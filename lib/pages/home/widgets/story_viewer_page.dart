import 'dart:async';
import 'dart:ui';

import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/discovery/discovery.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../api/ffi_core.dart';
import '../../../services/discovery_service.dart';
import '../../../services/media_service.dart';
import '../../../theme/theme.dart';
import '../../../utils/app_navigation.dart';
import '../../../utils/utils.dart';
import '../../activity/widgets/activity_comments_sheet.dart';

/// Full-screen Instagram-style story viewer for followed users' media updates.
class StoryViewerPage extends StatefulWidget {
  /// Ordered story groups across followed users.
  final List<UserStoryGroup> groups;

  /// Index of the initially opened user group in [groups].
  final int initialGroupIndex;

  /// Map of `userId -> maxSeenActivityId` at the time the viewer is opened.
  final Map<int, int> seenMaxActivityIdByUser;

  /// Story filtering mode separating unread and read viewer sessions.
  final StoryViewerFilterMode filterMode;

  /// Optional callback invoked when a story becomes active and is marked seen.
  final Future<void> Function(int userId, int activityId)? onStorySeen;

  /// Optional test override for toggling a story's like state.
  final Future<void> Function(int activityId)? onToggleLike;

  /// Optional callback invoked when a story's like or comment count updates.
  final void Function(UserActivity updatedActivity)? onActivityUpdated;

  /// Optional test override for opening the comments sheet.
  final void Function(BuildContext context, UserActivity activity)?
  onOpenComments;

  /// Optional override for loading full per-user story history.
  @visibleForTesting
  final Future<List<UserActivity>> Function(int userId)?
  fetchUserStoriesOverride;

  /// Duration each story segment plays before auto-advancing.
  final Duration storyDuration;

  /// Creates a full-screen story viewer page.
  const StoryViewerPage({
    super.key,
    required this.groups,
    this.initialGroupIndex = 0,
    this.seenMaxActivityIdByUser = const <int, int>{},
    this.filterMode = StoryViewerFilterMode.all,
    this.onStorySeen,
    this.onToggleLike,
    this.onActivityUpdated,
    this.onOpenComments,
    this.fetchUserStoriesOverride,
    this.storyDuration = const Duration(seconds: 5),
  });

  @override
  State<StoryViewerPage> createState() => _StoryViewerPageState();
}

class _StoryViewerPageState extends State<StoryViewerPage>
    with SingleTickerProviderStateMixin {
  late List<UserStoryGroup> _groups;
  late PageController _pageController;
  late AnimationController _progressController;
  late int _currentGroupIndex;
  late int _targetGroupIndex;
  bool _isPageTransitioning = false;
  bool _hasActivatedInitialStory = false;
  (int, int)? _lastActivatedStoryKey;
  final Map<int, int> _storyIndexByGroup = <int, int>{};
  final Set<int> _togglingLikeIds = <int>{};
  final Set<int> _revealedAdultStoryIds = <int>{};
  final Set<int> _hydratedUserIds = <int>{};

  @override
  void initState() {
    super.initState();
    _groups = widget.groups
        .map(
          (g) => UserStoryGroup(
            user: g.user,
            stories: List<UserActivity>.from(g.stories),
          ),
        )
        .toList();
    _currentGroupIndex = _groups.isEmpty
        ? 0
        : widget.initialGroupIndex.clamp(0, _groups.length - 1);
    _targetGroupIndex = _currentGroupIndex;

    for (var i = 0; i < _groups.length; i++) {
      _storyIndexByGroup[i] = _groups[i].firstUnseenIndex(
        widget.seenMaxActivityIdByUser,
      );
    }

    _pageController = PageController(initialPage: _currentGroupIndex);
    _progressController = AnimationController(
      vsync: this,
      duration: widget.storyDuration,
    )..addStatusListener(_onProgressStatusChanged);

    if (_groups.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _groups.isNotEmpty && !_hasActivatedInitialStory) {
          _activateCurrentStory();
        }
      });
    }
  }

  @override
  void dispose() {
    _progressController.removeStatusListener(_onProgressStatusChanged);
    _progressController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _onProgressStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted) {
      _advanceNext();
    }
  }

  UserStoryGroup get _activeGroup => _groups[_currentGroupIndex];

  int get _activeStoryIndex => _storyIndexByGroup[_currentGroupIndex] ?? 0;

  UserActivity get _activeStory => _activeGroup.stories[_activeStoryIndex];

  bool _isAdultSpoiled(UserActivity story) {
    return (story.media?.isAdult ?? false) &&
        !_revealedAdultStoryIds.contains(story.id);
  }

  void _revealAdultStory(UserActivity story) {
    if (!mounted) return;
    setState(() {
      _revealedAdultStoryIds.add(story.id);
    });
    if (_groups.isNotEmpty && story.id == _activeStory.id) {
      unawaited(_progressController.forward());
    }
  }

  void _activateCurrentStory({bool forceRestart = false}) {
    if (!mounted || _groups.isEmpty) return;
    _hasActivatedInitialStory = true;
    final group = _activeGroup;
    final story = _activeStory;
    final storyKey = (_currentGroupIndex, story.id);
    if (!forceRestart && _lastActivatedStoryKey == storyKey) return;
    _lastActivatedStoryKey = storyKey;
    _progressController
      ..stop()
      ..reset();
    if (!_isAdultSpoiled(story)) {
      unawaited(_progressController.forward());
    }
    _recordSeen(group.user.id, story.id);
    if (group.user.id > 0 && !_hydratedUserIds.contains(group.user.id)) {
      unawaited(_hydrateGroupStories(_currentGroupIndex));
    }
  }

  Future<void> _hydrateGroupStories(int groupIndex) async {
    if (groupIndex < 0 || groupIndex >= _groups.length) return;
    final group = _groups[groupIndex];
    final userId = group.user.id;
    if (userId <= 0 || !_hydratedUserIds.add(userId)) return;

    try {
      final fetched =
          await (widget.fetchUserStoriesOverride?.call(userId) ??
              DiscoveryService.getUserStories(userId));
      if (!mounted || groupIndex >= _groups.length) return;
      final latestGroup = _groups[groupIndex];
      final liveIdx = (_storyIndexByGroup[groupIndex] ?? 0).clamp(
        0,
        latestGroup.stories.length - 1,
      );
      final liveStoryId = latestGroup.stories.isNotEmpty
          ? latestGroup.stories[liveIdx].id
          : null;

      final merged = DiscoveryService.mergeUserStoriesForViewer(
        latestGroup.stories,
        fetched,
      );
      final filtered = UserStoryGroup.filterStoriesForMode(
        merged,
        userId: userId,
        seenMaxActivityIdByUser: widget.seenMaxActivityIdByUser,
        mode: widget.filterMode,
      );
      if (filtered.isEmpty) return;

      var preservedIndex = liveIdx.clamp(0, filtered.length - 1);
      if (liveStoryId != null) {
        final foundIdx = filtered.indexWhere((s) => s.id == liveStoryId);
        if (foundIdx != -1) {
          preservedIndex = foundIdx;
        }
      }

      setState(() {
        _groups[groupIndex] = UserStoryGroup(
          user: latestGroup.user,
          stories: filtered,
        );
        _storyIndexByGroup[groupIndex] = preservedIndex;
      });
    } on RateLimitException {
      if (mounted) {
        AppNavigation.showRateLimitToast();
      }
    } catch (_) {}
  }

  void _recordSeen(int userId, int activityId) {
    if (widget.onStorySeen != null) {
      unawaited(widget.onStorySeen!(userId, activityId));
    } else {
      unawaited(
        DiscoveryService.markStorySeen(userId: userId, activityId: activityId),
      );
    }
  }

  void _settlePendingPageTransition() {
    if (!_isPageTransitioning) return;
    _pageController.jumpToPage(_targetGroupIndex);
    _currentGroupIndex = _targetGroupIndex;
    _isPageTransitioning = false;
  }

  void _animateToGroup(int targetIndex) {
    _targetGroupIndex = targetIndex;
    _isPageTransitioning = true;
    unawaited(
      _pageController
          .animateToPage(
            targetIndex,
            duration: kAnimStandard,
            curve: kCurveEnter,
          )
          .whenComplete(() {
            if (mounted && _targetGroupIndex == targetIndex) {
              _isPageTransitioning = false;
            }
          }),
    );
  }

  void _advanceNext() {
    if (!mounted || _groups.isEmpty) return;
    _hasActivatedInitialStory = true;
    _settlePendingPageTransition();
    final group = _activeGroup;
    final currentStoryIdx = _activeStoryIndex;
    if (currentStoryIdx + 1 < group.stories.length) {
      setState(() {
        _storyIndexByGroup[_currentGroupIndex] = currentStoryIdx + 1;
      });
      _activateCurrentStory();
      return;
    }

    if (_currentGroupIndex + 1 < _groups.length) {
      _animateToGroup(_currentGroupIndex + 1);
      return;
    }

    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  void _stepPrevious() {
    if (!mounted || _groups.isEmpty) return;
    _hasActivatedInitialStory = true;
    _settlePendingPageTransition();
    final currentStoryIdx = _activeStoryIndex;
    if (currentStoryIdx > 0) {
      setState(() {
        _storyIndexByGroup[_currentGroupIndex] = currentStoryIdx - 1;
      });
      _activateCurrentStory();
      return;
    }

    if (_currentGroupIndex > 0) {
      _animateToGroup(_currentGroupIndex - 1);
      return;
    }

    _activateCurrentStory(forceRestart: true);
  }

  void _onPageChanged(int newGroupIndex) {
    if (!mounted) return;
    setState(() {
      _currentGroupIndex = newGroupIndex;
      if (!_isPageTransitioning) {
        _targetGroupIndex = newGroupIndex;
      }
    });
    _activateCurrentStory();
  }

  void _handleTapUp(TapUpDetails details, double width) {
    if (width <= 0) return;
    if (details.localPosition.dx < width * 0.3) {
      _stepPrevious();
    } else {
      _advanceNext();
    }
  }

  void _updateStoryInPlace(UserActivity updated) {
    for (var gIdx = 0; gIdx < _groups.length; gIdx++) {
      final stories = _groups[gIdx].stories;
      for (var sIdx = 0; sIdx < stories.length; sIdx++) {
        if (stories[sIdx].id == updated.id) {
          stories[sIdx] = updated;
        }
      }
    }
    widget.onActivityUpdated?.call(updated);
  }

  Future<void> _handleToggleLike(UserActivity story) async {
    if (_togglingLikeIds.contains(story.id)) return;
    final optimistic = story.toggleLikeOptimistic();

    setState(() {
      _togglingLikeIds.add(story.id);
      _updateStoryInPlace(optimistic);
    });

    try {
      if (widget.onToggleLike != null) {
        await widget.onToggleLike!(story.id);
      } else {
        await MediaService.toggleActivityLike(story.id);
      }
      if (!mounted) return;
      setState(() {
        _togglingLikeIds.remove(story.id);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _togglingLikeIds.remove(story.id);
        _updateStoryInPlace(story);
      });
    }
  }

  Future<void> _handleOpenComments(UserActivity story) async {
    _progressController.stop();
    if (widget.onOpenComments != null) {
      widget.onOpenComments!(context, story);
      if (mounted && !_isAdultSpoiled(_activeStory)) {
        unawaited(_progressController.forward());
      }
      return;
    }

    await ActivityCommentsSheet.show(
      context,
      activityId: story.id,
      initialReplyCount: story.replyCount,
      onReplyCountChanged: (newCount) {
        if (!mounted) return;
        setState(() {
          _updateStoryInPlace(story.copyWith(replyCount: newCount));
        });
      },
    );

    if (mounted && !_isAdultSpoiled(_activeStory)) {
      unawaited(_progressController.forward());
    }
  }

  Future<void> _handleOpenMedia(int mediaId) async {
    if (mediaId <= 0) return;
    _progressController.stop();
    await AppNavigation.toMedia(context, mediaId);
    if (mounted && !_isAdultSpoiled(_activeStory)) {
      unawaited(_progressController.forward());
    }
  }

  Future<void> _handleOpenAuthor(UserActivityAuthor author) async {
    if (author.id <= 0) return;
    _progressController.stop();
    await AppNavigation.toProfile(
      context,
      userId: author.id,
      username: author.name,
    );
    if (mounted && !_isAdultSpoiled(_activeStory)) {
      unawaited(_progressController.forward());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_groups.isEmpty) {
      return const Scaffold(backgroundColor: bgColor, body: SizedBox.shrink());
    }

    return Scaffold(
      backgroundColor: bgColor,
      body: PageView.builder(
        controller: _pageController,
        itemCount: _groups.length,
        onPageChanged: _onPageChanged,
        itemBuilder: (context, groupIndex) {
          final group = _groups[groupIndex];
          final storyIndex = (_storyIndexByGroup[groupIndex] ?? 0).clamp(
            0,
            group.stories.length - 1,
          );
          final story = group.stories[storyIndex];
          final isCurrentPage = groupIndex == _currentGroupIndex;

          return _buildGroupPage(
            context,
            group: group,
            story: story,
            storyIndex: storyIndex,
            isCurrentPage: isCurrentPage,
          );
        },
      ),
    );
  }

  Widget _buildGroupPage(
    BuildContext context, {
    required UserStoryGroup group,
    required UserActivity story,
    required int storyIndex,
    required bool isCurrentPage,
  }) {
    final accentColor = ColorUtils.fromHex(
      story.media?.coverImage.color,
      fallback: paletteBlueDark,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (details) => _handleTapUp(details, constraints.maxWidth),
          onLongPressStart: (_) => _progressController.stop(),
          onLongPressEnd: (_) {
            if (mounted && !_isAdultSpoiled(_activeStory)) {
              unawaited(_progressController.forward());
            }
          },
          onLongPressCancel: () {
            if (mounted && !_isAdultSpoiled(_activeStory)) {
              unawaited(_progressController.forward());
            }
          },
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.lerp(bgColor, accentColor, 0.42)!,
                  Color.lerp(bgColor, accentColor, 0.18)!,
                  bgColor,
                ],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  _buildHeader(
                    context,
                    group: group,
                    story: story,
                    activeStoryIndex: storyIndex,
                    isCurrentPage: isCurrentPage,
                  ),
                  Expanded(
                    child: _buildStoryCenterContent(
                      context,
                      story: story,
                      accentColor: accentColor,
                    ),
                  ),
                  _buildFooterActions(context, story: story),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(
    BuildContext context, {
    required UserStoryGroup group,
    required UserActivity story,
    required int activeStoryIndex,
    required bool isCurrentPage,
  }) {
    final timeStr = story.createdAt > 0
        ? timeago.format(
            DateTime.fromMillisecondsSinceEpoch(story.createdAt * 1000),
          )
        : '';
    final avatarSize = getResponsiveSize(context, 36);

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: List.generate(group.stories.length, (idx) {
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: idx + 1 < group.stories.length ? 4 : 0,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: SizedBox(
                      height: 3,
                      child: AnimatedBuilder(
                        animation: _progressController,
                        builder: (context, _) {
                          final double value;
                          if (idx < activeStoryIndex) {
                            value = 1.0;
                          } else if (idx > activeStoryIndex) {
                            value = 0.0;
                          } else {
                            value = isCurrentPage
                                ? _progressController.value
                                : 0.0;
                          }
                          return LinearProgressIndicator(
                            value: value,
                            backgroundColor: textHint,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              textPrimary,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () => _handleOpenAuthor(group.user),
                    behavior: HitTestBehavior.opaque,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppNetworkImage(
                          imageUrl: group.user.avatarUrl,
                          width: avatarSize,
                          height: avatarSize,
                          borderRadius: BorderRadius.circular(avatarSize / 2),
                          fallbackIcon: LucideIcons.user,
                          checkDefault: true,
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            group.user.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: textPrimary,
                              fontSize: fontBody(context),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (timeStr.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Text(
                            timeStr,
                            style: TextStyle(
                              color: textMuted,
                              fontSize: fontSmall(context),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(LucideIcons.x, color: textPrimary),
                tooltip: 'Close',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStoryCenterContent(
    BuildContext context, {
    required UserActivity story,
    required Color accentColor,
  }) {
    final media = story.media;
    final coverUrl = (media?.coverImage.extraLarge.isNotEmpty ?? false)
        ? media!.coverImage.extraLarge
        : (media?.coverImage.large ?? '');
    final posterWidth = getResponsiveSize(context, 220);
    final posterHeight = getResponsiveSize(context, 315);
    final mediaId = media?.id ?? 0;
    final mediaTitle = story.mediaDisplayTitle;
    final isAdult = media?.isAdult ?? false;
    final isSpoiled = _isAdultSpoiled(story);

    final Widget content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => _handleOpenMedia(mediaId),
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: posterWidth,
                height: posterHeight,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.7),
                    width: 2,
                  ),
                  boxShadow: const [cardShadow],
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AppNetworkImage(
                      imageUrl: coverUrl,
                      width: posterWidth,
                      height: posterHeight,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    if (isAdult)
                      const Positioned(top: 10, left: 10, child: AdultBadge()),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            story.formattedListPrefix,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textSecondary,
              fontSize: fontMedium(context),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          if (mediaTitle.isNotEmpty)
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () => _handleOpenMedia(mediaId),
                behavior: HitTestBehavior.opaque,
                child: Text(
                  mediaTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: getResponsiveFontSize(context, 21.0),
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    if (!isSpoiled) {
      return content;
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        IgnorePointer(
          child: ClipRect(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: content,
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: ColoredBox(color: bgColor.withValues(alpha: 0.55)),
          ),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: surfaceBackgroundDark,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: cardBorderColor),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  LucideIcons.eyeOff,
                  color: adultBadge,
                  size: getResponsiveSize(context, 32),
                ),
                const SizedBox(height: 10),
                const AdultBadge(),
                const SizedBox(height: 12),
                Text(
                  'Sensitive Content',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: fontLarge(context),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'This story contains 18+ adult media. Tap below to reveal.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: textSecondary,
                    fontSize: fontSmall(context),
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 18),
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () => _revealAdultStory(story),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: surfaceBackground,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: cardBorderColor),
                      ),
                      child: Text(
                        'Show Content',
                        style: TextStyle(
                          color: textPrimary,
                          fontSize: fontBody(context),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFooterActions(
    BuildContext context, {
    required UserActivity story,
  }) {
    final isLiked = story.isLiked;
    final iconSize = getResponsiveSize(context, 20);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => _handleToggleLike(story),
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isLiked
                      ? paletteRed.withValues(alpha: 0.22)
                      : surfaceBackgroundDark,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isLiked ? paletteRed : cardBorderColor,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    LucideHeartIcon(
                      isFilled: isLiked,
                      color: isLiked ? paletteRed : textPrimary,
                      size: iconSize,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      StringUtils.formatCompactNumber(story.likeCount),
                      style: TextStyle(
                        color: isLiked ? paletteRed : textPrimary,
                        fontSize: fontBody(context),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => _handleOpenComments(story),
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: surfaceBackgroundDark,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: cardBorderColor),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      LucideIcons.messageSquare,
                      color: textPrimary,
                      size: iconSize,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      StringUtils.formatCompactNumber(story.replyCount),
                      style: TextStyle(
                        color: textPrimary,
                        fontSize: fontBody(context),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

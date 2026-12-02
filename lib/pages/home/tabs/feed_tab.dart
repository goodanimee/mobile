import 'dart:async';

import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../api/ffi_core.dart';
import '../../../services/activity_service.dart';
import '../../../services/media_service.dart';
import '../../../theme/theme.dart';
import '../../../utils/app_navigation.dart';
import '../../activity/activity_composer_page.dart';
import '../../activity/widgets/activity_action_dialogs.dart';
import '../../activity/widgets/activity_composer_prompt_card.dart';
import '../../profile/widgets/user_activity_card.dart';

/// Signature for fetching a page of global or following feed activities.
typedef FetchActivityFeedCallback =
    Future<UserActivityPage> Function({
      required ActivityFeedScope scope,
      required ActivityFeedTypeFilter filter,
      required bool hasReplies,
      required int page,
      required bool forceRefresh,
    });

/// Signature for toggling a like on an activity item.
typedef ToggleFeedActivityLikeCallback = Future<void> Function(int activityId);

/// Activity feed tab displaying Following or Global activity streams.
class ActivityFeedTab extends StatefulWidget {
  /// Currently active feed scope (Following or Global).
  final ActivityFeedScope scope;

  /// Callback invoked when the user taps the scope pill in the header.
  final VoidCallback? onToggleScope;

  /// Optional test override for fetching feed pages.
  final FetchActivityFeedCallback? fetchFeed;

  /// Optional test override for toggling activity likes.
  final ToggleFeedActivityLikeCallback? toggleLike;

  /// Optional test override for opening a media details page.
  final ValueChanged<int>? onOpenMedia;

  /// Optional test override for opening a user profile page.
  final ActivityUserTapCallback? onOpenUser;

  /// Optional test override for opening a full activity post page.
  final Future<UserActivity?> Function(UserActivity activity)? onOpenPost;

  /// Creates the activity feed tab.
  const ActivityFeedTab({
    super.key,
    required this.scope,
    this.onToggleScope,
    this.fetchFeed,
    this.toggleLike,
    this.onOpenMedia,
    this.onOpenUser,
    this.onOpenPost,
  });

  @override
  State<ActivityFeedTab> createState() => ActivityFeedTabState();
}

/// Public state for [ActivityFeedTab] exposing composer trigger support.
class ActivityFeedTabState extends State<ActivityFeedTab> {
  final List<UserActivity> _activities = <UserActivity>[];
  final Set<int> _togglingIds = <int>{};

  Timer? _rateLimitRetryTimer;
  StreamSubscription<int>? _deletedSub;
  StreamSubscription<ActivityUpdateEvent>? _updatedSub;
  int? _viewerId;
  ActivityFeedTypeFilter _selectedFilter = ActivityFeedTypeFilter.all;
  bool _hasReplies = false;
  int _currentPage = 1;
  bool _hasNextPage = false;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  int _requestToken = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_loadViewerId());
    _deletedSub = ActivityService.deletedActivityStream.listen(
      _removeLocalById,
    );
    _updatedSub = ActivityService.updatedActivityStream.listen((event) {
      _upsertLocal(
        event.activity,
        prependIfMissing:
            event.isCreate && event.activity.kind != UserActivityKind.message,
      );
    });
    unawaited(_loadFirstPage());
  }

  Future<void> _loadViewerId() async {
    final id = await resolveViewerIdSafely();
    if (mounted && id != null) {
      setState(() => _viewerId = id);
    }
  }

  @override
  void didUpdateWidget(ActivityFeedTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scope != widget.scope) {
      _rateLimitRetryTimer?.cancel();
      _rateLimitRetryTimer = null;
      _activities.clear();
      _currentPage = 1;
      _hasNextPage = false;
      _isLoadingMore = false;
      _error = null;
      unawaited(_loadFirstPage());
    }
  }

  @override
  void dispose() {
    _rateLimitRetryTimer?.cancel();
    _deletedSub?.cancel();
    _updatedSub?.cancel();
    super.dispose();
  }

  void _removeLocalById(int activityId) {
    if (!mounted) return;
    final hasMatch = _activities.any((a) => a.id == activityId);
    if (!hasMatch) return;
    setState(() {
      _activities.removeWhere((a) => a.id == activityId);
    });
  }

  void _upsertLocal(UserActivity activity, {bool prependIfMissing = false}) {
    if (!mounted) return;
    final idx = _activities.indexWhere((a) => a.id == activity.id);
    if (idx != -1) {
      setState(() => _activities[idx] = activity);
      return;
    }
    if (!prependIfMissing) return;
    if (_hasReplies ||
        !_selectedFilter.apiTypes.contains(activity.type.toUpperCase())) {
      return;
    }
    setState(() => _activities.insert(0, activity));
  }

  /// Opens the status post composer and prepends the published post locally.
  Future<void> openStatusComposer() async {
    final created = await AppNavigation.toActivityComposer(
      context,
      mode: ActivityComposerMode.status,
    );
    if (created != null && mounted) {
      _upsertLocal(created, prependIfMissing: true);
    }
  }

  Future<UserActivityPage> _performFetch({
    required int page,
    required bool forceRefresh,
    required int requestToken,
  }) {
    final activeScope = widget.scope;
    final activeFilter = _selectedFilter;
    final activeHasReplies = _hasReplies;

    final fetcher = widget.fetchFeed;
    if (fetcher != null) {
      return fetcher(
        scope: activeScope,
        filter: activeFilter,
        hasReplies: activeHasReplies,
        page: page,
        forceRefresh: forceRefresh,
      );
    }

    return ActivityService.getActivityFeed(
      scope: activeScope,
      filter: activeFilter,
      hasReplies: activeHasReplies,
      page: page,
      forceRefresh: forceRefresh,
      onBackgroundUpdated: page == 1
          ? (fresh) {
              if (!mounted ||
                  requestToken != _requestToken ||
                  widget.scope != activeScope ||
                  _selectedFilter != activeFilter ||
                  _hasReplies != activeHasReplies) {
                return;
              }
              setState(() {
                _activities
                  ..clear()
                  ..addAll(fresh.activities);
                _currentPage = fresh.pageInfo.currentPage > 0
                    ? fresh.pageInfo.currentPage
                    : 1;
                _hasNextPage = fresh.pageInfo.hasNextPage;
                _isLoading = false;
                _error = null;
              });
            }
          : null,
      onBackgroundError: (error) {
        if (!mounted || requestToken != _requestToken) return;
        if (error is RateLimitException) {
          AppNavigation.showRateLimitToast();
        }
      },
    );
  }

  Future<void> _performToggleLike(int activityId) async {
    final toggler = widget.toggleLike;
    if (toggler != null) {
      await toggler(activityId);
      return;
    }
    await MediaService.toggleActivityLike(activityId);
  }

  Future<void> _loadFirstPage({bool forceRefresh = false}) async {
    _rateLimitRetryTimer?.cancel();
    _rateLimitRetryTimer = null;
    final token = ++_requestToken;
    setState(() {
      _isLoading = _activities.isEmpty;
      _isLoadingMore = false;
      _error = null;
    });

    try {
      final page = await _performFetch(
        page: 1,
        forceRefresh: forceRefresh,
        requestToken: token,
      );
      if (!mounted || token != _requestToken) return;
      setState(() {
        _activities
          ..clear()
          ..addAll(page.activities);
        _currentPage = page.pageInfo.currentPage > 0
            ? page.pageInfo.currentPage
            : 1;
        _hasNextPage = page.pageInfo.hasNextPage;
        _isLoading = false;
        _error = null;
      });
    } on RateLimitException catch (e) {
      if (!mounted || token != _requestToken) return;
      if (_activities.isNotEmpty) {
        setState(() {
          _isLoading = false;
          _error = null;
        });
        AppNavigation.showRateLimitToast();
        return;
      }
      setState(() {
        _isLoading = true;
        _error = null;
      });
      AppNavigation.showDelayedLoadToast();
      final delaySeconds = e.retryAfterSeconds > 0 ? e.retryAfterSeconds : 60;
      _rateLimitRetryTimer?.cancel();
      _rateLimitRetryTimer = Timer(
        Duration(seconds: delaySeconds),
        () => unawaited(_loadFirstPage(forceRefresh: forceRefresh)),
      );
    } catch (e) {
      if (!mounted || token != _requestToken) return;
      if (_activities.isNotEmpty) {
        setState(() => _isLoading = false);
        return;
      }
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _loadNextPage() async {
    if (_isLoading || _isLoadingMore || !_hasNextPage) return;
    final token = _requestToken;
    setState(() => _isLoadingMore = true);

    try {
      final nextPageNum = _currentPage + 1;
      final page = await _performFetch(
        page: nextPageNum,
        forceRefresh: false,
        requestToken: token,
      );
      if (!mounted || token != _requestToken) return;
      final existingIds = _activities.map((a) => a.id).toSet();
      final newActivities = page.activities
          .where((a) => existingIds.add(a.id))
          .toList();
      setState(() {
        _activities.addAll(newActivities);
        _currentPage = page.pageInfo.currentPage > 0
            ? page.pageInfo.currentPage
            : nextPageNum;
        _hasNextPage = page.pageInfo.hasNextPage;
        _isLoadingMore = false;
      });
    } on RateLimitException {
      if (!mounted || token != _requestToken) return;
      setState(() => _isLoadingMore = false);
      AppNavigation.showRateLimitToast();
    } catch (_) {
      if (!mounted || token != _requestToken) return;
      setState(() => _isLoadingMore = false);
    }
  }

  void _selectFilter(ActivityFeedTypeFilter filter) {
    if (_selectedFilter == filter) return;
    setState(() {
      _selectedFilter = filter;
      _activities.clear();
      _currentPage = 1;
      _hasNextPage = false;
    });
    unawaited(_loadFirstPage());
  }

  void _toggleHasReplies() {
    setState(() {
      _hasReplies = !_hasReplies;
      _activities.clear();
      _currentPage = 1;
      _hasNextPage = false;
    });
    unawaited(_loadFirstPage());
  }

  void _rollbackToggleLike(int activityId, UserActivity previous) {
    setState(() {
      final rollbackIdx = _activities.indexWhere((a) => a.id == activityId);
      if (rollbackIdx != -1) {
        _activities[rollbackIdx] = previous;
      }
      _togglingIds.remove(activityId);
    });
  }

  Future<void> _handleToggleLike(UserActivity activity) async {
    if (_togglingIds.contains(activity.id)) return;

    final index = _activities.indexWhere((a) => a.id == activity.id);
    if (index == -1) return;

    final previous = _activities[index];
    final optimistic = previous.toggleLikeOptimistic();

    setState(() {
      _togglingIds.add(activity.id);
      _activities[index] = optimistic;
    });

    try {
      await _performToggleLike(activity.id);
      if (mounted) {
        setState(() => _togglingIds.remove(activity.id));
      }
    } on RateLimitException {
      if (!mounted) return;
      _rollbackToggleLike(activity.id, previous);
      AppNavigation.showRateLimitToast();
    } catch (e) {
      if (!mounted) return;
      _rollbackToggleLike(activity.id, previous);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to update like: $e')));
    }
  }

  Future<void> _handleOpenPost(UserActivity activity) async {
    final openOverride = widget.onOpenPost;
    final updated = openOverride != null
        ? await openOverride(activity)
        : await AppNavigation.toActivity(
            context,
            initialActivity: activity,
            onDeleted: () => _removeLocalById(activity.id),
          );
    if (updated != null && mounted) {
      _upsertLocal(updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(),
        const SizedBox(height: 12),
        _buildFilterBar(),
        const SizedBox(height: 12),
        Expanded(child: _buildBody()),
      ],
    );
  }

  Widget _buildHeader() {
    final isFollowing = widget.scope == ActivityFeedScope.following;
    final tooltip = isFollowing
        ? 'Switch to Global Feed'
        : 'Switch to Following Feed';

    return Container(
      height: 56,
      decoration: const BoxDecoration(
        color: bgColor,
        border: Border(bottom: BorderSide(color: cardBorderColor)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          const Text(
            'Feed',
            style: TextStyle(
              color: textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              height: 1.0,
            ),
          ),
          const SizedBox(width: 10),
          Tooltip(
            message: tooltip,
            child: Material(
              color: paletteBlue.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                onTap: widget.onToggleScope,
                borderRadius: BorderRadius.circular(20),
                splashColor: pressBgColor,
                highlightColor: pressBgColor,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: paletteBlue.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isFollowing ? LucideIcons.users : LucideIcons.globe,
                        size: 14,
                        color: paletteBlue,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        widget.scope.label,
                        style: const TextStyle(
                          color: textPrimary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (
                    var i = 0;
                    i < ActivityFeedTypeFilter.values.length;
                    i++
                  ) ...[
                    if (i > 0) const SizedBox(width: 8),
                    _buildTypePill(ActivityFeedTypeFilter.values[i]),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          _buildHasRepliesPill(),
        ],
      ),
    );
  }

  Widget _buildTypePill(ActivityFeedTypeFilter filter) {
    final isSelected = _selectedFilter == filter;
    return Material(
      color: isSelected ? paletteBlue.withValues(alpha: 0.2) : hoverBgColor,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: () => _selectFilter(filter),
        borderRadius: BorderRadius.circular(20),
        splashColor: pressBgColor,
        highlightColor: pressBgColor,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? borderColor : cardBorderColor,
            ),
          ),
          child: Text(
            filter.label,
            style: TextStyle(
              color: isSelected ? textPrimary : textSecondary,
              fontSize: 12.5,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHasRepliesPill() {
    final activeIconColor = Color.lerp(paletteGreen, Colors.white, 0.25)!;
    return Material(
      color: _hasReplies
          ? paletteGreen.withValues(alpha: 0.22)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: _toggleHasReplies,
        borderRadius: BorderRadius.circular(20),
        splashColor: pressBgColor,
        highlightColor: pressBgColor,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _hasReplies ? paletteGreen : cardBorderColor,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                LucideIcons.messageSquare,
                size: 13,
                color: _hasReplies ? activeIconColor : textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                'Has Replies',
                style: TextStyle(
                  color: _hasReplies ? textPrimary : textSecondary,
                  fontSize: 12.5,
                  fontWeight: _hasReplies ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading && _activities.isEmpty) {
      return _buildLoadingSkeleton();
    }

    if (_error != null && _activities.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _loadFirstPage(forceRefresh: true),
        color: paletteBlue,
        backgroundColor: hoverBgColor,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            AppErrorView(
              message: _error!,
              topPadding: 64,
              onRetry: () => unawaited(_loadFirstPage(forceRefresh: true)),
            ),
          ],
        ),
      );
    }

    if (_activities.isEmpty) {
      final isDefaultFollowing =
          widget.scope == ActivityFeedScope.following &&
          _selectedFilter == ActivityFeedTypeFilter.all &&
          !_hasReplies;
      return RefreshIndicator(
        onRefresh: () => _loadFirstPage(forceRefresh: true),
        color: paletteBlue,
        backgroundColor: hoverBgColor,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
          children: [
            if (_viewerId != null) ...[
              ActivityComposerPromptCard(
                promptText: "Write what's on your mind...",
                onTap: () => unawaited(openStatusComposer()),
              ),
              const SizedBox(height: 56),
            ] else
              const SizedBox(height: 72),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    LucideIcons.activity,
                    size: 42,
                    color: textHint.withValues(alpha: 0.45),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isDefaultFollowing
                        ? 'No following activity yet.'
                        : 'No matching activity.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: textMuted, fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final showPrompt = _viewerId != null;
    final totalCount =
        (showPrompt ? 1 : 0) + _activities.length + (_isLoadingMore ? 1 : 0);

    return RefreshIndicator(
      onRefresh: () => _loadFirstPage(forceRefresh: true),
      color: paletteBlue,
      backgroundColor: hoverBgColor,
      child: PagedScrollListener(
        hasMore: _hasNextPage && !_isLoading,
        isLoading: _isLoadingMore,
        onLoadMore: _loadNextPage,
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
          itemCount: totalCount,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            if (showPrompt && index == 0) {
              return ActivityComposerPromptCard(
                promptText: "Write what's on your mind...",
                onTap: () => unawaited(openStatusComposer()),
              );
            }
            final activityIndex = showPrompt ? index - 1 : index;
            if (activityIndex >= _activities.length) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: AppLoadingIndicator(topPadding: 0),
              );
            }
            final activity = _activities[activityIndex];
            final canManage =
                activity.canEdit(_viewerId) || activity.canDelete(_viewerId);
            return UserActivityCard(
              activity: activity,
              isLargeFeedCard: true,
              maxContentHeight: 300.0,
              isTogglingLike: _togglingIds.contains(activity.id),
              onToggleLike: () => unawaited(_handleToggleLike(activity)),
              onOpenMedia: widget.onOpenMedia,
              onOpenUser: widget.onOpenUser,
              onOpenPost: () => unawaited(_handleOpenPost(activity)),
              onLongPress: canManage
                  ? () => unawaited(
                      handleActivityLongPress(
                        context,
                        activity: activity,
                        viewerId: _viewerId,
                        onUpdated: _upsertLocal,
                        onDeleted: _removeLocalById,
                      ),
                    )
                  : null,
            );
          },
        ),
      ),
    );
  }

  Widget _buildLoadingSkeleton() {
    return SkeletonShimmer(
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
        itemCount: 4,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, _) {
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: hoverBgColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: cardBorderColor),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SkeletonBox(width: 30, height: 30, borderRadius: 15),
                    SizedBox(width: 10),
                    SkeletonBox(width: 110, height: 14),
                    Spacer(),
                    SkeletonBox(width: 48, height: 12),
                  ],
                ),
                SizedBox(height: 12),
                SkeletonBox(width: double.infinity, height: 16),
                SizedBox(height: 8),
                SkeletonBox(width: 220, height: 14),
              ],
            ),
          );
        },
      ),
    );
  }
}

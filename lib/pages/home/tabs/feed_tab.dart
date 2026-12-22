import 'dart:async';

import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../api/ffi_core.dart';
import '../../../services/activity_service.dart';
import '../../../services/app_settings_service.dart';
import '../../../services/floating_notification_service.dart';
import '../../../services/media_service.dart';
import '../../../theme/theme.dart';
import '../../../utils/activity_feed_controller.dart';
import '../../../utils/adult_content_filter.dart';
import '../../../utils/app_navigation.dart';
import '../../activity/activity_composer_page.dart';
import '../../activity/widgets/activity_action_dialogs.dart';
import '../../activity/widgets/activity_composer_prompt_card.dart';
import '../../activity/widgets/user_activity_card.dart';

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

  /// Creates state for [ActivityFeedTab].
  @override
  State<ActivityFeedTab> createState() => ActivityFeedTabState();
}

/// Public state for [ActivityFeedTab] exposing composer trigger support.
class ActivityFeedTabState extends State<ActivityFeedTab> {
  late final ActivityFeedController _controller;
  ActivityFeedTypeFilter _selectedFilter = ActivityFeedTypeFilter.all;
  bool _hasReplies = false;

  /// Initializes feed state, stream listeners, and loads the first page.
  @override
  void initState() {
    super.initState();
    _controller = ActivityFeedController(
      shouldPrependStreamCreate: (event) =>
          event.activity.kind != UserActivityKind.message,
      matchesPrependFilter: (activity) =>
          !_hasReplies &&
          _selectedFilter.apiTypes.contains(activity.type.toUpperCase()),
    )..addListener(_onControllerChanged);
    AppSettingsService.adultActivitiesListenable.addListener(
      _onAdultActivitiesChanged,
    );
    unawaited(_controller.loadViewerId());
    unawaited(_loadFirstPage());
  }

  void _onAdultActivitiesChanged() {
    if (mounted) setState(() {});
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  /// Reloads the feed when the requested [scope] changes.
  @override
  void didUpdateWidget(ActivityFeedTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scope != widget.scope) {
      unawaited(_loadFirstPage(clearBeforeLoad: true));
    }
  }

  /// Removes listeners and disposes the feed controller.
  @override
  void dispose() {
    AppSettingsService.adultActivitiesListenable.removeListener(
      _onAdultActivitiesChanged,
    );
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    super.dispose();
  }

  /// Opens the status post composer and prepends the published post locally.
  Future<void> openStatusComposer() async {
    final created = await AppNavigation.toActivityComposer(
      context,
      mode: ActivityComposerMode.status,
    );
    if (created != null && mounted) {
      _controller.upsertLocal(created, prependIfMissing: true);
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
                  widget.scope != activeScope ||
                  _selectedFilter != activeFilter ||
                  _hasReplies != activeHasReplies) {
                return;
              }
              _controller.applyBackgroundUpdate(
                fresh,
                requestToken: requestToken,
              );
            }
          : null,
      onBackgroundError: (error) {
        if (!mounted || !_controller.isCurrentToken(requestToken)) return;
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

  Future<void> _loadFirstPage({
    bool forceRefresh = false,
    bool clearBeforeLoad = false,
  }) {
    return _controller.loadFirstPage(
      clearBeforeLoad: clearBeforeLoad,
      fetch: (token) => _performFetch(
        page: 1,
        forceRefresh: forceRefresh,
        requestToken: token,
      ),
    );
  }

  Future<void> _loadNextPage() {
    return _controller.loadMore(
      fetch: (nextPage, token) => _performFetch(
        page: nextPage,
        forceRefresh: false,
        requestToken: token,
      ),
    );
  }

  void _selectFilter(ActivityFeedTypeFilter filter) {
    if (_selectedFilter == filter) return;
    setState(() => _selectedFilter = filter);
    unawaited(_loadFirstPage(clearBeforeLoad: true));
  }

  void _toggleHasReplies() {
    setState(() => _hasReplies = !_hasReplies);
    unawaited(_loadFirstPage(clearBeforeLoad: true));
  }

  Future<void> _handleToggleLike(UserActivity activity) {
    return _controller.toggleLike(
      activity,
      performToggle: _performToggleLike,
      onError: (e) {
        if (!mounted) return;
        AppNavigation.showToast(
          'Failed to update like: $e',
          tone: FloatingToastTone.error,
        );
      },
    );
  }

  Future<void> _handleOpenPost(UserActivity activity) async {
    final openOverride = widget.onOpenPost;
    final updated = openOverride != null
        ? await openOverride(activity)
        : await AppNavigation.toActivity(
            context,
            initialActivity: activity,
            onDeleted: () => _controller.removeLocalById(activity.id),
          );
    if (updated != null && mounted) {
      _controller.upsertLocal(updated);
    }
  }

  /// Builds the activity feed tab layout.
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
          Text(
            'Feed',
            style: TextStyle(
              color: textPrimary,
              fontSize: fontHeading(context),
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
                        style: TextStyle(
                          color: textPrimary,
                          fontSize: fontSmall(context),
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
    return AppFilterChip(
      label: filter.label,
      selected: _selectedFilter == filter,
      onTap: () => _selectFilter(filter),
    );
  }

  Widget _buildHasRepliesPill() {
    final activeIconColor = Color.lerp(paletteGreen, textPrimary, 0.25)!;
    return AppFilterChip(
      label: 'Has Replies',
      selected: _hasReplies,
      onTap: _toggleHasReplies,
      icon: LucideIcons.messageSquare,
      iconSize: 13,
      iconColor: _hasReplies ? activeIconColor : textSecondary,
      selectedBackgroundColor: paletteGreen.withValues(alpha: 0.22),
      unselectedBackgroundColor: transparentColor,
      selectedBorderColor: paletteGreen,
    );
  }

  Widget _buildBody() {
    final rawActivities = _controller.activities;
    final viewerId = _controller.viewerId;
    final displayAdult = AppSettingsService.effectiveDisplayAdultActivities;
    final activities = rawActivities
        .where(
          (a) => isActivityVisibleForAdultSetting(
            a,
            displayAdult: displayAdult,
            viewerId: viewerId,
          ),
        )
        .toList();

    if (_controller.isLoading && rawActivities.isEmpty) {
      return _buildLoadingSkeleton();
    }

    if (_controller.error != null && rawActivities.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _loadFirstPage(forceRefresh: true),
        color: paletteBlue,
        backgroundColor: hoverBgColor,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            AppErrorView(
              message: _controller.error!,
              topPadding: 64,
              onRetry: () => unawaited(_loadFirstPage(forceRefresh: true)),
            ),
          ],
        ),
      );
    }

    if (activities.isEmpty) {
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
            if (viewerId != null) ...[
              ActivityComposerPromptCard(
                promptText: "Write what's on your mind...",
                onTap: () => unawaited(openStatusComposer()),
              ),
              const SizedBox(height: 56),
            ] else
              const SizedBox(height: 72),
            AppEmptyState(
              icon: LucideIcons.activity,
              iconSize: 42,
              padding: EdgeInsets.zero,
              message: isDefaultFollowing
                  ? 'No following activity yet.'
                  : 'No matching activity.',
            ),
          ],
        ),
      );
    }

    final showPrompt = viewerId != null;
    final totalCount =
        (showPrompt ? 1 : 0) +
        activities.length +
        (_controller.isLoadingMore ? 1 : 0);

    return RefreshIndicator(
      onRefresh: () => _loadFirstPage(forceRefresh: true),
      color: paletteBlue,
      backgroundColor: hoverBgColor,
      child: PagedScrollListener(
        hasMore: _controller.hasNextPage && !_controller.isLoading,
        isLoading: _controller.isLoadingMore,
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
            if (activityIndex >= activities.length) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: AppLoadingIndicator(topPadding: 0),
              );
            }
            final activity = activities[activityIndex];
            final canManage =
                activity.canEdit(viewerId) || activity.canDelete(viewerId);
            return UserActivityCard(
              activity: activity,
              isLargeFeedCard: true,
              maxContentHeight: 300.0,
              isTogglingLike: _controller.isTogglingLike(activity.id),
              onToggleLike: () => unawaited(_handleToggleLike(activity)),
              onOpenMedia: widget.onOpenMedia,
              onOpenUser: widget.onOpenUser,
              onOpenPost: () => unawaited(_handleOpenPost(activity)),
              onLongPress: canManage
                  ? () => unawaited(
                      handleActivityLongPress(
                        context,
                        activity: activity,
                        viewerId: viewerId,
                        onUpdated: _controller.upsertLocal,
                        onDeleted: _controller.removeLocalById,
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

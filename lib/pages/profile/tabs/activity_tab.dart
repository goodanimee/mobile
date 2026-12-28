import 'dart:async';

import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../api/ffi_core.dart';
import '../../../services/activity_service.dart';
import '../../../services/app_settings_service.dart';
import '../../../services/floating_notification_service.dart';
import '../../../services/media_service.dart';
import '../../../services/user_service.dart';
import '../../../theme/theme.dart';
import '../../../utils/activity_feed_controller.dart';
import '../../../utils/adult_content_filter.dart';
import '../../../utils/app_navigation.dart';
import '../../activity/activity_composer_page.dart';
import '../../activity/widgets/activity_action_dialogs.dart';
import '../../activity/widgets/activity_composer_prompt_card.dart';
import '../../activity/widgets/user_activity_card.dart';

/// Signature for fetching a page of user activities.
typedef FetchUserActivitiesCallback =
    Future<UserActivityPage> Function({
      required int userId,
      required int page,
      required List<String> typeIn,
    });

/// Signature for toggling a like on an activity item.
typedef ToggleActivityLikeCallback = Future<void> Function(int activityId);

/// Profile tab displaying a user's chronological activity stream with type filters.
class ProfileActivityTab extends StatefulWidget {
  /// Target profile user ID.
  final int userId;

  /// Optional parent scroll controller driving infinite pagination.
  final ScrollController? scrollController;

  /// Monotonic counter incremented when the parent profile refreshes.
  final int refreshTrigger;

  /// Optional cached initial `All` page from parent state.
  final UserActivityPage? initialPage;

  /// Callback invoked when page 1 of `All` activities loads or updates.
  final ValueChanged<UserActivityPage>? onInitialPageLoaded;

  /// Optional override for fetching activities (used in tests).
  final FetchUserActivitiesCallback? fetchActivities;

  /// Optional override for toggling likes (used in tests).
  final ToggleActivityLikeCallback? toggleLike;

  /// Optional override for media card navigation.
  final ValueChanged<int>? onOpenMedia;

  /// Optional override for user profile navigation.
  final ActivityUserTapCallback? onOpenUser;

  /// Whether the displayed profile belongs to the signed-in viewer.
  final bool isSelf;

  /// Whether the viewer can compose a post or message on this profile.
  final bool canCompose;

  /// Authenticated viewer ID used for compose/edit/delete permissions.
  final int? viewerId;

  /// Profile owner's username for message composer subtitles.
  final String? profileUsername;

  /// Callback invoked when an activity is created or edited.
  final ValueChanged<UserActivity>? onActivityUpserted;

  /// Callback invoked when an activity is deleted.
  final ValueChanged<int>? onActivityDeleted;

  /// Creates a profile activity tab.
  const ProfileActivityTab({
    super.key,
    required this.userId,
    this.scrollController,
    this.refreshTrigger = 0,
    this.initialPage,
    this.onInitialPageLoaded,
    this.fetchActivities,
    this.toggleLike,
    this.onOpenMedia,
    this.onOpenUser,
    this.isSelf = false,
    this.canCompose = true,
    this.viewerId,
    this.profileUsername,
    this.onActivityUpserted,
    this.onActivityDeleted,
  });

  /// Creates the state for this tab.
  @override
  State<ProfileActivityTab> createState() => ProfileActivityTabState();
}

/// Public state for [ProfileActivityTab] exposing composer trigger support.
class ProfileActivityTabState extends State<ProfileActivityTab> {
  late final ActivityFeedController _controller;
  UserActivityTypeFilter _selectedFilter = UserActivityTypeFilter.all;

  /// Initializes the activity feed controller and listeners.
  @override
  void initState() {
    super.initState();
    _controller = ActivityFeedController(
      initialViewerId: widget.viewerId,
      initialPage: widget.initialPage,
      shouldAcceptStreamUpdate: _shouldAcceptStreamUpdate,
      matchesPrependFilter: (activity) =>
          _selectedFilter == UserActivityTypeFilter.all ||
          _selectedFilter.apiTypes.contains(activity.type.toUpperCase()),
      onItemsMutated: _syncCachedAllPage,
    )..addListener(_onControllerChanged);
    AppSettingsService.adultActivitiesListenable.addListener(
      _onAdultActivitiesChanged,
    );

    if (widget.viewerId == null) {
      unawaited(_controller.loadViewerId());
    }
    widget.scrollController?.addListener(_onScroll);
    if (widget.initialPage == null) {
      _loadFirstPage();
    }
  }

  void _onAdultActivitiesChanged() {
    if (mounted) setState(() {});
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  bool _shouldAcceptStreamUpdate(ActivityUpdateEvent event) {
    final activity = event.activity;
    return activity.kind == UserActivityKind.message
        ? (activity.recipient?.id ?? activity.user?.id) == widget.userId
        : activity.user?.id == widget.userId;
  }

  /// Updates listeners and refreshes when widget inputs change.
  @override
  void didUpdateWidget(ProfileActivityTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.viewerId != null) {
      _controller.setViewerId(widget.viewerId);
    }
    if (oldWidget.scrollController != widget.scrollController) {
      oldWidget.scrollController?.removeListener(_onScroll);
      widget.scrollController?.addListener(_onScroll);
    }
    if (oldWidget.userId != widget.userId) {
      _selectedFilter = UserActivityTypeFilter.all;
      _loadFirstPage(clearBeforeLoad: true);
    } else if (oldWidget.refreshTrigger != widget.refreshTrigger) {
      _loadFirstPage(forceRefresh: true);
    }
  }

  /// Disposes listeners and the activity feed controller.
  @override
  void dispose() {
    AppSettingsService.adultActivitiesListenable.removeListener(
      _onAdultActivitiesChanged,
    );
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    widget.scrollController?.removeListener(_onScroll);
    super.dispose();
  }

  /// Opens the status or message composer for this profile and prepends on success.
  Future<void> openComposer() async {
    if (!widget.canCompose || _controller.viewerId == null) return;
    final saved = await AppNavigation.toActivityComposer(
      context,
      mode: widget.isSelf
          ? ActivityComposerMode.status
          : ActivityComposerMode.message,
      recipientId: widget.isSelf ? null : widget.userId,
      recipientName: widget.isSelf ? null : widget.profileUsername,
    );
    if (saved != null && mounted) {
      _controller.upsertLocal(saved, prependIfMissing: true);
      widget.onActivityUpserted?.call(saved);
    }
  }

  void _onScroll() {
    final controller = widget.scrollController;
    if (controller == null || !controller.hasClients) return;
    if (_controller.isLoading ||
        _controller.isLoadingMore ||
        !_controller.hasNextPage) {
      return;
    }

    final maxScroll = controller.position.maxScrollExtent;
    final currentScroll = controller.position.pixels;
    if (maxScroll - currentScroll <= 300) {
      _loadNextPage();
    }
  }

  Future<UserActivityPage> _performFetch({
    required int page,
    required List<String> typeIn,
    bool forceRefresh = false,
    int? requestToken,
  }) async {
    final fetcher = widget.fetchActivities;
    if (fetcher != null) {
      return fetcher(userId: widget.userId, page: page, typeIn: typeIn);
    }
    final activeFilter = _selectedFilter;
    return UserService.getUserActivities(
      userId: widget.userId,
      page: page,
      typeIn: typeIn,
      forceRefresh: forceRefresh,
      onBackgroundUpdated: page == 1
          ? (fresh) {
              if (!mounted ||
                  requestToken == null ||
                  _selectedFilter != activeFilter) {
                return;
              }
              final applied = _controller.applyBackgroundUpdate(
                fresh,
                requestToken: requestToken,
              );
              if (applied && activeFilter == UserActivityTypeFilter.all) {
                widget.onInitialPageLoaded?.call(fresh);
              }
            }
          : null,
      onBackgroundError: (error) {
        if (!mounted ||
            requestToken == null ||
            !_controller.isCurrentToken(requestToken)) {
          return;
        }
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
    final activeFilter = _selectedFilter;
    return _controller.loadFirstPage(
      clearBeforeLoad: clearBeforeLoad,
      errorFormatter: (_) => 'Failed to load activity.',
      fetch: (token) => _performFetch(
        page: 1,
        typeIn: activeFilter.apiTypes,
        forceRefresh: forceRefresh,
        requestToken: token,
      ),
      onSuccess: (page) {
        if (activeFilter == UserActivityTypeFilter.all) {
          widget.onInitialPageLoaded?.call(page);
        }
      },
    );
  }

  Future<void> _loadNextPage() {
    final activeFilter = _selectedFilter;
    return _controller.loadMore(
      fetch: (nextPage, token) => _performFetch(
        page: nextPage,
        typeIn: activeFilter.apiTypes,
        requestToken: token,
      ),
      onSuccess: (_) => _syncCachedAllPage(),
    );
  }

  void _selectFilter(UserActivityTypeFilter filter) {
    if (_selectedFilter == filter) return;
    setState(() => _selectedFilter = filter);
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
    final updated = await AppNavigation.toActivity(
      context,
      initialActivity: activity,
      onDeleted: () {
        _controller.removeLocalById(activity.id);
        widget.onActivityDeleted?.call(activity.id);
      },
    );
    if (updated != null && mounted) {
      _controller.upsertLocal(updated);
      widget.onActivityUpserted?.call(updated);
    }
  }

  void _syncCachedAllPage() {
    if (_selectedFilter != UserActivityTypeFilter.all) return;
    if (widget.onInitialPageLoaded == null) return;
    final cached = widget.initialPage;
    if (cached == null) return;
    widget.onInitialPageLoaded!(
      UserActivityPage(
        pageInfo: PageInfo(
          currentPage: _controller.currentPage,
          hasNextPage: _controller.hasNextPage,
        ),
        activities: List<UserActivity>.unmodifiable(_controller.activities),
      ),
    );
  }

  /// Builds the profile activity tab sliver.
  @override
  Widget build(BuildContext context) {
    final showPrompt = widget.canCompose && _controller.viewerId != null;

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: kPageHorizontalPadding),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                _buildFilterBar(),
                if (showPrompt) ...[
                  const SizedBox(height: 12),
                  ActivityComposerPromptCard(
                    promptText: widget.isSelf
                        ? "Write what's on your mind..."
                        : 'Write a message...',
                    icon: widget.isSelf
                        ? LucideIcons.squarePen
                        : LucideIcons.messageSquarePlus,
                    onTap: () => unawaited(openComposer()),
                  ),
                ],
                const SizedBox(height: 14),
              ],
            ),
          ),
          _buildBodySliver(),
          if (_controller.isLoadingMore)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: AppLoadingIndicator(topPadding: 0),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < UserActivityTypeFilter.values.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            _buildFilterPill(UserActivityTypeFilter.values[i]),
          ],
        ],
      ),
    );
  }

  Widget _buildFilterPill(UserActivityTypeFilter filter) {
    return AppFilterChip(
      label: filter.label,
      selected: _selectedFilter == filter,
      onTap: () => _selectFilter(filter),
    );
  }

  Widget _buildBodySliver() {
    final viewerId = _controller.viewerId;
    final displayAdult = AppSettingsService.effectiveDisplayAdultActivities;
    final activities = _controller.activities
        .where(
          (a) => isActivityVisibleForAdultSetting(
            a,
            displayAdult: displayAdult,
            viewerId: viewerId,
            isSelfProfile: widget.isSelf,
          ),
        )
        .toList();

    if (_controller.isLoading) {
      return const SliverToBoxAdapter(
        child: AppLoadingIndicator(topPadding: 48),
      );
    }

    if (_controller.error != null) {
      return SliverToBoxAdapter(
        child: AppErrorView(
          message: _controller.error!,
          topPadding: 36,
          onRetry: _loadFirstPage,
        ),
      );
    }

    if (activities.isEmpty) {
      return const SliverToBoxAdapter(
        child: AppEmptyState(
          icon: LucideIcons.activity,
          message: 'No recent activity.',
        ),
      );
    }

    return SliverList.separated(
      itemCount: activities.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final activity = activities[i];
        return RepaintBoundary(
          key: ValueKey(activity.id),
          child: UserActivityCard(
            activity: activity,
            isTogglingLike: _controller.isTogglingLike(activity.id),
            onToggleLike: () => _handleToggleLike(activity),
            onOpenMedia: widget.onOpenMedia,
            onOpenUser: widget.onOpenUser,
            onOpenPost: () => _handleOpenPost(activity),
            onLongPress:
                (activity.canEdit(viewerId) || activity.canDelete(viewerId))
                ? () => unawaited(
                    handleActivityLongPress(
                      context,
                      activity: activity,
                      viewerId: viewerId,
                      onUpdated: (edited) {
                        _controller.upsertLocal(edited);
                        widget.onActivityUpserted?.call(edited);
                      },
                      onDeleted: (deletedId) {
                        _controller.removeLocalById(deletedId);
                        widget.onActivityDeleted?.call(deletedId);
                      },
                    ),
                  )
                : null,
          ),
        );
      },
    );
  }
}

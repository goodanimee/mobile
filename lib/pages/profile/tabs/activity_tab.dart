import 'dart:async';

import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../api/ffi_core.dart';
import '../../../services/activity_service.dart';
import '../../../services/media_service.dart';
import '../../../services/user_service.dart';
import '../../../theme/theme.dart';
import '../../../utils/app_navigation.dart';
import '../../activity/activity_composer_page.dart';
import '../../activity/widgets/activity_action_dialogs.dart';
import '../../activity/widgets/activity_composer_prompt_card.dart';
import '../widgets/user_activity_card.dart';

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
    this.viewerId,
    this.profileUsername,
    this.onActivityUpserted,
    this.onActivityDeleted,
  });

  @override
  State<ProfileActivityTab> createState() => ProfileActivityTabState();
}

/// Public state for [ProfileActivityTab] exposing composer trigger support.
class ProfileActivityTabState extends State<ProfileActivityTab> {
  final List<UserActivity> _activities = [];
  final Set<int> _togglingIds = {};

  Timer? _rateLimitRetryTimer;
  StreamSubscription<int>? _deletedSub;
  StreamSubscription<ActivityUpdateEvent>? _updatedSub;
  int? _resolvedViewerId;
  UserActivityTypeFilter _selectedFilter = UserActivityTypeFilter.all;
  int _currentPage = 1;
  bool _hasNextPage = false;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  int _requestToken = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _resolvedViewerId = widget.viewerId;
    if (_resolvedViewerId == null) {
      unawaited(_loadViewerId());
    }
    _deletedSub = ActivityService.deletedActivityStream.listen(
      _removeLocalById,
    );
    _updatedSub = ActivityService.updatedActivityStream.listen(
      _handleStreamUpdate,
    );
    widget.scrollController?.addListener(_onScroll);
    if (widget.initialPage != null) {
      _activities.addAll(widget.initialPage!.activities);
      _currentPage = widget.initialPage!.pageInfo.currentPage;
      _hasNextPage = widget.initialPage!.pageInfo.hasNextPage;
      _isLoading = false;
    } else {
      _loadFirstPage();
    }
  }

  Future<void> _loadViewerId() async {
    final id = await resolveViewerIdSafely();
    if (mounted && id != null) {
      setState(() => _resolvedViewerId = id);
    }
  }

  @override
  void didUpdateWidget(ProfileActivityTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.viewerId != null && widget.viewerId != _resolvedViewerId) {
      _resolvedViewerId = widget.viewerId;
    }
    if (oldWidget.scrollController != widget.scrollController) {
      oldWidget.scrollController?.removeListener(_onScroll);
      widget.scrollController?.addListener(_onScroll);
    }
    if (oldWidget.refreshTrigger != widget.refreshTrigger) {
      _loadFirstPage(forceRefresh: true);
    }
  }

  @override
  void dispose() {
    _rateLimitRetryTimer?.cancel();
    _deletedSub?.cancel();
    _updatedSub?.cancel();
    widget.scrollController?.removeListener(_onScroll);
    super.dispose();
  }

  void _handleStreamUpdate(ActivityUpdateEvent event) {
    if (!mounted) return;
    final activity = event.activity;
    final belongsHere = activity.kind == UserActivityKind.message
        ? (activity.recipient?.id ?? activity.user?.id) == widget.userId
        : activity.user?.id == widget.userId;
    if (belongsHere) {
      _upsertLocal(activity, prependIfMissing: event.isCreate);
    }
  }

  void _removeLocalById(int activityId) {
    if (!mounted) return;
    if (!_activities.any((a) => a.id == activityId)) return;
    setState(() {
      _activities.removeWhere((a) => a.id == activityId);
    });
    _syncCachedAllPage();
  }

  void _upsertLocal(UserActivity activity, {bool prependIfMissing = false}) {
    if (!mounted) return;
    final idx = _activities.indexWhere((a) => a.id == activity.id);
    if (idx != -1) {
      setState(() {
        _activities[idx] = activity;
      });
      _syncCachedAllPage();
      return;
    }
    if (!prependIfMissing) return;
    final matchesFilter =
        _selectedFilter == UserActivityTypeFilter.all ||
        _selectedFilter.apiTypes.contains(activity.type.toUpperCase());
    if (!matchesFilter) return;
    setState(() {
      _activities.insert(0, activity);
    });
    _syncCachedAllPage();
  }

  /// Opens the status or message composer for this profile and prepends on success.
  Future<void> openComposer() async {
    if (_resolvedViewerId == null) return;
    final saved = await AppNavigation.toActivityComposer(
      context,
      mode: widget.isSelf
          ? ActivityComposerMode.status
          : ActivityComposerMode.message,
      recipientId: widget.isSelf ? null : widget.userId,
      recipientName: widget.isSelf ? null : widget.profileUsername,
    );
    if (saved != null && mounted) {
      _upsertLocal(saved, prependIfMissing: true);
      widget.onActivityUpserted?.call(saved);
    }
  }

  void _onScroll() {
    final controller = widget.scrollController;
    if (controller == null || !controller.hasClients) return;
    if (_isLoading || _isLoadingMore || !_hasNextPage) return;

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
                  requestToken != _requestToken ||
                  _selectedFilter != activeFilter) {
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
              if (activeFilter == UserActivityTypeFilter.all) {
                widget.onInitialPageLoaded?.call(fresh);
              }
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
        typeIn: _selectedFilter.apiTypes,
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
      });
      if (_selectedFilter == UserActivityTypeFilter.all) {
        widget.onInitialPageLoaded?.call(page);
      }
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
        () => _loadFirstPage(forceRefresh: forceRefresh),
      );
    } catch (_) {
      if (!mounted || token != _requestToken) return;
      if (_activities.isNotEmpty) {
        setState(() => _isLoading = false);
        return;
      }
      setState(() {
        _error = 'Failed to load activity.';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadNextPage() async {
    if (_isLoadingMore || !_hasNextPage) return;
    final token = _requestToken;
    setState(() => _isLoadingMore = true);

    try {
      final nextPageNum = _currentPage + 1;
      final page = await _performFetch(
        page: nextPageNum,
        typeIn: _selectedFilter.apiTypes,
      );
      if (!mounted || token != _requestToken) return;
      setState(() {
        _activities.addAll(page.activities);
        _currentPage = page.pageInfo.currentPage > 0
            ? page.pageInfo.currentPage
            : nextPageNum;
        _hasNextPage = page.pageInfo.hasNextPage;
        _isLoadingMore = false;
      });
      _syncCachedAllPage();
    } on RateLimitException {
      if (!mounted || token != _requestToken) return;
      setState(() => _isLoadingMore = false);
      AppNavigation.showRateLimitToast();
    } catch (_) {
      if (!mounted || token != _requestToken) return;
      setState(() => _isLoadingMore = false);
    }
  }

  void _selectFilter(UserActivityTypeFilter filter) {
    if (_selectedFilter == filter) return;
    setState(() {
      _selectedFilter = filter;
      _activities.clear();
    });
    _loadFirstPage();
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
    _syncCachedAllPage();

    try {
      await _performToggleLike(activity.id);
      if (mounted) {
        setState(() => _togglingIds.remove(activity.id));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        final rollbackIdx = _activities.indexWhere((a) => a.id == activity.id);
        if (rollbackIdx != -1) {
          _activities[rollbackIdx] = previous;
        }
        _togglingIds.remove(activity.id);
      });
      _syncCachedAllPage();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to update like: $e')));
    }
  }

  Future<void> _handleOpenPost(UserActivity activity) async {
    final updated = await AppNavigation.toActivity(
      context,
      initialActivity: activity,
      onDeleted: () {
        _removeLocalById(activity.id);
        widget.onActivityDeleted?.call(activity.id);
      },
    );
    if (updated != null && mounted) {
      _upsertLocal(updated);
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
        pageInfo: cached.pageInfo,
        activities: List<UserActivity>.unmodifiable(_activities),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showPrompt = _resolvedViewerId != null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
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
          _buildBody(),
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

  Widget _buildBody() {
    if (_isLoading) {
      return const AppLoadingIndicator(topPadding: 48);
    }

    if (_error != null) {
      return AppErrorView(
        message: _error!,
        topPadding: 36,
        onRetry: _loadFirstPage,
      );
    }

    if (_activities.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                LucideIcons.activity,
                size: 40,
                color: textHint.withValues(alpha: 0.4),
              ),
              const SizedBox(height: 12),
              const Text(
                'No recent activity.',
                style: TextStyle(color: textMuted, fontSize: 14),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < _activities.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          UserActivityCard(
            activity: _activities[i],
            isTogglingLike: _togglingIds.contains(_activities[i].id),
            onToggleLike: () => _handleToggleLike(_activities[i]),
            onOpenMedia: widget.onOpenMedia,
            onOpenUser: widget.onOpenUser,
            onOpenPost: () => _handleOpenPost(_activities[i]),
            onLongPress:
                (_activities[i].canEdit(_resolvedViewerId) ||
                    _activities[i].canDelete(_resolvedViewerId))
                ? () => unawaited(
                    handleActivityLongPress(
                      context,
                      activity: _activities[i],
                      viewerId: _resolvedViewerId,
                      onUpdated: (edited) {
                        _upsertLocal(edited);
                        widget.onActivityUpserted?.call(edited);
                      },
                      onDeleted: (deletedId) {
                        _removeLocalById(deletedId);
                        widget.onActivityDeleted?.call(deletedId);
                      },
                    ),
                  )
                : null,
          ),
        ],
        if (_isLoadingMore)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: AppLoadingIndicator(topPadding: 0),
          ),
      ],
    );
  }
}

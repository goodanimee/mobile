import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:goodanime/models/activity/activity.dart';

import '../../../api/ffi_core.dart';
import '../../../services/activity_service.dart';
import '../../../utils/app_navigation.dart';
import '../../../utils/paged_list_controller.dart';
import '../widgets/activity_action_dialogs.dart';

/// Shared controller unifying activity pagination, stream synchronization, viewer resolution, and optimistic like toggles.
class ActivityFeedController extends ChangeNotifier {
  final PagedListController<UserActivity> _list;
  final bool _ownsList;
  final bool Function(ActivityUpdateEvent event)? _shouldAcceptStreamUpdate;
  final bool Function(ActivityUpdateEvent event)? _shouldPrependStreamCreate;
  final bool Function(UserActivity activity)? _matchesPrependFilter;
  final VoidCallback? _onItemsMutated;

  final Set<int> _togglingIds = <int>{};
  StreamSubscription<int>? _deletedSub;
  StreamSubscription<ActivityUpdateEvent>? _updatedSub;
  int? _viewerId;
  bool _disposed = false;

  /// Creates an activity feed controller bound to activity mutation streams.
  ActivityFeedController({
    PagedListController<UserActivity>? listController,
    int? initialViewerId,
    UserActivityPage? initialPage,
    Stream<int>? deletedStream,
    Stream<ActivityUpdateEvent>? updatedStream,
    bool Function(ActivityUpdateEvent event)? shouldAcceptStreamUpdate,
    bool Function(ActivityUpdateEvent event)? shouldPrependStreamCreate,
    bool Function(UserActivity activity)? matchesPrependFilter,
    VoidCallback? onItemsMutated,
  }) : _list =
           listController ??
           PagedListController<UserActivity>(
             initialItems: initialPage?.activities ?? const [],
             initialPage: initialPage?.pageInfo.currentPage ?? 1,
             initialHasNextPage: initialPage?.pageInfo.hasNextPage ?? false,
             initialIsLoading: initialPage == null,
             itemKey: (a) => a.id,
           ),
       _ownsList = listController == null,
       _viewerId = initialViewerId,
       _shouldAcceptStreamUpdate = shouldAcceptStreamUpdate,
       _shouldPrependStreamCreate = shouldPrependStreamCreate,
       _matchesPrependFilter = matchesPrependFilter,
       _onItemsMutated = onItemsMutated {
    _list.addListener(_handleListChanged);
    _deletedSub = (deletedStream ?? ActivityService.deletedActivityStream)
        .listen(removeLocalById);
    _updatedSub = (updatedStream ?? ActivityService.updatedActivityStream)
        .listen(_handleUpdatedEvent);
  }

  /// Underlying paginated list controller.
  PagedListController<UserActivity> get list => _list;

  /// Read-only list of loaded activities.
  List<UserActivity> get activities => _list.items;

  /// Authenticated viewer ID used for permission checks and composer prompts.
  int? get viewerId => _viewerId;

  /// Activity IDs with an in-flight like mutation.
  Set<int> get togglingIds => Set<int>.unmodifiable(_togglingIds);

  /// Current 1-based page index.
  int get currentPage => _list.currentPage;

  /// Whether additional pages exist.
  bool get hasNextPage => _list.hasNextPage;

  /// Whether an initial or cold load is currently active.
  bool get isLoading => _list.isLoading;

  /// Whether a subsequent page append is currently active.
  bool get isLoadingMore => _list.isLoadingMore;

  /// Terminal error message when no activities are available.
  String? get error => _list.error;

  /// Monotonic token identifying the active request generation.
  int get requestToken => _list.requestToken;

  /// Whether a like mutation is currently in flight for [activityId].
  bool isTogglingLike(int activityId) => _togglingIds.contains(activityId);

  /// Whether [token] matches the active request generation.
  bool isCurrentToken(int token) => _list.isCurrentToken(token);

  void _handleListChanged() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  void _handleUpdatedEvent(ActivityUpdateEvent event) {
    if (_disposed) return;
    if (_shouldAcceptStreamUpdate != null &&
        !_shouldAcceptStreamUpdate(event)) {
      return;
    }
    final prepend =
        event.isCreate && (_shouldPrependStreamCreate?.call(event) ?? true);
    upsertLocal(event.activity, prependIfMissing: prepend);
  }

  /// Updates [viewerId] synchronously when already resolved by a parent widget.
  void setViewerId(int? id) {
    if (_disposed || id == _viewerId) return;
    _viewerId = id;
    notifyListeners();
  }

  /// Resolves and stores the authenticated viewer ID without throwing.
  Future<int?> loadViewerId({Future<int?> Function()? resolveViewerId}) async {
    final id = await (resolveViewerId ?? resolveViewerIdSafely)();
    if (_disposed || id == null) return null;
    if (_viewerId != id) {
      _viewerId = id;
      notifyListeners();
    }
    return id;
  }

  /// Fetches page 1 of activities using [fetch] and updates pagination state.
  Future<void> loadFirstPage({
    required Future<UserActivityPage> Function(int requestToken) fetch,
    bool clearBeforeLoad = false,
    void Function(UserActivityPage page)? onSuccess,
    String Function(Object error)? errorFormatter,
  }) {
    UserActivityPage? capturedPage;
    return _list.loadFirstPage(
      clearBeforeLoad: clearBeforeLoad,
      errorFormatter: errorFormatter,
      fetch: (token) async {
        final page = await fetch(token);
        capturedPage = page;
        return PagedResult<UserActivity>(
          items: page.activities,
          currentPage: page.pageInfo.currentPage,
          hasNextPage: page.pageInfo.hasNextPage,
        );
      },
      onSuccess: (_) {
        final page = capturedPage;
        if (page != null) {
          onSuccess?.call(page);
        }
      },
    );
  }

  /// Fetches and appends the next page of activities using [fetch].
  Future<void> loadMore({
    required Future<UserActivityPage> Function(int nextPage, int requestToken)
    fetch,
    void Function(UserActivityPage page)? onSuccess,
  }) {
    UserActivityPage? capturedPage;
    return _list.loadMore(
      fetch: (nextPage, token) async {
        final page = await fetch(nextPage, token);
        capturedPage = page;
        return PagedResult<UserActivity>(
          items: page.activities,
          currentPage: page.pageInfo.currentPage,
          hasNextPage: page.pageInfo.hasNextPage,
        );
      },
      onSuccess: (_) {
        final page = capturedPage;
        if (page != null) {
          onSuccess?.call(page);
        }
      },
    );
  }

  /// Applies a stale-while-revalidate page 1 update when [requestToken] is still active.
  bool applyBackgroundUpdate(
    UserActivityPage page, {
    required int requestToken,
  }) {
    return _list.applyBackgroundUpdate(
      PagedResult<UserActivity>(
        items: page.activities,
        currentPage: page.pageInfo.currentPage,
        hasNextPage: page.pageInfo.hasNextPage,
      ),
      requestToken: requestToken,
    );
  }

  /// Updates an existing activity by ID, or prepends it when [prependIfMissing] and filter checks pass.
  void upsertLocal(UserActivity activity, {bool prependIfMissing = false}) {
    if (_disposed) return;
    final items = _list.items;
    final existingIdx = items.indexWhere((a) => a.id == activity.id);
    if (existingIdx != -1) {
      _list.mutateItems((mutable) {
        final idx = mutable.indexWhere((a) => a.id == activity.id);
        if (idx != -1) {
          mutable[idx] = activity;
        }
      });
      _onItemsMutated?.call();
      return;
    }
    if (!prependIfMissing) return;
    if (_matchesPrependFilter != null && !_matchesPrependFilter(activity)) {
      return;
    }
    _list.mutateItems((mutable) => mutable.insert(0, activity));
    _onItemsMutated?.call();
  }

  /// Removes any local activity matching [activityId].
  void removeLocalById(int activityId) {
    if (_disposed) return;
    if (!_list.items.any((a) => a.id == activityId)) return;
    _list.mutateItems(
      (mutable) => mutable.removeWhere((a) => a.id == activityId),
    );
    _onItemsMutated?.call();
  }

  void _rollbackLike(int activityId, UserActivity previous) {
    _togglingIds.remove(activityId);
    _list.mutateItems((mutable) {
      final idx = mutable.indexWhere((a) => a.id == activityId);
      if (idx != -1) {
        mutable[idx] = previous;
      }
    });
    _onItemsMutated?.call();
  }

  /// Optimistically toggles the like state of [activity] and rolls back on failure.
  Future<void> toggleLike(
    UserActivity activity, {
    required Future<void> Function(int activityId) performToggle,
    VoidCallback? onRateLimited,
    void Function(Object error)? onError,
  }) async {
    if (_disposed || _togglingIds.contains(activity.id)) return;

    final current = _list.items;
    final index = current.indexWhere((a) => a.id == activity.id);
    if (index == -1) return;

    final previous = current[index];
    final optimistic = previous.toggleLikeOptimistic();

    _togglingIds.add(activity.id);
    _list.mutateItems((mutable) {
      final idx = mutable.indexWhere((a) => a.id == activity.id);
      if (idx != -1) {
        mutable[idx] = optimistic;
      }
    });
    _onItemsMutated?.call();

    try {
      await performToggle(activity.id);
      if (_disposed) return;
      _togglingIds.remove(activity.id);
      notifyListeners();
    } on RateLimitException {
      if (_disposed) return;
      _rollbackLike(activity.id, previous);
      (onRateLimited ?? AppNavigation.showRateLimitToast)();
    } catch (e) {
      if (_disposed) return;
      _rollbackLike(activity.id, previous);
      onError?.call(e);
    }
  }

  /// Resets the underlying paginated list and cancels pending retry timers.
  void reset({UserActivityPage? initialPage, bool isLoading = false}) {
    _list.reset(
      initialItems: initialPage?.activities ?? const [],
      initialPage: initialPage?.pageInfo.currentPage ?? 1,
      initialHasNextPage: initialPage?.pageInfo.hasNextPage ?? false,
      isLoading: isLoading,
    );
  }

  /// Cancels any pending rate-limit retry timer.
  void cancelRateLimitRetry() {
    _list.cancelRateLimitRetry();
  }

  @override
  void dispose() {
    _disposed = true;
    _deletedSub?.cancel();
    _updatedSub?.cancel();
    _list.removeListener(_handleListChanged);
    if (_ownsList) {
      _list.dispose();
    }
    super.dispose();
  }
}

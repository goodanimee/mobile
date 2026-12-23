import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../api/ffi_core.dart';
import '../services/diagnostics/diagnostics.dart';
import 'app_navigation.dart';

/// Manages a single retry timer after hitting an API rate limit.
class RateLimitRetryRunner {
  Timer? _timer;
  bool _disposed = false;

  /// Creates a rate-limit retry runner.
  RateLimitRetryRunner();

  /// Whether a retry timer is currently pending.
  bool get isActive => _timer?.isActive ?? false;

  /// Schedules [action] after [retryAfterSeconds], defaulting non-positive values to 60s.
  void schedule(int retryAfterSeconds, VoidCallback action) {
    if (_disposed) return;
    cancel();
    final delaySeconds = retryAfterSeconds > 0 ? retryAfterSeconds : 60;
    _timer = Timer(Duration(seconds: delaySeconds), () {
      _timer = null;
      if (_disposed) return;
      action();
    });
  }

  /// Cancels any pending retry timer.
  void cancel() {
    _timer?.cancel();
    _timer = null;
  }

  /// Cancels any pending retry timer and prevents future scheduling.
  void dispose() {
    _disposed = true;
    cancel();
  }
}

/// Paginated fetch result consumed by [PagedListController].
class PagedResult<T> {
  /// Items returned for the requested page.
  final List<T> items;

  /// Current 1-based page number reported by the backend, or `0` when omitted.
  final int currentPage;

  /// Whether additional pages exist after this page.
  final bool hasNextPage;

  /// Creates a paginated fetch result.
  const PagedResult({
    required this.items,
    required this.currentPage,
    required this.hasNextPage,
  });
}

/// Shared `ChangeNotifier` managing paginated list state, request tokens, SWR updates, and rate-limit retries.
class PagedListController<T> extends ChangeNotifier {
  final Object Function(T item)? _itemKey;
  final RateLimitRetryRunner _retryRunner = RateLimitRetryRunner();

  List<T> _items;
  int _currentPage;
  bool _hasNextPage;
  bool _isLoading;
  bool _isLoadingMore = false;
  String? _error;
  int _requestToken = 0;
  bool _disposed = false;

  /// Creates a paginated list controller with optional initial state and deduplication key extractor.
  PagedListController({
    List<T> initialItems = const [],
    int initialPage = 1,
    bool initialHasNextPage = false,
    bool initialIsLoading = true,
    Object Function(T item)? itemKey,
  }) : _items = List<T>.of(initialItems),
       _currentPage = initialPage > 0 ? initialPage : 1,
       _hasNextPage = initialHasNextPage,
       _isLoading = initialIsLoading,
       _itemKey = itemKey;

  /// Read-only view of the currently loaded items.
  List<T> get items => UnmodifiableListView<T>(_items);

  /// Current 1-based page index.
  int get currentPage => _currentPage;

  /// Whether more pages can be fetched.
  bool get hasNextPage => _hasNextPage;

  /// Whether an initial or cold load is currently in progress.
  bool get isLoading => _isLoading;

  /// Whether a subsequent page append is currently in progress.
  bool get isLoadingMore => _isLoadingMore;

  /// Terminal error message when the list has no cached items to display.
  String? get error => _error;

  /// Monotonic token identifying the active request generation.
  int get requestToken => _requestToken;

  /// Whether a rate-limit retry timer is currently pending.
  bool get hasPendingRateLimitRetry => _retryRunner.isActive;

  /// Whether [token] matches the active request generation and the controller is not disposed.
  bool isCurrentToken(int token) => !_disposed && token == _requestToken;

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  List<T> _deduplicateIncoming(List<T> incoming) {
    final keyFn = _itemKey;
    if (keyFn == null) return incoming;
    final seen = _items.map(keyFn).toSet();
    return incoming.where((item) => seen.add(keyFn(item))).toList();
  }

  /// Fetches page 1, invalidating stale in-flight requests and handling rate-limit retries.
  Future<void> loadFirstPage({
    required Future<PagedResult<T>> Function(int requestToken) fetch,
    bool clearBeforeLoad = false,
    bool retryOnRateLimit = true,
    void Function(PagedResult<T> result)? onSuccess,
    VoidCallback? onRateLimitedWithData,
    void Function(RateLimitException error)? onColdRateLimit,
    String Function(Object error)? errorFormatter,
  }) async {
    if (_disposed) return;
    _retryRunner.cancel();
    final token = ++_requestToken;
    if (clearBeforeLoad) {
      _items.clear();
      _currentPage = 1;
      _hasNextPage = false;
    }
    _isLoading = _items.isEmpty;
    _isLoadingMore = false;
    _error = null;
    _notify();

    try {
      final result = await fetch(token);
      if (!isCurrentToken(token)) return;
      _items = List<T>.of(result.items);
      _currentPage = result.currentPage > 0 ? result.currentPage : 1;
      _hasNextPage = result.hasNextPage;
      _isLoading = false;
      _error = null;
      _notify();
      onSuccess?.call(result);
    } on RateLimitException catch (e) {
      if (!isCurrentToken(token)) return;
      if (_items.isNotEmpty) {
        _isLoading = false;
        _error = null;
        _notify();
        (onRateLimitedWithData ?? AppNavigation.showRateLimitToast)();
        return;
      }
      if (!retryOnRateLimit) {
        _isLoading = false;
        _error = null;
        _notify();
        (onRateLimitedWithData ?? AppNavigation.showRateLimitToast)();
        return;
      }
      _isLoading = true;
      _error = null;
      _notify();
      if (onColdRateLimit != null) {
        onColdRateLimit(e);
        return;
      }
      LogService.log(
        level: LogLevel.warn,
        category: LogCategory.api,
        event: 'paged_rate_limit_retry_scheduled',
        data: {'retryAfterSeconds': e.retryAfterSeconds},
      );
      AppNavigation.showDelayedLoadToast();
      _retryRunner.schedule(
        e.retryAfterSeconds,
        () => unawaited(
          loadFirstPage(
            fetch: fetch,
            clearBeforeLoad: clearBeforeLoad,
            retryOnRateLimit: retryOnRateLimit,
            onSuccess: onSuccess,
            onRateLimitedWithData: onRateLimitedWithData,
            onColdRateLimit: onColdRateLimit,
            errorFormatter: errorFormatter,
          ),
        ),
      );
    } catch (e, stack) {
      if (!isCurrentToken(token)) return;
      if (_items.isNotEmpty) {
        LogService.log(
          level: LogLevel.warn,
          category: LogCategory.error,
          event: 'paged_refresh_error',
          error: e.toString(),
          data: {'stack': stack.toString()},
        );
        _isLoading = false;
        _notify();
        return;
      }
      _error = errorFormatter != null ? errorFormatter(e) : e.toString();
      _isLoading = false;
      _notify();
    }
  }

  /// Fetches and appends the next page when [hasNextPage] is true and no load is active.
  Future<void> loadMore({
    required Future<PagedResult<T>> Function(int nextPage, int requestToken)
    fetch,
    void Function(PagedResult<T> result)? onSuccess,
    VoidCallback? onRateLimited,
  }) async {
    if (_disposed || _isLoading || _isLoadingMore || !_hasNextPage) return;
    final token = _requestToken;
    final nextPage = _currentPage + 1;
    _isLoadingMore = true;
    _notify();

    try {
      final result = await fetch(nextPage, token);
      if (!isCurrentToken(token)) return;
      _items.addAll(_deduplicateIncoming(result.items));
      _currentPage = result.currentPage > 0 ? result.currentPage : nextPage;
      _hasNextPage = result.hasNextPage;
      _isLoadingMore = false;
      _notify();
      onSuccess?.call(result);
    } on RateLimitException {
      if (!isCurrentToken(token)) return;
      _isLoadingMore = false;
      _notify();
      (onRateLimited ?? AppNavigation.showRateLimitToast)();
    } catch (e, stack) {
      if (!isCurrentToken(token)) return;
      LogService.log(
        level: LogLevel.warn,
        category: LogCategory.error,
        event: 'paged_load_more_error',
        error: e.toString(),
        data: {'page': nextPage, 'stack': stack.toString()},
      );
      _isLoadingMore = false;
      _notify();
    }
  }

  /// Applies a stale-while-revalidate page 1 update if [requestToken] is still active.
  bool applyBackgroundUpdate(
    PagedResult<T> result, {
    required int requestToken,
  }) {
    if (!isCurrentToken(requestToken)) return false;
    _items = List<T>.of(result.items);
    _currentPage = result.currentPage > 0 ? result.currentPage : 1;
    _hasNextPage = result.hasNextPage;
    _isLoading = false;
    _error = null;
    _notify();
    return true;
  }

  /// Applies an in-place [mutator] to the current items and notifies listeners.
  void mutateItems(void Function(List<T> items) mutator) {
    if (_disposed) return;
    mutator(_items);
    _notify();
  }

  /// Resets pagination state, cancels any pending retry timer, and invalidates in-flight requests.
  void reset({
    List<T> initialItems = const [],
    int initialPage = 1,
    bool initialHasNextPage = false,
    bool isLoading = false,
    String? error,
  }) {
    if (_disposed) return;
    _retryRunner.cancel();
    _requestToken++;
    _items = List<T>.of(initialItems);
    _currentPage = initialPage > 0 ? initialPage : 1;
    _hasNextPage = initialHasNextPage;
    _isLoading = isLoading;
    _isLoadingMore = false;
    _error = error;
    _notify();
  }

  /// Cancels any scheduled rate-limit retry timer.
  void cancelRateLimitRetry() {
    _retryRunner.cancel();
  }

  @override
  void dispose() {
    _disposed = true;
    _retryRunner.dispose();
    _requestToken++;
    super.dispose();
  }
}

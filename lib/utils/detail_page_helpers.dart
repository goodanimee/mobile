import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../api/ffi_core.dart';
import 'app_navigation.dart';

/// Coordinates detail-page loading, stale-while-revalidate updates, and rate-limit retries.
class DetailFetchController {
  int _requestToken = 0;
  Timer? _rateLimitRetryTimer;

  /// Cancels any pending retry timer and invalidates in-flight requests.
  void dispose() {
    _rateLimitRetryTimer?.cancel();
    _rateLimitRetryTimer = null;
    _requestToken++;
  }

  /// Loads detail data using [fetch] with SWR callbacks and rate-limit handling.
  Future<void> load<T>({
    required BuildContext Function() context,
    required bool Function() isMounted,
    required Future<T> Function(
      void Function(T fresh) onBackgroundUpdated,
      void Function(Object error) onBackgroundError,
    )
    fetch,
    required bool Function() hasData,
    required void Function(T data, {required bool isBackgroundUpdate}) onData,
    required void Function() onRateLimitedWithData,
    required void Function() onColdRateLimit,
    required void Function() onErrorWithData,
    required void Function(String message) onError,
    String errorPrefix = 'Failed to load details',
    String? errorSnackBarMessage,
  }) async {
    _rateLimitRetryTimer?.cancel();
    _rateLimitRetryTimer = null;
    final token = ++_requestToken;

    bool isActive() => isMounted() && token == _requestToken;

    try {
      final data = await fetch(
        (fresh) {
          if (!isActive()) return;
          onData(fresh, isBackgroundUpdate: true);
        },
        (error) {
          if (!isActive()) return;
          if (error is RateLimitException) {
            AppNavigation.showRateLimitToast();
          }
        },
      );

      if (!isActive()) return;
      onData(data, isBackgroundUpdate: false);
    } on RateLimitException catch (e) {
      if (!isActive()) return;
      if (hasData()) {
        onRateLimitedWithData();
        AppNavigation.showRateLimitToast();
        return;
      }

      onColdRateLimit();
      final currentContext = context();
      if (currentContext.mounted && Navigator.of(currentContext).canPop()) {
        AppNavigation.handleColdRateLimit(currentContext);
      } else {
        AppNavigation.showDelayedLoadToast();
        final delaySeconds = e.retryAfterSeconds > 0 ? e.retryAfterSeconds : 60;
        _rateLimitRetryTimer?.cancel();
        _rateLimitRetryTimer = Timer(
          Duration(seconds: delaySeconds),
          () => unawaited(
            load<T>(
              context: context,
              isMounted: isMounted,
              fetch: fetch,
              hasData: hasData,
              onData: onData,
              onRateLimitedWithData: onRateLimitedWithData,
              onColdRateLimit: onColdRateLimit,
              onErrorWithData: onErrorWithData,
              onError: onError,
              errorPrefix: errorPrefix,
              errorSnackBarMessage: errorSnackBarMessage,
            ),
          ),
        );
      }
    } catch (e) {
      if (!isActive()) return;
      if (hasData()) {
        onErrorWithData();
        return;
      }
      onError('$errorPrefix: $e');
      if (errorSnackBarMessage != null) {
        AppNavigation.showSnackBar(errorSnackBarMessage);
      }
    }
  }
}

/// Shared helpers for detail page actions.
class DetailPageHelpers {
  /// Computes the updated favourite count after toggling from [wasFavourite].
  static int nextFavouriteCount(int currentCount, bool wasFavourite) {
    if (!wasFavourite) return currentCount + 1;
    return currentCount > 0 ? currentCount - 1 : 0;
  }

  /// Optimistically toggles favourite state and rolls back with a SnackBar on error.
  static Future<void> toggleFavourite<T>({
    required BuildContext context,
    required bool Function() isMounted,
    required T? current,
    required bool isLoading,
    required void Function(bool loading) setLoading,
    required T Function(T previous) optimisticValue,
    required void Function(T value) applyState,
    required Future<void> Function(T previous) performToggle,
    VoidCallback? onSuccess,
    String errorPrefix = 'Failed to update favourite',
  }) async {
    if (current == null || isLoading) return;

    final previous = current;
    applyState(optimisticValue(previous));
    setLoading(true);

    try {
      await performToggle(previous);
      if (!isMounted()) return;
      onSuccess?.call();
    } catch (e) {
      if (isMounted()) {
        applyState(previous);
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('$errorPrefix: $e')));
        }
      }
    } finally {
      if (isMounted()) {
        setLoading(false);
      }
    }
  }
}

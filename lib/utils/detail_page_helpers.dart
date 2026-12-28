import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../api/ffi_core.dart';
import '../services/diagnostics/diagnostics.dart';
import '../services/floating_notification_service.dart';
import 'app_navigation.dart';
import 'paged_list_controller.dart';

/// Coordinates detail-page loading, stale-while-revalidate updates, and rate-limit retries.
class DetailFetchController {
  int _requestToken = 0;
  final RateLimitRetryRunner _retryRunner = RateLimitRetryRunner();

  /// Cancels any pending retry timer and invalidates in-flight requests.
  void dispose() {
    _retryRunner.dispose();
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
    String? errorToastMessage,
  }) async {
    _retryRunner.cancel();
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
          LogService.log(
            level: error is RateLimitException ? LogLevel.warn : LogLevel.error,
            category: LogCategory.error,
            event: 'detail_background_error',
            error: error.toString(),
            data: {'errorPrefix': errorPrefix},
          );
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
        LogService.log(
          level: LogLevel.warn,
          category: LogCategory.api,
          event: 'cold_rate_limit_pop',
          data: {
            'retryAfterSeconds': e.retryAfterSeconds,
            'errorPrefix': errorPrefix,
          },
        );
        AppNavigation.handleColdRateLimit(currentContext);
      } else {
        LogService.log(
          level: LogLevel.warn,
          category: LogCategory.api,
          event: 'cold_rate_limit_retry_scheduled',
          data: {
            'retryAfterSeconds': e.retryAfterSeconds,
            'errorPrefix': errorPrefix,
          },
        );
        AppNavigation.showDelayedLoadToast();
        _retryRunner.schedule(
          e.retryAfterSeconds,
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
              errorToastMessage: errorToastMessage,
            ),
          ),
        );
      }
    } catch (e, stack) {
      if (!isActive()) return;
      if (hasData()) {
        LogService.log(
          level: LogLevel.warn,
          category: LogCategory.error,
          event: 'detail_refresh_error',
          error: e.toString(),
          data: {'errorPrefix': errorPrefix, 'stack': stack.toString()},
        );
        onErrorWithData();
        return;
      }
      onError('$errorPrefix: $e');
      if (errorToastMessage != null) {
        AppNavigation.showToast(
          errorToastMessage,
          tone: FloatingToastTone.error,
        );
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

  /// Optimistically toggles favourite state and rolls back with a toast on error.
  static Future<void> toggleFavourite<T>({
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
        AppNavigation.showToast(
          '$errorPrefix: $e',
          tone: FloatingToastTone.error,
        );
      }
    } finally {
      if (isMounted()) {
        setLoading(false);
      }
    }
  }
}

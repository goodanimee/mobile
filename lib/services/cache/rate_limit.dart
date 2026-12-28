import 'package:flutter/foundation.dart';

import '../../api/ffi_core.dart';
import '../diagnostics/diagnostics.dart';

/// Guards background cache refreshes against AniList API rate-limit exhaustion.
class RateLimitGuard {
  /// Minimum remaining requests reserved for interactive foreground actions.
  static const int backgroundReserve = 20;

  static const Duration _skipLogThrottle = Duration(seconds: 60);
  static DateTime? _lastSkipLoggedAt;

  /// Quota provider used to inspect remaining requests, overridable in tests.
  @visibleForTesting
  static int Function() remainingQuotaProvider = FfiCore.getRateLimitRemaining;

  /// Returns true when remaining quota allows a background refresh.
  static bool canRunBackgroundRefresh() {
    final remaining = remainingQuotaProvider();
    final allowed = remaining < 0 || remaining > backgroundReserve;
    if (!allowed) {
      _logSkip('background', remaining);
    }
    return allowed;
  }

  /// Returns true when remaining quota allows an automated notification check.
  static bool canRunNotificationCheck() {
    final remaining = remainingQuotaProvider();
    final allowed = remaining < 0 || remaining > 0;
    if (!allowed) {
      _logSkip('notification', remaining);
    }
    return allowed;
  }

  static void _logSkip(String kind, int remaining) {
    final now = LogService.nowUtc();
    if (_lastSkipLoggedAt != null) {
      final elapsed = now.difference(_lastSkipLoggedAt!);
      if (!elapsed.isNegative && elapsed < _skipLogThrottle) {
        return;
      }
    }
    _lastSkipLoggedAt = now;
    LogService.log(
      level: LogLevel.warn,
      category: LogCategory.api,
      event: 'rate_limit_reserve_skip',
      data: {'kind': kind, 'remaining': remaining},
    );
  }

  /// Restores the default quota provider and throttle state for tests.
  @visibleForTesting
  static void resetForTesting() {
    remainingQuotaProvider = FfiCore.getRateLimitRemaining;
    _lastSkipLoggedAt = null;
  }
}

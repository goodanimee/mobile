import 'package:flutter/foundation.dart';

import '../../api/ffi_core.dart';

/// Guards background cache refreshes against AniList API rate-limit exhaustion.
class RateLimitGuard {
  /// Minimum remaining requests reserved for interactive foreground actions.
  static const int backgroundReserve = 20;

  /// Quota provider used to inspect remaining requests, overridable in tests.
  @visibleForTesting
  static int Function() remainingQuotaProvider = FfiCore.getRateLimitRemaining;

  /// Returns true when remaining quota allows a background refresh.
  static bool canRunBackgroundRefresh() {
    final remaining = remainingQuotaProvider();
    return remaining < 0 || remaining > backgroundReserve;
  }

  /// Returns true when remaining quota allows an automated notification check.
  static bool canRunNotificationCheck() {
    final remaining = remainingQuotaProvider();
    return remaining < 0 || remaining > 0;
  }

  /// Restores the default quota provider for tests.
  @visibleForTesting
  static void resetForTesting() {
    remainingQuotaProvider = FfiCore.getRateLimitRemaining;
  }
}

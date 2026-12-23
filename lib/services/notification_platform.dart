import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../theme/animations.dart';
import 'diagnostics/diagnostics.dart';

/// Result of checking or requesting OS notification permission.
@immutable
class NotificationPermissionResult {
  /// Whether notification permission is currently granted.
  final bool granted;

  /// Whether the OS blocks further in-app permission prompts.
  final bool permanentlyDenied;

  /// Creates an immutable permission result.
  const NotificationPermissionResult({
    required this.granted,
    this.permanentlyDenied = false,
  });
}

/// Platform channel bridge for Android notification permission and WorkManager scheduling.
class NotificationPlatform {
  NotificationPlatform._();

  static const MethodChannel _channel = MethodChannel(
    'dev.thedrone7.goodanime/notifications',
  );
  static const MethodChannel _bgChannel = MethodChannel(
    'dev.thedrone7.goodanime/notifications_bg',
  );

  static VoidCallback? _openNotificationsHandler;
  static bool _handlerRegistered = false;

  /// Optional test override for [checkPermission].
  @visibleForTesting
  static Future<NotificationPermissionResult> Function()?
  checkPermissionOverride;

  /// Optional test override for [requestPermission].
  @visibleForTesting
  static Future<NotificationPermissionResult> Function()?
  requestPermissionOverride;

  /// Optional test override for [openNotificationSettings].
  @visibleForTesting
  static Future<void> Function()? openNotificationSettingsOverride;

  /// Optional test override for [schedulePeriodicCheck].
  @visibleForTesting
  static Future<void> Function(Duration interval)?
  schedulePeriodicCheckOverride;

  /// Optional test override for [cancelPeriodicCheck].
  @visibleForTesting
  static Future<void> Function()? cancelPeriodicCheckOverride;

  /// Optional test override for [consumePendingOpenNotifications].
  @visibleForTesting
  static Future<bool> Function()? consumePendingOpenNotificationsOverride;

  /// Optional test override for [showBackgroundNotifications].
  @visibleForTesting
  static Future<void> Function(List<Map<String, Object?>> items)?
  showBackgroundNotificationsOverride;

  /// Optional test override for [completeBackgroundCheck].
  @visibleForTesting
  static Future<void> Function()? completeBackgroundCheckOverride;

  /// Registers or clears the callback invoked when a notification tap arrives from native code.
  static void setOpenNotificationsHandler(VoidCallback? handler) {
    _openNotificationsHandler = handler;
    if (handler == null || _handlerRegistered) return;
    _handlerRegistered = true;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'openNotifications') {
        final activeHandler = _openNotificationsHandler;
        if (activeHandler == null) return false;
        activeHandler();
        return true;
      }
      return null;
    });
  }

  /// Checks current OS notification permission status without prompting.
  static Future<NotificationPermissionResult> checkPermission() async {
    if (checkPermissionOverride != null) {
      return checkPermissionOverride!();
    }
    try {
      final raw = await _channel.invokeMapMethod<Object?, Object?>(
        'checkPermission',
      );
      return _parsePermissionResult(raw);
    } on MissingPluginException {
      return const NotificationPermissionResult(granted: false);
    } on PlatformException catch (err) {
      _logPlatformFailure('checkPermission', err);
      return const NotificationPermissionResult(granted: false);
    } on FlutterError catch (err) {
      _logPlatformFailure('checkPermission', err);
      return const NotificationPermissionResult(granted: false);
    }
  }

  /// Requests OS notification permission if supported by the current platform.
  static Future<NotificationPermissionResult> requestPermission() async {
    if (requestPermissionOverride != null) {
      return requestPermissionOverride!();
    }
    try {
      final raw = await _channel.invokeMapMethod<Object?, Object?>(
        'requestPermission',
      );
      return _parsePermissionResult(raw);
    } on MissingPluginException {
      return const NotificationPermissionResult(granted: false);
    } on PlatformException catch (err) {
      _logPlatformFailure('requestPermission', err);
      return const NotificationPermissionResult(granted: false);
    } on FlutterError catch (err) {
      _logPlatformFailure('requestPermission', err);
      return const NotificationPermissionResult(granted: false);
    }
  }

  /// Opens the app's OS notification settings screen.
  static Future<void> openNotificationSettings() async {
    if (openNotificationSettingsOverride != null) {
      await openNotificationSettingsOverride!();
      return;
    }
    try {
      await _channel.invokeMethod<void>('openNotificationSettings');
    } on MissingPluginException {
      return;
    } on PlatformException catch (err) {
      _logPlatformFailure('openNotificationSettings', err);
      return;
    } on FlutterError catch (err) {
      _logPlatformFailure('openNotificationSettings', err);
      return;
    }
  }

  /// Schedules the native periodic background notification check.
  static Future<void> schedulePeriodicCheck({
    Duration interval = kAnimNotificationPollInterval,
  }) async {
    if (schedulePeriodicCheckOverride != null) {
      await schedulePeriodicCheckOverride!(interval);
      return;
    }
    try {
      await _channel.invokeMethod<void>('schedulePeriodicCheck', {
        'intervalMinutes': interval.inMinutes,
      });
    } on MissingPluginException {
      return;
    } on PlatformException catch (err) {
      _logPlatformFailure('schedulePeriodicCheck', err);
      return;
    } on FlutterError catch (err) {
      _logPlatformFailure('schedulePeriodicCheck', err);
      return;
    }
  }

  /// Cancels any scheduled native periodic background notification check.
  static Future<void> cancelPeriodicCheck() async {
    if (cancelPeriodicCheckOverride != null) {
      await cancelPeriodicCheckOverride!();
      return;
    }
    try {
      await _channel.invokeMethod<void>('cancelPeriodicCheck');
    } on MissingPluginException {
      return;
    } on PlatformException catch (err) {
      _logPlatformFailure('cancelPeriodicCheck', err);
      return;
    } on FlutterError catch (err) {
      _logPlatformFailure('cancelPeriodicCheck', err);
      return;
    }
  }

  /// Returns and clears whether a launch intent requested opening notifications.
  static Future<bool> consumePendingOpenNotifications() async {
    if (consumePendingOpenNotificationsOverride != null) {
      return consumePendingOpenNotificationsOverride!();
    }
    try {
      final raw = await _channel.invokeMethod<bool>(
        'consumePendingOpenNotifications',
      );
      return raw ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException catch (err) {
      _logPlatformFailure('consumePendingOpenNotifications', err);
      return false;
    } on FlutterError catch (err) {
      _logPlatformFailure('consumePendingOpenNotifications', err);
      return false;
    }
  }

  /// Posts OS notifications from the headless background isolate.
  static Future<void> showBackgroundNotifications(
    List<Map<String, Object?>> items,
  ) async {
    if (showBackgroundNotificationsOverride != null) {
      await showBackgroundNotificationsOverride!(items);
      return;
    }
    try {
      await _bgChannel.invokeMethod<void>('showNotifications', items);
    } on MissingPluginException {
      return;
    } on PlatformException catch (err) {
      _logPlatformFailure('showBackgroundNotifications', err);
      return;
    } on FlutterError catch (err) {
      _logPlatformFailure('showBackgroundNotifications', err);
      return;
    }
  }

  /// Signals the native worker that the background notification check finished.
  static Future<void> completeBackgroundCheck() async {
    if (completeBackgroundCheckOverride != null) {
      await completeBackgroundCheckOverride!();
      return;
    }
    try {
      await _bgChannel.invokeMethod<void>('completeBackgroundCheck');
    } on MissingPluginException {
      return;
    } on PlatformException catch (err) {
      _logPlatformFailure('completeBackgroundCheck', err);
      return;
    } on FlutterError catch (err) {
      _logPlatformFailure('completeBackgroundCheck', err);
      return;
    }
  }

  static void _logPlatformFailure(String method, Object err) {
    LogService.log(
      level: LogLevel.error,
      category: LogCategory.error,
      event: 'notification_platform_error',
      error: err.toString(),
      data: {'method': method},
    );
  }

  /// Clears handler state and test overrides.
  @visibleForTesting
  static void resetForTesting() {
    _openNotificationsHandler = null;
    checkPermissionOverride = null;
    requestPermissionOverride = null;
    openNotificationSettingsOverride = null;
    schedulePeriodicCheckOverride = null;
    cancelPeriodicCheckOverride = null;
    consumePendingOpenNotificationsOverride = null;
    showBackgroundNotificationsOverride = null;
    completeBackgroundCheckOverride = null;
  }

  static NotificationPermissionResult _parsePermissionResult(
    Map<Object?, Object?>? raw,
  ) {
    final granted = raw?['granted'] == true;
    final permanentlyDenied = raw?['permanentlyDenied'] == true;
    return NotificationPermissionResult(
      granted: granted,
      permanentlyDenied: permanentlyDenied,
    );
  }
}

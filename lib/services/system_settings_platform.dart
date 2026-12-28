import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'diagnostics/diagnostics.dart';

/// Platform channel bridge for Android system app-link settings.
class SystemSettingsPlatform {
  SystemSettingsPlatform._();

  static const MethodChannel _channel = MethodChannel(
    'dev.thedrone7.goodanime/system_settings',
  );

  /// Optional test override for [areAnilistLinksEnabled].
  @visibleForTesting
  static Future<bool?> Function()? areAnilistLinksEnabledOverride;

  /// Optional test override for [openDefaultLinksSettings].
  @visibleForTesting
  static Future<void> Function()? openDefaultLinksSettingsOverride;

  /// Optional test override for [getDeviceInfo].
  @visibleForTesting
  static Future<Map<String, dynamic>?> Function()? getDeviceInfoOverride;

  /// Returns Android device metadata (`sdkInt`, `release`, `manufacturer`, `model`).
  static Future<Map<String, dynamic>?> getDeviceInfo() async {
    final override = getDeviceInfoOverride;
    if (override != null) {
      return override();
    }
    try {
      final raw = await _channel.invokeMethod<Map<dynamic, dynamic>>(
        'getDeviceInfo',
      );
      if (raw == null) return null;
      return Map<String, dynamic>.from(raw);
    } on MissingPluginException {
      return null;
    } on PlatformException catch (err) {
      _logPlatformFailure('getDeviceInfo', err);
      return null;
    } on FlutterError catch (err) {
      _logPlatformFailure('getDeviceInfo', err);
      return null;
    }
  }

  /// Returns whether Android is configured to open `anilist.co` links in GoodAnime.
  static Future<bool?> areAnilistLinksEnabled() async {
    if (areAnilistLinksEnabledOverride != null) {
      return areAnilistLinksEnabledOverride!();
    }
    try {
      return await _channel.invokeMethod<bool>('areAnilistLinksEnabled');
    } on MissingPluginException {
      return null;
    } on PlatformException catch (err) {
      _logPlatformFailure('areAnilistLinksEnabled', err);
      return null;
    } on FlutterError catch (err) {
      _logPlatformFailure('areAnilistLinksEnabled', err);
      return null;
    }
  }

  /// Opens the app's Android "Open by default" settings page.
  static Future<void> openDefaultLinksSettings() async {
    if (openDefaultLinksSettingsOverride != null) {
      await openDefaultLinksSettingsOverride!();
      return;
    }
    try {
      await _channel.invokeMethod<void>('openDefaultLinksSettings');
    } on MissingPluginException {
      return;
    } on PlatformException catch (err) {
      _logPlatformFailure('openDefaultLinksSettings', err);
      return;
    } on FlutterError catch (err) {
      _logPlatformFailure('openDefaultLinksSettings', err);
      return;
    }
  }

  static void _logPlatformFailure(String method, Object err) {
    LogService.log(
      level: LogLevel.error,
      category: LogCategory.error,
      event: 'system_settings_platform_error',
      error: err.toString(),
      data: {'method': method},
    );
  }

  /// Clears test overrides.
  @visibleForTesting
  static void resetForTesting() {
    areAnilistLinksEnabledOverride = null;
    openDefaultLinksSettingsOverride = null;
    getDeviceInfoOverride = null;
  }
}

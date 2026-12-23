import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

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

  /// Returns whether Android is configured to open `anilist.co` links in GoodAnime.
  static Future<bool?> areAnilistLinksEnabled() async {
    if (areAnilistLinksEnabledOverride != null) {
      return areAnilistLinksEnabledOverride!();
    }
    try {
      return await _channel.invokeMethod<bool>('areAnilistLinksEnabled');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    } on FlutterError {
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
    } on PlatformException {
      return;
    } on FlutterError {
      return;
    }
  }

  /// Clears test overrides.
  @visibleForTesting
  static void resetForTesting() {
    areAnilistLinksEnabledOverride = null;
    openDefaultLinksSettingsOverride = null;
  }
}

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Handedness layout preference for floating navigation and action buttons.
enum HandednessMode {
  /// Anchors floating controls to the bottom-right corner.
  right,

  /// Anchors floating controls to the bottom-left corner.
  left,
}

/// Persistent application-wide UI settings service.
class AppSettingsService {
  AppSettingsService._();

  /// SharedPreferences key storing the active handedness mode.
  static const String handednessPrefKey = 'app_handedness_mode';

  /// Reactive handedness mode listened to by floating navigation controls.
  static final ValueNotifier<HandednessMode> handedness =
      ValueNotifier<HandednessMode>(HandednessMode.right);

  /// Whether left-handed layout mode is currently active.
  static bool get isLeftHanded => handedness.value == HandednessMode.left;

  /// Loads persisted settings from [SharedPreferences].
  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(handednessPrefKey);
    handedness.value = stored == 'left'
        ? HandednessMode.left
        : HandednessMode.right;
  }

  /// Updates the active handedness mode and persists it to [SharedPreferences].
  static Future<void> setHandedness(HandednessMode mode) async {
    handedness.value = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      handednessPrefKey,
      mode == HandednessMode.left ? 'left' : 'right',
    );
  }

  /// Resets in-memory settings state back to defaults for tests.
  @visibleForTesting
  static void resetForTesting() {
    handedness.value = HandednessMode.right;
  }
}

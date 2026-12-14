import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Handedness layout preference for floating navigation and action buttons.
enum HandednessMode {
  /// Anchors floating controls to the bottom-right corner.
  right,

  /// Anchors floating controls to the bottom-left corner.
  left,
}

/// Preferred display language for media titles.
enum TitleLanguage {
  /// Displays the original native script title.
  native,

  /// Displays the romanized Japanese title.
  romaji,

  /// Displays the localized English title.
  english;

  /// Returns the corresponding AniList UserTitleLanguage enum value.
  String get anilistValue => switch (this) {
    TitleLanguage.native => 'NATIVE',
    TitleLanguage.romaji => 'ROMAJI',
    TitleLanguage.english => 'ENGLISH',
  };

  /// Parses a raw AniList title language string into a [TitleLanguage], or `null`.
  static TitleLanguage? fromAnilistValue(String? raw) {
    if (raw == null) return null;
    return switch (raw.trim().toUpperCase()) {
      'NATIVE' || 'NATIVE_STYLISED' => TitleLanguage.native,
      'ROMAJI' || 'ROMAJI_STYLISED' => TitleLanguage.romaji,
      'ENGLISH' || 'ENGLISH_STYLISED' => TitleLanguage.english,
      _ => null,
    };
  }
}

/// Preferred display language for staff and character names.
enum StaffNameLanguage {
  /// Displays the native script name.
  native,

  /// Displays the romanized name in family-first order.
  romaji,

  /// Displays the romanized name in given-first Western order.
  romajiWestern;

  /// Returns the corresponding AniList UserStaffNameLanguage enum value.
  String get anilistValue => switch (this) {
    StaffNameLanguage.native => 'NATIVE',
    StaffNameLanguage.romaji => 'ROMAJI',
    StaffNameLanguage.romajiWestern => 'ROMAJI_WESTERN',
  };

  /// Parses a raw AniList staff name language string into a [StaffNameLanguage], or `null`.
  static StaffNameLanguage? fromAnilistValue(String? raw) {
    if (raw == null) return null;
    return switch (raw.trim().toUpperCase()) {
      'NATIVE' => StaffNameLanguage.native,
      'ROMAJI' => StaffNameLanguage.romaji,
      'ROMAJI_WESTERN' => StaffNameLanguage.romajiWestern,
      _ => null,
    };
  }
}

/// Persistent application-wide UI settings service.
class AppSettingsService {
  AppSettingsService._();

  /// SharedPreferences key storing the active handedness mode.
  static const String handednessPrefKey = 'app_handedness_mode';

  /// SharedPreferences key storing the active media title language.
  static const String titleLanguagePrefKey = 'app_title_language';

  /// SharedPreferences key storing the active staff and character name language.
  static const String staffNameLanguagePrefKey = 'app_staff_name_language';

  /// SharedPreferences key storing whether 18+ adult content is displayed.
  static const String displayAdultContentPrefKey = 'app_display_adult_content';

  /// Reactive handedness mode listened to by floating navigation controls.
  static final ValueNotifier<HandednessMode> handedness =
      ValueNotifier<HandednessMode>(HandednessMode.right);

  /// Reactive media title language listened to by pages and media widgets.
  static final ValueNotifier<TitleLanguage> titleLanguage =
      ValueNotifier<TitleLanguage>(TitleLanguage.romaji);

  /// Reactive staff and character name language listened to by pages and person widgets.
  static final ValueNotifier<StaffNameLanguage> staffNameLanguage =
      ValueNotifier<StaffNameLanguage>(StaffNameLanguage.romajiWestern);

  /// Reactive flag indicating whether 18+ adult content should be displayed.
  static final ValueNotifier<bool> displayAdultContent = ValueNotifier<bool>(
    false,
  );

  /// Combined listenable notifying when either media title or person name language changes.
  static final Listenable displayLanguageListenable = Listenable.merge([
    titleLanguage,
    staffNameLanguage,
  ]);

  /// Whether left-handed layout mode is currently active.
  static bool get isLeftHanded => handedness.value == HandednessMode.left;

  /// Loads persisted settings from [SharedPreferences].
  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(handednessPrefKey);
    handedness.value = stored == 'left'
        ? HandednessMode.left
        : HandednessMode.right;
    final storedLang = prefs.getString(titleLanguagePrefKey);
    titleLanguage.value =
        TitleLanguage.fromAnilistValue(storedLang) ?? TitleLanguage.romaji;
    final storedStaffLang = prefs.getString(staffNameLanguagePrefKey);
    staffNameLanguage.value =
        StaffNameLanguage.fromAnilistValue(storedStaffLang) ??
        StaffNameLanguage.romajiWestern;
    displayAdultContent.value =
        prefs.getBool(displayAdultContentPrefKey) ?? false;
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

  /// Updates the active media title language and persists it to [SharedPreferences].
  static Future<void> setTitleLanguage(TitleLanguage language) async {
    titleLanguage.value = language;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(titleLanguagePrefKey, language.anilistValue);
  }

  /// Seeds [titleLanguage] from viewer options without overwriting local prefs on cache reads.
  static Future<void> seedTitleLanguageFromViewer(
    String? raw, {
    bool fromFreshNetwork = false,
  }) async {
    final parsed = TitleLanguage.fromAnilistValue(raw);
    if (parsed == null) return;
    final prefs = await SharedPreferences.getInstance();
    if (!fromFreshNetwork && prefs.containsKey(titleLanguagePrefKey)) return;
    titleLanguage.value = parsed;
    await prefs.setString(titleLanguagePrefKey, parsed.anilistValue);
  }

  /// Updates the active staff and character name language and persists it to [SharedPreferences].
  static Future<void> setStaffNameLanguage(StaffNameLanguage language) async {
    staffNameLanguage.value = language;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(staffNameLanguagePrefKey, language.anilistValue);
  }

  /// Seeds [staffNameLanguage] from viewer options without overwriting local prefs on cache reads.
  static Future<void> seedStaffNameLanguageFromViewer(
    String? raw, {
    bool fromFreshNetwork = false,
  }) async {
    final parsed = StaffNameLanguage.fromAnilistValue(raw);
    if (parsed == null) return;
    final prefs = await SharedPreferences.getInstance();
    if (!fromFreshNetwork && prefs.containsKey(staffNameLanguagePrefKey)) {
      return;
    }
    staffNameLanguage.value = parsed;
    await prefs.setString(staffNameLanguagePrefKey, parsed.anilistValue);
  }

  /// Updates whether 18+ adult content is displayed and persists it to [SharedPreferences].
  static Future<void> setDisplayAdultContent(bool enabled) async {
    displayAdultContent.value = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(displayAdultContentPrefKey, enabled);
  }

  /// Seeds [displayAdultContent] from viewer options without overwriting local prefs on cache reads.
  static Future<void> seedDisplayAdultContentFromViewer(
    bool enabled, {
    bool fromFreshNetwork = false,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (!fromFreshNetwork && prefs.containsKey(displayAdultContentPrefKey)) {
      return;
    }
    displayAdultContent.value = enabled;
    await prefs.setBool(displayAdultContentPrefKey, enabled);
  }

  /// Resets in-memory settings state back to defaults for tests.
  @visibleForTesting
  static void resetForTesting() {
    handedness.value = HandednessMode.right;
    titleLanguage.value = TitleLanguage.romaji;
    staffNameLanguage.value = StaffNameLanguage.romajiWestern;
    displayAdultContent.value = false;
  }
}

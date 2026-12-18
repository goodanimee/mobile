import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/markdown/markdown.dart';
import 'auth_service.dart';
import 'cache/cache.dart';
import 'custom_list_service.dart';
import 'deep_link_service.dart';
import 'media_list_controller.dart';
import 'notification_service.dart';

/// Application-wide text and UI display scale preference.
enum DisplaySize {
  /// Compact 80% scale.
  small(0.80),

  /// Default 100% scale.
  normal(1.00),

  /// Large 120% scale.
  large(1.20),

  /// Huge 150% scale.
  huge(1.50);

  /// Multiplier applied to the ambient text scale factor.
  final double scaleFactor;

  const DisplaySize(this.scaleFactor);

  /// Parses a stored string into a [DisplaySize], defaulting to [DisplaySize.normal].
  static DisplaySize fromStorageValue(String? value) {
    if (value == null) return DisplaySize.normal;
    return switch (value.trim().toLowerCase()) {
      'small' => DisplaySize.small,
      'large' => DisplaySize.large,
      'huge' => DisplaySize.huge,
      _ => DisplaySize.normal,
    };
  }
}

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

  /// SharedPreferences key storing the active display size preference.
  static const String displaySizePrefKey = 'app_display_size';

  /// SharedPreferences key storing the active handedness mode.
  static const String handednessPrefKey = 'app_handedness_mode';

  /// SharedPreferences key storing the active media title language.
  static const String titleLanguagePrefKey = 'app_title_language';

  /// SharedPreferences key storing the active staff and character name language.
  static const String staffNameLanguagePrefKey = 'app_staff_name_language';

  /// SharedPreferences key storing whether 18+ adult content is displayed.
  static const String displayAdultContentPrefKey = 'app_display_adult_content';

  /// SharedPreferences key storing whether 18+ adult content is included in search by default.
  static const String includeAdultContentInSearchPrefKey =
      'app_include_adult_content_in_search';

  /// SharedPreferences key storing whether others' 18+ adult activities are displayed.
  static const String displayAdultActivitiesPrefKey =
      'app_display_adult_activities';

  /// SharedPreferences key storing whether 18+ adult content is included in Discover and Top Charts.
  static const String includeAdultContentInDiscoverPrefKey =
      'app_include_adult_content_in_discover';

  /// SharedPreferences key storing whether profile messages are restricted to followed users.
  static const String restrictMessagesToFollowingPrefKey =
      'app_restrict_messages_to_following';

  /// Reactive display size listened to by the root application wrapper.
  static final ValueNotifier<DisplaySize> displaySize =
      ValueNotifier<DisplaySize>(DisplaySize.normal);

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

  /// Reactive flag indicating whether 18+ content is included in search by default.
  static final ValueNotifier<bool> includeAdultContentInSearch =
      ValueNotifier<bool>(false);

  /// Reactive flag indicating whether others' 18+ activities are shown.
  static final ValueNotifier<bool> displayAdultActivities = ValueNotifier<bool>(
    false,
  );

  /// Reactive flag indicating whether 18+ content is included in Discover and Top Charts.
  static final ValueNotifier<bool> includeAdultContentInDiscover =
      ValueNotifier<bool>(false);

  /// Reactive flag indicating whether profile messages are restricted to followed users.
  static final ValueNotifier<bool> restrictMessagesToFollowing =
      ValueNotifier<bool>(false);

  /// Combined listenable notifying when either media title or person name language changes.
  static final Listenable displayLanguageListenable = Listenable.merge([
    titleLanguage,
    staffNameLanguage,
  ]);

  /// Combined listenable notifying when master 18+ or search adult default changes.
  static final Listenable adultSearchListenable = Listenable.merge([
    displayAdultContent,
    includeAdultContentInSearch,
  ]);

  /// Combined listenable notifying when master 18+ or activity adult visibility changes.
  static final Listenable adultActivitiesListenable = Listenable.merge([
    displayAdultContent,
    displayAdultActivities,
  ]);

  /// Combined listenable notifying when master 18+ or Discover adult visibility changes.
  static final Listenable adultDiscoverListenable = Listenable.merge([
    displayAdultContent,
    includeAdultContentInDiscover,
  ]);

  /// Effective search default for 18+ content gated by [displayAdultContent].
  static bool get effectiveIncludeAdultInSearch =>
      displayAdultContent.value && includeAdultContentInSearch.value;

  /// Effective visibility for others' 18+ activities gated by [displayAdultContent].
  static bool get effectiveDisplayAdultActivities =>
      displayAdultContent.value && displayAdultActivities.value;

  /// Effective Discover and Top Charts 18+ inclusion gated by [displayAdultContent].
  static bool get effectiveIncludeAdultInDiscover =>
      displayAdultContent.value && includeAdultContentInDiscover.value;

  /// Whether left-handed layout mode is currently active.
  static bool get isLeftHanded => handedness.value == HandednessMode.left;

  /// Loads persisted settings from [SharedPreferences].
  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    displaySize.value = DisplaySize.fromStorageValue(
      prefs.getString(displaySizePrefKey),
    );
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
    includeAdultContentInSearch.value =
        prefs.getBool(includeAdultContentInSearchPrefKey) ?? false;
    displayAdultActivities.value =
        prefs.getBool(displayAdultActivitiesPrefKey) ?? false;
    includeAdultContentInDiscover.value =
        prefs.getBool(includeAdultContentInDiscoverPrefKey) ?? false;
    restrictMessagesToFollowing.value =
        prefs.getBool(restrictMessagesToFollowingPrefKey) ?? false;
  }

  /// Updates the active display size and persists it to [SharedPreferences].
  static Future<void> setDisplaySize(DisplaySize value) async {
    displaySize.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(displaySizePrefKey, value.name);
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

  static Future<void> _setBoolSetting(
    ValueNotifier<bool> notifier,
    String prefKey,
    bool enabled,
  ) async {
    notifier.value = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(prefKey, enabled);
  }

  static Future<void> _seedBoolSettingFromViewer(
    ValueNotifier<bool> notifier,
    String prefKey,
    bool enabled, {
    required bool fromFreshNetwork,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (!fromFreshNetwork && prefs.containsKey(prefKey)) {
      return;
    }
    notifier.value = enabled;
    await prefs.setBool(prefKey, enabled);
  }

  /// Updates whether 18+ adult content is displayed and persists it to [SharedPreferences].
  static Future<void> setDisplayAdultContent(bool enabled) =>
      _setBoolSetting(displayAdultContent, displayAdultContentPrefKey, enabled);

  /// Seeds [displayAdultContent] from viewer options without overwriting local prefs on cache reads.
  static Future<void> seedDisplayAdultContentFromViewer(
    bool enabled, {
    bool fromFreshNetwork = false,
  }) => _seedBoolSettingFromViewer(
    displayAdultContent,
    displayAdultContentPrefKey,
    enabled,
    fromFreshNetwork: fromFreshNetwork,
  );

  /// Updates whether 18+ content is included in search by default and persists it to [SharedPreferences].
  static Future<void> setIncludeAdultContentInSearch(bool enabled) =>
      _setBoolSetting(
        includeAdultContentInSearch,
        includeAdultContentInSearchPrefKey,
        enabled,
      );

  /// Seeds [includeAdultContentInSearch] from viewer options without overwriting local prefs on cache reads.
  static Future<void> seedIncludeAdultContentInSearchFromViewer(
    bool enabled, {
    bool fromFreshNetwork = false,
  }) => _seedBoolSettingFromViewer(
    includeAdultContentInSearch,
    includeAdultContentInSearchPrefKey,
    enabled,
    fromFreshNetwork: fromFreshNetwork,
  );

  /// Updates whether others' 18+ activities are displayed and persists it to [SharedPreferences].
  static Future<void> setDisplayAdultActivities(bool enabled) =>
      _setBoolSetting(
        displayAdultActivities,
        displayAdultActivitiesPrefKey,
        enabled,
      );

  /// Seeds [displayAdultActivities] from viewer options without overwriting local prefs on cache reads.
  static Future<void> seedDisplayAdultActivitiesFromViewer(
    bool enabled, {
    bool fromFreshNetwork = false,
  }) => _seedBoolSettingFromViewer(
    displayAdultActivities,
    displayAdultActivitiesPrefKey,
    enabled,
    fromFreshNetwork: fromFreshNetwork,
  );

  /// Updates whether 18+ content is included in Discover and Top Charts and persists it to [SharedPreferences].
  static Future<void> setIncludeAdultContentInDiscover(bool enabled) =>
      _setBoolSetting(
        includeAdultContentInDiscover,
        includeAdultContentInDiscoverPrefKey,
        enabled,
      );

  /// Updates whether profile messages are restricted to followed users and persists it to [SharedPreferences].
  static Future<void> setRestrictMessagesToFollowing(bool enabled) =>
      _setBoolSetting(
        restrictMessagesToFollowing,
        restrictMessagesToFollowingPrefKey,
        enabled,
      );

  /// Seeds [restrictMessagesToFollowing] from viewer options without overwriting local prefs on cache reads.
  static Future<void> seedRestrictMessagesToFollowingFromViewer(
    bool enabled, {
    bool fromFreshNetwork = false,
  }) => _seedBoolSettingFromViewer(
    restrictMessagesToFollowing,
    restrictMessagesToFollowingPrefKey,
    enabled,
    fromFreshNetwork: fromFreshNetwork,
  );

  /// Optional test override for clearing the disk image cache.
  @visibleForTesting
  static Future<void> Function()? clearDiskImageCacheOverride;

  /// Clears cached API responses, parsed markdown, and images while keeping viewer identity.
  static Future<void> clearAppCache() async {
    await CacheStore.instance.clearAll(
      preserveNamespaces: const <CacheNamespace>{CacheNamespace.viewer},
    );
    AnilistMarkdown.clearCache();
    try {
      if (clearDiskImageCacheOverride != null) {
        await clearDiskImageCacheOverride!();
      } else {
        await CachedNetworkImageProvider.defaultCacheManager.emptyCache();
      }
    } catch (_) {}
    try {
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
    } catch (_) {}
  }

  /// Clears authentication, cached session data, and in-memory controllers on sign out.
  static Future<void> clearSessionForSignOut() async {
    await AuthService.clearToken();
    await CacheStore.instance.clearAll();
    AnilistMarkdown.clearCache();
    DeepLinkService.instance.markUnauthenticated();
    MediaListController.resetAll();
    CustomListService.instance.reset();
    NotificationService.clear();
  }

  /// Resets in-memory settings state back to defaults for tests.
  @visibleForTesting
  static void resetForTesting() {
    clearDiskImageCacheOverride = null;
    displaySize.value = DisplaySize.normal;
    handedness.value = HandednessMode.right;
    titleLanguage.value = TitleLanguage.romaji;
    staffNameLanguage.value = StaffNameLanguage.romajiWestern;
    displayAdultContent.value = false;
    includeAdultContentInSearch.value = false;
    displayAdultActivities.value = false;
    includeAdultContentInDiscover.value = false;
    restrictMessagesToFollowing.value = false;
  }
}

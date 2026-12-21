import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user/notification_preferences.dart';
import '../utils/markdown/markdown.dart';
import 'app_settings_enums.dart';
import 'auth_service.dart';
import 'cache/cache.dart';
import 'custom_list_service.dart';
import 'deep_link_service.dart';
import 'launch_tab_resolver.dart';
import 'media_list_controller.dart';
import 'notification_service.dart';

export 'app_settings_enums.dart';

/// Persistent application-wide UI settings service.
class AppSettingsService {
  AppSettingsService._();

  static final RegExp _timezoneOffsetPattern = RegExp(
    r'^([+-]?)(\d{1,2}):(\d{2})$',
  );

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

  /// SharedPreferences key storing the user's AniList account privacy level.
  static const String accountPrivacyPrefKey = 'app_account_privacy';

  /// SharedPreferences key storing the active timezone preference.
  static const String timezonePrefKey = 'app_timezone';

  /// Sentinel value indicating the device's current UTC offset should be used.
  static const String deviceTimezoneValue = 'device';

  /// SharedPreferences key storing the active activity merge time preference.
  static const String activityMergeTimePrefKey = 'app_activity_merge_time';

  /// SharedPreferences key storing the default launch tab preference.
  static const String defaultLaunchTabPrefKey = 'app_default_launch_tab';

  /// SharedPreferences key storing whether airing episode notifications are enabled.
  static const String airingNotificationsPrefKey = 'app_airing_notifications';

  /// SharedPreferences key storing serialized non-Airing notification preferences.
  static const String notificationOptionsPrefKey = 'app_notification_options';

  /// Minutes in two weeks (maximum fixed merge interval before "always").
  static const int activityMergeTimeTwoWeeksMinutes = 20160;

  /// Minutes value sent to AniList representing "always" merge activities.
  static const int activityMergeTimeAlwaysMinutes = 29160;

  /// Sentinel string value representing "always" merge activities.
  static const String activityMergeTimeAlwaysValue = 'always';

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

  /// Reactive AniList account privacy level.
  static final ValueNotifier<AccountPrivacy> accountPrivacy =
      ValueNotifier<AccountPrivacy>(AccountPrivacy.public);

  /// Reactive timezone preference (`'device'` or normalized `'+/-HH:MM'`).
  static final ValueNotifier<String> timezone = ValueNotifier<String>(
    deviceTimezoneValue,
  );

  /// Reactive activity merge time preference (`'0'`, minutes string, or `'always'`).
  static final ValueNotifier<String> activityMergeTime = ValueNotifier<String>(
    '0',
  );

  /// Reactive default launch tab preference.
  static final ValueNotifier<DefaultLaunchTab> defaultLaunchTab =
      ValueNotifier<DefaultLaunchTab>(DefaultLaunchTab.resume);

  /// Reactive AniList notification preferences for airing and 21 category types.
  static final ValueNotifier<NotificationPreferencesState>
  notificationPreferences = ValueNotifier<NotificationPreferencesState>(
    NotificationPreferencesState.defaults(),
  );

  /// Optional test override for resolving the device's current UTC offset.
  @visibleForTesting
  static Duration Function()? deviceTimezoneOffsetOverride;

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

  /// Formats [offset] (or the device UTC offset) as `'+HH:MM'` or `'-HH:MM'`.
  static String formatDeviceTimezoneOptionValue([Duration? offset]) {
    final resolved =
        offset ??
        deviceTimezoneOffsetOverride?.call() ??
        DateTime.now().timeZoneOffset;
    final totalMinutes = resolved.inMinutes;
    final sign = totalMinutes < 0 ? '-' : '+';
    final absMinutes = totalMinutes.abs();
    final hours = (absMinutes ~/ 60).toString().padLeft(2, '0');
    final minutes = (absMinutes % 60).toString().padLeft(2, '0');
    return '$sign$hours:$minutes';
  }

  /// Normalizes a raw AniList timezone string to `'+/-HH:MM'`, or `null` if invalid.
  static String? normalizeTimezoneFromAnilist(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final match = _timezoneOffsetPattern.firstMatch(trimmed);
    if (match == null) return null;
    final rawSign = match.group(1)!;
    final hours = int.parse(match.group(2)!);
    final minutes = int.parse(match.group(3)!);
    if (hours > 14 || minutes >= 60 || (hours == 14 && minutes > 0)) {
      return null;
    }
    final paddedHours = hours.toString().padLeft(2, '0');
    final paddedMinutes = minutes.toString().padLeft(2, '0');
    if (hours == 0 && minutes == 0) {
      return '+00:00';
    }
    final sign = rawSign == '-' ? '-' : '+';
    return '$sign$paddedHours:$paddedMinutes';
  }

  /// Converts a local timezone setting value to AniList `-?HH:MM` format.
  static String? timezoneToAnilistValue(
    String value, {
    Duration? deviceOffset,
  }) {
    final candidate = value == deviceTimezoneValue
        ? formatDeviceTimezoneOptionValue(deviceOffset)
        : value;
    final normalized = normalizeTimezoneFromAnilist(candidate);
    if (normalized == null) return null;
    if (normalized.startsWith('+')) {
      return normalized.substring(1);
    }
    return normalized;
  }

  /// Normalizes AniList activity merge time in [minutes] to a local option value.
  static String normalizeActivityMergeTimeFromMinutes(int minutes) {
    if (minutes <= 0) return '0';
    if (minutes > activityMergeTimeTwoWeeksMinutes) {
      return activityMergeTimeAlwaysValue;
    }
    return minutes.toString();
  }

  /// Converts a local activity merge time option value to AniList minutes.
  static int? activityMergeTimeToAnilistMinutes(String value) {
    final trimmed = value.trim();
    if (trimmed == activityMergeTimeAlwaysValue) {
      return activityMergeTimeAlwaysMinutes;
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed < 0) return null;
    return parsed;
  }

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
    accountPrivacy.value =
        AccountPrivacy.fromAnilistValue(
          prefs.getString(accountPrivacyPrefKey),
        ) ??
        AccountPrivacy.public;
    final storedTimezone = prefs.getString(timezonePrefKey);
    if (storedTimezone == null ||
        storedTimezone.trim().isEmpty ||
        storedTimezone == deviceTimezoneValue) {
      timezone.value = deviceTimezoneValue;
    } else {
      timezone.value =
          normalizeTimezoneFromAnilist(storedTimezone) ?? deviceTimezoneValue;
    }
    final storedMergeTime = prefs.getString(activityMergeTimePrefKey);
    if (storedMergeTime == null || storedMergeTime.trim().isEmpty) {
      activityMergeTime.value = '0';
    } else if (storedMergeTime == activityMergeTimeAlwaysValue) {
      activityMergeTime.value = activityMergeTimeAlwaysValue;
    } else {
      final parsed = int.tryParse(storedMergeTime);
      activityMergeTime.value = parsed == null
          ? '0'
          : normalizeActivityMergeTimeFromMinutes(parsed);
    }
    defaultLaunchTab.value = DefaultLaunchTab.fromStorageValue(
      prefs.getString(defaultLaunchTabPrefKey),
    );
    notificationPreferences
        .value = NotificationPreferencesState.fromAnilistOptions(
      airingNotifications: prefs.getBool(airingNotificationsPrefKey) ?? true,
      options: NotificationPreferencesState.decodeOptionsJson(
        prefs.getString(notificationOptionsPrefKey),
      ),
    );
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

  /// Seeds [accountPrivacy] from viewer data without overwriting local prefs on cache reads.
  static Future<void> seedAccountPrivacyFromViewer(
    String? raw, {
    bool fromFreshNetwork = false,
  }) async {
    final parsed = AccountPrivacy.fromAnilistValue(raw);
    if (parsed == null) return;
    final prefs = await SharedPreferences.getInstance();
    if (!fromFreshNetwork && prefs.containsKey(accountPrivacyPrefKey)) {
      return;
    }
    accountPrivacy.value = parsed;
    await prefs.setString(accountPrivacyPrefKey, parsed.anilistValue);
  }

  /// Updates the active timezone preference and persists it to [SharedPreferences].
  static Future<void> setTimezone(String value) async {
    final normalized = value == deviceTimezoneValue
        ? deviceTimezoneValue
        : (normalizeTimezoneFromAnilist(value) ?? deviceTimezoneValue);
    timezone.value = normalized;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(timezonePrefKey, normalized);
  }

  /// Seeds [timezone] from viewer options while preserving `'device'` when matching the device offset.
  static Future<void> seedTimezoneFromViewer(
    String? raw, {
    bool fromFreshNetwork = false,
  }) async {
    final normalized = normalizeTimezoneFromAnilist(raw);
    if (normalized == null) return;
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(timezonePrefKey);
    if (!fromFreshNetwork && stored != null) {
      return;
    }
    final isDeviceStored = stored == deviceTimezoneValue;
    if (isDeviceStored && normalized == formatDeviceTimezoneOptionValue()) {
      timezone.value = deviceTimezoneValue;
      return;
    }
    timezone.value = normalized;
    await prefs.setString(timezonePrefKey, normalized);
  }

  /// Updates the active activity merge time preference and persists it to [SharedPreferences].
  static Future<void> setActivityMergeTime(String value) async {
    final trimmed = value.trim();
    final normalized = trimmed == activityMergeTimeAlwaysValue
        ? activityMergeTimeAlwaysValue
        : normalizeActivityMergeTimeFromMinutes(int.tryParse(trimmed) ?? 0);
    activityMergeTime.value = normalized;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(activityMergeTimePrefKey, normalized);
  }

  /// Seeds [activityMergeTime] from viewer options without overwriting local prefs on cache reads.
  static Future<void> seedActivityMergeTimeFromViewer(
    int? minutes, {
    bool fromFreshNetwork = false,
  }) async {
    if (minutes == null) return;
    final prefs = await SharedPreferences.getInstance();
    if (!fromFreshNetwork && prefs.containsKey(activityMergeTimePrefKey)) {
      return;
    }
    final normalized = normalizeActivityMergeTimeFromMinutes(minutes);
    activityMergeTime.value = normalized;
    await prefs.setString(activityMergeTimePrefKey, normalized);
  }

  /// Updates the default launch tab preference and persists it to [SharedPreferences].
  static Future<void> setDefaultLaunchTab(DefaultLaunchTab value) async {
    defaultLaunchTab.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(defaultLaunchTabPrefKey, value.storageValue);
  }

  /// Updates AniList notification preferences and persists both keys to [SharedPreferences].
  static Future<void> setNotificationPreferences(
    NotificationPreferencesState value,
  ) async {
    final normalized = NotificationPreferencesState(
      airingNotifications: value.airingNotifications,
      options: NotificationPreferencesState.normalizeOptions(value.options),
    );
    notificationPreferences.value = normalized;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(
      airingNotificationsPrefKey,
      normalized.airingNotifications,
    );
    await prefs.setString(
      notificationOptionsPrefKey,
      NotificationPreferencesState.encodeOptionsJson(normalized.options),
    );
  }

  /// Seeds [notificationPreferences] from viewer options without overwriting local prefs on cache reads.
  static Future<void> seedNotificationPreferencesFromViewer({
    bool? airingNotifications,
    Map<String, bool>? options,
    bool fromFreshNetwork = false,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final current = notificationPreferences.value;
    var nextAiring = current.airingNotifications;
    var nextOptions = current.options;
    var updated = false;

    if (airingNotifications != null &&
        (fromFreshNetwork || !prefs.containsKey(airingNotificationsPrefKey))) {
      nextAiring = airingNotifications;
      await prefs.setBool(airingNotificationsPrefKey, nextAiring);
      updated = true;
    }
    final hasKnownOptions =
        options != null &&
        options.keys.any(NotificationPreferencesState.knownTypes.contains);
    if (hasKnownOptions &&
        (fromFreshNetwork || !prefs.containsKey(notificationOptionsPrefKey))) {
      nextOptions = NotificationPreferencesState.normalizeOptions(options);
      await prefs.setString(
        notificationOptionsPrefKey,
        NotificationPreferencesState.encodeOptionsJson(nextOptions),
      );
      updated = true;
    }
    if (updated) {
      notificationPreferences.value = NotificationPreferencesState(
        airingNotifications: nextAiring,
        options: nextOptions,
      );
    }
  }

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
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(keyLastHomeTab);
    await prefs.remove(keyLastHomeSubTab);
    await prefs.remove(keyLastAnimeSubTab);
    await prefs.remove(keyLastMangaSubTab);
    await prefs.remove(keyLastProfileSubTab);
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
    deviceTimezoneOffsetOverride = null;
    displaySize.value = DisplaySize.normal;
    handedness.value = HandednessMode.right;
    titleLanguage.value = TitleLanguage.romaji;
    staffNameLanguage.value = StaffNameLanguage.romajiWestern;
    displayAdultContent.value = false;
    includeAdultContentInSearch.value = false;
    displayAdultActivities.value = false;
    includeAdultContentInDiscover.value = false;
    restrictMessagesToFollowing.value = false;
    accountPrivacy.value = AccountPrivacy.public;
    timezone.value = deviceTimezoneValue;
    activityMergeTime.value = '0';
    defaultLaunchTab.value = DefaultLaunchTab.resume;
    notificationPreferences.value = NotificationPreferencesState.defaults();
  }
}

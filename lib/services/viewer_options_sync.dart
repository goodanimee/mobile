import 'package:flutter/foundation.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../proto/api.pb.dart';
import '../proto/viewer.pb.dart' as pb_viewer;
import 'app_settings_service.dart';
import 'cache/cache.dart';
import 'notification_service.dart';

/// Seeds reactive app settings and notifications atomically from [viewer].
Future<bool> seedViewerSettings(
  Viewer viewer, {
  bool fromFreshNetwork = false,
  int? expectedEpoch,
  bool Function()? shouldApply,
}) async {
  bool isStillValid() =>
      (expectedEpoch == null ||
          CacheStore.instance.clearEpoch == expectedEpoch) &&
      (shouldApply == null || shouldApply());

  final prefs = await SharedPreferences.getInstance();
  if (!isStillValid()) return false;

  final prefWrites = <Future<bool>>[];
  final notifierUpdates = <VoidCallback>[];

  final parsedTitle = TitleLanguage.fromAnilistValue(viewer.titleLanguage);
  if (parsedTitle != null &&
      (fromFreshNetwork ||
          !prefs.containsKey(AppSettingsService.titleLanguagePrefKey))) {
    prefWrites.add(
      prefs.setString(
        AppSettingsService.titleLanguagePrefKey,
        parsedTitle.anilistValue,
      ),
    );
    notifierUpdates.add(
      () => AppSettingsService.titleLanguage.value = parsedTitle,
    );
  }

  final parsedStaff = StaffNameLanguage.fromAnilistValue(
    viewer.staffNameLanguage,
  );
  if (parsedStaff != null &&
      (fromFreshNetwork ||
          !prefs.containsKey(AppSettingsService.staffNameLanguagePrefKey))) {
    prefWrites.add(
      prefs.setString(
        AppSettingsService.staffNameLanguagePrefKey,
        parsedStaff.anilistValue,
      ),
    );
    notifierUpdates.add(
      () => AppSettingsService.staffNameLanguage.value = parsedStaff,
    );
  }

  void queueBool(ValueNotifier<bool> notifier, String prefKey, bool value) {
    if (fromFreshNetwork || !prefs.containsKey(prefKey)) {
      prefWrites.add(prefs.setBool(prefKey, value));
      notifierUpdates.add(() => notifier.value = value);
    }
  }

  queueBool(
    AppSettingsService.displayAdultContent,
    AppSettingsService.displayAdultContentPrefKey,
    viewer.displayAdultContent,
  );
  queueBool(
    AppSettingsService.includeAdultContentInSearch,
    AppSettingsService.includeAdultContentInSearchPrefKey,
    viewer.includeAdultContentInSearch,
  );
  queueBool(
    AppSettingsService.displayAdultActivities,
    AppSettingsService.displayAdultActivitiesPrefKey,
    viewer.displayAdultActivities,
  );
  queueBool(
    AppSettingsService.restrictMessagesToFollowing,
    AppSettingsService.restrictMessagesToFollowingPrefKey,
    viewer.restrictMessagesToFollowing,
  );

  final parsedPrivacy = AccountPrivacy.fromAnilistValue(viewer.privacy);
  if (parsedPrivacy != null &&
      (fromFreshNetwork ||
          !prefs.containsKey(AppSettingsService.accountPrivacyPrefKey))) {
    prefWrites.add(
      prefs.setString(
        AppSettingsService.accountPrivacyPrefKey,
        parsedPrivacy.anilistValue,
      ),
    );
    notifierUpdates.add(
      () => AppSettingsService.accountPrivacy.value = parsedPrivacy,
    );
  }

  final normalizedTimezone = AppSettingsService.normalizeTimezoneFromAnilist(
    viewer.timezone,
  );
  if (normalizedTimezone != null) {
    final storedTimezone = prefs.getString(AppSettingsService.timezonePrefKey);
    if (fromFreshNetwork || storedTimezone == null) {
      final matchesDevice =
          storedTimezone == AppSettingsService.deviceTimezoneValue &&
          normalizedTimezone ==
              AppSettingsService.formatDeviceTimezoneOptionValue();
      if (matchesDevice) {
        notifierUpdates.add(
          () => AppSettingsService.timezone.value =
              AppSettingsService.deviceTimezoneValue,
        );
      } else {
        prefWrites.add(
          prefs.setString(
            AppSettingsService.timezonePrefKey,
            normalizedTimezone,
          ),
        );
        notifierUpdates.add(
          () => AppSettingsService.timezone.value = normalizedTimezone,
        );
      }
    }
  }

  if (viewer.activityMergeTime != null &&
      (fromFreshNetwork ||
          !prefs.containsKey(AppSettingsService.activityMergeTimePrefKey))) {
    final normalizedMerge =
        AppSettingsService.normalizeActivityMergeTimeFromMinutes(
          viewer.activityMergeTime!,
        );
    prefWrites.add(
      prefs.setString(
        AppSettingsService.activityMergeTimePrefKey,
        normalizedMerge,
      ),
    );
    notifierUpdates.add(
      () => AppSettingsService.activityMergeTime.value = normalizedMerge,
    );
  }

  final currentNotif = AppSettingsService.notificationPreferences.value;
  var nextAiring = currentNotif.airingNotifications;
  var nextOptions = currentNotif.options;
  var notifUpdated = false;
  if (viewer.airingNotifications != null &&
      (fromFreshNetwork ||
          !prefs.containsKey(AppSettingsService.airingNotificationsPrefKey))) {
    nextAiring = viewer.airingNotifications!;
    prefWrites.add(
      prefs.setBool(AppSettingsService.airingNotificationsPrefKey, nextAiring),
    );
    notifUpdated = true;
  }
  final hasKnownOptions = viewer.notificationOptions.keys.any(
    NotificationPreferencesState.knownTypes.contains,
  );
  if (hasKnownOptions &&
      (fromFreshNetwork ||
          !prefs.containsKey(AppSettingsService.notificationOptionsPrefKey))) {
    nextOptions = NotificationPreferencesState.normalizeOptions(
      viewer.notificationOptions,
    );
    prefWrites.add(
      prefs.setString(
        AppSettingsService.notificationOptionsPrefKey,
        NotificationPreferencesState.encodeOptionsJson(nextOptions),
      ),
    );
    notifUpdated = true;
  }
  if (notifUpdated) {
    final finalAiring = nextAiring;
    final finalOptions = nextOptions;
    notifierUpdates.add(
      () => AppSettingsService.notificationPreferences.value =
          NotificationPreferencesState(
            airingNotifications: finalAiring,
            options: finalOptions,
          ),
    );
  }

  await Future.wait(prefWrites);
  if (!isStillValid()) return false;

  NotificationService.seedUnreadCount(
    viewer.unreadNotificationCount,
    fromFreshNetwork: fromFreshNetwork,
  );
  for (final apply in notifierUpdates) {
    apply();
  }
  return true;
}

/// Applies updated user options from [resp] and request parameters to [current].
pb_viewer.Viewer? patchViewerOptionsProto(
  pb_viewer.Viewer current,
  UpdateUserOptionsResponse resp, {
  TitleLanguage? titleLanguage,
  StaffNameLanguage? staffNameLanguage,
  bool? displayAdultContent,
  bool? includeAdultContentInSearch,
  bool? displayAdultActivities,
  bool? restrictMessagesToFollowing,
  String? timezone,
  int? activityMergeTime,
  bool? airingNotifications,
  Map<String, bool>? notificationOptions,
}) {
  final updated = current.deepCopy();
  var changed = false;

  if (titleLanguage != null || resp.titleLanguage.isNotEmpty) {
    final nextTitle = resp.titleLanguage.isNotEmpty
        ? resp.titleLanguage
        : titleLanguage!.anilistValue;
    if (updated.titleLanguage != nextTitle) {
      updated.titleLanguage = nextTitle;
      changed = true;
    }
  }
  if (staffNameLanguage != null || resp.staffNameLanguage.isNotEmpty) {
    final nextStaff = resp.staffNameLanguage.isNotEmpty
        ? resp.staffNameLanguage
        : staffNameLanguage!.anilistValue;
    if (updated.staffNameLanguage != nextStaff) {
      updated.staffNameLanguage = nextStaff;
      changed = true;
    }
  }
  if (displayAdultContent != null || resp.hasDisplayAdultContent()) {
    final nextAdult = resp.hasDisplayAdultContent()
        ? resp.displayAdultContent
        : displayAdultContent!;
    if (updated.displayAdultContent != nextAdult) {
      updated.displayAdultContent = nextAdult;
      changed = true;
    }
  }
  if (includeAdultContentInSearch != null ||
      resp.hasIncludeAdultContentInSearch()) {
    final nextSearch = resp.hasIncludeAdultContentInSearch()
        ? resp.includeAdultContentInSearch
        : includeAdultContentInSearch!;
    if (updated.includeAdultContentInSearch != nextSearch) {
      updated.includeAdultContentInSearch = nextSearch;
      changed = true;
    }
  }
  if (displayAdultActivities != null || resp.hasDisplayAdultActivities()) {
    final nextActivities = resp.hasDisplayAdultActivities()
        ? resp.displayAdultActivities
        : displayAdultActivities!;
    if (updated.displayAdultActivities != nextActivities) {
      updated.displayAdultActivities = nextActivities;
      changed = true;
    }
  }
  if (restrictMessagesToFollowing != null ||
      resp.hasRestrictMessagesToFollowing()) {
    final nextRestrict = resp.hasRestrictMessagesToFollowing()
        ? resp.restrictMessagesToFollowing
        : restrictMessagesToFollowing!;
    if (updated.restrictMessagesToFollowing != nextRestrict) {
      updated.restrictMessagesToFollowing = nextRestrict;
      changed = true;
    }
  }
  if ((timezone != null && timezone.isNotEmpty) || resp.timezone.isNotEmpty) {
    final nextTimezone = resp.timezone.isNotEmpty ? resp.timezone : timezone!;
    if (updated.timezone != nextTimezone) {
      updated.timezone = nextTimezone;
      changed = true;
    }
  }
  if (activityMergeTime != null || resp.hasActivityMergeTime()) {
    final nextMerge = resp.hasActivityMergeTime()
        ? resp.activityMergeTime
        : activityMergeTime!;
    if (!updated.hasActivityMergeTime() ||
        updated.activityMergeTime != nextMerge) {
      updated.activityMergeTime = nextMerge;
      changed = true;
    }
  }
  if (airingNotifications != null || resp.hasAiringNotifications()) {
    final nextAiring = resp.hasAiringNotifications()
        ? resp.airingNotifications
        : airingNotifications!;
    if (!updated.hasAiringNotifications() ||
        updated.airingNotifications != nextAiring) {
      updated.airingNotifications = nextAiring;
      changed = true;
    }
  }
  final respKnown = <String, bool>{
    for (final opt in resp.notificationOptions)
      if (NotificationPreferencesState.knownTypes.contains(opt.type))
        opt.type: opt.enabled,
  };
  final reqKnown = notificationOptions == null
      ? const <String, bool>{}
      : <String, bool>{
          for (final entry in notificationOptions.entries)
            if (NotificationPreferencesState.knownTypes.contains(entry.key))
              entry.key: entry.value,
        };
  if (respKnown.isNotEmpty || reqKnown.isNotEmpty) {
    final currentMap = <String, bool>{
      for (final opt in updated.notificationOptions)
        if (NotificationPreferencesState.knownTypes.contains(opt.type))
          opt.type: opt.enabled,
    };
    final sourceMap = respKnown.isNotEmpty
        ? <String, bool>{...reqKnown, ...respKnown}
        : reqKnown;
    final nextNormalized = NotificationPreferencesState.normalizeOptions({
      ...currentMap,
      ...sourceMap,
    });
    if (!NotificationPreferencesState.optionsEqual(
      currentMap,
      nextNormalized,
    )) {
      updated.notificationOptions
        ..clear()
        ..addAll(
          nextNormalized.entries.map(
            (e) => pb_viewer.NotificationOption(type: e.key, enabled: e.value),
          ),
        );
      changed = true;
    }
  }

  return changed ? updated : null;
}

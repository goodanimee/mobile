import 'dart:async';

import 'package:goodanime/models/user/user.dart';

import '../proto/api.pb.dart';
import '../proto/viewer.pb.dart' as pb_viewer;
import 'app_settings_service.dart';
import 'notification_service.dart';

/// Seeds reactive app settings and notifications from a fetched or cached [viewer].
void seedViewerSettings(Viewer viewer, {bool fromFreshNetwork = false}) {
  NotificationService.seedUnreadCount(
    viewer.unreadNotificationCount,
    fromFreshNetwork: fromFreshNetwork,
  );
  unawaited(
    AppSettingsService.seedTitleLanguageFromViewer(
      viewer.titleLanguage,
      fromFreshNetwork: fromFreshNetwork,
    ),
  );
  unawaited(
    AppSettingsService.seedStaffNameLanguageFromViewer(
      viewer.staffNameLanguage,
      fromFreshNetwork: fromFreshNetwork,
    ),
  );
  unawaited(
    AppSettingsService.seedDisplayAdultContentFromViewer(
      viewer.displayAdultContent,
      fromFreshNetwork: fromFreshNetwork,
    ),
  );
  unawaited(
    AppSettingsService.seedIncludeAdultContentInSearchFromViewer(
      viewer.includeAdultContentInSearch,
      fromFreshNetwork: fromFreshNetwork,
    ),
  );
  unawaited(
    AppSettingsService.seedDisplayAdultActivitiesFromViewer(
      viewer.displayAdultActivities,
      fromFreshNetwork: fromFreshNetwork,
    ),
  );
  unawaited(
    AppSettingsService.seedRestrictMessagesToFollowingFromViewer(
      viewer.restrictMessagesToFollowing,
      fromFreshNetwork: fromFreshNetwork,
    ),
  );
  unawaited(
    AppSettingsService.seedAccountPrivacyFromViewer(
      viewer.privacy,
      fromFreshNetwork: fromFreshNetwork,
    ),
  );
  unawaited(
    AppSettingsService.seedTimezoneFromViewer(
      viewer.timezone,
      fromFreshNetwork: fromFreshNetwork,
    ),
  );
  unawaited(
    AppSettingsService.seedActivityMergeTimeFromViewer(
      viewer.activityMergeTime,
      fromFreshNetwork: fromFreshNetwork,
    ),
  );
  unawaited(
    AppSettingsService.seedNotificationPreferencesFromViewer(
      airingNotifications: viewer.airingNotifications,
      options: viewer.notificationOptions,
      fromFreshNetwork: fromFreshNetwork,
    ),
  );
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

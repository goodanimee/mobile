import 'dart:async';

import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:material_ui/material_ui.dart';

import '../../api/ffi_core.dart';
import '../../services/app_settings_service.dart';
import '../../services/user_service.dart';
import '../../theme/theme.dart';
import '../../utils/app_navigation.dart';
import 'settings_card.dart';
import 'settings_controls.dart';
import 'settings_segmented_control.dart';

/// Card for configuring the floating navigation button handedness.
class ButtonPositionSettingsCard extends StatelessWidget {
  /// Creates a button position settings card.
  const ButtonPositionSettingsCard({super.key});

  /// Builds the button position settings card.
  @override
  Widget build(BuildContext context) {
    return SettingsCard(
      child: ValueListenableBuilder<HandednessMode>(
        valueListenable: AppSettingsService.handedness,
        builder: (context, handedness, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SettingsTitleHeader(title: 'Button position'),
              const SizedBox(height: 10),
              SettingsSegmentedControl<HandednessMode>(
                options: const [
                  (value: HandednessMode.left, label: 'Left'),
                  (value: HandednessMode.right, label: 'Right'),
                ],
                selectedValue: handedness,
                onChanged: (selected) =>
                    unawaited(AppSettingsService.setHandedness(selected)),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Card for configuring the preferred AniList media title language.
class TitleLanguageSettingsCard extends StatelessWidget {
  /// Creates a title language settings card.
  const TitleLanguageSettingsCard({super.key});

  /// Builds the title language settings card.
  @override
  Widget build(BuildContext context) {
    return SettingsCard(
      child: ValueListenableBuilder<TitleLanguage>(
        valueListenable: AppSettingsService.titleLanguage,
        builder: (context, titleLanguage, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SettingsTitleHeader(
                title: 'Media Title Language',
                syncsWithAnilist: true,
              ),
              const SizedBox(height: 10),
              SettingsSegmentedControl<TitleLanguage>(
                options: const [
                  (value: TitleLanguage.native, label: 'Native'),
                  (value: TitleLanguage.romaji, label: 'Romaji'),
                  (value: TitleLanguage.english, label: 'English'),
                ],
                selectedValue: titleLanguage,
                onChanged: (selected) =>
                    unawaited(AppSettingsService.setTitleLanguage(selected)),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Card for configuring the preferred AniList staff and character name language.
class StaffNameLanguageSettingsCard extends StatelessWidget {
  /// Creates a staff and character name language settings card.
  const StaffNameLanguageSettingsCard({super.key});

  /// Builds the staff and character name language settings card.
  @override
  Widget build(BuildContext context) {
    return SettingsCard(
      child: ValueListenableBuilder<StaffNameLanguage>(
        valueListenable: AppSettingsService.staffNameLanguage,
        builder: (context, staffNameLanguage, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SettingsTitleHeader(
                title: 'Staff & Character Names',
                syncsWithAnilist: true,
              ),
              const SizedBox(height: 10),
              SettingsSegmentedControl<StaffNameLanguage>(
                options: const [
                  (value: StaffNameLanguage.native, label: 'Native'),
                  (value: StaffNameLanguage.romaji, label: 'Romaji'),
                  (value: StaffNameLanguage.romajiWestern, label: 'Western'),
                ],
                selectedValue: staffNameLanguage,
                onChanged: (selected) => unawaited(
                  AppSettingsService.setStaffNameLanguage(selected),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Captures initial AniList-synced settings to batch-sync only changed values.
class AnilistSettingsSyncSnapshot {
  final TitleLanguage _initialTitleLanguage;
  final StaffNameLanguage _initialStaffNameLanguage;
  final bool _initialDisplayAdultContent;
  final bool _initialIncludeAdultContentInSearch;
  final bool _initialDisplayAdultActivities;
  final bool _initialRestrictMessagesToFollowing;
  final String _initialTimezone;
  final String _initialActivityMergeTime;
  final NotificationPreferencesState _initialNotificationPreferences;

  const AnilistSettingsSyncSnapshot._({
    required TitleLanguage titleLanguage,
    required StaffNameLanguage staffNameLanguage,
    required bool displayAdultContent,
    required bool includeAdultContentInSearch,
    required bool displayAdultActivities,
    required bool restrictMessagesToFollowing,
    required String timezone,
    required String activityMergeTime,
    required NotificationPreferencesState notificationPreferences,
  }) : _initialTitleLanguage = titleLanguage,
       _initialStaffNameLanguage = staffNameLanguage,
       _initialDisplayAdultContent = displayAdultContent,
       _initialIncludeAdultContentInSearch = includeAdultContentInSearch,
       _initialDisplayAdultActivities = displayAdultActivities,
       _initialRestrictMessagesToFollowing = restrictMessagesToFollowing,
       _initialTimezone = timezone,
       _initialActivityMergeTime = activityMergeTime,
       _initialNotificationPreferences = notificationPreferences;

  /// Captures the current AniList-synced settings from [AppSettingsService].
  factory AnilistSettingsSyncSnapshot.capture() {
    return AnilistSettingsSyncSnapshot._(
      titleLanguage: AppSettingsService.titleLanguage.value,
      staffNameLanguage: AppSettingsService.staffNameLanguage.value,
      displayAdultContent: AppSettingsService.displayAdultContent.value,
      includeAdultContentInSearch:
          AppSettingsService.includeAdultContentInSearch.value,
      displayAdultActivities: AppSettingsService.displayAdultActivities.value,
      restrictMessagesToFollowing:
          AppSettingsService.restrictMessagesToFollowing.value,
      timezone: AppSettingsService.timezone.value,
      activityMergeTime: AppSettingsService.activityMergeTime.value,
      notificationPreferences: AppSettingsService.notificationPreferences.value,
    );
  }

  /// Syncs any settings that changed since capture to AniList.
  Future<void> syncIfChanged() async {
    final currentTitle = AppSettingsService.titleLanguage.value;
    final currentStaff = AppSettingsService.staffNameLanguage.value;
    final currentAdult = AppSettingsService.displayAdultContent.value;
    final currentAdultSearch =
        AppSettingsService.includeAdultContentInSearch.value;
    final currentAdultActivities =
        AppSettingsService.displayAdultActivities.value;
    final currentRestrictMessages =
        AppSettingsService.restrictMessagesToFollowing.value;
    final currentTimezone = AppSettingsService.timezone.value;
    final currentActivityMergeTime = AppSettingsService.activityMergeTime.value;
    final currentNotif = AppSettingsService.notificationPreferences.value;

    final changedTitle = currentTitle != _initialTitleLanguage
        ? currentTitle
        : null;
    final changedStaff = currentStaff != _initialStaffNameLanguage
        ? currentStaff
        : null;
    final changedAdult = currentAdult != _initialDisplayAdultContent
        ? currentAdult
        : null;
    final changedAdultSearch =
        currentAdultSearch != _initialIncludeAdultContentInSearch
        ? currentAdultSearch
        : null;
    final changedAdultActivities =
        currentAdultActivities != _initialDisplayAdultActivities
        ? currentAdultActivities
        : null;
    final changedRestrictMessages =
        currentRestrictMessages != _initialRestrictMessagesToFollowing
        ? currentRestrictMessages
        : null;
    final timezoneChanged = currentTimezone != _initialTimezone;
    final changedTimezone = timezoneChanged
        ? AppSettingsService.timezoneToAnilistValue(currentTimezone)
        : null;
    final activityMergeTimeChanged =
        currentActivityMergeTime != _initialActivityMergeTime;
    final changedActivityMergeTime = activityMergeTimeChanged
        ? AppSettingsService.activityMergeTimeToAnilistMinutes(
            currentActivityMergeTime,
          )
        : null;
    final changedAiring =
        currentNotif.airingNotifications !=
            _initialNotificationPreferences.airingNotifications
        ? currentNotif.airingNotifications
        : null;
    final changedNotifOptions =
        !NotificationPreferencesState.optionsEqual(
          currentNotif.options,
          _initialNotificationPreferences.options,
        )
        ? currentNotif.options
        : null;

    if (changedTitle == null &&
        changedStaff == null &&
        changedAdult == null &&
        changedAdultSearch == null &&
        changedAdultActivities == null &&
        changedRestrictMessages == null &&
        changedTimezone == null &&
        changedActivityMergeTime == null &&
        changedAiring == null &&
        changedNotifOptions == null) {
      return;
    }

    Future<void> rollback() async {
      if (changedTitle != null) {
        await AppSettingsService.setTitleLanguage(_initialTitleLanguage);
      }
      if (changedStaff != null) {
        await AppSettingsService.setStaffNameLanguage(
          _initialStaffNameLanguage,
        );
      }
      if (changedAdult != null) {
        await AppSettingsService.setDisplayAdultContent(
          _initialDisplayAdultContent,
        );
      }
      if (changedAdultSearch != null) {
        await AppSettingsService.setIncludeAdultContentInSearch(
          _initialIncludeAdultContentInSearch,
        );
      }
      if (changedAdultActivities != null) {
        await AppSettingsService.setDisplayAdultActivities(
          _initialDisplayAdultActivities,
        );
      }
      if (changedRestrictMessages != null) {
        await AppSettingsService.setRestrictMessagesToFollowing(
          _initialRestrictMessagesToFollowing,
        );
      }
      if (timezoneChanged) {
        await AppSettingsService.setTimezone(_initialTimezone);
      }
      if (activityMergeTimeChanged) {
        await AppSettingsService.setActivityMergeTime(
          _initialActivityMergeTime,
        );
      }
      if (changedAiring != null || changedNotifOptions != null) {
        await AppSettingsService.setNotificationPreferences(
          NotificationPreferencesState(
            airingNotifications: changedAiring != null
                ? _initialNotificationPreferences.airingNotifications
                : currentNotif.airingNotifications,
            options: changedNotifOptions != null
                ? _initialNotificationPreferences.options
                : currentNotif.options,
          ),
        );
      }
    }

    try {
      await UserService.updateUserOptions(
        titleLanguage: changedTitle,
        staffNameLanguage: changedStaff,
        displayAdultContent: changedAdult,
        includeAdultContentInSearch: changedAdultSearch,
        displayAdultActivities: changedAdultActivities,
        restrictMessagesToFollowing: changedRestrictMessages,
        timezone: changedTimezone,
        activityMergeTime: changedActivityMergeTime,
        airingNotifications: changedAiring,
        notificationOptions: changedNotifOptions,
      );
    } on RateLimitException {
      await rollback();
      AppNavigation.showRateLimitToast();
    } catch (_) {
      await rollback();
    }
  }
}

/// Centered drag-handle pill rendered at the top of settings modal sheets.
class SettingsDragHandlePill extends StatelessWidget {
  /// Creates a settings sheet drag-handle pill.
  const SettingsDragHandlePill({super.key});

  /// Builds the settings drag-handle pill.
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Center(
        child: Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: textPrimary.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }
}

/// Shared elevated modal sheet frame with optional drag-header support.
class SettingsSheetFrame extends StatelessWidget {
  /// Header widget displayed above the divider.
  final Widget header;

  /// Scrollable or primary body widget inside the sheet.
  final Widget body;

  /// Optional footer rendered below [body].
  final Widget? footer;

  /// Optional controller enabling drag-to-resize on [header].
  final DraggableScrollableController? sheetController;

  /// Minimum fractional height when [sheetController] is provided.
  final double minChildSize;

  /// Maximum fractional height when [sheetController] is provided.
  final double maxChildSize;

  /// Creates a shared settings sheet frame.
  const SettingsSheetFrame({
    super.key,
    required this.header,
    required this.body,
    this.footer,
    this.sheetController,
    this.minChildSize = 0.4,
    this.maxChildSize = 0.92,
  });

  /// Builds the shared settings sheet frame.
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: surfaceElevated,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: cardBorderColor),
      ),
      child: Column(
        children: [
          if (sheetController != null)
            BottomSheetDragHeader(
              controller: sheetController!,
              minChildSize: minChildSize,
              maxChildSize: maxChildSize,
              child: header,
            )
          else
            header,
          const Divider(height: 1, color: cardBorderColor),
          Expanded(child: body),
          ?footer,
        ],
      ),
    );
  }
}

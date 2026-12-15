import 'dart:async';

import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/components/navigation/navigation.dart';
import 'package:goodanime/components/settings/settings.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../api/ffi_core.dart';
import '../../services/app_settings_service.dart';
import '../../services/update_service.dart';
import '../../services/user_service.dart';
import '../../theme/theme.dart';
import '../../utils/app_navigation.dart';
import '../../utils/semver.dart';
import 'widgets/discover_layout_sheet.dart';
import 'widgets/notification_preferences_sheet.dart';
import 'widgets/settings_ui_widgets.dart';

const List<SettingsPickerOption> _activityMergeTimeOptions = [
  (value: '0', label: 'Never', subtitle: null),
  (value: '30', label: '30 minutes', subtitle: null),
  (value: '60', label: '1 hour', subtitle: null),
  (value: '120', label: '2 hours', subtitle: null),
  (value: '180', label: '3 hours', subtitle: null),
  (value: '360', label: '6 hours', subtitle: null),
  (value: '720', label: '12 hours', subtitle: null),
  (value: '1440', label: '1 day', subtitle: null),
  (value: '2880', label: '2 days', subtitle: null),
  (value: '4320', label: '3 days', subtitle: null),
  (value: '10080', label: '1 week', subtitle: null),
  (value: '20160', label: '2 weeks', subtitle: null),
  (value: 'always', label: 'Always', subtitle: null),
];

const List<SettingsPickerOption> _defaultLaunchTabOptions = [
  (value: 'resume', label: 'Resume Last', subtitle: null),
  (value: 'home', label: 'Home', subtitle: null),
  (value: 'anime', label: 'Anime List', subtitle: null),
  (value: 'manga', label: 'Manga List', subtitle: null),
  (value: 'search', label: 'Search', subtitle: null),
  (value: 'profile', label: 'Profile', subtitle: null),
];

const List<SettingsPickerOption> _timezoneOptions = [
  (
    value: 'device',
    label: 'Use Device Timezone',
    subtitle: 'Follow your system clock offset automatically',
  ),
  (
    value: '-12:00',
    label: 'UTC-12:00 (IDLW)',
    subtitle: 'Baker Island, Howland Island',
  ),
  (value: '-11:00', label: 'UTC-11:00 (SST)', subtitle: 'American Samoa, Niue'),
  (value: '-10:00', label: 'UTC-10:00 (HST)', subtitle: 'Hawaii, Honolulu'),
  (value: '-09:00', label: 'UTC-09:00 (AKST)', subtitle: 'Alaska, Anchorage'),
  (
    value: '-08:00',
    label: 'UTC-08:00 (PST)',
    subtitle: 'Pacific Time - Los Angeles, Vancouver',
  ),
  (
    value: '-07:00',
    label: 'UTC-07:00 (MST)',
    subtitle: 'Mountain Time - Denver, Phoenix',
  ),
  (
    value: '-06:00',
    label: 'UTC-06:00 (CST)',
    subtitle: 'Central Time - Chicago, Mexico City',
  ),
  (
    value: '-05:00',
    label: 'UTC-05:00 (EST)',
    subtitle: 'Eastern Time - New York, Toronto',
  ),
  (
    value: '-04:00',
    label: 'UTC-04:00 (AST)',
    subtitle: 'Atlantic Time - Halifax, Santiago',
  ),
  (
    value: '-03:30',
    label: 'UTC-03:30 (NST)',
    subtitle: "Newfoundland - St. John's",
  ),
  (
    value: '-03:00',
    label: 'UTC-03:00 (BRT/ART)',
    subtitle: 'Sao Paulo, Buenos Aires',
  ),
  (
    value: '-02:00',
    label: 'UTC-02:00 (GST)',
    subtitle: 'South Georgia, Fernando de Noronha',
  ),
  (value: '-01:00', label: 'UTC-01:00 (AZOT)', subtitle: 'Azores, Cape Verde'),
  (
    value: '+00:00',
    label: 'UTC+00:00 (UTC/GMT)',
    subtitle: 'London, Dublin, Lisbon',
  ),
  (
    value: '+01:00',
    label: 'UTC+01:00 (CET)',
    subtitle: 'Central European - Paris, Berlin, Madrid',
  ),
  (
    value: '+02:00',
    label: 'UTC+02:00 (EET)',
    subtitle: 'Eastern European - Athens, Cairo, Johannesburg',
  ),
  (
    value: '+03:00',
    label: 'UTC+03:00 (MSK/AST)',
    subtitle: 'Moscow, Istanbul, Riyadh',
  ),
  (
    value: '+03:30',
    label: 'UTC+03:30 (IRST)',
    subtitle: 'Iran Standard Time - Tehran',
  ),
  (
    value: '+04:00',
    label: 'UTC+04:00 (GST)',
    subtitle: 'Gulf Standard Time - Dubai, Baku',
  ),
  (
    value: '+04:30',
    label: 'UTC+04:30 (AFT)',
    subtitle: 'Afghanistan Time - Kabul',
  ),
  (
    value: '+05:00',
    label: 'UTC+05:00 (PKT)',
    subtitle: 'Pakistan Standard Time - Karachi, Tashkent',
  ),
  (
    value: '+05:30',
    label: 'UTC+05:30 (IST)',
    subtitle: 'India Standard Time - Mumbai, New Delhi',
  ),
  (
    value: '+05:45',
    label: 'UTC+05:45 (NPT)',
    subtitle: 'Nepal Time - Kathmandu',
  ),
  (
    value: '+06:00',
    label: 'UTC+06:00 (BST)',
    subtitle: 'Bangladesh Standard Time - Dhaka, Almaty',
  ),
  (
    value: '+06:30',
    label: 'UTC+06:30 (MMT)',
    subtitle: 'Myanmar Time - Yangon',
  ),
  (
    value: '+07:00',
    label: 'UTC+07:00 (ICT)',
    subtitle: 'Indochina Time - Bangkok, Jakarta, Hanoi',
  ),
  (
    value: '+08:00',
    label: 'UTC+08:00 (CST/SGT)',
    subtitle: 'Beijing, Singapore, Manila, Perth',
  ),
  (
    value: '+09:00',
    label: 'UTC+09:00 (JST/KST)',
    subtitle: 'Japan & Korea - Tokyo, Seoul',
  ),
  (
    value: '+09:30',
    label: 'UTC+09:30 (ACST)',
    subtitle: 'Australian Central - Adelaide, Darwin',
  ),
  (
    value: '+10:00',
    label: 'UTC+10:00 (AEST)',
    subtitle: 'Australian Eastern - Sydney, Melbourne',
  ),
  (
    value: '+11:00',
    label: 'UTC+11:00 (SBT)',
    subtitle: 'Solomon Islands, Noumea',
  ),
  (
    value: '+12:00',
    label: 'UTC+12:00 (NZST)',
    subtitle: 'New Zealand - Auckland, Fiji',
  ),
  (value: '+13:00', label: 'UTC+13:00 (TOT)', subtitle: 'Tonga, Samoa'),
  (
    value: '+14:00',
    label: 'UTC+14:00 (LINT)',
    subtitle: 'Line Islands - Kiritimati',
  ),
];

/// Full application settings page organized by Appearance, Behavior, Privacy, and System.
class SettingsPage extends StatefulWidget {
  /// Callback invoked after the user confirms sign out.
  final VoidCallback onSignOut;

  /// Creates the full settings page.
  const SettingsPage({super.key, required this.onSignOut});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final TitleLanguage _initialTitleLanguage;
  late final StaffNameLanguage _initialStaffNameLanguage;
  late final bool _initialDisplayAdultContent;
  late final bool _initialIncludeAdultContentInSearch;
  late final bool _initialDisplayAdultActivities;

  bool _didSignOut = false;
  String _currentVersion = '';

  String _displaySize = 'normal';
  String _timezone = 'device';
  String _activityMergeTime = '0';
  String _defaultLaunchTab = 'resume';
  DiscoverLayoutState _discoverLayout = DiscoverLayoutState.mostlyAnime();
  NotificationPreferencesState _notificationPreferences =
      NotificationPreferencesState.defaults();
  bool _restrictMessagesToFollowing = false;

  @override
  void initState() {
    super.initState();
    _initialTitleLanguage = AppSettingsService.titleLanguage.value;
    _initialStaffNameLanguage = AppSettingsService.staffNameLanguage.value;
    _initialDisplayAdultContent = AppSettingsService.displayAdultContent.value;
    _initialIncludeAdultContentInSearch =
        AppSettingsService.includeAdultContentInSearch.value;
    _initialDisplayAdultActivities =
        AppSettingsService.displayAdultActivities.value;
    unawaited(_loadCurrentVersion());
  }

  @override
  void dispose() {
    if (!_didSignOut) {
      final currentTitle = AppSettingsService.titleLanguage.value;
      final currentStaff = AppSettingsService.staffNameLanguage.value;
      final currentAdult = AppSettingsService.displayAdultContent.value;
      final currentAdultSearch =
          AppSettingsService.includeAdultContentInSearch.value;
      final currentAdultActivities =
          AppSettingsService.displayAdultActivities.value;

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

      if (changedTitle != null ||
          changedStaff != null ||
          changedAdult != null ||
          changedAdultSearch != null ||
          changedAdultActivities != null) {
        unawaited(
          _syncUserOptions(
            titleLanguage: changedTitle,
            staffNameLanguage: changedStaff,
            displayAdultContent: changedAdult,
            includeAdultContentInSearch: changedAdultSearch,
            displayAdultActivities: changedAdultActivities,
          ),
        );
      }
    }
    super.dispose();
  }

  static Future<void> _syncUserOptions({
    TitleLanguage? titleLanguage,
    StaffNameLanguage? staffNameLanguage,
    bool? displayAdultContent,
    bool? includeAdultContentInSearch,
    bool? displayAdultActivities,
  }) async {
    try {
      await UserService.updateUserOptions(
        titleLanguage: titleLanguage,
        staffNameLanguage: staffNameLanguage,
        displayAdultContent: displayAdultContent,
        includeAdultContentInSearch: includeAdultContentInSearch,
        displayAdultActivities: displayAdultActivities,
      );
    } on RateLimitException {
      AppNavigation.showRateLimitToast();
    } catch (_) {}
  }

  Future<void> _loadCurrentVersion() async {
    final version = await UpdateService.getCurrentVersion();
    if (!mounted || version.isEmpty) return;
    setState(() => _currentVersion = version);
  }

  String _labelForOption(List<SettingsPickerOption> options, String value) {
    for (final option in options) {
      if (option.value == value) return option.label;
    }
    return value;
  }

  Future<void> _pickTimezone() async {
    final selected = await SettingsOptionPickerSheet.show(
      context,
      title: 'Timezone',
      syncsWithAnilist: true,
      options: _timezoneOptions,
      selectedValue: _timezone,
    );
    if (!mounted || selected == null) return;
    setState(() => _timezone = selected);
  }

  Future<void> _pickActivityMergeTime() async {
    final selected = await SettingsOptionPickerSheet.show(
      context,
      title: 'Activity Merge Time',
      syncsWithAnilist: true,
      options: _activityMergeTimeOptions,
      selectedValue: _activityMergeTime,
    );
    if (!mounted || selected == null) return;
    setState(() => _activityMergeTime = selected);
  }

  Future<void> _pickDefaultLaunchTab() async {
    final selected = await SettingsOptionPickerSheet.show(
      context,
      title: 'Default Launch Tab',
      options: _defaultLaunchTabOptions,
      selectedValue: _defaultLaunchTab,
    );
    if (!mounted || selected == null) return;
    setState(() => _defaultLaunchTab = selected);
  }

  Future<void> _openDiscoverLayout() async {
    await DiscoverLayoutSheet.show(
      context,
      initialState: _discoverLayout,
      onChanged: (next) {
        if (!mounted) return;
        setState(() => _discoverLayout = next);
      },
    );
  }

  Future<void> _openNotificationPreferences() async {
    await NotificationPreferencesSheet.show(
      context,
      initialState: _notificationPreferences,
      onChanged: (next) {
        if (!mounted) return;
        setState(() => _notificationPreferences = next);
      },
    );
  }

  Future<void> _openAnilistAccountSettings() async {
    final uri = Uri.parse('https://anilist.co/settings/account');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _handleCheckForUpdates() {
    AppNavigation.showSnackBar('Check for updates will be wired next');
  }

  Future<void> _handleClearCacheTap() async {
    final confirmed = await showAppConfirmationDialog(
      context,
      title: 'Clear App Cache',
      message: 'Remove cached API responses and images from this device?',
      confirmLabel: 'Clear Cache',
      confirmColor: borderColor,
    );
    if (!confirmed || !mounted) return;
    AppNavigation.showSnackBar('Cache clearing will be wired next');
  }

  Future<void> _handleSignOutTap() async {
    final confirmed = await showAppConfirmationDialog(
      context,
      title: 'Sign Out',
      message: 'Are you sure you want to sign out?',
      confirmLabel: 'Sign Out',
    );
    if (!confirmed || !mounted) return;
    _didSignOut = true;
    Navigator.of(context).pop();
    widget.onSignOut();
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: const BoxDecoration(
        color: bgColor,
        border: Border(bottom: BorderSide(color: cardBorderColor)),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(LucideIcons.arrowLeft, color: textPrimary),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 8),
          Text(
            'Settings',
            style: TextStyle(
              color: textPrimary,
              fontSize: fontTitle(context),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVersionDetailRow(
    BuildContext context, {
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(color: textMuted, fontSize: fontSmall(context)),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style: TextStyle(
            color: textSecondary,
            fontSize: fontSmall(context),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
                    children: [
                      const SettingsSectionHeader(title: 'Appearance'),
                      SettingsCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SettingsTitleHeader(title: 'Display Size'),
                            const SizedBox(height: 10),
                            SettingsSegmentedControl<String>(
                              options: const [
                                (value: 'small', label: 'Small'),
                                (value: 'normal', label: 'Normal'),
                                (value: 'large', label: 'Large'),
                                (value: 'huge', label: 'Huge'),
                              ],
                              selectedValue: _displaySize,
                              onChanged: (selected) =>
                                  setState(() => _displaySize = selected),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      SettingsCard(
                        child: ValueListenableBuilder<HandednessMode>(
                          valueListenable: AppSettingsService.handedness,
                          builder: (context, handedness, _) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SettingsTitleHeader(
                                  title: 'Button position',
                                ),
                                const SizedBox(height: 10),
                                SettingsSegmentedControl<HandednessMode>(
                                  options: const [
                                    (value: HandednessMode.left, label: 'Left'),
                                    (
                                      value: HandednessMode.right,
                                      label: 'Right',
                                    ),
                                  ],
                                  selectedValue: handedness,
                                  onChanged: (selected) => unawaited(
                                    AppSettingsService.setHandedness(selected),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                      const SettingsSectionHeader(title: 'Behavior'),
                      SettingsCard(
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
                                    (
                                      value: TitleLanguage.native,
                                      label: 'Native',
                                    ),
                                    (
                                      value: TitleLanguage.romaji,
                                      label: 'Romaji',
                                    ),
                                    (
                                      value: TitleLanguage.english,
                                      label: 'English',
                                    ),
                                  ],
                                  selectedValue: titleLanguage,
                                  onChanged: (selected) => unawaited(
                                    AppSettingsService.setTitleLanguage(
                                      selected,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      SettingsCard(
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
                                    (
                                      value: StaffNameLanguage.native,
                                      label: 'Native',
                                    ),
                                    (
                                      value: StaffNameLanguage.romaji,
                                      label: 'Romaji',
                                    ),
                                    (
                                      value: StaffNameLanguage.romajiWestern,
                                      label: 'Western',
                                    ),
                                  ],
                                  selectedValue: staffNameLanguage,
                                  onChanged: (selected) => unawaited(
                                    AppSettingsService.setStaffNameLanguage(
                                      selected,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      const AdultContentSettingsCard(),
                      const SizedBox(height: 12),
                      SettingsActionCard(
                        title: 'Timezone',
                        syncsWithAnilist: true,
                        valueText: _labelForOption(_timezoneOptions, _timezone),
                        onTap: () => unawaited(_pickTimezone()),
                      ),
                      const SizedBox(height: 12),
                      SettingsActionCard(
                        title: 'Activity Merge Time',
                        syncsWithAnilist: true,
                        valueText: _labelForOption(
                          _activityMergeTimeOptions,
                          _activityMergeTime,
                        ),
                        onTap: () => unawaited(_pickActivityMergeTime()),
                      ),
                      const SizedBox(height: 12),
                      SettingsActionCard(
                        title: 'Default Launch Tab',
                        valueText: _labelForOption(
                          _defaultLaunchTabOptions,
                          _defaultLaunchTab,
                        ),
                        onTap: () => unawaited(_pickDefaultLaunchTab()),
                      ),
                      const SizedBox(height: 12),
                      SettingsActionCard(
                        title: 'Customize Discover Layout',
                        valueText: _discoverLayout.summaryLabel,
                        onTap: () => unawaited(_openDiscoverLayout()),
                      ),
                      const SizedBox(height: 12),
                      SettingsActionCard(
                        title: 'Notification Preferences',
                        syncsWithAnilist: true,
                        valueText:
                            '${_notificationPreferences.enabledCount} / ${_notificationPreferences.totalCount} enabled',
                        onTap: () => unawaited(_openNotificationPreferences()),
                      ),
                      const SizedBox(height: 24),
                      const SettingsSectionHeader(title: 'Privacy'),
                      SettingsCard(
                        child: Row(
                          children: [
                            const Expanded(
                              child: SettingsSwitchTextColumn(
                                title: 'Account Privacy',
                                subtitle: 'Public',
                                syncsWithAnilist: true,
                              ),
                            ),
                            const SizedBox(width: 12),
                            SettingsOutlineButton(
                              label: 'Manage on AniList',
                              icon: LucideIcons.externalLink,
                              onTap: () =>
                                  unawaited(_openAnilistAccountSettings()),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      SettingsSwitchCard(
                        title: 'Restrict Messages to Following',
                        subtitle:
                            'Only allow profile messages from users you follow',
                        syncsWithAnilist: true,
                        value: _restrictMessagesToFollowing,
                        onChanged: (value) => setState(
                          () => _restrictMessagesToFollowing = value,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const SettingsSectionHeader(
                        title: 'App Version & System',
                      ),
                      SettingsCard(
                        child: ValueListenableBuilder<ReleaseInfo?>(
                          valueListenable: UpdateService.availableUpdate,
                          builder: (context, release, _) {
                            final currentLabel = _currentVersion.isNotEmpty
                                ? 'v$_currentVersion'
                                : '-';
                            final latestLabel = release != null
                                ? 'v${SemVer.parse(release.tagName)}'
                                : 'Not checked';

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Expanded(
                                      child: SettingsTitleHeader(
                                        title: 'App version',
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    if (release != null)
                                      SettingsOutlineButton(
                                        label: 'Update now',
                                        accent: true,
                                        onTap: () => unawaited(
                                          UpdateDialog.show(context, release),
                                        ),
                                      )
                                    else
                                      SettingsOutlineButton(
                                        label: 'Check for updates',
                                        onTap: _handleCheckForUpdates,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                _buildVersionDetailRow(
                                  context,
                                  label: 'Current app version',
                                  value: currentLabel,
                                ),
                                const SizedBox(height: 6),
                                _buildVersionDetailRow(
                                  context,
                                  label: 'Latest app version',
                                  value: latestLabel,
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      SettingsActionCard(
                        title: 'Clear App Cache',
                        subtitle: 'Remove cached API responses and images',
                        onTap: () => unawaited(_handleClearCacheTap()),
                      ),
                      const SizedBox(height: 20),
                      SettingsSignOutButton(
                        onTap: () => unawaited(_handleSignOutTap()),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Positioned.fill(
              child: FloatingControlsDock(
                children: [
                  FloatingNav(
                    selectedIndex: -1,
                    onTap: (i) => AppNavigation.handleNavTap(context, i),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

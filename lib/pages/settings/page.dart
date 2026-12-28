import 'dart:async';

import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/components/navigation/navigation.dart';
import 'package:goodanime/components/settings/settings.dart';
import 'package:goodanime/models/discovery/discovery.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../services/app_settings_service.dart';
import '../../services/diagnostics/diagnostics.dart';
import '../../services/floating_notification_service.dart';
import '../../services/system_settings_platform.dart';
import '../../services/update_service.dart';
import '../../theme/theme.dart';
import '../../utils/app_navigation.dart';
import '../../utils/semver.dart';
import 'utils/settings_options.dart';
import 'widgets/discover_layout_sheet.dart';
import 'widgets/export_logs_sheet.dart';
import 'widgets/notification_preferences_sheet.dart';
import 'widgets/settings_ui_widgets.dart';

/// Full application settings page organized by Appearance, Behavior, Privacy, and System.
class SettingsPage extends StatefulWidget {
  /// Callback invoked after the user confirms sign out.
  final VoidCallback onSignOut;

  /// Creates the full settings page.
  const SettingsPage({super.key, required this.onSignOut});

  /// Creates the mutable state for [SettingsPage].
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage>
    with WidgetsBindingObserver {
  late AnilistSettingsSyncSnapshot _syncSnapshot;

  bool _didSignOut = false;
  bool _isRefreshingSettings = false;
  bool _isCheckingUpdates = false;
  bool _isClearingCache = false;
  bool? _anilistLinksEnabled;
  String _currentVersion = '';

  static final Listenable _updateListenable = Listenable.merge([
    UpdateService.availableUpdate,
    UpdateService.latestCheckedVersion,
  ]);

  /// Captures the initial AniList settings snapshot and loads app status details.
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _syncSnapshot = AnilistSettingsSyncSnapshot.capture();
    unawaited(_loadCurrentVersion());
    unawaited(_refreshAnilistLinksStatus());
  }

  /// Syncs any changed AniList settings when leaving the page.
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (!_didSignOut) {
      unawaited(_syncSnapshot.syncIfChanged());
    }
    super.dispose();
  }

  /// Refreshes AniList default link status when returning to the app.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_refreshAnilistLinksStatus());
    }
  }

  Future<void> _refreshAnilistLinksStatus() async {
    final enabled = await SystemSettingsPlatform.areAnilistLinksEnabled();
    if (!mounted) return;
    setState(() => _anilistLinksEnabled = enabled);
  }

  Future<void> _loadCurrentVersion() async {
    final version = await UpdateService.getCurrentVersion();
    if (!mounted || version.isEmpty) return;
    setState(() => _currentVersion = version);
  }

  Future<void> _pickTimezone() async {
    final selected = await SettingsOptionPickerSheet.show(
      context,
      title: 'Timezone',
      syncsWithAnilist: true,
      options: timezoneOptions,
      selectedValue: AppSettingsService.timezone.value,
    );
    if (!mounted || selected == null) return;
    await AppSettingsService.setTimezone(selected);
  }

  Future<void> _pickActivityMergeTime() async {
    final selected = await SettingsOptionPickerSheet.show(
      context,
      title: 'Activity Merge Time',
      syncsWithAnilist: true,
      options: activityMergeTimeOptions,
      selectedValue: AppSettingsService.activityMergeTime.value,
    );
    if (!mounted || selected == null) return;
    await AppSettingsService.setActivityMergeTime(selected);
  }

  Future<void> _pickDefaultLaunchTab() async {
    final selected = await SettingsOptionPickerSheet.show(
      context,
      title: 'Default Launch Tab',
      options: defaultLaunchTabOptions,
      selectedValue: AppSettingsService.defaultLaunchTab.value.storageValue,
    );
    if (!mounted || selected == null) return;
    await AppSettingsService.setDefaultLaunchTab(
      DefaultLaunchTab.fromStorageValue(selected),
    );
  }

  Future<void> _openDiscoverLayout() async {
    await DiscoverLayoutSheet.show(
      context,
      initialState: AppSettingsService.discoverLayout.value,
      onChanged: (next) =>
          unawaited(AppSettingsService.setDiscoverLayout(next)),
    );
  }

  Future<void> _openNotificationPreferences() async {
    await NotificationPreferencesSheet.show(
      context,
      initialState: AppSettingsService.notificationPreferences.value,
      onChanged: (next) =>
          unawaited(AppSettingsService.setNotificationPreferences(next)),
    );
  }

  Future<void> _openAnilistAccountSettings() async {
    final uri = Uri.parse('https://anilist.co/settings/account');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _handleRefreshSettings() async {
    if (_isRefreshingSettings) return;
    DiagnosticsContext.recordAction('refresh_settings');
    setState(() => _isRefreshingSettings = true);
    if (_syncSnapshot.hasChanges) {
      final synced = await _syncSnapshot.syncIfChanged();
      if (!mounted) return;
      if (!synced) {
        setState(() => _isRefreshingSettings = false);
        return;
      }
      _syncSnapshot = AnilistSettingsSyncSnapshot.capture();
    }
    final refreshed = await refreshAnilistSettingsWithFeedback(
      shouldApply: () => mounted,
    );
    if (!mounted) return;
    if (refreshed) {
      _syncSnapshot = AnilistSettingsSyncSnapshot.capture();
    }
    setState(() => _isRefreshingSettings = false);
  }

  Future<void> _handleCheckForUpdates() async {
    if (_isCheckingUpdates) return;
    DiagnosticsContext.recordAction('check_updates');
    setState(() => _isCheckingUpdates = true);
    final result = await UpdateService.checkForUpdateManually();
    if (!mounted) return;
    setState(() => _isCheckingUpdates = false);
    switch (result.status) {
      case UpdateCheckStatus.updateAvailable:
        if (result.release != null) {
          unawaited(UpdateDialog.show(context, result.release!));
        }
      case UpdateCheckStatus.upToDate:
        AppNavigation.showToast('You are on the latest version');
      case UpdateCheckStatus.failed:
        AppNavigation.showToast(
          'Could not check for updates. Please try again.',
          tone: FloatingToastTone.error,
        );
    }
  }

  Future<void> _handleClearCacheTap() async {
    if (_isClearingCache) return;
    final confirmed = await showAppConfirmationDialog(
      context,
      title: 'Clear App Cache',
      message:
          'Remove cached API responses and images from this device? You will stay signed in.',
      confirmLabel: 'Clear Cache',
      confirmColor: borderColor,
    );
    if (!confirmed || !mounted) return;
    DiagnosticsContext.recordAction('clear_cache');
    setState(() => _isClearingCache = true);
    await AppSettingsService.clearAppCache();
    if (!mounted) return;
    setState(() => _isClearingCache = false);
    AppNavigation.showToast(
      'App cache cleared',
      tone: FloatingToastTone.success,
    );
  }

  Future<void> _handleSignOutTap() async {
    final confirmed = await showAppConfirmationDialog(
      context,
      title: 'Sign Out',
      message: 'Are you sure you want to sign out?',
      confirmLabel: 'Sign Out',
    );
    if (!confirmed || !mounted) return;
    DiagnosticsContext.recordAction('sign_out');
    _didSignOut = true;
    Navigator.of(context).pop();
    widget.onSignOut();
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: kTopBarMinHeight),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      decoration: const BoxDecoration(
        color: bgColor,
        border: Border(bottom: BorderSide(color: cardBorderColor)),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            icon: Icon(
              LucideIcons.arrowLeft,
              color: textPrimary,
              size: scaledIconSize(context, 24),
            ),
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

  /// Builds the settings page.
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
                  child: RefreshIndicator(
                    color: borderColor,
                    backgroundColor: hoverBgColor,
                    onRefresh: _handleRefreshSettings,
                    child: AbsorbPointer(
                      absorbing: _isRefreshingSettings,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(
                          kPageHorizontalPadding,
                          16,
                          kPageHorizontalPadding,
                          120,
                        ),
                        children: [
                          const SettingsSectionHeader(title: 'Appearance'),
                          SettingsCard(
                            child: ValueListenableBuilder<DisplaySize>(
                              valueListenable: AppSettingsService.displaySize,
                              builder: (context, displaySize, _) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SettingsTitleHeader(
                                      title: 'Display Size',
                                    ),
                                    const SizedBox(height: 10),
                                    SettingsSegmentedControl<DisplaySize>(
                                      options: const [
                                        (
                                          value: DisplaySize.small,
                                          label: 'Small',
                                        ),
                                        (
                                          value: DisplaySize.normal,
                                          label: 'Normal',
                                        ),
                                        (
                                          value: DisplaySize.large,
                                          label: 'Large',
                                        ),
                                        (
                                          value: DisplaySize.huge,
                                          label: 'Huge',
                                        ),
                                      ],
                                      selectedValue: displaySize,
                                      onChanged: (selected) => unawaited(
                                        AppSettingsService.setDisplaySize(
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
                          const ButtonPositionSettingsCard(),
                          const SizedBox(height: 24),
                          const SettingsSectionHeader(title: 'Behavior'),
                          const TitleLanguageSettingsCard(),
                          const SizedBox(height: 12),
                          const StaffNameLanguageSettingsCard(),
                          const SizedBox(height: 12),
                          const AdultContentSettingsCard(),
                          const SizedBox(height: 12),
                          ValueListenableBuilder<String>(
                            valueListenable: AppSettingsService.timezone,
                            builder: (context, timezone, _) {
                              return SettingsActionCard(
                                title: 'Timezone',
                                syncsWithAnilist: true,
                                valueText: formatTimezoneLabel(timezone),
                                onTap: () => unawaited(_pickTimezone()),
                              );
                            },
                          ),
                          const SizedBox(height: 12),
                          ValueListenableBuilder<String>(
                            valueListenable:
                                AppSettingsService.activityMergeTime,
                            builder: (context, mergeTime, _) {
                              return SettingsActionCard(
                                title: 'Activity Merge Time',
                                syncsWithAnilist: true,
                                valueText: formatActivityMergeTimeLabel(
                                  mergeTime,
                                ),
                                onTap: () =>
                                    unawaited(_pickActivityMergeTime()),
                              );
                            },
                          ),
                          const SizedBox(height: 12),
                          ValueListenableBuilder<DefaultLaunchTab>(
                            valueListenable:
                                AppSettingsService.defaultLaunchTab,
                            builder: (context, launchTab, _) {
                              return SettingsActionCard(
                                title: 'Default Launch Tab',
                                valueText: launchTab.label,
                                onTap: () => unawaited(_pickDefaultLaunchTab()),
                              );
                            },
                          ),
                          const SizedBox(height: 12),
                          ValueListenableBuilder<DiscoverLayoutState>(
                            valueListenable: AppSettingsService.discoverLayout,
                            builder: (context, discoverLayout, _) {
                              return SettingsActionCard(
                                title: 'Customize Discover Layout',
                                valueText: discoverLayout.summaryLabel,
                                onTap: () => unawaited(_openDiscoverLayout()),
                              );
                            },
                          ),
                          const SizedBox(height: 12),
                          ValueListenableBuilder<NotificationPreferencesState>(
                            valueListenable:
                                AppSettingsService.notificationPreferences,
                            builder: (context, notificationPreferences, _) {
                              return SettingsActionCard(
                                title: 'Notification Preferences',
                                syncsWithAnilist: true,
                                valueText:
                                    '${notificationPreferences.enabledCount} / ${notificationPreferences.totalCount} enabled',
                                onTap: () =>
                                    unawaited(_openNotificationPreferences()),
                              );
                            },
                          ),
                          const SizedBox(height: 24),
                          const SettingsSectionHeader(title: 'Privacy'),
                          SettingsCard(
                            child: SizedBox(
                              width: double.infinity,
                              child: Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 12,
                                runSpacing: 10,
                                children: [
                                  ValueListenableBuilder<AccountPrivacy>(
                                    valueListenable:
                                        AppSettingsService.accountPrivacy,
                                    builder: (context, privacy, _) {
                                      return SettingsSwitchTextColumn(
                                        title: 'Account Privacy',
                                        subtitle: privacy.label,
                                        syncsWithAnilist: true,
                                      );
                                    },
                                  ),
                                  SettingsOutlineButton(
                                    label: 'Manage on AniList',
                                    icon: LucideIcons.externalLink,
                                    onTap: () => unawaited(
                                      _openAnilistAccountSettings(),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          ValueListenableBuilder<bool>(
                            valueListenable:
                                AppSettingsService.restrictMessagesToFollowing,
                            builder: (context, restrictMessages, _) {
                              return SettingsSwitchCard(
                                title: 'Restrict Messages to Following',
                                subtitle:
                                    'Only allow profile messages from users you follow',
                                syncsWithAnilist: true,
                                value: restrictMessages,
                                onChanged: (value) => unawaited(
                                  AppSettingsService.setRestrictMessagesToFollowing(
                                    value,
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 24),
                          const SettingsSectionHeader(title: 'System'),
                          SettingsCard(
                            child: AnimatedBuilder(
                              animation: _updateListenable,
                              builder: (context, _) {
                                final release =
                                    UpdateService.availableUpdate.value;
                                final latestChecked =
                                    UpdateService.latestCheckedVersion.value;
                                final currentLabel = _currentVersion.isNotEmpty
                                    ? 'v$_currentVersion'
                                    : '-';
                                final latestLabel = release != null
                                    ? 'v${SemVer.parse(release.tagName)}'
                                    : (latestChecked != null &&
                                          latestChecked.isNotEmpty)
                                    ? 'v$latestChecked'
                                    : currentLabel;

                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      width: double.infinity,
                                      child: Wrap(
                                        alignment: WrapAlignment.spaceBetween,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        spacing: 12,
                                        runSpacing: 8,
                                        children: [
                                          const SettingsTitleHeader(
                                            title: 'App version',
                                          ),
                                          if (release != null)
                                            SettingsOutlineButton(
                                              label: 'Update now',
                                              accent: true,
                                              onTap: () => unawaited(
                                                UpdateDialog.show(
                                                  context,
                                                  release,
                                                ),
                                              ),
                                            )
                                          else if (_isCheckingUpdates)
                                            const SettingsOutlineButton(
                                              label: 'Checking...',
                                              onTap: null,
                                            )
                                          else
                                            SettingsOutlineButton(
                                              label: 'Check for updates',
                                              onTap: () => unawaited(
                                                _handleCheckForUpdates(),
                                              ),
                                            ),
                                        ],
                                      ),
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
                            title: 'Open AniList Links',
                            subtitle: switch (_anilistLinksEnabled) {
                              true => 'Enabled for anilist.co links',
                              false =>
                                'Not enabled - tap to allow anilist.co links',
                              null => 'Open anilist.co links in GoodAnime',
                            },
                            onTap: () => unawaited(
                              SystemSettingsPlatform.openDefaultLinksSettings(),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SettingsActionCard(
                            title: 'Export Logs',
                            subtitle: 'Save recent diagnostics to Downloads',
                            onTap: () =>
                                unawaited(ExportLogsSheet.show(context)),
                          ),
                          const SizedBox(height: 12),
                          SettingsActionCard(
                            title: 'Clear App Cache',
                            subtitle: _isClearingCache
                                ? 'Clearing cache...'
                                : 'Remove cached API responses and images',
                            onTap: _isClearingCache
                                ? null
                                : () => unawaited(_handleClearCacheTap()),
                          ),
                          const SizedBox(height: 20),
                          SettingsSignOutButton(
                            onTap: () => unawaited(_handleSignOutTap()),
                          ),
                        ],
                      ),
                    ),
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

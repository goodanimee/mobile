import 'dart:async';

import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../api/ffi_core.dart';
import '../../services/app_settings_service.dart';
import '../../services/update_service.dart';
import '../../services/user_service.dart';
import '../../theme/theme.dart';
import '../../utils/app_navigation.dart';
import 'adult_content_settings_card.dart';
import 'anilist_sync_icon.dart';
import 'settings_card.dart';
import 'settings_segmented_control.dart';

/// Modal bottom sheet displaying quick application settings and sign-out action.
class SettingsBottomSheet extends StatefulWidget {
  /// Callback invoked after the user confirms sign out.
  final VoidCallback onSignOut;

  /// Callback invoked when the user opens the full settings page.
  final VoidCallback? onOpenAllSettings;

  /// Optional scroll controller provided by the parent scrollable sheet.
  final ScrollController? scrollController;

  /// Optional sheet controller enabling drag-handle resizing.
  final DraggableScrollableController? sheetController;

  /// Creates a quick settings bottom sheet.
  const SettingsBottomSheet({
    super.key,
    required this.onSignOut,
    this.onOpenAllSettings,
    this.scrollController,
    this.sheetController,
  });

  /// Displays the quick settings modal bottom sheet.
  static Future<void> show(
    BuildContext context, {
    required VoidCallback onSignOut,
    VoidCallback? onOpenAllSettings,
  }) async {
    final initialTitleLanguage = AppSettingsService.titleLanguage.value;
    final initialStaffNameLanguage = AppSettingsService.staffNameLanguage.value;
    final initialDisplayAdultContent =
        AppSettingsService.displayAdultContent.value;
    var didSignOut = false;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _SettingsSheetModal(
        onSignOut: () {
          didSignOut = true;
          onSignOut();
        },
        onOpenAllSettings: onOpenAllSettings,
      ),
    );
    if (didSignOut) return;
    final currentTitleLanguage = AppSettingsService.titleLanguage.value;
    final currentStaffNameLanguage = AppSettingsService.staffNameLanguage.value;
    final currentDisplayAdultContent =
        AppSettingsService.displayAdultContent.value;
    final changedTitle = currentTitleLanguage != initialTitleLanguage
        ? currentTitleLanguage
        : null;
    final changedStaff = currentStaffNameLanguage != initialStaffNameLanguage
        ? currentStaffNameLanguage
        : null;
    final changedAdult =
        currentDisplayAdultContent != initialDisplayAdultContent
        ? currentDisplayAdultContent
        : null;
    if (changedTitle != null || changedStaff != null || changedAdult != null) {
      unawaited(
        _syncUserOptions(
          titleLanguage: changedTitle,
          staffNameLanguage: changedStaff,
          displayAdultContent: changedAdult,
        ),
      );
    }
  }

  static Future<void> _syncUserOptions({
    TitleLanguage? titleLanguage,
    StaffNameLanguage? staffNameLanguage,
    bool? displayAdultContent,
  }) async {
    try {
      await UserService.updateUserOptions(
        titleLanguage: titleLanguage,
        staffNameLanguage: staffNameLanguage,
        displayAdultContent: displayAdultContent,
      );
    } on RateLimitException {
      AppNavigation.showRateLimitToast();
    } catch (_) {}
  }

  @override
  State<SettingsBottomSheet> createState() => _SettingsBottomSheetState();
}

class _SettingsBottomSheetState extends State<SettingsBottomSheet> {
  String _currentVersion = '';

  @override
  void initState() {
    super.initState();
    unawaited(_loadCurrentVersion());
  }

  Future<void> _loadCurrentVersion() async {
    final version = await UpdateService.getCurrentVersion();
    if (!mounted || version.isEmpty) return;
    setState(() => _currentVersion = version);
  }

  Future<void> _handleSignOutTap(BuildContext context) async {
    final confirmed = await showAppConfirmationDialog(
      context,
      title: 'Sign Out',
      message: 'Are you sure you want to sign out?',
      confirmLabel: 'Sign Out',
    );
    if (!confirmed || !context.mounted) return;

    Navigator.of(context).pop();
    widget.onSignOut();
  }

  void _handleOpenAllSettings(BuildContext context) {
    Navigator.of(context).pop();
    widget.onOpenAllSettings?.call();
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom + 20;
    final header = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 4),
          child: Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 12, 16),
          child: Row(
            children: [
              Expanded(
                child: ValueListenableBuilder<ReleaseInfo?>(
                  valueListenable: UpdateService.availableUpdate,
                  builder: (context, release, _) {
                    const headerTextHeightBehavior = TextHeightBehavior(
                      applyHeightToFirstAscent: false,
                      applyHeightToLastDescent: false,
                    );
                    return Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        Text(
                          'Quick Settings',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textHeightBehavior: headerTextHeightBehavior,
                          style: TextStyle(
                            color: textPrimary,
                            fontSize: fontLarge(context),
                            fontWeight: FontWeight.bold,
                            height: 1.0,
                            leadingDistribution: TextLeadingDistribution.even,
                          ),
                        ),
                        if (_currentVersion.isNotEmpty)
                          Text(
                            '(v$_currentVersion)',
                            textHeightBehavior: headerTextHeightBehavior,
                            style: TextStyle(
                              color: textMuted,
                              fontSize: fontSmall(context),
                              fontWeight: FontWeight.w500,
                              height: 1.0,
                              leadingDistribution: TextLeadingDistribution.even,
                            ),
                          ),
                        if (release != null)
                          Material(
                            color: borderColor.withValues(alpha: 0.18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                              side: const BorderSide(color: borderColor),
                            ),
                            child: InkWell(
                              onTap: () => unawaited(
                                UpdateDialog.show(context, release),
                              ),
                              borderRadius: BorderRadius.circular(999),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 4,
                                ),
                                child: Text(
                                  'UPDATE',
                                  textHeightBehavior: headerTextHeightBehavior,
                                  style: TextStyle(
                                    color: textPrimary,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    height: 1.0,
                                    leadingDistribution:
                                        TextLeadingDistribution.even,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: const BorderSide(color: cardBorderColor),
                ),
                child: InkWell(
                  onTap: () => _handleOpenAllSettings(context),
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'All Settings',
                          textHeightBehavior: const TextHeightBehavior(
                            applyHeightToFirstAscent: false,
                            applyHeightToLastDescent: false,
                          ),
                          style: TextStyle(
                            color: textPrimary,
                            fontSize: fontMedium(context),
                            fontWeight: FontWeight.w600,
                            height: 1.0,
                            leadingDistribution: TextLeadingDistribution.even,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          LucideIcons.chevronRight,
                          size: 16,
                          color: textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: surfaceElevated,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24.0)),
        border: Border.all(color: cardBorderColor),
      ),
      child: Column(
        children: [
          if (widget.sheetController != null)
            BottomSheetDragHeader(
              controller: widget.sheetController!,
              minChildSize: 0.4,
              maxChildSize: 0.92,
              child: header,
            )
          else
            header,
          const Divider(height: 1, color: cardBorderColor),
          Expanded(
            child: ListView(
              controller: widget.scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                SettingsCard(
                  child: ValueListenableBuilder<HandednessMode>(
                    valueListenable: AppSettingsService.handedness,
                    builder: (context, handedness, _) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSettingHeader(
                            context,
                            title: 'Button position',
                          ),
                          const SizedBox(height: 10),
                          SettingsSegmentedControl<HandednessMode>(
                            options: const [
                              (value: HandednessMode.left, label: 'Left'),
                              (value: HandednessMode.right, label: 'Right'),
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
                const SizedBox(height: 12),
                SettingsCard(
                  child: ValueListenableBuilder<TitleLanguage>(
                    valueListenable: AppSettingsService.titleLanguage,
                    builder: (context, titleLanguage, _) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSettingHeader(
                            context,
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
                            onChanged: (selected) => unawaited(
                              AppSettingsService.setTitleLanguage(selected),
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
                          _buildSettingHeader(
                            context,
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
                              AppSettingsService.setStaffNameLanguage(selected),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                const AdultContentSettingsCard(showSubOptions: false),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, 12, 20, bottomPadding),
            child: Material(
              color: Colors.redAccent.withValues(alpha: 0.14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: Colors.redAccent.withValues(alpha: 0.35),
                ),
              ),
              child: InkWell(
                onTap: () => _handleSignOutTap(context),
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        LucideIcons.logOut,
                        color: Colors.redAccent,
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Sign Out',
                        style: TextStyle(
                          color: Colors.redAccent,
                          fontSize: fontMedium(context),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingHeader(
    BuildContext context, {
    required String title,
    bool syncsWithAnilist = false,
  }) {
    final titleWidget = Text(
      title,
      style: TextStyle(
        color: textPrimary,
        fontSize: fontMedium(context),
        fontWeight: FontWeight.w600,
      ),
    );
    if (!syncsWithAnilist) {
      return titleWidget;
    }
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      runSpacing: 4,
      children: [titleWidget, const AnilistSyncIcon()],
    );
  }
}

class _SettingsSheetModal extends StatefulWidget {
  final VoidCallback onSignOut;
  final VoidCallback? onOpenAllSettings;

  const _SettingsSheetModal({required this.onSignOut, this.onOpenAllSettings});

  @override
  State<_SettingsSheetModal> createState() => _SettingsSheetModalState();
}

class _SettingsSheetModalState extends State<_SettingsSheetModal> {
  late final DraggableScrollableController _sheetController;

  @override
  void initState() {
    super.initState();
    _sheetController = DraggableScrollableController();
  }

  @override
  void dispose() {
    _sheetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      controller: _sheetController,
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollController) => SettingsBottomSheet(
        onSignOut: widget.onSignOut,
        onOpenAllSettings: widget.onOpenAllSettings,
        scrollController: scrollController,
        sheetController: _sheetController,
      ),
    );
  }
}

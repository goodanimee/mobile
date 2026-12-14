import 'dart:async';

import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../api/ffi_core.dart';
import '../../services/app_settings_service.dart';
import '../../services/user_service.dart';
import '../../theme/theme.dart';
import '../../utils/app_navigation.dart';
import 'settings_segmented_control.dart';

/// Modal bottom sheet displaying application settings and sign-out action.
class SettingsBottomSheet extends StatelessWidget {
  /// Callback invoked after the user confirms sign out.
  final VoidCallback onSignOut;

  /// Optional scroll controller provided by the parent scrollable sheet.
  final ScrollController? scrollController;

  /// Optional sheet controller enabling drag-handle resizing.
  final DraggableScrollableController? sheetController;

  /// Creates a settings bottom sheet.
  const SettingsBottomSheet({
    super.key,
    required this.onSignOut,
    this.scrollController,
    this.sheetController,
  });

  /// Displays the settings modal bottom sheet.
  static Future<void> show(
    BuildContext context, {
    required VoidCallback onSignOut,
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

  Future<void> _handleSignOutTap(BuildContext context) async {
    final confirmed = await showAppConfirmationDialog(
      context,
      title: 'Sign Out',
      message: 'Are you sure you want to sign out?',
      confirmLabel: 'Sign Out',
    );
    if (!confirmed || !context.mounted) return;

    Navigator.of(context).pop();
    onSignOut();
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
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Row(
            children: [
              Text(
                'App Settings',
                style: TextStyle(
                  color: textPrimary,
                  fontSize: fontLarge(context),
                  fontWeight: FontWeight.bold,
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
          if (sheetController != null)
            BottomSheetDragHeader(
              controller: sheetController!,
              minChildSize: 0.4,
              maxChildSize: 0.92,
              child: header,
            )
          else
            header,
          const Divider(height: 1, color: cardBorderColor),
          Expanded(
            child: ListView(
              controller: scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                ValueListenableBuilder<HandednessMode>(
                  valueListenable: AppSettingsService.handedness,
                  builder: (context, handedness, _) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Button position',
                          style: TextStyle(
                            color: textPrimary,
                            fontSize: fontMedium(context),
                            fontWeight: FontWeight.w600,
                          ),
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
                const SizedBox(height: 20),
                ValueListenableBuilder<TitleLanguage>(
                  valueListenable: AppSettingsService.titleLanguage,
                  builder: (context, titleLanguage, _) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Media Title Language',
                          style: TextStyle(
                            color: textPrimary,
                            fontSize: fontMedium(context),
                            fontWeight: FontWeight.w600,
                          ),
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
                const SizedBox(height: 20),
                ValueListenableBuilder<StaffNameLanguage>(
                  valueListenable: AppSettingsService.staffNameLanguage,
                  builder: (context, staffNameLanguage, _) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Staff & Character Names',
                          style: TextStyle(
                            color: textPrimary,
                            fontSize: fontMedium(context),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SettingsSegmentedControl<StaffNameLanguage>(
                          options: const [
                            (value: StaffNameLanguage.native, label: 'Native'),
                            (value: StaffNameLanguage.romaji, label: 'Romaji'),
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
                const SizedBox(height: 20),
                ValueListenableBuilder<bool>(
                  valueListenable: AppSettingsService.displayAdultContent,
                  builder: (context, displayAdult, _) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: cardBorderColor),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Show 18+ Content',
                                  style: TextStyle(
                                    color: textPrimary,
                                    fontSize: fontMedium(context),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Include adult anime and manga across discovery and search',
                                  style: TextStyle(
                                    color: textMuted,
                                    fontSize: fontSmall(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Switch(
                            value: displayAdult,
                            onChanged: (value) => unawaited(
                              AppSettingsService.setDisplayAdultContent(value),
                            ),
                            activeThumbColor: textPrimary,
                            activeTrackColor: borderColor,
                            inactiveThumbColor: textMuted,
                            inactiveTrackColor: bgColor,
                            trackOutlineColor:
                                WidgetStateProperty.resolveWith<Color?>((
                                  states,
                                ) {
                                  if (states.contains(WidgetState.selected)) {
                                    return borderColor;
                                  }
                                  return cardBorderColor;
                                }),
                          ),
                        ],
                      ),
                    );
                  },
                ),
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
}

class _SettingsSheetModal extends StatefulWidget {
  final VoidCallback onSignOut;

  const _SettingsSheetModal({required this.onSignOut});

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
        scrollController: scrollController,
        sheetController: _sheetController,
      ),
    );
  }
}

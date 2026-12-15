import 'dart:async';

import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../services/update_service.dart';
import '../../theme/theme.dart';
import 'adult_content_settings_card.dart';
import 'settings_controls.dart';
import 'settings_preference_cards.dart';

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
    final syncSnapshot = AnilistSettingsSyncSnapshot.capture();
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
    unawaited(syncSnapshot.syncIfChanged());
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
        const SettingsDragHandlePill(),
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
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 4,
                                ),
                                child: Text(
                                  'UPDATE',
                                  textHeightBehavior: headerTextHeightBehavior,
                                  style: TextStyle(
                                    color: textPrimary,
                                    fontSize: fontMini(context),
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

    return SettingsSheetFrame(
      header: header,
      sheetController: widget.sheetController,
      body: ListView(
        controller: widget.scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: const [
          ButtonPositionSettingsCard(),
          SizedBox(height: 12),
          TitleLanguageSettingsCard(),
          SizedBox(height: 12),
          StaffNameLanguageSettingsCard(),
          SizedBox(height: 12),
          AdultContentSettingsCard(showSubOptions: false),
        ],
      ),
      footer: Padding(
        padding: EdgeInsets.fromLTRB(20, 12, 20, bottomPadding),
        child: SettingsSignOutButton(onTap: () => _handleSignOutTap(context)),
      ),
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

import 'dart:async';

import 'package:goodanime/components/feedback/feedback.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../services/app_settings_service.dart';
import '../../theme/theme.dart';
import 'settings_segmented_control.dart';

/// Modal bottom sheet displaying application settings and sign-out action.
class SettingsBottomSheet extends StatelessWidget {
  /// Callback invoked after the user confirms sign out.
  final VoidCallback onSignOut;

  /// Optional scroll controller provided by the parent scrollable sheet.
  final ScrollController? scrollController;

  /// Creates a settings bottom sheet.
  const SettingsBottomSheet({
    super.key,
    required this.onSignOut,
    this.scrollController,
  });

  /// Displays the settings modal bottom sheet.
  static Future<void> show(
    BuildContext context, {
    required VoidCallback onSignOut,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.4,
        maxChildSize: 0.92,
        expand: false,
        builder: (context, scrollController) => SettingsBottomSheet(
          onSignOut: onSignOut,
          scrollController: scrollController,
        ),
      ),
    );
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

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: surfaceElevated,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24.0)),
        border: Border.all(color: cardBorderColor),
      ),
      child: Column(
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
                  'Settings',
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: fontLarge(context),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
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
                          'Handedness',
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

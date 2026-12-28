import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';
import 'option_section_card.dart';

/// Card containing visibility and privacy toggles for a media list entry
class EntryToggles extends StatelessWidget {
  /// Whether the entry is marked as private
  final bool isPrivate;

  /// Whether the entry is hidden from status lists
  final bool isHiddenFromStatusLists;

  /// Callback when private toggle changes
  final ValueChanged<bool> onPrivateChanged;

  /// Callback when hiddenFromStatusLists toggle changes
  final ValueChanged<bool> onHiddenFromStatusListsChanged;

  /// Creates an entry toggles widget
  const EntryToggles({
    super.key,
    required this.isPrivate,
    required this.isHiddenFromStatusLists,
    required this.onPrivateChanged,
    required this.onHiddenFromStatusListsChanged,
  });

  Widget _buildToggleRow({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Row(
          children: [
            Icon(icon, size: 20, color: value ? borderColor : textMuted),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: fontParagraph(context),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: textMuted,
                      fontSize: fontSmall(context),
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeTrackColor: borderColor,
              activeThumbColor: textPrimary,
              inactiveTrackColor: textPrimary.withValues(alpha: 0.08),
              inactiveThumbColor: textMuted,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return OptionSectionCard(
      title: 'VISIBILITY',
      titleSpacing: 8,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildToggleRow(
            context: context,
            icon: LucideIcons.lock,
            title: 'Private',
            subtitle: 'Hide entry from your public profile',
            value: isPrivate,
            onChanged: onPrivateChanged,
          ),
          const Divider(color: cardBorderColor, height: 16),
          _buildToggleRow(
            context: context,
            icon: LucideIcons.eyeOff,
            title: 'Hide from Status Lists',
            subtitle: 'Exclude entry from standard status lists',
            value: isHiddenFromStatusLists,
            onChanged: onHiddenFromStatusListsChanged,
          ),
        ],
      ),
    );
  }
}

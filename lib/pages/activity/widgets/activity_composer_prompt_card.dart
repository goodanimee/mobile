import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/theme.dart';

/// Compact top-of-feed prompt card opening the activity composer on tap.
class ActivityComposerPromptCard extends StatelessWidget {
  /// Placeholder prompt text shown inside the card.
  final String promptText;

  /// Leading icon displayed beside [promptText].
  final IconData icon;

  /// Callback invoked when the card is tapped.
  final VoidCallback onTap;

  /// Creates an activity composer prompt card.
  const ActivityComposerPromptCard({
    super.key,
    required this.promptText,
    required this.onTap,
    this.icon = LucideIcons.squarePen,
  });

  /// Builds the tappable activity composer prompt card.
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Color.alphaBlend(surfaceBackground, hoverBgColor),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        splashColor: pressBgColor,
        highlightColor: pressBgColor,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: cardBorderColor),
          ),
          child: Row(
            children: [
              Icon(icon, size: 17, color: textMuted),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  promptText,
                  style: TextStyle(
                    color: textMuted,
                    fontSize: fontBody(context),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

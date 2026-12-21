import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';

/// Rounded card container for individual setting groups.
class SettingsCard extends StatelessWidget {
  /// Content displayed inside the card.
  final Widget child;

  /// Creates a settings card.
  const SettingsCard({super.key, required this.child});

  /// Builds the settings card container.
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cardBorderColor),
      ),
      child: child,
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';

/// A standardized statistic item for displaying metadata
class StatItem extends StatelessWidget {
  /// The label for the statistic
  final String label;

  /// The value of the statistic
  final String value;

  /// Creates a statistic item
  const StatItem({super.key, required this.label, required this.value});

  @override
  /// Builds the statistic item widget
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: fontLarge(context),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(color: textMuted, fontSize: fontSmall(context)),
        ),
      ],
    );
  }
}

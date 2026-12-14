import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';

/// Interactive filter pill or toggle chip.
class AppFilterChip extends StatelessWidget {
  /// Text label displayed inside the chip.
  final String label;

  /// Whether the chip is currently active.
  final bool selected;

  /// Callback invoked when the chip is tapped.
  final VoidCallback? onTap;

  /// Optional leading icon.
  final IconData? icon;

  /// Size of [icon] when provided.
  final double iconSize;

  /// Optional override color for [icon].
  final Color? iconColor;

  /// Background color when [selected] is true.
  final Color? selectedBackgroundColor;

  /// Background color when [selected] is false.
  final Color unselectedBackgroundColor;

  /// Border color when [selected] is true.
  final Color selectedBorderColor;

  /// Border color when [selected] is false.
  final Color unselectedBorderColor;

  /// Corner radius for the chip outline.
  final double borderRadius;

  /// Inner padding around the label and icon.
  final EdgeInsetsGeometry padding;

  /// Font size of [label].
  final double fontSize;

  /// Optional override font weight of [label].
  final FontWeight? fontWeight;

  /// Splash and highlight color on press.
  final Color splashColor;

  /// Creates an interactive filter chip.
  const AppFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.iconSize = 14,
    this.iconColor,
    this.selectedBackgroundColor,
    this.unselectedBackgroundColor = hoverBgColor,
    this.selectedBorderColor = borderColor,
    this.unselectedBorderColor = cardBorderColor,
    this.borderRadius = 20,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
    this.fontSize = 12.5,
    this.fontWeight,
    this.splashColor = pressBgColor,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = selected
        ? (selectedBackgroundColor ?? paletteBlue.withValues(alpha: 0.2))
        : unselectedBackgroundColor;
    final fgColor = selected ? textPrimary : textSecondary;

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(borderRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        splashColor: splashColor,
        highlightColor: splashColor,
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: selected ? selectedBorderColor : unselectedBorderColor,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: iconSize, color: iconColor ?? fgColor),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  color: fgColor,
                  fontSize: fontSize,
                  fontWeight:
                      fontWeight ??
                      (selected ? FontWeight.w600 : FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

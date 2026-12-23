import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';
import '../../utils/utils.dart';
import 'lucide_icons_helper.dart';

/// A badge indicating adult/18+ content with glassmorphism effect
class AdultBadge extends StatelessWidget {
  /// Creates an adult badge
  const AdultBadge({super.key});

  @override
  /// Builds the adult badge widget
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6.0, sigmaY: 6.0),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          decoration: BoxDecoration(
            color: adultBadge.withValues(alpha: 0.2),
            border: Border.all(color: adultBadge.withValues(alpha: 0.5)),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            'ADULT',
            style: TextStyle(
              color: textPrimary,
              fontSize: fontMicro(context),
              fontWeight: FontWeight.w900,
              shadows: const [
                Shadow(
                  offset: Offset(0, 1),
                  blurRadius: 2.0,
                  color: surfaceBackgroundDeep,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A heart icon indicating a favorite item
class FavouriteBadge extends StatelessWidget {
  /// Whether to show a circular background
  final bool hasBackground;

  /// The size of the heart icon
  final double size;

  /// Creates a favorite badge
  const FavouriteBadge({super.key, this.hasBackground = false, this.size = 14});

  @override
  /// Builds the favorite badge widget
  Widget build(BuildContext context) {
    final icon = LucideHeartIcon(isFilled: true, size: size, color: heartIcon);

    if (!hasBackground) return icon;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: const BoxDecoration(
        color: surfaceBackgroundDark,
        shape: BoxShape.circle,
      ),
      child: icon,
    );
  }
}

/// Star icon paired with a formatted score string.
class ScoreBadge extends StatelessWidget {
  /// Formatted score text to render beside the star icon.
  final String label;

  /// Whether to render a rounded bordered container around the score.
  final bool boxed;

  /// Inner padding when [boxed] is true.
  final EdgeInsetsGeometry padding;

  /// Size of the star icon.
  final double iconSize;

  /// Font size of [label]. Defaults to [fontSmall] when null.
  final double? fontSize;

  /// Horizontal spacing between the star icon and [label].
  final double spacing;

  /// Text color of [label].
  final Color textColor;

  /// Creates a score badge.
  const ScoreBadge({
    super.key,
    required this.label,
    this.boxed = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    this.iconSize = 14,
    this.fontSize,
    this.spacing = 4,
    this.textColor = textSecondary,
  });

  /// Creates an inline score badge from an AniList 0-100 average score.
  factory ScoreBadge.fromAverageScore(
    int averageScore, {
    Key? key,
    double iconSize = 14,
    double? fontSize,
    double spacing = 4,
    Color textColor = textSecondary,
  }) => ScoreBadge(
    key: key,
    label: (averageScore / 10).toStringAsFixed(1),
    iconSize: iconSize,
    fontSize: fontSize,
    spacing: spacing,
    textColor: textColor,
  );

  @override
  Widget build(BuildContext context) {
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        LucideStarIcon(isFilled: true, size: iconSize, color: scoreStar),
        SizedBox(width: spacing),
        Text(
          label,
          style: TextStyle(
            color: textColor,
            fontSize: fontSize ?? fontSmall(context),
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );

    if (!boxed) return row;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: textPrimary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: cardBorderColor),
      ),
      child: row,
    );
  }
}

/// Icon paired with a compact-formatted integer count.
class CompactIconCount extends StatelessWidget {
  /// Leading icon displayed before the formatted count.
  final IconData icon;

  /// Color applied to [icon].
  final Color iconColor;

  /// Raw count value formatted via [StringUtils.formatCompactNumber].
  final int count;

  /// Size of [icon].
  final double iconSize;

  /// Font size of the count text. Defaults to [fontSmall] when null.
  final double? fontSize;

  /// Color of the count text.
  final Color textColor;

  /// Creates a compact icon-and-count indicator.
  const CompactIconCount({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.count,
    this.iconSize = 14,
    this.fontSize,
    this.textColor = textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: iconColor, size: iconSize),
        const SizedBox(width: 4),
        Text(
          StringUtils.formatCompactNumber(count),
          style: TextStyle(
            color: textColor,
            fontSize: fontSize ?? fontSmall(context),
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

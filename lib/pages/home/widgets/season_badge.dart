import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/theme.dart';
import '../../../utils/season_utils.dart';

/// Seasonal gradient pill displaying the upcoming anime broadcast season.
class SeasonBadge extends StatelessWidget {
  /// Target season and year displayed inside the badge.
  final SeasonYear seasonYear;

  /// Creates a [SeasonBadge] for [seasonYear].
  const SeasonBadge({super.key, required this.seasonYear});

  @override
  Widget build(BuildContext context) {
    final style = switch (seasonYear.season) {
      AnimeSeason.winter => (
        icon: LucideIcons.snowflake,
        gradientColors: <Color>[
          const Color(0xFFE0F2FE).withValues(alpha: 0.24),
          const Color(0xFF2563EB).withValues(alpha: 0.34),
        ],
        borderColor: const Color(0xFF93C5FD).withValues(alpha: 0.45),
        iconColor: const Color(0xFFBAE6FD),
      ),
      AnimeSeason.spring => (
        icon: LucideIcons.flower2,
        gradientColors: <Color>[
          const Color(0xFF2D6A4F).withValues(alpha: 0.36),
          const Color(0xFFEC4899).withValues(alpha: 0.30),
        ],
        borderColor: const Color(0xFFF9A8D4).withValues(alpha: 0.45),
        iconColor: const Color(0xFFFBCFE8),
      ),
      AnimeSeason.summer => (
        icon: LucideIcons.sun,
        gradientColors: <Color>[
          const Color(0xFF22C55E).withValues(alpha: 0.34),
          const Color(0xFFFACC15).withValues(alpha: 0.28),
        ],
        borderColor: const Color(0xFF4ADE80).withValues(alpha: 0.48),
        iconColor: const Color(0xFFFDE047),
      ),
      AnimeSeason.fall => (
        icon: LucideIcons.leaf,
        gradientColors: <Color>[
          const Color(0xFFEA580C).withValues(alpha: 0.34),
          const Color(0xFFD97706).withValues(alpha: 0.28),
        ],
        borderColor: const Color(0xFFFB923C).withValues(alpha: 0.48),
        iconColor: const Color(0xFFFDBA74),
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: style.gradientColors,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: style.borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            style.icon,
            size: getResponsiveSize(context, 13.5),
            color: style.iconColor,
          ),
          const SizedBox(width: 5),
          Text(
            seasonYear.label,
            style: TextStyle(
              color: textPrimary,
              fontSize: fontSmall(context),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Year gradient pill displaying a calendar year beside manga discovery sections.
class YearBadge extends StatelessWidget {
  /// Target calendar year displayed inside the badge.
  final int year;

  /// Creates a [YearBadge] for [year].
  const YearBadge({super.key, required this.year});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            paletteBlue.withValues(alpha: 0.34),
            palettePurple.withValues(alpha: 0.28),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF93C5FD).withValues(alpha: 0.42),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            LucideIcons.calendar,
            size: getResponsiveSize(context, 13.5),
            color: const Color(0xFFBAE6FD),
          ),
          const SizedBox(width: 5),
          Text(
            '$year',
            style: TextStyle(
              color: textPrimary,
              fontSize: fontSmall(context),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

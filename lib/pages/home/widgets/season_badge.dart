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

  /// Builds the seasonal gradient badge.
  @override
  Widget build(BuildContext context) {
    final style = switch (seasonYear.season) {
      AnimeSeason.winter => (
        icon: LucideIcons.snowflake,
        gradientColors: <Color>[
          seasonWinterStart.withValues(alpha: 0.24),
          seasonWinterEnd.withValues(alpha: 0.34),
        ],
        borderColor: seasonWinterBorder.withValues(alpha: 0.45),
        iconColor: seasonWinterIcon,
      ),
      AnimeSeason.spring => (
        icon: LucideIcons.flower2,
        gradientColors: <Color>[
          seasonSpringStart.withValues(alpha: 0.36),
          chartFormatMovie.withValues(alpha: 0.30),
        ],
        borderColor: seasonSpringBorder.withValues(alpha: 0.45),
        iconColor: seasonSpringIcon,
      ),
      AnimeSeason.summer => (
        icon: LucideIcons.sun,
        gradientColors: <Color>[
          chartStatusCompleted.withValues(alpha: 0.34),
          rankGold.withValues(alpha: 0.28),
        ],
        borderColor: seasonSummerBorder.withValues(alpha: 0.48),
        iconColor: seasonSummerIcon,
      ),
      AnimeSeason.fall => (
        icon: LucideIcons.leaf,
        gradientColors: <Color>[
          seasonFallStart.withValues(alpha: 0.34),
          seasonFallEnd.withValues(alpha: 0.28),
        ],
        borderColor: rankBronze.withValues(alpha: 0.48),
        iconColor: seasonFallIcon,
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

  /// Builds the year gradient badge.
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
        border: Border.all(color: seasonWinterBorder.withValues(alpha: 0.42)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            LucideIcons.calendar,
            size: getResponsiveSize(context, 13.5),
            color: seasonWinterIcon,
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

import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/theme.dart';
import '../../../utils/utils.dart';

/// A pill-shaped widget displaying ranking information for a media item.
class RankingPill extends StatelessWidget {
  /// The ranking data.
  final MediaRank ranking;

  /// Creates a ranking pill.
  const RankingPill({super.key, required this.ranking});

  @override
  Widget build(BuildContext context) {
    final type = ranking.type.toUpperCase();
    final isRated = type == 'RATED';
    final isPopular = type == 'POPULAR';

    final String titleText = isRated
        ? 'Highest Rated'
        : (isPopular ? 'Most Popular' : 'Ranked');

    String suffix = '';
    if (ranking.allTime) {
      suffix = 'of All Time';
    } else if (ranking.season.isNotEmpty || ranking.year > 0) {
      final parts = [
        'of',
        if (ranking.season.isNotEmpty) StringUtils.capitalize(ranking.season),
        if (ranking.year > 0) ranking.year.toString(),
      ];
      suffix = parts.join(' ');
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: hoverBgColor,
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: cardBorderColor),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            child: Align(
              alignment: Alignment.centerLeft,
              child: _buildPremiumIcon(isRated, isPopular),
            ),
          ),
          Expanded(
            child: Text(
              '$titleText $suffix'.trim(),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textPrimary,
                fontSize: fontParagraph(context),
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
              ),
            ),
          ),
          SizedBox(
            width: 44,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                '#${ranking.rank}',
                style: TextStyle(
                  color: textPrimary,
                  fontSize: fontMedium(context),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds a gradient icon based on the ranking type.
  Widget _buildPremiumIcon(bool isRated, bool isPopular) {
    final List<Color> colors = isRated
        ? goldGradient
        : (isPopular ? loveGradient : [paletteGray, paletteGrayDark]);

    final Widget iconWidget = isRated
        ? const LucideStarIcon(isFilled: false, color: textPrimary)
        : (isPopular
              ? const LucideHeartIcon(isFilled: false, color: textPrimary)
              : const Icon(
                  LucideIcons.badgeInfo,
                  color: textPrimary,
                  size: 24,
                ));

    return SizedBox(
      width: 32,
      height: 32,
      child: Center(
        child: ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            colors: colors,
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ).createShader(bounds),
          child: iconWidget,
        ),
      ),
    );
  }
}

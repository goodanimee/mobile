import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';
import '../../utils/utils.dart';

/// Card displaying a studio name, optional subtitle, and favourites count.
class StudioCard extends StatelessWidget {
  /// Studio data displayed on the card.
  final Studio studio;

  /// Callback when the card is tapped.
  final VoidCallback onTap;

  /// Optional subtitle displayed beneath [Studio.name].
  final String? subtitle;

  /// Whether to render the compact carousel variant.
  final bool compact;

  /// Creates a studio card.
  const StudioCard({
    super.key,
    required this.studio,
    required this.onTap,
    this.subtitle,
    this.compact = false,
  });

  /// Returns the scaled card height for [StudioCard] at the active text scale.
  static double preferredHeight(BuildContext context, {bool compact = false}) {
    final scaler = MediaQuery.textScalerOf(context);
    if (compact) {
      final nameHeight = scaler.scale(fontBody(context)) * 1.25 * 2;
      return (nameHeight + 24.0).clamp(52.0, 96.0);
    }
    final titleHeight = scaler.scale(fontSizeLarge) * 1.25;
    final subtitleHeight = scaler.scale(fontSizeSmall) * 1.25;
    return (titleHeight + subtitleHeight + 23.0).clamp(52.0, 110.0);
  }

  /// Builds the studio card.
  @override
  Widget build(BuildContext context) {
    final favCount = studio.favourites ?? 0;
    final showFavourites = !compact || favCount > 0;
    final iconSize = compact ? getResponsiveSize(context, 16) : 20.0;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: compact
            ? const EdgeInsets.symmetric(horizontal: 12)
            : const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: cardGlassFill,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: cardGlassBorder),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    studio.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: compact
                        ? TextStyle(
                            color: textPrimary,
                            fontSize: fontBody(context),
                            fontWeight: FontWeight.w600,
                            height: 1.2,
                          )
                        : const TextStyle(
                            color: textPrimary,
                            fontSize: fontSizeLarge,
                            fontWeight: FontWeight.bold,
                          ),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        color: textSecondary,
                        fontSize: fontSizeSmall,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (showFavourites) ...[
              SizedBox(width: compact ? 8 : 16),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    StringUtils.formatCompactNumber(favCount),
                    style: compact
                        ? TextStyle(
                            color: textSecondary,
                            fontSize: fontSmall(context),
                            fontWeight: FontWeight.w600,
                          )
                        : const TextStyle(
                            color: textSecondary,
                            fontSize: fontSizeParagraph,
                            fontWeight: FontWeight.bold,
                          ),
                  ),
                  SizedBox(width: compact ? 4 : 6),
                  _buildHeart(iconSize),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeart(double iconSize) {
    final heart = ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(
        colors: loveGradient,
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(bounds),
      child: LucideHeartIcon(
        isFilled: false,
        color: textPrimary,
        size: iconSize,
      ),
    );

    if (compact) return heart;
    return SizedBox(width: 24, height: 24, child: Center(child: heart));
  }
}

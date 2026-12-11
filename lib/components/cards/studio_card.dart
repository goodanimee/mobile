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
          color: Colors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white12),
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
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 12,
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
                            color: Colors.white70,
                            fontSize: 14,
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
        color: Colors.white,
        size: iconSize,
      ),
    );

    if (compact) return heart;
    return SizedBox(width: 24, height: 24, child: Center(child: heart));
  }
}

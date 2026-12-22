import 'package:goodanime/components/common/common.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';

/// Card for entities (staff/characters)
class EntityCard extends StatelessWidget {
  /// The image URL for the entity
  final String imageUrl;

  /// The full name of the entity
  final String name;

  /// The native name of the entity
  final String? nativeName;

  /// The role or position of the entity
  final String subtitle;

  /// Optional widget to display in the bottom right corner (e.g. info icon)
  final Widget? trailing;

  /// Callback when the card is tapped
  final VoidCallback? onTap;

  /// Creates an entity card
  const EntityCard({
    super.key,
    required this.imageUrl,
    required this.name,
    required this.subtitle,
    this.nativeName,
    this.trailing,
    this.onTap,
  });

  /// Returns the scaled card height for [EntityCard] at the active text scale.
  static double preferredHeight(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final nameHeight = scaler.scale(fontTitle(context)) * 1.25 * 2;
    final nativeHeight = scaler.scale(fontMedium(context)) * 1.25;
    final subtitleHeight = scaler.scale(fontSmall(context)) * 1.25;
    return (nameHeight + nativeHeight + subtitleHeight + 30.0).clamp(
      76.0,
      210.0,
    );
  }

  /// Builds the entity card.
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cardWidth = constraints.maxWidth;
          final imageWidth = (cardWidth * 0.35).clamp(65.0, 96.0);

          return Container(
            decoration: BoxDecoration(
              color: cardGlassFill,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: cardGlassBorder),
            ),
            child: Stack(
              children: [
                Row(
                  children: [
                    AppNetworkImage(
                      imageUrl: imageUrl,
                      width: imageWidth,
                      height: double.infinity,
                      fallbackIcon: LucideIcons.user,
                      checkDefault: true,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(11),
                        bottomLeft: Radius.circular(11),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(0, 10, 8, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: textPrimary,
                                fontSize: fontTitle(context),
                                fontWeight: FontWeight.bold,
                                height: 1.2,
                              ),
                            ),
                            if (nativeName != null &&
                                nativeName!.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                nativeName!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: textSubtle,
                                  fontSize: fontMedium(context),
                                  height: 1.2,
                                ),
                              ),
                            ],
                            const SizedBox(height: 8),
                            Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: textMuted,
                                fontSize: fontSmall(context),
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                if (trailing != null)
                  Positioned(bottom: 8, right: 8, child: trailing!),
              ],
            ),
          );
        },
      ),
    );
  }
}

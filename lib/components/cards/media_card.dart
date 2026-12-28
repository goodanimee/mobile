import 'package:goodanime/components/common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';
import '../../utils/utils.dart';

/// A specialized card for media items with dynamic borders and status badges
class MediaCard extends StatelessWidget {
  /// The image URL for the media
  final String imageUrl;

  /// The title of the media
  final String title;

  /// Hex color string for the dynamic border
  final String? colorStr;

  /// Whether the media is marked as favorite
  final bool isFavourite;

  /// Whether the media is adult content
  final bool isAdult;

  /// Callback when the card is tapped
  final VoidCallback? onTap;

  /// Callback when the card is long pressed
  final VoidCallback? onLongPress;

  /// The Favorite badge widget (passed to maintain consistent styling)
  final Widget? favouriteBadge;

  /// The Adult badge widget
  final Widget? adultBadge;

  /// Creates a media card
  const MediaCard({
    super.key,
    required this.imageUrl,
    required this.title,
    this.colorStr,
    this.isFavourite = false,
    this.isAdult = false,
    this.onTap,
    this.onLongPress,
    this.favouriteBadge = const FavouriteBadge(hasBackground: true),
    this.adultBadge = const AdultBadge(),
  });

  /// Builds the media card widget.
  @override
  Widget build(BuildContext context) {
    final accentColor = ColorUtils.fromHex(colorStr);

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: accentColor.withValues(alpha: 0.5),
            width: 1.5,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10.5),
          child: Stack(
            fit: StackFit.expand,
            children: [
              AppNetworkImage(
                imageUrl: imageUrl,
                width: double.infinity,
                height: double.infinity,
                memCacheWidth: (220 * MediaQuery.devicePixelRatioOf(context))
                    .round()
                    .clamp(1, 1200),
              ),
              if (isFavourite && favouriteBadge != null)
                Positioned(top: 6, right: 6, child: favouriteBadge!),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (isAdult && adultBadge != null)
                      Padding(
                        padding: const EdgeInsets.only(right: 6, bottom: 6),
                        child: adultBadge!,
                      ),
                    SizedBox(
                      width: double.infinity,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              bgColor.withValues(alpha: 0.78),
                              bgColor.withValues(alpha: 0.94),
                            ],
                          ),
                          border: const Border(
                            top: BorderSide(color: cardGlassBorder),
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8.0,
                          vertical: 6.0,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight:
                                MediaQuery.textScalerOf(
                                  context,
                                ).scale(fontSmall(context)) *
                                1.2 *
                                2,
                          ),
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: Text(
                              title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: textPrimary,
                                fontSize: fontSmall(context),
                                fontWeight: FontWeight.w600,
                                height: 1.2,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

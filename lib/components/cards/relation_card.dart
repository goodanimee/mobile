import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';
import '../../utils/utils.dart';

/// Shared gradient or translucent surface decoration tinted by [color].
BoxDecoration tintedCardDecoration(Color? color) {
  return BoxDecoration(
    gradient: color != null
        ? LinearGradient(
            colors: [
              color.withValues(alpha: 0.15),
              Color.lerp(color.withValues(alpha: 0.15), hoverBgColor, 0.75)!,
            ],
          )
        : null,
    color: color == null ? cardGlassFill : null,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(
      color: color != null ? color.withValues(alpha: 0.2) : cardGlassBorder,
    ),
  );
}

/// Card for related media entries
class RelationCard extends StatelessWidget {
  /// The cover image URL
  final String imageUrl;

  /// The English/Main title
  final String title;

  /// The native title
  final String? nativeTitle;

  /// The format and relation type string
  final String subtitle;

  /// Optional icon next to subtitle
  final Widget? subtitleIcon;

  /// Optional format string (renders as Line 3)
  final String? format;

  /// Optional image URL to render on the right side
  final String? rightImageUrl;

  /// Whether the subtitle should be right-aligned
  final bool rightAlignSubtitle;

  /// The accent color for theme
  final Color? color;

  /// Optional widget in the bottom right
  final Widget? trailing;

  /// Callback when tapped
  final VoidCallback? onTap;

  /// Callback when long-pressed
  final VoidCallback? onLongPress;

  /// Optional callback when the right image is tapped
  final VoidCallback? onRightTap;

  /// Optional callback when the right image is long-pressed
  final VoidCallback? onRightLongPress;

  /// Creates a relation card
  const RelationCard({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.subtitle,
    this.nativeTitle,
    this.format,
    this.rightImageUrl,
    this.rightAlignSubtitle = false,
    this.subtitleIcon,
    this.color,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.onRightTap,
    this.onRightLongPress,
  });

  /// Creates a relation card populated from a [MediaMin] item.
  RelationCard.fromMedia({
    super.key,
    required MediaMin media,
    String? subtitle,
    this.format,
    this.trailing,
    this.onTap,
    this.onLongPress,
  }) : imageUrl = media.coverImage.preferredUrl,
       title = media.title.displayTitle,
       nativeTitle = media.title.secondaryTitle,
       subtitle = subtitle ?? media.formatSubtitle,
       color = ColorUtils.tryFromHex(media.coverImage.color),
       subtitleIcon = null,
       rightImageUrl = null,
       rightAlignSubtitle = false,
       onRightTap = null,
       onRightLongPress = null;

  /// Returns the scaled card height for [RelationCard] at the active text scale.
  static double preferredHeight(BuildContext context) =>
      horizontalMediaCardHeight(context);

  double _imageWidth(BuildContext context, {required bool hasRightImage}) =>
      horizontalMediaCardImageWidth(context, isDual: hasRightImage);

  Widget _buildLeftImage(BuildContext context, {required bool hasRightImage}) {
    return AppNetworkImage(
      imageUrl: imageUrl,
      width: _imageWidth(context, hasRightImage: hasRightImage),
      height: double.infinity,
      fallbackIcon: LucideIcons.clapperboard,
      checkDefault: true,
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(11),
        bottomLeft: Radius.circular(11),
      ),
    );
  }

  Widget _buildRightImage(BuildContext context) {
    final imageWidth = _imageWidth(context, hasRightImage: true);
    return SizedBox(
      width: imageWidth,
      height: double.infinity,
      child: AnimatedSwitcher(
        duration: kAnimStandard,
        switchInCurve: kCurveEnter,
        switchOutCurve: kCurveExit,
        child: AppNetworkImage(
          key: ValueKey<String?>(rightImageUrl),
          imageUrl: rightImageUrl!,
          width: imageWidth,
          height: double.infinity,
          fallbackIcon: LucideIcons.clapperboard,
          checkDefault: true,
          borderRadius: const BorderRadius.only(
            topRight: Radius.circular(11),
            bottomRight: Radius.circular(11),
          ),
        ),
      ),
    );
  }

  Widget _buildTextColumn() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                maxLines: format != null ? 1 : 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: textPrimary,
                  fontSize: fontSizeTitle,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
              ),
              if (nativeTitle != null &&
                  nativeTitle!.isNotEmpty &&
                  nativeTitle != title) ...[
                const SizedBox(height: 2),
                Text(
                  nativeTitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: textMuted,
                    fontSize: fontSizeMedium,
                    height: 1.2,
                  ),
                ),
              ],
              if (format != null && format!.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  format!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: textSecondary,
                    fontSize: fontSizeSmall,
                    fontWeight: FontWeight.w500,
                    height: 1.2,
                  ),
                ),
              ],
            ],
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: rightAlignSubtitle
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            children: [
              Flexible(
                child: Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: rightAlignSubtitle
                      ? TextAlign.end
                      : TextAlign.start,
                  style: const TextStyle(
                    color: textSecondary,
                    fontSize: fontSizeSmall,
                    fontWeight: FontWeight.w500,
                    height: 1.2,
                  ),
                ),
              ),
              if (subtitleIcon != null) ...[
                const SizedBox(width: 4),
                subtitleIcon!,
              ],
            ],
          ),
        ],
      ),
    );
  }

  /// Builds the relation card.
  @override
  Widget build(BuildContext context) {
    final hasRightImage = rightImageUrl != null && rightImageUrl!.isNotEmpty;
    final isDualTap =
        (onRightTap != null || onRightLongPress != null) && hasRightImage;

    final cardDecoration = tintedCardDecoration(color);

    if (isDualTap) {
      return Container(
        decoration: cardDecoration,
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: onTap,
                      onLongPress: onLongPress,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(11),
                        bottomLeft: Radius.circular(11),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildLeftImage(
                            context,
                            hasRightImage: hasRightImage,
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: _buildTextColumn()),
                          const SizedBox(width: 12),
                        ],
                      ),
                    ),
                  ),
                ),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onRightTap,
                    onLongPress: onRightLongPress,
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(11),
                      bottomRight: Radius.circular(11),
                    ),
                    child: _buildRightImage(context),
                  ),
                ),
              ],
            ),
            if (trailing != null)
              Positioned(bottom: 8, right: 8, child: trailing!),
          ],
        ),
      );
    }

    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: cardDecoration,
        child: Stack(
          children: [
            Row(
              children: [
                _buildLeftImage(context, hasRightImage: hasRightImage),
                const SizedBox(width: 12),
                Expanded(child: _buildTextColumn()),
                if (hasRightImage) ...[
                  const SizedBox(width: 12),
                  _buildRightImage(context),
                ],
              ],
            ),
            if (trailing != null)
              Positioned(bottom: 8, right: 8, child: trailing!),
          ],
        ),
      ),
    );
  }
}

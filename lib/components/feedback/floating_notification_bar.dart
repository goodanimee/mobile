import 'dart:math' as math;
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../services/floating_notification_service.dart';
import '../../theme/theme.dart';

class _MatteGlassSurface extends StatelessWidget {
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;
  final double opacity;
  final Widget child;

  const _MatteGlassSurface({
    required this.borderRadius,
    required this.padding,
    this.opacity = 1.0,
    required this.child,
  });

  /// Builds the blurred matte glass surface.
  @override
  Widget build(BuildContext context) {
    final resolvedOpacity = opacity.clamp(0.0, 1.0);
    final sigma = 16.0 * resolvedOpacity;
    final container = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bgColor.withValues(alpha: 0.74 * resolvedOpacity),
        borderRadius: borderRadius,
        border: Border.all(
          color: cardGlassBorder.withValues(
            alpha: cardGlassBorder.a * resolvedOpacity,
          ),
        ),
      ),
      child: child,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: shadowColor.withValues(alpha: 0.45 * resolvedOpacity),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: sigma >= 0.5
            ? BackdropFilter(
                filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                child: container,
              )
            : container,
      ),
    );
  }
}

/// Resolves the default leading icon for a [FloatingToastTone].
IconData toastIconForTone(FloatingToastTone tone) {
  return switch (tone) {
    FloatingToastTone.info => LucideIcons.info,
    FloatingToastTone.success => LucideIcons.check,
    FloatingToastTone.warning => LucideIcons.triangleAlert,
    FloatingToastTone.error => LucideIcons.circleAlert,
  };
}

/// Resolves the default accent color for a [FloatingToastTone].
Color toastColorForTone(FloatingToastTone tone) {
  return switch (tone) {
    FloatingToastTone.info => borderColor,
    FloatingToastTone.success => paletteGreen,
    FloatingToastTone.warning => scoreStar,
    FloatingToastTone.error => dangerColor,
  };
}

/// Pill-shaped matte-black glassy toast for brief one-off messages.
class FloatingBottomToast extends StatelessWidget {
  /// Message text displayed inside the toast.
  final String message;

  /// Semantic tone selecting the default icon and tint.
  final FloatingToastTone tone;

  /// Optional leading icon overriding [tone].
  final IconData? icon;

  /// Optional accent color overriding [tone].
  final Color? iconColor;

  /// Opacity multiplier applied directly to surface colors and blur sigma.
  final double opacity;

  /// Creates a pill-shaped floating bottom toast.
  const FloatingBottomToast({
    super.key,
    required this.message,
    this.tone = FloatingToastTone.info,
    this.icon,
    this.iconColor,
    this.opacity = 1.0,
  });

  /// Builds the floating bottom toast.
  @override
  Widget build(BuildContext context) {
    final maxWidth = math.max(
      0.0,
      MediaQuery.sizeOf(context).width - kPageHorizontalPadding * 2,
    );
    final resolvedOpacity = opacity.clamp(0.0, 1.0);
    final resolvedIcon = icon ?? toastIconForTone(tone);
    final resolvedColor = iconColor ?? toastColorForTone(tone);
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: _MatteGlassSurface(
        borderRadius: BorderRadius.circular(999),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        opacity: resolvedOpacity,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              resolvedIcon,
              size: scaledIconSize(context, 16),
              color: resolvedColor.withValues(
                alpha: resolvedColor.a * resolvedOpacity,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                message,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: fontBody(context),
                  fontWeight: FontWeight.w500,
                  color: textPrimary.withValues(
                    alpha: textPrimary.a * resolvedOpacity,
                  ),
                  decoration: TextDecoration.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Renders a front [FloatingBottomToast] with up to two peeking queue shells.
class FloatingBottomToastStack extends StatelessWidget {
  /// Front toast pill currently displayed.
  final FloatingBottomToast toast;

  /// Number of queued toasts waiting behind [toast].
  final int queuedCount;

  /// Opacity multiplier applied directly to peeking shell colors.
  final double opacity;

  /// Creates a stacked bottom toast widget.
  const FloatingBottomToastStack({
    super.key,
    required this.toast,
    required this.queuedCount,
    this.opacity = 1.0,
  });

  /// Builds the front toast with non-interactive peeking shells behind it.
  @override
  Widget build(BuildContext context) {
    final resolvedOpacity = opacity.clamp(0.0, 1.0);
    final peekCount = math.min(2, math.max(0, queuedCount));
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        if (peekCount >= 2)
          _ToastPeekShell(
            key: const ValueKey('floating_toast_peek_2'),
            offsetY: 12,
            scale: 0.88,
            opacity: 0.42 * resolvedOpacity,
          ),
        if (peekCount >= 1)
          _ToastPeekShell(
            key: const ValueKey('floating_toast_peek_1'),
            offsetY: 6,
            scale: 0.94,
            opacity: 0.68 * resolvedOpacity,
          ),
        toast,
      ],
    );
  }
}

class _ToastPeekShell extends StatelessWidget {
  final double offsetY;
  final double scale;
  final double opacity;

  const _ToastPeekShell({
    super.key,
    required this.offsetY,
    required this.scale,
    required this.opacity,
  });

  /// Builds a non-interactive peeking shell behind the active toast.
  @override
  Widget build(BuildContext context) {
    final shellOpacity = opacity.clamp(0.0, 1.0);
    return Positioned.fill(
      child: IgnorePointer(
        child: Transform.translate(
          offset: Offset(0, offsetY),
          child: Transform.scale(
            scale: scale,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: bgColor.withValues(alpha: 0.74 * shellOpacity),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: cardGlassBorder.withValues(
                    alpha: cardGlassBorder.a * shellOpacity,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Rounded rectangular matte-black glassy banner for richer notifications.
class FloatingTopNotification extends StatelessWidget {
  /// Notification headline text.
  final String title;

  /// Notification body text.
  final String body;

  /// Optional compact timestamp label shown next to [title].
  final String? timestamp;

  /// Optional icon shown inside the leading badge.
  final IconData icon;

  /// Optional accent color for the leading icon and badge border.
  final Color? accentColor;

  /// Optional right-side thumbnail image URL.
  final String? imageUrl;

  /// Whether [imageUrl] should be clipped as a circle instead of a portrait card.
  final bool isCircularImage;

  /// Opacity multiplier applied directly to surface colors and blur sigma.
  final double opacity;

  /// Creates a rounded floating top notification banner.
  const FloatingTopNotification({
    super.key,
    required this.title,
    required this.body,
    this.timestamp,
    this.icon = LucideIcons.bell,
    this.accentColor,
    this.imageUrl,
    this.isCircularImage = false,
    this.opacity = 1.0,
  });

  /// Builds the floating top notification banner.
  @override
  Widget build(BuildContext context) {
    final resolvedOpacity = opacity.clamp(0.0, 1.0);
    final resolvedAccent = accentColor ?? borderColor;
    final hasTimestamp = timestamp != null && timestamp!.isNotEmpty;
    final trimmedImageUrl = imageUrl?.trim() ?? '';
    final hasImage = trimmedImageUrl.isNotEmpty;
    final badgeSize = 42 * controlScale(context);
    final thumbWidth = (isCircularImage ? 46 : 48) * controlScale(context);
    final thumbHeight = (isCircularImage ? 46 : 66) * controlScale(context);
    final thumbRadius = BorderRadius.circular(isCircularImage ? 999 : 10);
    return _MatteGlassSurface(
      borderRadius: BorderRadius.circular(16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      opacity: resolvedOpacity,
      child: Row(
        children: [
          Container(
            width: badgeSize,
            height: badgeSize,
            decoration: BoxDecoration(
              color: resolvedAccent.withValues(alpha: 0.16 * resolvedOpacity),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: resolvedAccent.withValues(alpha: 0.35 * resolvedOpacity),
              ),
            ),
            alignment: Alignment.center,
            child: Icon(
              icon,
              size: scaledIconSize(context, 21),
              color: resolvedAccent.withValues(
                alpha: resolvedAccent.a * resolvedOpacity,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: fontMedium(context),
                          fontWeight: FontWeight.w600,
                          color: textPrimary.withValues(
                            alpha: textPrimary.a * resolvedOpacity,
                          ),
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                    if (hasTimestamp) ...[
                      const SizedBox(width: 6),
                      Text(
                        timestamp!,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: fontSmall(context),
                          color: textMuted.withValues(
                            alpha: textMuted.a * resolvedOpacity,
                          ),
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  body,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: fontBody(context),
                    color: textSecondary.withValues(
                      alpha: textSecondary.a * resolvedOpacity,
                    ),
                    height: 1.3,
                    decoration: TextDecoration.none,
                  ),
                ),
              ],
            ),
          ),
          if (hasImage) ...[
            const SizedBox(width: 12),
            Container(
              width: thumbWidth,
              height: thumbHeight,
              foregroundDecoration: BoxDecoration(
                borderRadius: thumbRadius,
                border: Border.all(
                  color: cardGlassBorder.withValues(
                    alpha: cardGlassBorder.a * resolvedOpacity,
                  ),
                ),
              ),
              child: ClipRRect(
                borderRadius: thumbRadius,
                child: CachedNetworkImage(
                  imageUrl: trimmedImageUrl,
                  fit: BoxFit.cover,
                  imageBuilder: (context, provider) => Image(
                    image: provider,
                    fit: BoxFit.cover,
                    opacity: AlwaysStoppedAnimation<double>(resolvedOpacity),
                  ),
                  placeholder: (context, url) => Container(
                    color: skeletonBase.withValues(alpha: resolvedOpacity),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: skeletonBase.withValues(alpha: resolvedOpacity),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

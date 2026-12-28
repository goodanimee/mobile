import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';

/// Shared matte-black blurred glass surface for floating overlays.
class MatteGlassSurface extends StatelessWidget {
  /// Content displayed inside the glass surface.
  final Widget child;

  /// Corner radius used when [shape] is not [BoxShape.circle].
  final BorderRadius? borderRadius;

  /// Outer geometric shape of the glass surface.
  final BoxShape shape;

  /// Optional padding applied around [child].
  final EdgeInsetsGeometry? padding;

  /// Opacity multiplier applied to fill, border, shadow, and blur sigma.
  final double opacity;

  /// Whether to render the drop shadow beneath the surface.
  final bool showShadow;

  /// Whether to render the glass fill, border, blur, and shadow.
  final bool enabled;

  /// Creates a matte glass surface.
  const MatteGlassSurface({
    super.key,
    required this.child,
    this.borderRadius,
    this.shape = BoxShape.rectangle,
    this.padding,
    this.opacity = 1.0,
    this.showShadow = true,
    this.enabled = true,
  });

  /// Builds the matte glass surface or raw child when disabled.
  @override
  Widget build(BuildContext context) {
    if (!enabled) {
      return padding != null ? Padding(padding: padding!, child: child) : child;
    }

    final resolvedOpacity = opacity.clamp(0.0, 1.0);
    final sigma = matteGlassBlurSigma * resolvedOpacity;
    final isCircle = shape == BoxShape.circle;
    final resolvedRadius = isCircle
        ? null
        : (borderRadius ?? BorderRadius.zero);

    final container = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bgColor.withValues(alpha: matteGlassFillAlpha * resolvedOpacity),
        shape: shape,
        borderRadius: resolvedRadius,
        border: Border.all(
          color: cardGlassBorder.withValues(
            alpha: cardGlassBorder.a * resolvedOpacity,
          ),
        ),
      ),
      child: child,
    );

    final filtered = sigma >= 0.5
        ? BackdropFilter(
            filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
            child: container,
          )
        : container;

    final clipped = isCircle
        ? ClipOval(child: filtered)
        : ClipRRect(borderRadius: resolvedRadius!, child: filtered);

    if (!showShadow) {
      return clipped;
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        shape: shape,
        borderRadius: resolvedRadius,
        boxShadow: [
          BoxShadow(
            color: shadowColor.withValues(
              alpha: matteGlassShadowAlpha * resolvedOpacity,
            ),
            blurRadius: matteGlassShadowBlur,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: clipped,
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';

/// A custom vertical bar thumb shape for a modern, sleek slider.
class CustomSliderThumbShape extends SliderComponentShape {
  /// Width of the vertical bar thumb.
  final double thumbWidth;

  /// Height of the vertical bar thumb.
  final double thumbHeight;

  /// Corner radius of the vertical bar thumb.
  final double borderRadius;

  /// Creates a custom slider thumb shape.
  const CustomSliderThumbShape({
    this.thumbWidth = 6.0,
    this.thumbHeight = 16.0,
    this.borderRadius = 3.0,
  });

  /// Returns the preferred size of the thumb.
  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return Size(thumbWidth, thumbHeight);
  }

  /// Paints the vertical bar thumb.
  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final Canvas canvas = context.canvas;

    final RRect rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: thumbWidth, height: thumbHeight),
      Radius.circular(borderRadius),
    );

    final Paint fillPaint = Paint()
      ..color = surfaceElevated
      ..style = PaintingStyle.fill;
    canvas.drawRRect(rect, fillPaint);

    final Paint strokePaint = Paint()
      ..color = sliderTheme.thumbColor ?? borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(rect, strokePaint);
  }
}

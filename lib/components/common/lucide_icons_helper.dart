import 'package:material_ui/material_ui.dart';

final Path _heartPath = Path()
  ..moveTo(19, 14)
  ..relativeCubicTo(1.49, -1.46, 3, -3.21, 3, -5.5)
  ..arcToPoint(
    const Offset(16.5, 3),
    radius: const Radius.circular(5.5),
    clockwise: false,
  )
  ..relativeCubicTo(-1.76, 0, -3, 0.5, -4.5, 2)
  ..relativeCubicTo(-1.5, -1.5, -2.74, -2, -4.5, -2)
  ..arcToPoint(
    const Offset(2, 8.5),
    radius: const Radius.circular(5.5),
    clockwise: false,
  )
  ..relativeCubicTo(0, 2.3, 1.5, 4.05, 3, 5.5)
  ..relativeLineTo(7, 7)
  ..close();

final Path _starPath = Path()
  ..moveTo(11.525, 2.295)
  ..relativeArcToPoint(
    const Offset(0.95, 0),
    radius: const Radius.circular(0.53),
  )
  ..relativeLineTo(2.31, 4.679)
  ..relativeArcToPoint(
    const Offset(1.595, 1.16),
    radius: const Radius.circular(2.123),
    clockwise: false,
  )
  ..relativeLineTo(5.166, 0.756)
  ..relativeArcToPoint(
    const Offset(0.294, 0.904),
    radius: const Radius.circular(0.53),
  )
  ..relativeLineTo(-3.736, 3.638)
  ..relativeArcToPoint(
    const Offset(-0.611, 1.878),
    radius: const Radius.circular(2.123),
    clockwise: false,
  )
  ..relativeLineTo(0.882, 5.14)
  ..relativeArcToPoint(
    const Offset(-0.771, 0.56),
    radius: const Radius.circular(0.53),
  )
  ..relativeLineTo(-4.618, -2.428)
  ..relativeArcToPoint(
    const Offset(-1.973, 0),
    radius: const Radius.circular(2.122),
    clockwise: false,
  )
  ..lineTo(6.396, 21.01)
  ..relativeArcToPoint(
    const Offset(-0.77, -0.56),
    radius: const Radius.circular(0.53),
  )
  ..relativeLineTo(0.881, -5.139)
  ..relativeArcToPoint(
    const Offset(-0.611, -1.879),
    radius: const Radius.circular(2.122),
    clockwise: false,
  )
  ..lineTo(2.16, 9.795)
  ..relativeArcToPoint(
    const Offset(0.294, -0.906),
    radius: const Radius.circular(0.53),
  )
  ..relativeLineTo(5.165, -0.755)
  ..relativeArcToPoint(
    const Offset(1.597, -1.16),
    radius: const Radius.circular(2.122),
    clockwise: false,
  )
  ..close();

class _LucidePathPainter extends CustomPainter {
  final Path path;
  final bool isFilled;
  final Color color;
  final Color strokeColor;

  const _LucidePathPainter({
    required this.path,
    required this.isFilled,
    required this.color,
    required this.strokeColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24.0, size.height / 24.0);
    if (isFilled) {
      final fillPaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;
      canvas.drawPath(path, fillPaint);
    }
    final strokePaint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, strokePaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LucidePathPainter oldDelegate) =>
      oldDelegate.path != path ||
      oldDelegate.isFilled != isFilled ||
      oldDelegate.color != color ||
      oldDelegate.strokeColor != strokeColor;
}

abstract class _LucideFillableIcon extends StatelessWidget {
  final bool isFilled;
  final double size;
  final Color color;
  final Color? strokeColor;

  const _LucideFillableIcon({
    super.key,
    required this.isFilled,
    required this.color,
    this.size = 24,
    this.strokeColor,
  });

  Path get path;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _LucidePathPainter(
          path: path,
          isFilled: isFilled,
          color: color,
          strokeColor: strokeColor ?? color,
        ),
      ),
    );
  }
}

/// Custom Lucide Heart Icon with dynamic fill support.
class LucideHeartIcon extends _LucideFillableIcon {
  /// Creates a Lucide Heart Icon.
  const LucideHeartIcon({
    super.key,
    required super.isFilled,
    required super.color,
    super.size = 24,
    super.strokeColor,
  });

  @override
  Path get path => _heartPath;
}

/// Custom Lucide Star Icon with dynamic fill support.
class LucideStarIcon extends _LucideFillableIcon {
  /// Creates a Lucide Star Icon.
  const LucideStarIcon({
    super.key,
    required super.isFilled,
    required super.color,
    super.size = 24,
    super.strokeColor,
  });

  @override
  Path get path => _starPath;
}

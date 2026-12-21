import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';
import 'settings_controls.dart';

/// Vertical tree stem spacer connecting a parent setting row to sub-options.
class SettingsTreeGap extends StatelessWidget {
  /// Height of the vertical gap.
  final double height;

  /// Top inset applied before drawing the vertical stem line.
  final double topInset;

  /// Creates a tree stem gap.
  const SettingsTreeGap({super.key, required this.height, this.topInset = 0.0});

  /// Builds the vertical tree stem spacer.
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Row(
        children: [
          SizedBox(
            width: 26.0,
            height: double.infinity,
            child: CustomPaint(painter: _TreeStemPainter(topInset: topInset)),
          ),
          const Expanded(child: SizedBox.shrink()),
        ],
      ),
    );
  }
}

/// Indented sub-option switch row with a rounded tree branch connector.
class SettingsTreeSubSwitchRow extends StatelessWidget {
  /// Sub-option title.
  final String title;

  /// Optional sub-option subtitle.
  final String? subtitle;

  /// Whether this sub-option syncs with the user's AniList account.
  final bool syncsWithAnilist;

  /// Current toggle state.
  final bool value;

  /// Callback invoked when the switch is toggled.
  final ValueChanged<bool> onChanged;

  /// Whether this row is the last branch in its tree group.
  final bool isLast;

  /// Creates a tree-connected sub-option switch row.
  const SettingsTreeSubSwitchRow({
    super.key,
    required this.title,
    this.subtitle,
    this.syncsWithAnilist = false,
    required this.value,
    required this.onChanged,
    required this.isLast,
  });

  /// Builds the indented tree-connected sub-switch row.
  @override
  Widget build(BuildContext context) {
    final firstLineCenterY =
        (MediaQuery.textScalerOf(context).scale(fontMedium(context)) * 1.25) /
        2;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: const [
                      SizedBox(
                        width: 26.0,
                        child: CustomPaint(painter: _TreeStemPainter()),
                      ),
                    ],
                  ),
                ),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: 26.0,
                        child: CustomPaint(
                          painter: _TreeBranchPainter(
                            isLast: isLast,
                            branchY: firstLineCenterY,
                          ),
                        ),
                      ),
                      Expanded(
                        child: SettingsSwitchTextColumn(
                          title: title,
                          subtitle: subtitle,
                          syncsWithAnilist: syncsWithAnilist,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: 26.0,
                        child: isLast
                            ? null
                            : const CustomPaint(painter: _TreeStemPainter()),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Center(
            child: SettingsSwitch(value: value, onChanged: onChanged),
          ),
        ],
      ),
    );
  }
}

/// Returns the branch Y offset when [painter] is a tree branch painter.
@visibleForTesting
double? treeBranchYForTesting(CustomPainter? painter) =>
    painter is _TreeBranchPainter ? painter.branchY : null;

Paint _treeConnectorPaint() {
  return Paint()
    ..color = Color.alphaBlend(textMuted.withValues(alpha: 0.45), bgColor)
    ..strokeWidth = 1.5
    ..strokeCap = StrokeCap.butt
    ..style = PaintingStyle.stroke;
}

class _TreeStemPainter extends CustomPainter {
  final double topInset;

  const _TreeStemPainter({this.topInset = 0.0});

  /// Paints the vertical tree stem line.
  @override
  void paint(Canvas canvas, Size size) {
    if (size.height <= 0) return;
    const x = 8.0;
    final paint = _treeConnectorPaint();
    canvas.drawLine(
      Offset(x, topInset > 0 ? topInset : -0.5),
      Offset(x, size.height + 0.5),
      paint,
    );
  }

  /// Returns true when [topInset] changes.
  @override
  bool shouldRepaint(_TreeStemPainter oldDelegate) =>
      oldDelegate.topInset != topInset;
}

class _TreeBranchPainter extends CustomPainter {
  final bool isLast;
  final double branchY;

  const _TreeBranchPainter({required this.isLast, required this.branchY});

  /// Paints the rounded tree branch connector.
  @override
  void paint(Canvas canvas, Size size) {
    if (size.height <= 0) return;
    const x = 8.0;
    const maxRadius = 9.0;
    const endX = 21.0;
    final radius = branchY.clamp(0.0, maxRadius);
    final arcStartY = branchY - radius;
    final paint = _treeConnectorPaint();

    if (isLast) {
      final path = Path()
        ..moveTo(x, -0.5)
        ..lineTo(x, arcStartY)
        ..arcToPoint(
          Offset(x + radius, branchY),
          radius: Radius.circular(radius),
          clockwise: false,
        )
        ..lineTo(endX, branchY);
      canvas.drawPath(path, paint);
      return;
    }

    final stemPath = Path()
      ..moveTo(x, -0.5)
      ..lineTo(x, size.height + 0.5);
    final branchPath = Path()
      ..moveTo(x, arcStartY)
      ..arcToPoint(
        Offset(x + radius, branchY),
        radius: Radius.circular(radius),
        clockwise: false,
      )
      ..lineTo(endX, branchY);
    canvas.drawPath(stemPath, paint);
    canvas.drawPath(branchPath, paint);
  }

  /// Returns true when [isLast] or [branchY] changes.
  @override
  bool shouldRepaint(_TreeBranchPainter oldDelegate) =>
      oldDelegate.isLast != isLast || oldDelegate.branchY != branchY;
}

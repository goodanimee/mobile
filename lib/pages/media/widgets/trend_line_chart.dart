import 'dart:math' as math;

import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/theme.dart';
import 'stat_tooltip.dart';

/// A widget displaying a line chart of various anime trends
class TrendLineChart extends StatefulWidget {
  /// The trend data
  final List<MediaTrend> trends;

  /// Creates a trend line chart
  const TrendLineChart({super.key, required this.trends});

  @override
  State<TrendLineChart> createState() => _TrendLineChartState();
}

/// State for TrendLineChart
class _TrendLineChartState extends State<TrendLineChart> {
  static final DateFormat _dateFormat = DateFormat('MMM d, y');
  late List<LayerLink> _trendLinks;

  @override
  void initState() {
    super.initState();
    _trendLinks = List.generate(widget.trends.length, (_) => LayerLink());
  }

  @override
  void didUpdateWidget(TrendLineChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trends.length != widget.trends.length) {
      _trendLinks = List.generate(widget.trends.length, (_) => LayerLink());
    }
  }

  @override
  /// Builds the trend line chart widget
  Widget build(BuildContext context) {
    if (widget.trends.isEmpty) return const SizedBox.shrink();

    final reversedTrends = widget.trends.reversed.toList();

    return Section(
      title: 'Trends',
      children: [
        const SizedBox(height: 8),
        _buildChart(context, reversedTrends),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildLegendItem(context, 'Score', scoreYellow),
            const SizedBox(width: 16),
            _buildLegendItem(context, 'Viewers', scoreBlue),
            const SizedBox(width: 16),
            _buildLegendItem(context, 'Popularity', scorePurple),
          ],
        ),
      ],
    );
  }

  /// Builds a single legend item with a color dot and label
  Widget _buildLegendItem(BuildContext context, String label, Color color) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(color: textTitle, fontSize: fontCaption(context)),
        ),
      ],
    );
  }

  /// Builds the main chart area
  Widget _buildChart(BuildContext context, List<MediaTrend> trends) {
    if (trends.isEmpty) return const SizedBox.shrink();

    final firstDate = trends.first.date;
    final lastDate = trends.last.date;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        const height = 160.0;

        return Column(
          children: [
            Stack(
              children: [
                SizedBox(
                  height: height,
                  width: width,
                  child: Container(
                    decoration: BoxDecoration(
                      color: textPrimary.withValues(alpha: 0.02),
                      borderRadius: BorderRadius.circular(8),
                      border: Border(
                        top: BorderSide(
                          color: textPrimary.withValues(alpha: 0.05),
                        ),
                        bottom: BorderSide(
                          color: textPrimary.withValues(alpha: 0.05),
                        ),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: _TrendLinePainter(trends: trends),
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: List.generate(trends.length, (index) {
                        return Expanded(
                          child: CompositedTransformTarget(
                            link: _trendLinks[index],
                            child: Builder(
                              builder: (localContext) => GestureDetector(
                                onTap: () => _showTrendTooltip(
                                  localContext,
                                  index,
                                  trends[index],
                                ),
                                behavior: HitTestBehavior.opaque,
                                child: const SizedBox.expand(),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatDate(firstDate),
                  style: TextStyle(
                    color: textMuted,
                    fontSize: fontMini(context),
                  ),
                ),
                Text(
                  _formatDate(lastDate),
                  style: TextStyle(
                    color: textMuted,
                    fontSize: fontMini(context),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  /// Shows a tooltip with detailed trend information at a specific point
  void _showTrendTooltip(BuildContext context, int index, MediaTrend node) {
    final date = node.date;
    final score = node.averageScore.toDouble();
    final viewers = node.inProgress;
    final popularity = node.popularity;

    StatTooltip.show(
      context: context,
      link: _trendLinks[index],
      width: 200,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _formatDate(date),
            style: TextStyle(
              color: textPrimary,
              fontSize: fontMedium(context),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Table(
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            columnWidths: const {
              0: FixedColumnWidth(20),
              1: FlexColumnWidth(),
              2: IntrinsicColumnWidth(),
            },
            children: [
              _buildTrendTooltipRow(
                context,
                'Score',
                (score / 10).toStringAsFixed(1),
                scoreYellow,
              ),
              _buildTrendTooltipRow(
                context,
                'Viewers',
                viewers.toString(),
                scoreBlue,
              ),
              _buildTrendTooltipRow(
                context,
                'Popularity',
                popularity.toString(),
                scorePurple,
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Builds a row for the trend tooltip table
  TableRow _buildTrendTooltipRow(
    BuildContext context,
    String label,
    String value,
    Color color,
  ) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: textSecondary,
            fontSize: fontParagraph(context),
          ),
        ),
        Text(
          value,
          textAlign: TextAlign.right,
          style: TextStyle(
            color: textPrimary,
            fontSize: fontParagraph(context),
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  /// Formats a timestamp into a readable date string
  String _formatDate(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    return _dateFormat.format(date);
  }
}

/// Painter for drawing the trend lines on the canvas
class _TrendLinePainter extends CustomPainter {
  final List<MediaTrend> trends;

  _TrendLinePainter({required this.trends});

  @override
  void paint(Canvas canvas, Size size) {
    if (trends.length < 2) return;

    final gridPaint = Paint()
      ..color = textPrimary.withValues(alpha: 0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    const int horizontalLines = 4;
    for (int i = 1; i < horizontalLines; i++) {
      final double y = size.height * (i / horizontalLines);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final scores = trends.map((n) => n.averageScore.toDouble()).toList();
    final viewers = trends.map((n) => n.inProgress.toDouble()).toList();
    final popularity = trends.map((n) => n.popularity.toDouble()).toList();

    _drawLine(
      canvas,
      size,
      scores,
      [scoreYellow, scoreYellowDark],
      forcedMin: 0,
      forcedMax: 100.0,
    );
    _drawLine(canvas, size, viewers, [
      scoreBlue,
      scoreBlueDark,
    ], useExpScale: true);
    _drawLine(canvas, size, popularity, [
      scorePurple,
      scorePurpleDark,
    ], useExpScale: true);
  }

  /// Draws a single line for a set of values
  void _drawLine(
    Canvas canvas,
    Size size,
    List<double> values,
    List<Color> gradientColors, {
    double? forcedMin,
    double? forcedMax,
    bool useExpScale = false,
  }) {
    const verticalPadding = 12.0;
    final drawableHeight = size.height - (verticalPadding * 2);

    final topColor = gradientColors[0];
    final bottomColor = gradientColors[1];

    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [topColor, bottomColor],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final double maxVal = forcedMax ?? (values.reduce((a, b) => a > b ? a : b));
    final double minVal = forcedMin ?? 0.0;

    double scale(double v) {
      if (maxVal <= minVal) return 0.5;
      final double normalized =
          (v - minVal).clamp(0.0, maxVal - minVal) / (maxVal - minVal);

      if (useExpScale) {
        return math.pow(normalized, 20).toDouble();
      }
      return normalized;
    }

    final path = Path();
    for (int i = 0; i < values.length; i++) {
      final double x = size.width * (i / (values.length - 1));
      final double y =
          verticalPadding + drawableHeight * (1.0 - scale(values[i]));

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);

    final dotPaint = Paint()
      ..color = topColor
      ..style = PaintingStyle.fill;

    for (int i = 0; i < values.length; i++) {
      final double x = size.width * (i / (values.length - 1));
      final double y =
          verticalPadding + drawableHeight * (1.0 - scale(values[i]));
      canvas.drawCircle(Offset(x, y), 3, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _TrendLinePainter oldDelegate) =>
      oldDelegate.trends != trends;
}

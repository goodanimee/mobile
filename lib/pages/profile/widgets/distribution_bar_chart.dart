import 'dart:math' as math;

import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/theme.dart';

/// Metric mode plotted by [DistributionBarChart].
enum DistributionMetric {
  /// Number of titles per bucket.
  titles,

  /// Hours watched (anime) or chapters read (manga) per bucket.
  timeSpent,

  /// Normalized mean score (0-10 scale) per bucket.
  score,
}

/// Normalized data point for a single bar in [DistributionBarChart].
class DistributionBucket {
  /// Bottom axis label for the bar.
  final String label;

  /// Title count in this bucket.
  final int count;

  /// Hours watched (anime) or chapters read (manga).
  final double secondaryValue;

  /// Raw mean score (0-100 scale) before normalization.
  final double meanScore;

  /// Creates a [DistributionBucket].
  const DistributionBucket({
    required this.label,
    required this.count,
    required this.secondaryValue,
    this.meanScore = 0,
  });
}

/// Reusable bar distribution chart with metric toggles and optional horizontal scrolling.
class DistributionBarChart extends StatefulWidget {
  /// Section header title.
  final String title;

  /// Ordered distribution buckets to plot.
  final List<DistributionBucket> buckets;

  /// Whether rendering anime (`true`) or manga (`false`) labels.
  final bool isAnime;

  /// Whether the `Score` metric toggle is shown.
  final bool showScoreMetric;

  /// Font size of bottom axis bucket labels.
  final double labelFontSize;

  /// Bucket count above which bars scroll horizontally instead of compressing.
  final int? scrollableThreshold;

  /// Creates a [DistributionBarChart].
  const DistributionBarChart({
    super.key,
    required this.title,
    required this.buckets,
    required this.isAnime,
    this.showScoreMetric = true,
    this.labelFontSize = 10.0,
    this.scrollableThreshold,
  });

  /// Creates a score histogram chart from raw [scores].
  factory DistributionBarChart.score({
    Key? key,
    required List<UserScoreStat> scores,
    required bool isAnime,
  }) {
    final histogram = StatisticsMathUtils.computeScoreHistogram(scores);
    return DistributionBarChart(
      key: key,
      title: 'Score Distribution',
      isAnime: isAnime,
      showScoreMetric: false,
      labelFontSize: 11.0,
      buckets: [
        for (final s in histogram)
          DistributionBucket(
            label: s.score.toString(),
            count: s.count,
            secondaryValue: isAnime
                ? (s.minutesWatched / 60.0)
                : s.chaptersRead.toDouble(),
          ),
      ],
    );
  }

  /// Creates an episode or chapter length distribution chart from [lengths].
  factory DistributionBarChart.length({
    Key? key,
    required List<UserLengthStat> lengths,
    required bool isAnime,
  }) {
    final sorted = StatisticsMathUtils.sortLengthBuckets(lengths);
    return DistributionBarChart(
      key: key,
      title: isAnime
          ? 'Episode Count Distribution'
          : 'Chapter Count Distribution',
      isAnime: isAnime,
      buckets: [
        for (final l in sorted)
          DistributionBucket(
            label: l.length,
            count: l.count,
            secondaryValue: isAnime
                ? (l.minutesWatched / 60.0)
                : l.chaptersRead.toDouble(),
            meanScore: l.meanScore,
          ),
      ],
    );
  }

  /// Creates a chronological release year distribution chart from [releaseYears].
  factory DistributionBarChart.releaseYear({
    Key? key,
    required List<UserReleaseYearStat> releaseYears,
    required bool isAnime,
  }) {
    final sorted = StatisticsMathUtils.sortChronologicalYears(releaseYears);
    return DistributionBarChart(
      key: key,
      title: 'Release Year Distribution',
      isAnime: isAnime,
      scrollableThreshold: 10,
      buckets: [
        for (final y in sorted)
          DistributionBucket(
            label: y.releaseYear.toString(),
            count: y.count,
            secondaryValue: isAnime
                ? (y.minutesWatched / 60.0)
                : y.chaptersRead.toDouble(),
            meanScore: y.meanScore,
          ),
      ],
    );
  }

  @override
  State<DistributionBarChart> createState() => _DistributionBarChartState();
}

class _DistributionBarChartState extends State<DistributionBarChart> {
  DistributionMetric _activeMetric = DistributionMetric.titles;

  DistributionMetric get _effectiveMetric =>
      (!widget.showScoreMetric && _activeMetric == DistributionMetric.score)
      ? DistributionMetric.titles
      : _activeMetric;

  @override
  Widget build(BuildContext context) {
    final hasData =
        widget.buckets.isNotEmpty && widget.buckets.any((b) => b.count > 0);
    if (!hasData) {
      return const SizedBox.shrink();
    }

    final trailingToggle = Container(
      decoration: BoxDecoration(
        color: hoverBgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cardBorderColor),
      ),
      padding: const EdgeInsets.all(2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildTogglePill('Titles', DistributionMetric.titles),
          _buildTogglePill(
            widget.isAnime ? 'Hours' : 'Chapters',
            DistributionMetric.timeSpent,
          ),
          if (widget.showScoreMetric)
            _buildTogglePill('Score', DistributionMetric.score),
        ],
      ),
    );

    return Section(
      title: widget.title,
      trailing: trailingToggle,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          decoration: BoxDecoration(
            color: hoverBgColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: cardBorderColor),
          ),
          child: _buildChart(),
        ),
      ],
    );
  }

  Widget _buildTogglePill(String label, DistributionMetric metric) {
    final isActive = _effectiveMetric == metric;
    return GestureDetector(
      onTap: () => setState(() => _activeMetric = metric),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isActive
              ? paletteBlue.withValues(alpha: 0.25)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? borderColor : textSecondary,
            fontSize: 11,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _buildChart() {
    final metric = _effectiveMetric;
    final buckets = widget.buckets;
    final values = [
      for (final b in buckets)
        switch (metric) {
          DistributionMetric.titles => b.count.toDouble(),
          DistributionMetric.timeSpent => b.secondaryValue,
          DistributionMetric.score => StatisticsMathUtils.normalizeScore(
            b.meanScore,
          ),
        },
    ];
    final maxVal = metric == DistributionMetric.score
        ? 10.0
        : values.fold<double>(0.0, math.max);

    final bars = List.generate(buckets.length, (index) {
      final bucket = buckets[index];
      final val = values[index];
      final ratio = maxVal > 0 ? (val / maxVal).clamp(0.0, 1.0) : 0.0;

      String displayVal = '';
      if (val > 0) {
        displayVal = switch (metric) {
          DistributionMetric.titles => bucket.count.toString(),
          DistributionMetric.timeSpent =>
            widget.isAnime
                ? (val < 10 ? val.toStringAsFixed(1) : val.toStringAsFixed(0))
                : val.round().toString(),
          DistributionMetric.score => val.toStringAsFixed(1),
        };
      }

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            SizedBox(
              height: 16,
              child: Text(
                displayVal,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: textMuted,
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(4),
                ),
                alignment: Alignment.bottomCenter,
                child: FractionallySizedBox(
                  heightFactor: ratio > 0 ? ratio : 0.02,
                  widthFactor: 1.0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: ratio > 0
                          ? borderColor
                          : Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              bucket.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: ratio > 0 ? textPrimary : textMuted,
                fontSize: widget.labelFontSize,
                fontWeight: ratio > 0 ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      );
    });

    final threshold = widget.scrollableThreshold;
    if (threshold == null || buckets.length <= threshold) {
      return SizedBox(
        height: 160,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [for (final bar in bars) Expanded(child: bar)],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final barWidth = math.max(38.0, availableWidth / buckets.length);
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: availableWidth),
            child: SizedBox(
              height: 160,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final bar in bars) SizedBox(width: barWidth, child: bar),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/theme.dart';
import '../widgets/ranking_pill.dart';
import '../widgets/score_histogram.dart';
import '../widgets/stat_tooltip.dart';
import '../widgets/status_distribution_bar.dart';
import '../widgets/trend_line_chart.dart';

/// A tab displaying ranking and statistical information for a media item
class MediaRankingsTab extends StatefulWidget {
  /// The media data
  final Media media;

  /// Creates a media rankings tab
  const MediaRankingsTab({super.key, required this.media});

  @override
  State<MediaRankingsTab> createState() => _MediaRankingsTabState();
}

/// State for MediaRankingsTab
class _MediaRankingsTabState extends State<MediaRankingsTab> {
  @override
  void dispose() {
    StatTooltip.hide();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rawRankings = widget.media.rankings;
    final rankings = _sortRankings(List<MediaRank>.from(rawRankings));

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (rankings.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(40),
              child: Text(
                'No rankings available',
                style: TextStyle(
                  color: textMuted,
                  fontSize: fontLarge(context),
                ),
              ),
            ),
          )
        else
          ...rankings.map((ranking) => RankingPill(ranking: ranking)),
        const SizedBox(height: 16),
        _buildStatsSection(context),
        const SizedBox(height: 8),
        _buildTrendsSection(context),
      ],
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: content,
    );
  }

  /// Sorts rankings based on type and time scope
  List<MediaRank> _sortRankings(List<MediaRank> rankings) {
    rankings.sort((a, b) {
      int getWeight(MediaRank ranking) {
        int weight = 0;
        final type = ranking.type.toUpperCase();

        if (type == 'RATED') {
          weight += 1000;
        } else if (type == 'POPULAR') {
          weight += 500;
        }

        if (ranking.allTime) {
          weight += 100;
        } else if (ranking.season.isEmpty && ranking.year > 0) {
          weight += 50;
        } else if (ranking.season.isNotEmpty && ranking.year > 0) {
          weight += 10;
        }

        return weight;
      }

      return getWeight(b).compareTo(getWeight(a));
    });
    return rankings;
  }

  /// Builds the statistical charts section
  Widget _buildStatsSection(BuildContext context) {
    final stats = widget.media.stats;

    return Section(
      title: 'Stats',
      children: [
        const SizedBox(height: 16),
        ScoreHistogram(distribution: stats?.scoreDistribution ?? const []),
        const SizedBox(height: 16),
        StatusDistributionBar(
          distribution: stats?.statusDistribution ?? const [],
          isManga: widget.media.type == 'MANGA',
        ),
      ],
    );
  }

  /// Builds the trend line chart section
  Widget _buildTrendsSection(BuildContext context) {
    final trendsNodes = widget.media.trends?.nodes ?? const <MediaTrend>[];

    if (trendsNodes.isEmpty) return const SizedBox.shrink();

    return TrendLineChart(trends: trendsNodes);
  }
}

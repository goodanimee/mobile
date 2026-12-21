import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/theme.dart';

/// Renders visual breakdowns for list statuses and media formats.
class StatusFormatBreakdown extends StatelessWidget {
  /// Status statistics entries.
  final List<UserStatusStat> statuses;

  /// Format statistics entries.
  final List<UserFormatStat> formats;

  /// Whether rendering anime (true) or manga (false).
  final bool isAnime;

  /// Creates a status and format breakdown widget.
  const StatusFormatBreakdown({
    super.key,
    required this.statuses,
    required this.formats,
    required this.isAnime,
  });

  /// Builds the status and format breakdown sections.
  @override
  Widget build(BuildContext context) {
    final statusSegments = [
      for (final s in statuses)
        if (s.count > 0)
          _BarSegment(
            label: _formatStatusLabel(s.status, isAnime),
            count: s.count,
            color: _statusColor(s.status),
          ),
    ];
    final formatSegments = [
      for (final f in formats)
        if (f.count > 0)
          _BarSegment(
            label: _formatName(f.format),
            count: f.count,
            color: _formatColor(f.format),
          ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDistributionSection(
          title: 'Status Distribution',
          segments: statusSegments,
        ),
        _buildDistributionSection(
          title: 'Format Distribution',
          segments: formatSegments,
        ),
      ],
    );
  }

  Widget _buildDistributionSection({
    required String title,
    required List<_BarSegment> segments,
  }) {
    final total = segments.fold<int>(0, (sum, seg) => sum + seg.count);
    if (total == 0) {
      return const SizedBox.shrink();
    }

    return Section(
      title: title,
      children: [
        Builder(
          builder: (context) => Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: hoverBgColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: cardBorderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSegmentedBar(segments: segments, total: total),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    for (final seg in segments)
                      _buildLegendItem(
                        context: context,
                        color: seg.color,
                        label: seg.label,
                        value:
                            '${seg.count} (${StatisticsMathUtils.calculatePercentage(seg.count, total).toStringAsFixed(0)}%)',
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSegmentedBar({
    required List<_BarSegment> segments,
    required int total,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: SizedBox(
        height: 12,
        child: Row(
          children: segments.map((seg) {
            return Expanded(
              flex: seg.count,
              child: Container(color: seg.color),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildLegendItem({
    required BuildContext context,
    required Color color,
    required String label,
    required String value,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: textPrimary,
            fontSize: fontSmall(context),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          value,
          style: TextStyle(color: textSecondary, fontSize: fontMini(context)),
        ),
      ],
    );
  }

  static Color _statusColor(String status) {
    return switch (status.toUpperCase()) {
      'COMPLETED' => chartStatusCompleted,
      'CURRENT' => borderColor,
      'PLANNING' => chartStatusPlanning,
      'PAUSED' => chartStatusPaused,
      'DROPPED' => chartStatusDropped,
      'REPEATING' => chartStatusRepeating,
      _ => chartStatusOther,
    };
  }

  static String _formatStatusLabel(String status, bool isAnime) {
    return switch (status.toUpperCase()) {
      'CURRENT' => isAnime ? 'Watching' : 'Reading',
      'COMPLETED' => 'Completed',
      'PLANNING' => 'Planning',
      'PAUSED' => 'Paused',
      'DROPPED' => 'Dropped',
      'REPEATING' => isAnime ? 'Rewatching' : 'Rereading',
      _ => status,
    };
  }

  static Color _formatColor(String format) {
    return switch (format.toUpperCase()) {
      'TV' => chartFormatTv,
      'TV_SHORT' => chartFormatTvShort,
      'MOVIE' => chartFormatMovie,
      'SPECIAL' => chartFormatSpecial,
      'OVA' => chartFormatOva,
      'ONA' => chartFormatOna,
      'MUSIC' => chartFormatMusic,
      'MANGA' => chartFormatManga,
      'NOVEL' => chartFormatNovel,
      'ONE_SHOT' => chartFormatOneShot,
      _ => chartFormatOther,
    };
  }

  static String _formatName(String format) {
    return switch (format.toUpperCase()) {
      'TV' => 'TV',
      'TV_SHORT' => 'TV Short',
      'MOVIE' => 'Movie',
      'SPECIAL' => 'Special',
      'OVA' => 'OVA',
      'ONA' => 'ONA',
      'MUSIC' => 'Music',
      'MANGA' => 'Manga',
      'NOVEL' => 'Light Novel',
      'ONE_SHOT' => 'One Shot',
      _ => format,
    };
  }
}

class _BarSegment {
  final String label;
  final int count;
  final Color color;

  const _BarSegment({
    required this.label,
    required this.count,
    required this.color,
  });
}

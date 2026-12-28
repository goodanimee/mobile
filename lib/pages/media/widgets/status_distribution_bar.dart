import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/theme.dart';
import 'stat_tooltip.dart';

/// A widget displaying a horizontal bar showing the status distribution of an anime
class StatusDistributionBar extends StatefulWidget {
  /// The distribution data
  final List<StatusDistribution> distribution;

  /// Whether this is for a manga
  final bool isManga;

  /// Creates a status distribution bar
  const StatusDistributionBar({
    super.key,
    required this.distribution,
    this.isManga = false,
  });

  @override
  State<StatusDistributionBar> createState() => _StatusDistributionBarState();
}

/// State for StatusDistributionBar
class _StatusDistributionBarState extends State<StatusDistributionBar> {
  final LayerLink _statusLink = LayerLink();

  @override
  /// Builds the status distribution bar widget
  Widget build(BuildContext context) {
    if (widget.distribution.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Status Distribution',
              style: TextStyle(
                color: textSecondary,
                fontSize: fontParagraph(context),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(LucideIcons.badgeInfo, size: 12, color: textHint),
            const SizedBox(width: 4),
            Text(
              'Tap for details',
              style: TextStyle(color: textMuted, fontSize: fontMicro(context)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        CompositedTransformTarget(
          link: _statusLink,
          child: Builder(
            builder: (localContext) => GestureDetector(
              onTap: () =>
                  _showStatusTooltip(localContext, widget.distribution),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: SizedBox(
                  height: 8,
                  child: Row(
                    children: (() {
                      final validItems = widget.distribution
                          .where((item) => item.amount > 0)
                          .toList();
                      return validItems.asMap().entries.map((entry) {
                        final isLast = entry.key == validItems.length - 1;
                        final item = entry.value;
                        final status = item.status;
                        final amount = item.amount;

                        final gradientColors = _getStatusGradient(status);
                        final leftColor = gradientColors[0];
                        final rightColor = gradientColors[1];

                        return Flexible(
                          flex: amount,
                          child: Container(
                            margin: EdgeInsets.only(right: isLast ? 0 : 3),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [leftColor, rightColor],
                              ),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        );
                      }).toList();
                    })(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Shows a tooltip with detailed status distribution information
  void _showStatusTooltip(
    BuildContext context,
    List<StatusDistribution> distribution,
  ) {
    StatTooltip.show(
      context: context,
      link: _statusLink,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Distribution',
            style: TextStyle(
              color: textPrimary,
              fontSize: fontParagraph(context),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Table(
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            columnWidths: const {
              0: FixedColumnWidth(24),
              1: FlexColumnWidth(),
              2: IntrinsicColumnWidth(),
            },
            children: distribution.map((item) {
              final status = item.status;
              final amount = item.amount;
              return TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _getStatusColor(status),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(
                      _formatStatus(status),
                      style: TextStyle(
                        color: textSecondary,
                        fontSize: fontCaption(context),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(
                      amount.toString(),
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: textPrimary,
                        fontSize: fontCaption(context),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  /// Returns the primary color for a status
  Color _getStatusColor(String status) {
    switch (status) {
      case 'CURRENT':
        return statusWatching;
      case 'COMPLETED':
        return statusCompleted;
      case 'PAUSED':
        return statusPaused;
      case 'DROPPED':
        return statusDropped;
      case 'PLANNING':
        return statusPlanning;
      default:
        return statusOther;
    }
  }

  /// Returns the gradient colors for a status
  List<Color> _getStatusGradient(String status) {
    switch (status) {
      case 'CURRENT':
        return [statusWatching, statusWatchingDark];
      case 'COMPLETED':
        return [statusCompleted, statusCompletedDark];
      case 'PAUSED':
        return [statusPaused, statusPausedDark];
      case 'DROPPED':
        return [statusDropped, statusDroppedDark];
      case 'PLANNING':
        return [statusPlanning, statusPlanningDark];
      default:
        return [statusOther, statusOtherDark];
    }
  }

  /// Formats the status string for display
  String _formatStatus(String status) {
    return MediaListStatus.fromString(
      status,
    ).displayName(isManga: widget.isManga);
  }
}

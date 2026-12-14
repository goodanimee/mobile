import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../theme/theme.dart';
import '../../utils/search_filter_helpers.dart';
import '../common/filter_dropdown.dart';
import '../common/search_filter_button.dart';
import '../panels/range_filter_panel.dart';

/// A row widget containing the Episode/Chapter Count and Duration/Volume filters.
class CountDurationRow extends StatelessWidget {
  /// Horizontal padding for the row.
  final double padding;

  /// Active media type (ANIME or MANGA).
  final String mediaType;

  /// Currently selected minimum count limit.
  final int? countMin;

  /// Currently selected maximum count limit.
  final int? countMax;

  /// Currently selected minimum duration/volume limit.
  final int? durationMin;

  /// Currently selected maximum duration/volume limit.
  final int? durationMax;

  /// Whether the count dropdown is open.
  final bool isCountOpen;

  /// Whether the duration dropdown is open.
  final bool isDurationOpen;

  /// LayerLink for anchoring the count dropdown overlay.
  final LayerLink countLayerLink;

  /// LayerLink for anchoring the duration dropdown overlay.
  final LayerLink durationLayerLink;

  /// Callback to toggle count dropdown.
  final VoidCallback toggleCount;

  /// Callback to toggle duration dropdown.
  final VoidCallback toggleDuration;

  /// Callback when the count range selection changes.
  final void Function(int? min, int? max) onCountChanged;

  /// Callback when the duration range selection changes.
  final void Function(int? min, int? max) onDurationChanged;

  /// Creates a count and duration row.
  const CountDurationRow({
    super.key,
    required this.padding,
    required this.mediaType,
    required this.countMin,
    required this.countMax,
    required this.durationMin,
    required this.durationMax,
    required this.isCountOpen,
    required this.isDurationOpen,
    required this.countLayerLink,
    required this.durationLayerLink,
    required this.toggleCount,
    required this.toggleDuration,
    required this.onCountChanged,
    required this.onDurationChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isAnime = mediaType == 'ANIME';
    final countVisuals = filterButtonVisuals(
      isActive: countMin != null || countMax != null,
      isOpen: isCountOpen,
    );
    final countLabel = formatIntRangeLabel(
      countMin,
      countMax,
      isAnime ? 'Episodes' : 'Chapters',
    );

    final durationVisuals = filterButtonVisuals(
      isActive: durationMin != null || durationMax != null,
      isOpen: isDurationOpen,
    );
    final durationLabel = formatIntRangeLabel(
      durationMin,
      durationMax,
      isAnime ? 'Duration' : 'Volumes',
    );

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: padding),
      child: CompositedTransformTarget(
        link: countLayerLink,
        child: CompositedTransformTarget(
          link: durationLayerLink,
          child: SizedBox(
            width: double.infinity,
            child: Wrap(
              spacing: 8.0,
              runSpacing: 8.0,
              children: [
                FilterDropdown(
                  layerLink: countLayerLink,
                  useAnchorAsTarget: false,
                  isOpen: isCountOpen,
                  onTapOutside: toggleCount,
                  anchor: SearchFilterButton(
                    label: countLabel,
                    onTap: toggleCount,
                    icon: isAnime
                        ? LucideIcons.tvMinimalPlay
                        : LucideIcons.bookOpen,
                    iconColor: countVisuals.iconColor,
                    backgroundColor: countVisuals.backgroundColor,
                    borderColor: countVisuals.borderColor,
                    textColor: textPrimary,
                  ),
                  menu: RangeFilterPanel(
                    title: isAnime ? 'Episode Range' : 'Chapter Range',
                    minLabel: isAnime ? 'Min Episodes' : 'Min Chapters',
                    maxLabel: isAnime ? 'Max Episodes' : 'Max Chapters',
                    minLimit: 0,
                    maxLimit: 500,
                    selectedMin: countMin?.toDouble(),
                    selectedMax: countMax?.toDouble(),
                    divisions: 500,
                    isDecimal: false,
                    onChanged: (min, max) {
                      final intMin = min?.round();
                      final intMax = max?.round();
                      if (intMin == 0 && intMax == 500) {
                        onCountChanged(null, null);
                      } else {
                        onCountChanged(intMin, intMax);
                      }
                    },
                  ),
                ),
                FilterDropdown(
                  layerLink: durationLayerLink,
                  useAnchorAsTarget: false,
                  isOpen: isDurationOpen,
                  onTapOutside: toggleDuration,
                  anchor: SearchFilterButton(
                    label: durationLabel,
                    onTap: toggleDuration,
                    icon: isAnime ? LucideIcons.clock : LucideIcons.bookCopy,
                    iconColor: durationVisuals.iconColor,
                    backgroundColor: durationVisuals.backgroundColor,
                    borderColor: durationVisuals.borderColor,
                    textColor: textPrimary,
                  ),
                  menu: RangeFilterPanel(
                    title: isAnime ? 'Duration Range' : 'Volume Range',
                    minLabel: isAnime ? 'Min Duration (mins)' : 'Min Volumes',
                    maxLabel: isAnime ? 'Max Duration (mins)' : 'Max Volumes',
                    minLimit: 0,
                    maxLimit: 200,
                    selectedMin: durationMin?.toDouble(),
                    selectedMax: durationMax?.toDouble(),
                    divisions: 200,
                    isDecimal: false,
                    onChanged: (min, max) {
                      final intMin = min?.round();
                      final intMax = max?.round();
                      if (intMin == 0 && intMax == 200) {
                        onDurationChanged(null, null);
                      } else {
                        onDurationChanged(intMin, intMax);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

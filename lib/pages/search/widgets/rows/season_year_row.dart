import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../theme/theme.dart';
import '../../utils/search_filter_helpers.dart';
import '../common/filter_dropdown.dart';
import '../common/search_filter_button.dart';
import '../panels/option_filter_panels.dart';
import '../panels/range_filter_panel.dart';

/// A row widget containing the Season (for anime) and Year filters.
class SeasonYearRow extends StatelessWidget {
  /// Horizontal padding for the row.
  final double padding;

  /// Whether to include the Season filter button alongside Year.
  final bool showSeason;

  /// Currently selected season.
  final String? season;

  /// Currently selected minimum year.
  final int? startYearMin;

  /// Currently selected maximum year.
  final int? startYearMax;

  /// Whether the season dropdown is open.
  final bool isSeasonOpen;

  /// Whether the year dropdown is open.
  final bool isYearOpen;

  /// LayerLink for anchoring the season dropdown overlay.
  final LayerLink seasonLayerLink;

  /// LayerLink for anchoring the year dropdown overlay.
  final LayerLink yearLayerLink;

  /// Callback to toggle season dropdown.
  final VoidCallback toggleSeason;

  /// Callback to toggle year dropdown.
  final VoidCallback toggleYear;

  /// Callback when the season selection changes.
  final ValueChanged<String?> onSeasonChanged;

  /// Callback when the year range selection changes.
  final void Function(int? min, int? max) onYearChanged;

  /// Creates a season and year row.
  const SeasonYearRow({
    super.key,
    required this.padding,
    this.showSeason = true,
    required this.season,
    required this.startYearMin,
    required this.startYearMax,
    required this.isSeasonOpen,
    required this.isYearOpen,
    required this.seasonLayerLink,
    required this.yearLayerLink,
    required this.toggleSeason,
    required this.toggleYear,
    required this.onSeasonChanged,
    required this.onYearChanged,
  });

  @override
  Widget build(BuildContext context) {
    final hasSeason = season != null;
    final seasonVisuals = filterButtonVisuals(
      isActive: hasSeason,
      isOpen: isSeasonOpen,
    );
    final seasonLabel = hasSeason ? season! : 'Season';
    final IconData? seasonIcon = hasSeason ? mediaSeasonIcon(season!) : null;

    final hasYear = startYearMin != null || startYearMax != null;
    final yearVisuals = filterButtonVisuals(
      isActive: hasYear,
      isOpen: isYearOpen,
    );
    final yearLabel = formatIntRangeLabel(startYearMin, startYearMax, 'Year');
    final int currentYearLimit = DateTime.now().year + 1;

    Widget content = CompositedTransformTarget(
      link: yearLayerLink,
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          spacing: 8.0,
          runSpacing: 8.0,
          children: [
            if (showSeason)
              FilterDropdown(
                layerLink: seasonLayerLink,
                useAnchorAsTarget: false,
                isOpen: isSeasonOpen,
                onTapOutside: toggleSeason,
                anchor: SearchFilterButton(
                  label: seasonLabel,
                  onTap: toggleSeason,
                  icon: seasonIcon,
                  iconColor: hasSeason
                      ? seasonVisuals.iconColor
                      : Colors.transparent,
                  backgroundColor: seasonVisuals.backgroundColor,
                  borderColor: seasonVisuals.borderColor,
                  textColor: textPrimary,
                ),
                menu: SingleSelectFilterPanel.season(
                  selectedSeason: season,
                  onChanged: onSeasonChanged,
                ),
              ),
            FilterDropdown(
              layerLink: yearLayerLink,
              useAnchorAsTarget: false,
              isOpen: isYearOpen,
              onTapOutside: toggleYear,
              anchor: SearchFilterButton(
                label: yearLabel,
                onTap: toggleYear,
                icon: LucideIcons.calendarDays,
                iconColor: yearVisuals.iconColor,
                backgroundColor: yearVisuals.backgroundColor,
                borderColor: yearVisuals.borderColor,
                textColor: textPrimary,
              ),
              menu: RangeFilterPanel(
                title: 'Year Range',
                minLabel: 'Min Year',
                maxLabel: 'Max Year',
                minLimit: 1917.0,
                maxLimit: currentYearLimit.toDouble(),
                selectedMin: startYearMin?.toDouble(),
                selectedMax: startYearMax?.toDouble(),
                divisions: currentYearLimit - 1917,
                isDecimal: false,
                onChanged: (min, max) =>
                    onYearChanged(min?.round(), max?.round()),
              ),
            ),
          ],
        ),
      ),
    );

    if (showSeason) {
      content = CompositedTransformTarget(
        link: seasonLayerLink,
        child: content,
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: padding),
      child: content,
    );
  }
}

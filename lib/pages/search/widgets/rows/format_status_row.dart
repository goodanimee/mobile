import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../theme/theme.dart';
import '../../utils/search_filter_helpers.dart';
import '../common/filter_dropdown.dart';
import '../common/search_filter_button.dart';
import '../panels/option_filter_panels.dart';
import '../panels/range_filter_panel.dart';

/// A row widget containing the Format, Status, onList, and Score filters.
class FormatStatusRow extends StatelessWidget {
  /// Horizontal padding for the row.
  final double padding;

  /// Active formats selection.
  final Map<String, bool?> formats;

  /// Allowed formats for the current search type.
  final List<String> allowedFormats;

  /// Selected media release status.
  final String? status;

  /// Personalized listing filter status.
  final bool? onList;

  /// Current minimum score range value.
  final double? scoreMin;

  /// Current maximum score range value.
  final double? scoreMax;

  /// Whether the Format dropdown is open.
  final bool isFormatOpen;

  /// Whether the Status dropdown is open.
  final bool isStatusOpen;

  /// Whether the Score dropdown is open.
  final bool isScoreOpen;

  /// LayerLink for anchoring the Format dropdown overlay.
  final LayerLink formatLayerLink;

  /// LayerLink for anchoring the Status dropdown overlay.
  final LayerLink statusLayerLink;

  /// LayerLink for anchoring the Score dropdown overlay.
  final LayerLink scoreLayerLink;

  /// Callback to toggle the Format dropdown visibility.
  final VoidCallback toggleFormat;

  /// Callback to toggle the Status dropdown visibility.
  final VoidCallback toggleStatus;

  /// Callback to toggle the Score dropdown visibility.
  final VoidCallback toggleScore;

  /// Callback when a format inclusion/exclusion state changes.
  final void Function(String key, bool? state) onFormatChanged;

  /// Callback when the status selection changes.
  final ValueChanged<String?> onStatusChanged;

  /// Callback when the onList filter state changes.
  final ValueChanged<bool?> onOnListChanged;

  /// Callback when the score range selection changes.
  final void Function(double? min, double? max) onScoreChanged;

  /// Creates a format and status row.
  const FormatStatusRow({
    super.key,
    required this.padding,
    required this.formats,
    required this.allowedFormats,
    required this.status,
    required this.onList,
    required this.scoreMin,
    required this.scoreMax,
    required this.isFormatOpen,
    required this.isStatusOpen,
    required this.isScoreOpen,
    required this.formatLayerLink,
    required this.statusLayerLink,
    required this.scoreLayerLink,
    required this.toggleFormat,
    required this.toggleStatus,
    required this.toggleScore,
    required this.onFormatChanged,
    required this.onStatusChanged,
    required this.onOnListChanged,
    required this.onScoreChanged,
  });

  @override
  Widget build(BuildContext context) {
    final formatSummary = summarizeTriStateEntries<String>(
      entries: formats.entries.where((e) => allowedFormats.contains(e.key)),
      defaultLabel: 'Format',
      singleLabelBuilder: formatFilterEnumLabel,
      singleIconBuilder: (key, _) => mediaFormatIcon(key),
      isOpen: isFormatOpen,
    );

    final hasStatus = status != null;
    final statusVisuals = filterButtonVisuals(
      isActive: hasStatus,
      isOpen: isStatusOpen,
    );
    final statusLabel = hasStatus ? formatFilterEnumLabel(status!) : 'Status';
    final IconData? statusIcon = hasStatus ? mediaStatusIcon(status!) : null;

    final hasScore = scoreMin != null || scoreMax != null;
    final scoreVisuals = filterButtonVisuals(
      isActive: hasScore,
      isOpen: isScoreOpen,
    );
    final scoreLabel = formatDoubleRangeLabel(scoreMin, scoreMax, 'Score');

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: padding),
      child: CompositedTransformTarget(
        link: formatLayerLink,
        child: CompositedTransformTarget(
          link: statusLayerLink,
          child: CompositedTransformTarget(
            link: scoreLayerLink,
            child: SizedBox(
              width: double.infinity,
              child: Wrap(
                spacing: 8.0,
                runSpacing: 8.0,
                children: [
                  FilterDropdown(
                    layerLink: formatLayerLink,
                    useAnchorAsTarget: false,
                    isOpen: isFormatOpen,
                    onTapOutside: toggleFormat,
                    anchor: SearchFilterButton(
                      label: formatSummary.label,
                      onTap: toggleFormat,
                      icon: formatSummary.icon,
                      iconColor: formatSummary.iconColor,
                      backgroundColor: formatSummary.backgroundColor,
                      borderColor: formatSummary.borderColor,
                      textColor: textPrimary,
                      badge: formatSummary.badge,
                    ),
                    menu: FormatFilterPanel(
                      formats: formats,
                      allowedFormats: allowedFormats,
                      onChanged: onFormatChanged,
                    ),
                  ),
                  FilterDropdown(
                    layerLink: statusLayerLink,
                    useAnchorAsTarget: false,
                    isOpen: isStatusOpen,
                    onTapOutside: toggleStatus,
                    anchor: SearchFilterButton(
                      label: statusLabel,
                      onTap: toggleStatus,
                      icon: statusIcon,
                      iconColor: hasStatus
                          ? statusVisuals.iconColor
                          : Colors.transparent,
                      backgroundColor: statusVisuals.backgroundColor,
                      borderColor: statusVisuals.borderColor,
                      textColor: textPrimary,
                    ),
                    menu: SingleSelectFilterPanel.status(
                      selectedStatus: status,
                      onChanged: onStatusChanged,
                    ),
                  ),
                  _buildOnListButton(),
                  FilterDropdown(
                    layerLink: scoreLayerLink,
                    useAnchorAsTarget: false,
                    isOpen: isScoreOpen,
                    onTapOutside: toggleScore,
                    anchor: SearchFilterButton(
                      label: scoreLabel,
                      onTap: toggleScore,
                      icon: LucideIcons.star,
                      iconColor: scoreVisuals.iconColor,
                      backgroundColor: scoreVisuals.backgroundColor,
                      borderColor: scoreVisuals.borderColor,
                      textColor: textPrimary,
                    ),
                    menu: RangeFilterPanel(
                      title: 'Score Range',
                      minLabel: 'Min Score',
                      maxLabel: 'Max Score',
                      minLimit: 0.0,
                      maxLimit: 10.0,
                      selectedMin: scoreMin,
                      selectedMax: scoreMax,
                      divisions: 100,
                      isDecimal: true,
                      onChanged: onScoreChanged,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOnListButton() {
    final Color bg;
    final Color border;
    final IconData? icon;
    final Color iconColor;

    if (onList == null) {
      bg = Colors.transparent;
      border = cardBorderColor;
      icon = null;
      iconColor = Colors.transparent;
    } else if (onList == true) {
      bg = paletteGreen.withValues(alpha: 0.15);
      border = paletteGreen;
      icon = LucideIcons.circleCheck;
      iconColor = paletteGreen;
    } else {
      bg = paletteRed.withValues(alpha: 0.15);
      border = paletteRed;
      icon = LucideIcons.circleX;
      iconColor = paletteRed;
    }

    return SearchFilterButton(
      label: 'On my lists',
      onTap: () => onOnListChanged(nextTriState(onList)),
      icon: icon,
      iconColor: iconColor,
      backgroundColor: bg,
      borderColor: border,
      textColor: textPrimary,
    );
  }
}

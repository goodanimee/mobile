import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../theme/theme.dart';
import '../../utils/search_filter_helpers.dart';

/// The selection dropdown panel for advanced format filters.
class FormatFilterPanel extends StatelessWidget {
  /// Current map of format states.
  final Map<String, bool?> formats;

  /// List of format keys that are allowed for this search type.
  final List<String> allowedFormats;

  /// Callback when a format chip state changes.
  final void Function(String key, bool? state) onChanged;

  /// Creates a format filter panel.
  const FormatFilterPanel({
    super.key,
    required this.formats,
    required this.allowedFormats,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: surfaceElevated,
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: cardBorderColor),
      ),
      padding: EdgeInsets.all(getResponsiveSize(context, 12.0)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < allowedFormats.length; i++) ...[
            if (i > 0)
              const Divider(
                color: cardBorderColor,
                height: 1.0,
                thickness: 1.0,
              ),
            _buildOption(context, allowedFormats[i]),
          ],
        ],
      ),
    );
  }

  Widget _buildOption(BuildContext context, String key) {
    final state = formats[key];
    final double paddingVal = getResponsiveSize(context, 12.0);

    final Color bg;
    final Color border;
    final Color iconColor;
    final Color textColor;
    final FontWeight fontWeight;
    final IconData? rightIcon;
    final Color rightIconColor;

    if (state == null) {
      bg = Colors.transparent;
      border = Colors.transparent;
      iconColor = textMuted;
      textColor = textMuted;
      fontWeight = FontWeight.normal;
      rightIcon = null;
      rightIconColor = Colors.transparent;
    } else if (state == true) {
      bg = paletteGreen.withValues(alpha: 0.1);
      border = paletteGreen.withValues(alpha: 0.3);
      iconColor = paletteGreen;
      textColor = textPrimary;
      fontWeight = FontWeight.bold;
      rightIcon = LucideIcons.circleCheck;
      rightIconColor = paletteGreen;
    } else {
      bg = paletteRed.withValues(alpha: 0.1);
      border = paletteRed.withValues(alpha: 0.3);
      iconColor = paletteRed;
      textColor = textPrimary;
      fontWeight = FontWeight.bold;
      rightIcon = LucideIcons.circleX;
      rightIconColor = paletteRed;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: InkWell(
        onTap: () => onChanged(key, nextTriState(state)),
        borderRadius: BorderRadius.circular(6.0),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: paddingVal,
            vertical: getResponsiveSize(context, 10.0),
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(6.0),
            border: Border.all(color: border),
          ),
          child: Row(
            children: [
              Icon(
                mediaFormatIcon(key),
                color: iconColor,
                size: getResponsiveSize(context, 18.0),
              ),
              const SizedBox(width: 10.0),
              Expanded(
                child: Text(
                  formatFilterEnumLabel(key),
                  style: TextStyle(
                    color: textColor,
                    fontSize: fontBody(context),
                    fontWeight: fontWeight,
                  ),
                ),
              ),
              if (rightIcon != null)
                Icon(
                  rightIcon,
                  color: rightIconColor,
                  size: getResponsiveSize(context, 18.0),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A dropdown panel for selecting a single option from a list of string keys.
class SingleSelectFilterPanel extends StatelessWidget {
  /// Available option keys rendered in order.
  final List<String> options;

  /// Currently selected option key, if any.
  final String? selectedValue;

  /// Callback invoked when an option is toggled.
  final ValueChanged<String?> onChanged;

  /// Resolves the leading icon for an option key.
  final IconData Function(String key) iconBuilder;

  /// Formats the display label for an option key.
  final String Function(String key) labelBuilder;

  /// Creates a single-select dropdown panel.
  const SingleSelectFilterPanel({
    super.key,
    required this.options,
    required this.selectedValue,
    required this.onChanged,
    required this.iconBuilder,
    this.labelBuilder = _defaultLabelBuilder,
  });

  /// Creates a status filter panel with AniList release statuses.
  const SingleSelectFilterPanel.status({
    super.key,
    required String? selectedStatus,
    required this.onChanged,
  }) : options = const [
         'FINISHED',
         'RELEASING',
         'NOT_YET_RELEASED',
         'CANCELLED',
         'HIATUS',
       ],
       selectedValue = selectedStatus,
       iconBuilder = mediaStatusIcon,
       labelBuilder = formatFilterEnumLabel;

  /// Creates a season filter panel with AniList release seasons.
  const SingleSelectFilterPanel.season({
    super.key,
    required String? selectedSeason,
    required this.onChanged,
  }) : options = const ['WINTER', 'SPRING', 'SUMMER', 'FALL'],
       selectedValue = selectedSeason,
       iconBuilder = mediaSeasonIcon,
       labelBuilder = _defaultLabelBuilder;

  static String _defaultLabelBuilder(String key) => key;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: surfaceElevated,
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: cardBorderColor),
      ),
      padding: EdgeInsets.all(getResponsiveSize(context, 12.0)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < options.length; i++) ...[
            if (i > 0)
              const Divider(
                color: cardBorderColor,
                height: 1.0,
                thickness: 1.0,
              ),
            _buildOption(context, options[i]),
          ],
        ],
      ),
    );
  }

  Widget _buildOption(BuildContext context, String key) {
    final isSelected = selectedValue == key;
    final double paddingVal = getResponsiveSize(context, 12.0);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: InkWell(
        onTap: () => onChanged(isSelected ? null : key),
        borderRadius: BorderRadius.circular(6.0),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: paddingVal,
            vertical: getResponsiveSize(context, 10.0),
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? borderColor.withValues(alpha: 0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(6.0),
            border: Border.all(
              color: isSelected
                  ? borderColor.withValues(alpha: 0.3)
                  : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              Icon(
                iconBuilder(key),
                color: isSelected ? borderColor : textMuted,
                size: getResponsiveSize(context, 18.0),
              ),
              const SizedBox(width: 10.0),
              Expanded(
                child: Text(
                  labelBuilder(key),
                  style: TextStyle(
                    color: isSelected ? textPrimary : textMuted,
                    fontSize: fontBody(context),
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ),
              if (isSelected)
                Icon(
                  LucideIcons.check,
                  color: borderColor,
                  size: getResponsiveSize(context, 18.0),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

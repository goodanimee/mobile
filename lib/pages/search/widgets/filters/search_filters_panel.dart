import 'package:goodanime/models/media/media.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../theme/theme.dart';
import '../../utils/search_filter_state.dart';
import '../controls/active_dropdown.dart';
import '../controls/search_filter_button.dart';
import '../controls/search_type_selector.dart';
import 'filter_actions_row.dart';
import 'media_filters.dart';

/// Displays the search type selector, active type filters, and filter actions.
class SearchFiltersPanel extends StatelessWidget {
  /// Horizontal padding value for inner rows.
  final double paddingVal;

  /// Shared filter state.
  final SearchFilterState filterState;

  /// Callback when the search category changes.
  final ValueChanged<String> onSearchTypeChanged;

  /// Animation controlling the collapsible media filter section.
  final Animation<double> filtersAnimation;

  /// Currently open dropdown, if any.
  final ActiveDropdown? activeDropdown;

  /// All available media tags.
  final List<MediaTag> allTags;

  /// Whether the adult content filter row is shown.
  final bool showAdultFilter;

  /// Callback to toggle a dropdown overlay.
  final void Function(ActiveDropdown type) onToggleDropdown;

  /// Callback that executes filter state mutations inside `setState`.
  final void Function(VoidCallback mutate) onUpdateFilter;

  /// Callback when the character/staff birthday filter changes.
  final ValueChanged<bool?>? onBirthdayChanged;

  /// Callback to open the genre selector bottom sheet.
  final VoidCallback showGenreBottomSheet;

  /// Callback to open the tag selector bottom sheet.
  final VoidCallback showTagBottomSheet;

  /// Whether the media filters section is expanded.
  final bool showAllFilters;

  /// Callback to expand or collapse the media filters section.
  final VoidCallback onToggleFilters;

  /// Callback to reset active filter values.
  final VoidCallback onReset;

  /// Callback to apply filters and execute a search.
  final VoidCallback onApply;

  /// Creates a search filters panel.
  const SearchFiltersPanel({
    super.key,
    required this.paddingVal,
    required this.filterState,
    required this.onSearchTypeChanged,
    required this.filtersAnimation,
    required this.activeDropdown,
    required this.allTags,
    this.showAdultFilter = true,
    required this.onToggleDropdown,
    required this.onUpdateFilter,
    this.onBirthdayChanged,
    required this.showGenreBottomSheet,
    required this.showTagBottomSheet,
    required this.showAllFilters,
    required this.onToggleFilters,
    required this.onReset,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    final searchType = filterState.searchType;
    final bool isMedia = searchType == 'ANIME' || searchType == 'MANGA';
    final bool isCharacterOrStaff =
        searchType == 'CHARACTER' || searchType == 'STAFF';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: paddingVal),
          child: SearchTypeSelector(
            selectedType: searchType,
            onChanged: onSearchTypeChanged,
          ),
        ),
        if (isMedia) ...[
          ClipRect(
            child: SizeTransition(
              sizeFactor: filtersAnimation,
              alignment: Alignment.topCenter,
              child: MediaFilters(
                paddingVal: paddingVal,
                isAnime: searchType == 'ANIME',
                filterState: filterState,
                activeDropdown: activeDropdown,
                allTags: allTags,
                showAdultFilter: showAdultFilter,
                onToggleDropdown: onToggleDropdown,
                onUpdateFilter: onUpdateFilter,
                showGenreBottomSheet: showGenreBottomSheet,
                showTagBottomSheet: showTagBottomSheet,
              ),
            ),
          ),
          const SizedBox(height: 8.0),
          FilterActionsRow(
            padding: paddingVal,
            showAllFilters: showAllFilters,
            hasActiveFilters: filterState.hasActiveFilters,
            onToggleFilters: onToggleFilters,
            onReset: onReset,
            onApply: onApply,
          ),
        ] else if (isCharacterOrStaff) ...[
          const SizedBox(height: 16.0),
          _buildBirthdayFilter(),
        ],
      ],
    );
  }

  Widget _buildBirthdayFilter() {
    final bool active = filterState.isBirthday ?? false;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: paddingVal),
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          spacing: 8.0,
          runSpacing: 8.0,
          children: [
            SearchFilterButton(
              label: 'Birthday Today',
              icon: LucideIcons.cake,
              iconColor: active ? borderColor : textSecondary,
              backgroundColor: active
                  ? borderColor.withValues(alpha: 0.15)
                  : Colors.transparent,
              borderColor: active ? borderColor : cardBorderColor,
              textColor: textPrimary,
              onTap: () => onBirthdayChanged?.call(!active),
            ),
          ],
        ),
      ),
    );
  }
}

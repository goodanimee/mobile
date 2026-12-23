import 'package:goodanime/models/media/media.dart';
import 'package:material_ui/material_ui.dart';

import '../../utils/search_filter_state.dart';
import 'tri_state_filter_sheet.dart';

/// Helper sheets for editing genre and tag filters from the search page.
class SearchFilterSheets {
  /// Opens the genre selection sheet and updates [filterState] when applied.
  static Future<bool> showGenres(
    BuildContext context, {
    required SearchFilterState filterState,
    required List<String> allGenres,
  }) async {
    final result = await TriStateFilterSheet.showGenres(
      context,
      initialGenres: filterState.genres,
      allGenres: allGenres,
    );
    if (result == null) return false;
    filterState.genres
      ..clear()
      ..addAll(result);
    return true;
  }

  /// Opens the tag selection sheet and updates [filterState] when applied.
  static Future<bool> showTags(
    BuildContext context, {
    required SearchFilterState filterState,
    required List<MediaTag> allTags,
  }) async {
    final result = await TriStateFilterSheet.showTags(
      context,
      initialTags: filterState.tags,
      initialMinPercentage: filterState.minTagPercentage,
      allTags: allTags,
    );
    if (result == null) return false;
    filterState.tags
      ..clear()
      ..addAll(result.tags);
    filterState.minTagPercentage = result.minPercentage;
    return true;
  }
}

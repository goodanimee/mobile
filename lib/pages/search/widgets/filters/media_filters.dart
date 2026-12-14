import 'package:goodanime/models/media/media.dart';
import 'package:material_ui/material_ui.dart';

import '../../utils/search_filter_state.dart';
import '../controls/active_dropdown.dart';
import 'adult_row.dart';
import 'count_duration_row.dart';
import 'format_status_row.dart';
import 'genres_tags_row.dart';
import 'season_year_row.dart';

/// Unified filter section for both `ANIME` and `MANGA` search types.
class MediaFilters extends StatelessWidget {
  /// Horizontal padding value for filter rows.
  final double paddingVal;

  /// Whether the active media search type is `ANIME` (`false` for `MANGA`).
  final bool isAnime;

  /// Shared filter state.
  final SearchFilterState filterState;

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

  /// Callback to open the genre selector bottom sheet.
  final VoidCallback showGenreBottomSheet;

  /// Callback to open the tag selector bottom sheet.
  final VoidCallback showTagBottomSheet;

  /// Creates media search filters for anime or manga.
  const MediaFilters({
    super.key,
    required this.paddingVal,
    required this.isAnime,
    required this.filterState,
    required this.activeDropdown,
    required this.allTags,
    this.showAdultFilter = true,
    required this.onToggleDropdown,
    required this.onUpdateFilter,
    required this.showGenreBottomSheet,
    required this.showTagBottomSheet,
  });

  static const List<String> _animeFormats = [
    'TV',
    'MOVIE',
    'SPECIAL',
    'OVA',
    'ONA',
    'MUSIC',
  ];

  static const List<String> _mangaFormats = ['MANGA', 'NOVEL', 'ONE_SHOT'];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16.0),
        FormatStatusRow(
          padding: paddingVal,
          formats: filterState.formats,
          allowedFormats: isAnime ? _animeFormats : _mangaFormats,
          status: filterState.status,
          onList: filterState.onList,
          scoreMin: filterState.scoreMin,
          scoreMax: filterState.scoreMax,
          isFormatOpen: activeDropdown == ActiveDropdown.format,
          isStatusOpen: activeDropdown == ActiveDropdown.status,
          isScoreOpen: activeDropdown == ActiveDropdown.score,
          formatLayerLink: filterState.layerLinkFor(ActiveDropdown.format),
          statusLayerLink: filterState.layerLinkFor(ActiveDropdown.status),
          scoreLayerLink: filterState.layerLinkFor(ActiveDropdown.score),
          toggleFormat: () => onToggleDropdown(ActiveDropdown.format),
          toggleStatus: () => onToggleDropdown(ActiveDropdown.status),
          toggleScore: () => onToggleDropdown(ActiveDropdown.score),
          onFormatChanged: (key, state) =>
              onUpdateFilter(() => filterState.formats[key] = state),
          onStatusChanged: (status) =>
              onUpdateFilter(() => filterState.status = status),
          onOnListChanged: (val) =>
              onUpdateFilter(() => filterState.onList = val),
          onScoreChanged: (min, max) =>
              onUpdateFilter(() => filterState.setScoreRange(min, max)),
        ),
        const SizedBox(height: 16.0),
        SeasonYearRow(
          padding: paddingVal,
          showSeason: isAnime,
          season: filterState.season,
          startYearMin: filterState.startYearMin,
          startYearMax: filterState.startYearMax,
          isSeasonOpen: activeDropdown == ActiveDropdown.season,
          isYearOpen: activeDropdown == ActiveDropdown.year,
          seasonLayerLink: filterState.layerLinkFor(ActiveDropdown.season),
          yearLayerLink: filterState.layerLinkFor(ActiveDropdown.year),
          toggleSeason: () => onToggleDropdown(ActiveDropdown.season),
          toggleYear: () => onToggleDropdown(ActiveDropdown.year),
          onSeasonChanged: (season) =>
              onUpdateFilter(() => filterState.season = season),
          onYearChanged: (min, max) =>
              onUpdateFilter(() => filterState.setYearRange(min, max)),
        ),
        const SizedBox(height: 16.0),
        CountDurationRow(
          padding: paddingVal,
          mediaType: isAnime ? 'ANIME' : 'MANGA',
          countMin: filterState.countMin,
          countMax: filterState.countMax,
          durationMin: filterState.durationMin,
          durationMax: filterState.durationMax,
          isCountOpen: activeDropdown == ActiveDropdown.count,
          isDurationOpen: activeDropdown == ActiveDropdown.duration,
          countLayerLink: filterState.layerLinkFor(ActiveDropdown.count),
          durationLayerLink: filterState.layerLinkFor(ActiveDropdown.duration),
          toggleCount: () => onToggleDropdown(ActiveDropdown.count),
          toggleDuration: () => onToggleDropdown(ActiveDropdown.duration),
          onCountChanged: (min, max) => onUpdateFilter(() {
            filterState.countMin = min;
            filterState.countMax = max;
          }),
          onDurationChanged: (min, max) => onUpdateFilter(() {
            filterState.durationMin = min;
            filterState.durationMax = max;
          }),
        ),
        if (showAdultFilter) ...[
          const SizedBox(height: 16.0),
          AdultRow(
            padding: paddingVal,
            isAdult: filterState.isAdult,
            onAdultChanged: (val) =>
                onUpdateFilter(() => filterState.isAdult = val),
          ),
        ],
        const SizedBox(height: 16.0),
        GenresTagsRow(
          padding: paddingVal,
          genres: filterState.genres,
          tags: filterState.tags,
          allTags: allTags,
          showGenreBottomSheet: showGenreBottomSheet,
          showTagBottomSheet: showTagBottomSheet,
        ),
      ],
    );
  }
}

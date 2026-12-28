import 'package:material_ui/material_ui.dart';

import '../widgets/controls/active_dropdown.dart';

/// Mutable holder for active search filters, sort selection, and dropdown anchors.
class SearchFilterState {
  /// Active search category (`ANIME`, `MANGA`, `STUDIO`, `CHARACTER`, `STAFF`, `USER`).
  String searchType;

  /// Active sort key for the current search category.
  String sortBy;

  /// Filter for entries on (`true`) or off (`false`) the viewer's lists.
  bool? onList;

  /// Tri-state format selections keyed by AniList format name.
  final Map<String, bool?> formats;

  /// Selected media release status.
  String? status;

  /// Selected anime release season.
  String? season;

  /// Selected minimum release year.
  int? startYearMin;

  /// Selected maximum release year.
  int? startYearMax;

  /// Selected minimum episode or chapter count.
  int? countMin;

  /// Selected maximum episode or chapter count.
  int? countMax;

  /// Selected minimum duration or volume count.
  int? durationMin;

  /// Selected maximum duration or volume count.
  int? durationMax;

  /// Selected minimum average score.
  double? scoreMin;

  /// Selected maximum average score.
  double? scoreMax;

  /// Tri-state adult content filter.
  bool? isAdult;

  /// Default tri-state adult content filter derived from settings.
  bool? defaultIsAdult;

  /// Filter for characters or staff with birthdays today.
  bool? isBirthday;

  /// Tri-state genre selections keyed by genre name.
  final Map<String, bool?> genres;

  /// Tri-state tag selections keyed by tag ID.
  final Map<int, bool?> tags;

  /// Minimum tag relevance percentage threshold.
  int minTagPercentage;

  final Map<ActiveDropdown, LayerLink> _layerLinks = {};

  /// Creates a [SearchFilterState] with default values.
  SearchFilterState({
    this.searchType = 'ANIME',
    this.sortBy = 'search_match',
    this.onList,
    Map<String, bool?>? formats,
    this.status,
    this.season,
    this.startYearMin,
    this.startYearMax,
    this.countMin,
    this.countMax,
    this.durationMin,
    this.durationMax,
    this.scoreMin,
    this.scoreMax,
    this.isAdult = false,
    this.defaultIsAdult = false,
    this.isBirthday,
    Map<String, bool?>? genres,
    Map<int, bool?>? tags,
    this.minTagPercentage = 18,
  }) : formats =
           formats ??
           {
             'TV': null,
             'MOVIE': null,
             'SPECIAL': null,
             'OVA': null,
             'ONA': null,
             'MUSIC': null,
             'MANGA': null,
             'NOVEL': null,
             'ONE_SHOT': null,
           },
       genres = genres ?? {},
       tags = tags ?? {};

  /// Returns the lazily created [LayerLink] for [dropdown].
  LayerLink layerLinkFor(ActiveDropdown dropdown) {
    return _layerLinks.putIfAbsent(dropdown, LayerLink.new);
  }

  /// Whether any filter field differs from its default cleared state.
  bool get hasActiveFilters {
    if (onList != null) return true;
    if (formats.values.any((val) => val != null)) return true;
    if (status != null) return true;
    if (season != null) return true;
    if (startYearMin != null || startYearMax != null) return true;
    if (countMin != null || countMax != null) return true;
    if (durationMin != null || durationMax != null) return true;
    if (scoreMin != null || scoreMax != null) return true;
    if (isAdult != defaultIsAdult) return true;
    if (isBirthday != null) return true;
    if (genres.values.any((val) => val != null)) return true;
    if (tags.values.any((val) => val != null)) return true;
    if (minTagPercentage != 18) return true;
    return false;
  }

  /// Resets all filter values while preserving [searchType] and [sortBy].
  void resetFilters() {
    onList = null;
    formats.updateAll((key, val) => null);
    status = null;
    season = null;
    startYearMin = null;
    startYearMax = null;
    countMin = null;
    countMax = null;
    durationMin = null;
    durationMax = null;
    scoreMin = null;
    scoreMax = null;
    isAdult = defaultIsAdult;
    isBirthday = null;
    genres.updateAll((key, val) => null);
    tags.updateAll((key, val) => null);
    minTagPercentage = 18;
  }

  /// Switches [searchType] and clears type-specific filters.
  void switchSearchType(String nextType) {
    searchType = nextType;
    season = null;
    countMin = null;
    countMax = null;
    durationMin = null;
    durationMax = null;
    formats.updateAll((key, val) => null);
    isBirthday = null;
    sortBy = 'search_match';
  }

  /// Updates the score range, normalizing full-span defaults to `null`.
  void setScoreRange(double? min, double? max) {
    if (min == 0.0 && max == 10.0) {
      scoreMin = null;
      scoreMax = null;
    } else {
      scoreMin = min;
      scoreMax = max;
    }
  }

  /// Updates the release year range, normalizing full-span defaults to `null`.
  void setYearRange(int? min, int? max, {int? maxLimit}) {
    final limit = maxLimit ?? (DateTime.now().year + 1);
    if (min == 1917 && max == limit) {
      startYearMin = null;
      startYearMax = null;
    } else {
      startYearMin = min;
      startYearMax = max;
    }
  }
}

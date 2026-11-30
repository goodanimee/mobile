/// Standard anime broadcast seasons recognized by AniList.
enum AnimeSeason {
  /// Winter season (January to March).
  winter(apiValue: 'WINTER', displayName: 'Winter'),

  /// Spring season (April to June).
  spring(apiValue: 'SPRING', displayName: 'Spring'),

  /// Summer season (July to September).
  summer(apiValue: 'SUMMER', displayName: 'Summer'),

  /// Fall season (October to December).
  fall(apiValue: 'FALL', displayName: 'Fall');

  /// Uppercase AniList GraphQL `MediaSeason` enum value.
  final String apiValue;

  /// Human-readable season name.
  final String displayName;

  const AnimeSeason({required this.apiValue, required this.displayName});
}

/// Pair of an [AnimeSeason] and calendar [year].
class SeasonYear {
  /// The anime season.
  final AnimeSeason season;

  /// The calendar year.
  final int year;

  /// Creates a season and year pair.
  const SeasonYear({required this.season, required this.year});

  /// Formatted display label such as `Spring 2026`.
  String get label => '${season.displayName} $year';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SeasonYear &&
          runtimeType == other.runtimeType &&
          season == other.season &&
          year == other.year;

  @override
  int get hashCode => Object.hash(season, year);

  @override
  String toString() => label;
}

/// Utilities for computing current and upcoming anime broadcast seasons.
class SeasonUtils {
  const SeasonUtils._();

  /// Resolves the active [SeasonYear] for [date].
  static SeasonYear currentSeason(DateTime date) {
    final season = switch (date.month) {
      >= 1 && <= 3 => AnimeSeason.winter,
      >= 4 && <= 6 => AnimeSeason.spring,
      >= 7 && <= 9 => AnimeSeason.summer,
      _ => AnimeSeason.fall,
    };
    return SeasonYear(season: season, year: date.year);
  }

  /// Resolves the immediately following [SeasonYear] after [date]'s season.
  static SeasonYear nextSeason(DateTime date) {
    final current = currentSeason(date);
    return switch (current.season) {
      AnimeSeason.winter => SeasonYear(
        season: AnimeSeason.spring,
        year: current.year,
      ),
      AnimeSeason.spring => SeasonYear(
        season: AnimeSeason.summer,
        year: current.year,
      ),
      AnimeSeason.summer => SeasonYear(
        season: AnimeSeason.fall,
        year: current.year,
      ),
      AnimeSeason.fall => SeasonYear(
        season: AnimeSeason.winter,
        year: current.year + 1,
      ),
    };
  }
}

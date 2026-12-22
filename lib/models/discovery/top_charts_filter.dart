import '../../proto/api.pb.dart';
import '../../utils/season_utils.dart';

/// Media category selectable on the Top Charts tab.
enum TopChartsMediaType {
  /// Anime media charts.
  anime('ANIME', 'Anime'),

  /// Manga media charts.
  manga('MANGA', 'Manga');

  /// AniList GraphQL `MediaType` string sent in search requests.
  final String apiValue;

  /// Human-readable display label.
  final String label;

  const TopChartsMediaType(this.apiValue, this.label);
}

/// Format filter options supported on Top Charts.
enum TopChartsFormat {
  /// Television anime series.
  tv('TV', 'TV', TopChartsMediaType.anime),

  /// Short television anime series.
  tvShort('TV_SHORT', 'TV Short', TopChartsMediaType.anime),

  /// Theatrical anime film.
  movie('MOVIE', 'Movie', TopChartsMediaType.anime),

  /// Anime special broadcast or bonus episode.
  special('SPECIAL', 'Special', TopChartsMediaType.anime),

  /// Original Video Animation.
  ova('OVA', 'OVA', TopChartsMediaType.anime),

  /// Original Net Animation.
  ona('ONA', 'ONA', TopChartsMediaType.anime),

  /// Anime music video.
  music('MUSIC', 'Music', TopChartsMediaType.anime),

  /// Standard manga serialization.
  manga('MANGA', 'Manga', TopChartsMediaType.manga),

  /// Light novel.
  novel('NOVEL', 'Novel', TopChartsMediaType.manga),

  /// Single-chapter one-shot manga.
  oneShot('ONE_SHOT', 'One-Shot', TopChartsMediaType.manga);

  /// AniList GraphQL `MediaFormat` string.
  final String apiValue;

  /// Human-readable format chip and heading label.
  final String label;

  /// Media type that supports this format.
  final TopChartsMediaType mediaType;

  const TopChartsFormat(this.apiValue, this.label, this.mediaType);

  /// Returns all formats applicable to [type].
  static List<TopChartsFormat> forMediaType(TopChartsMediaType type) {
    return values.where((f) => f.mediaType == type).toList();
  }
}

/// Time window options for ranking Top Charts entries.
enum TopChartsTimePeriod {
  /// All-time highest-scored entries.
  allTime('All Time'),

  /// Highest-scored entries released during the current calendar year.
  thisYear('This Year'),

  /// Highest-scored anime released in the current broadcast season.
  thisSeason('This Season');

  /// Human-readable time period label.
  final String label;

  const TopChartsTimePeriod(this.label);

  /// Returns valid time periods for [type].
  static List<TopChartsTimePeriod> forMediaType(TopChartsMediaType type) {
    return type == TopChartsMediaType.anime
        ? const <TopChartsTimePeriod>[allTime, thisYear, thisSeason]
        : const <TopChartsTimePeriod>[allTime, thisYear];
  }
}

/// Immutable filter state for the Top Charts tab.
class TopChartsFilter {
  /// Selected media type (Anime or Manga).
  final TopChartsMediaType mediaType;

  /// Selected format filter, or `null` for `All`.
  final TopChartsFormat? format;

  /// Selected time window filter.
  final TopChartsTimePeriod timePeriod;

  /// Creates a Top Charts filter state.
  const TopChartsFilter({
    this.mediaType = TopChartsMediaType.anime,
    this.format,
    this.timePeriod = TopChartsTimePeriod.allTime,
  });

  /// Whether any format or time period filter is active.
  bool get hasActiveFilters =>
      format != null || timePeriod != TopChartsTimePeriod.allTime;

  /// Whether format is `All` and time period is `All Time`.
  bool get isDefault => !hasActiveFilters;

  /// Returns an updated filter with [next] media type, clearing incompatible options.
  TopChartsFilter withMediaType(TopChartsMediaType next) {
    final nextTimePeriod =
        next == TopChartsMediaType.manga &&
            timePeriod == TopChartsTimePeriod.thisSeason
        ? TopChartsTimePeriod.allTime
        : timePeriod;
    return TopChartsFilter(mediaType: next, timePeriod: nextTimePeriod);
  }

  /// Returns an updated filter with [next] format (`null` if incompatible).
  TopChartsFilter withFormat(TopChartsFormat? next) {
    final resolved = next != null && next.mediaType != mediaType ? null : next;
    return TopChartsFilter(
      mediaType: mediaType,
      format: resolved,
      timePeriod: timePeriod,
    );
  }

  /// Returns an updated filter with [next] time period (coerced if invalid).
  TopChartsFilter withTimePeriod(TopChartsTimePeriod next) {
    final resolved =
        mediaType == TopChartsMediaType.manga &&
            next == TopChartsTimePeriod.thisSeason
        ? TopChartsTimePeriod.allTime
        : next;
    return TopChartsFilter(
      mediaType: mediaType,
      format: format,
      timePeriod: resolved,
    );
  }

  /// Resets format to `All` and time period to `All Time` while preserving [mediaType].
  TopChartsFilter reset() => TopChartsFilter(mediaType: mediaType);

  /// Dynamic chart heading reflecting the active filters.
  String get subheading =>
      'Top ${format?.label ?? mediaType.label} of ${timePeriod.label}';

  /// Converts this filter into a [FetchMediaSearchRequest] for [page].
  FetchMediaSearchRequest toSearchRequest({
    required int page,
    DateTime? now,
    bool allowAdult = false,
  }) {
    final targetNow = (now ?? DateTime.now()).toUtc();
    final req = FetchMediaSearchRequest(page: page)
      ..type = mediaType.apiValue
      ..sort.addAll(const <String>['SCORE_DESC', 'POPULARITY_DESC']);

    if (!allowAdult) {
      req.isAdult = false;
    }

    if (format != null) {
      req.format = format!.apiValue;
    }

    if (timePeriod == TopChartsTimePeriod.thisYear) {
      req.startDate = targetNow.year;
    } else if (timePeriod == TopChartsTimePeriod.thisSeason &&
        mediaType == TopChartsMediaType.anime) {
      final currentSeason = SeasonUtils.currentSeason(targetNow);
      req.season = currentSeason.season.apiValue;
      req.startDate = currentSeason.year;
    }

    return req;
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is TopChartsFilter &&
            runtimeType == other.runtimeType &&
            mediaType == other.mediaType &&
            format == other.format &&
            timePeriod == other.timePeriod;
  }

  @override
  int get hashCode => Object.hash(mediaType, format, timePeriod);
}

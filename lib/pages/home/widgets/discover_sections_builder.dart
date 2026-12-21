import 'package:goodanime/models/discovery/discovery.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:material_ui/material_ui.dart';

import '../../../utils/season_utils.dart';
import 'season_badge.dart';

/// Render specification for a single Home Discover carousel section.
class DiscoverCarouselSectionSpec {
  /// Layout key identifying this Discover section.
  final DiscoverSectionKey key;

  /// Display heading shown above the carousel.
  final String title;

  /// Media items to render in standard carousels.
  final List<MediaMin> items;

  /// Airing schedule items to render in the Up Next carousel.
  final List<AiringScheduleItem> airingItems;

  /// Paginated section type if this carousel supports load-more.
  final DiscoveryCarouselSectionType? section;

  /// Optional widget rendered beside [title].
  final Widget? titleTrailing;

  /// Whether this section uses the airing-countdown card layout.
  final bool isAiring;

  /// Creates a Discover carousel section render specification.
  const DiscoverCarouselSectionSpec({
    required this.key,
    required this.title,
    this.items = const <MediaMin>[],
    this.airingItems = const <AiringScheduleItem>[],
    this.section,
    this.titleTrailing,
    this.isAiring = false,
  });

  /// Whether this section has any items to render.
  bool get hasItems => isAiring ? airingItems.isNotEmpty : items.isNotEmpty;
}

/// Builds ordered Discover carousel section specs matching [layout.enabled].
List<DiscoverCarouselSectionSpec> buildDiscoverCarouselSections({
  required DiscoverLayoutState layout,
  required HomeDiscoveryData data,
  required List<AiringScheduleItem> userAiring,
  required List<MediaMin> recommendedAnime,
  required List<MediaMin> recommendedManga,
  required DateTime nowDateTime,
  required bool allowAdult,
}) {
  final currentSeason = SeasonUtils.currentSeason(nowDateTime);
  final nextSeason = SeasonUtils.nextSeason(nowDateTime);

  final specs = <DiscoverCarouselSectionSpec>[];
  for (final key in layout.enabled) {
    final spec = _buildSpecForKey(
      key: key,
      data: data,
      userAiring: userAiring,
      recommendedAnime: recommendedAnime,
      recommendedManga: recommendedManga,
      currentSeason: currentSeason,
      nextSeason: nextSeason,
      currentYear: nowDateTime.year,
      allowAdult: allowAdult,
    );
    if (spec.hasItems) {
      specs.add(spec);
    }
  }
  return specs;
}

DiscoverCarouselSectionSpec _buildSpecForKey({
  required DiscoverSectionKey key,
  required HomeDiscoveryData data,
  required List<AiringScheduleItem> userAiring,
  required List<MediaMin> recommendedAnime,
  required List<MediaMin> recommendedManga,
  required SeasonYear currentSeason,
  required SeasonYear nextSeason,
  required int currentYear,
  required bool allowAdult,
}) {
  switch (key) {
    case DiscoverSectionKey.upNext:
      return DiscoverCarouselSectionSpec(
        key: key,
        title: key.title,
        airingItems: userAiring,
        isAiring: true,
      );
    case DiscoverSectionKey.currentSeasonAnime:
      return DiscoverCarouselSectionSpec(
        key: key,
        title: key.title,
        items: data.itemsForSection(
          DiscoveryCarouselSectionType.currentSeasonAnime,
          allowAdult: allowAdult,
        ),
        section: DiscoveryCarouselSectionType.currentSeasonAnime,
        titleTrailing: SeasonBadge(seasonYear: currentSeason),
      );
    case DiscoverSectionKey.nextSeasonAnime:
      return DiscoverCarouselSectionSpec(
        key: key,
        title: key.title,
        items: data.itemsForSection(
          DiscoveryCarouselSectionType.nextSeasonAnime,
          allowAdult: allowAdult,
        ),
        section: DiscoveryCarouselSectionType.nextSeasonAnime,
        titleTrailing: SeasonBadge(seasonYear: nextSeason),
      );
    case DiscoverSectionKey.newThisYearManga:
      return DiscoverCarouselSectionSpec(
        key: key,
        title: key.title,
        items: data.itemsForSection(
          DiscoveryCarouselSectionType.newThisYearManga,
          allowAdult: allowAdult,
        ),
        section: DiscoveryCarouselSectionType.newThisYearManga,
        titleTrailing: YearBadge(year: currentYear),
      );
    case DiscoverSectionKey.recentlyFinishedManga:
      return DiscoverCarouselSectionSpec(
        key: key,
        title: key.title,
        items: data.itemsForSection(
          DiscoveryCarouselSectionType.recentlyFinishedManga,
          allowAdult: allowAdult,
        ),
        section: DiscoveryCarouselSectionType.recentlyFinishedManga,
      );
    case DiscoverSectionKey.trendingAnime:
      return DiscoverCarouselSectionSpec(
        key: key,
        title: key.title,
        items: data.itemsForSection(
          DiscoveryCarouselSectionType.trendingAnime,
          allowAdult: allowAdult,
        ),
        section: DiscoveryCarouselSectionType.trendingAnime,
      );
    case DiscoverSectionKey.trendingManga:
      return DiscoverCarouselSectionSpec(
        key: key,
        title: key.title,
        items: data.itemsForSection(
          DiscoveryCarouselSectionType.trendingManga,
          allowAdult: allowAdult,
        ),
        section: DiscoveryCarouselSectionType.trendingManga,
      );
    case DiscoverSectionKey.recommendedAnime:
      return DiscoverCarouselSectionSpec(
        key: key,
        title: key.title,
        items: recommendedAnime,
      );
    case DiscoverSectionKey.recommendedManga:
      return DiscoverCarouselSectionSpec(
        key: key,
        title: key.title,
        items: recommendedManga,
      );
    case DiscoverSectionKey.newlyAddedAnime:
      return DiscoverCarouselSectionSpec(
        key: key,
        title: key.title,
        items: data.itemsForSection(
          DiscoveryCarouselSectionType.newlyAddedAnime,
          allowAdult: allowAdult,
        ),
        section: DiscoveryCarouselSectionType.newlyAddedAnime,
      );
    case DiscoverSectionKey.newlyAddedManga:
      return DiscoverCarouselSectionSpec(
        key: key,
        title: key.title,
        items: data.itemsForSection(
          DiscoveryCarouselSectionType.newlyAddedManga,
          allowAdult: allowAdult,
        ),
        section: DiscoveryCarouselSectionType.newlyAddedManga,
      );
  }
}

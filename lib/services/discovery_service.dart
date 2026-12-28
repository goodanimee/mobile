import 'dart:convert';

import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/discovery/discovery.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/discovery_api.dart';
import '../proto/api.pb.dart' as pb_api;
import '../proto/user.pb.dart' as pb_user;
import '../utils/season_utils.dart';
import 'app_settings_service.dart';
import 'auth_service.dart';
import 'cache/cache.dart';
import 'user_service.dart';

/// Service coordinating Home Discovery data fetching, caching, and story state.
class DiscoveryService {
  /// SharedPreferences key storing the user-to-activity high-water mark JSON map.
  static const String keySeenStoryActivityIds = 'seen_story_activity_ids_v1';

  /// Lookahead window in seconds for the airing schedule section (7 days).
  static const int airingWindowSeconds = HomeDiscoveryData.airingWindowSeconds;

  /// Lookback window in seconds for followed users' story activities (7 days).
  static const int storiesWindowSeconds = 7 * 86400;

  /// Cache freshness window for general discovery catalog carousels.
  static const Duration catalogTtl = Duration(hours: 6);

  /// Cache freshness window for personalized recommendation carousels.
  static const Duration recommendationsTtl = Duration(hours: 12);

  /// API section key for followed users' story activities.
  static const String sectionStories = 'stories';

  /// API section key for upcoming airing episodes.
  static const String sectionAiringSoon = 'airing_soon';

  /// Mapping from catalog layout keys to backend API section keys.
  static const Map<DiscoverSectionKey, String> catalogSectionKeys =
      <DiscoverSectionKey, String>{
        DiscoverSectionKey.currentSeasonAnime: 'current_season_anime',
        DiscoverSectionKey.trendingAnime: 'trending_anime',
        DiscoverSectionKey.trendingManga: 'trending_manga',
        DiscoverSectionKey.nextSeasonAnime: 'next_season_anime',
        DiscoverSectionKey.newThisYearManga: 'new_this_year_manga',
        DiscoverSectionKey.recentlyFinishedManga: 'recently_finished_manga',
        DiscoverSectionKey.newlyAddedAnime: 'newly_added_anime',
        DiscoverSectionKey.newlyAddedManga: 'newly_added_manga',
      };

  /// Mapping from recommendation layout keys to backend API section keys.
  static const Map<DiscoverSectionKey, String> recommendationSectionKeys =
      <DiscoverSectionKey, String>{
        DiscoverSectionKey.recommendedAnime: 'recommended_anime',
        DiscoverSectionKey.recommendedManga: 'recommended_manga',
      };

  static final Set<String> _catalogKeySet = catalogSectionKeys.values.toSet();
  static final Set<String> _recommendationKeySet = recommendationSectionKeys
      .values
      .toSet();

  static bool _isCatalogStale(
    pb_api.GetHomeDiscoveryResponse? cached,
    int nowEpoch,
  ) =>
      cached == null ||
      cached.catalogUpdatedAt <= 0 ||
      (nowEpoch - cached.catalogUpdatedAt) >= catalogTtl.inSeconds;

  static bool _isRecommendationsStale(
    pb_api.GetHomeDiscoveryResponse? cached,
    int nowEpoch,
  ) =>
      cached == null ||
      cached.recommendationsUpdatedAt <= 0 ||
      (nowEpoch - cached.recommendationsUpdatedAt) >=
          recommendationsTtl.inSeconds;

  /// Computes which Home Discovery API sections need to be fetched.
  static List<String> resolveSectionsToFetch({
    required DiscoverLayoutState layout,
    required int nowEpoch,
    required bool hasAiringIds,
    required bool hasViewerId,
    pb_api.GetHomeDiscoveryResponse? cached,
    bool includeLive = true,
  }) {
    final sections = <String>[];

    if (includeLive) {
      sections.add(sectionStories);
      if (layout.enabled.contains(DiscoverSectionKey.upNext) && hasAiringIds) {
        sections.add(sectionAiringSoon);
      }
    }

    final catalogStale = _isCatalogStale(cached, nowEpoch);
    for (final entry in catalogSectionKeys.entries) {
      if (!layout.enabled.contains(entry.key)) continue;
      if (catalogStale ||
          !(cached?.fetchedSections.contains(entry.value) ?? false)) {
        sections.add(entry.value);
      }
    }

    if (hasViewerId) {
      final recsStale = _isRecommendationsStale(cached, nowEpoch);
      for (final entry in recommendationSectionKeys.entries) {
        if (!layout.enabled.contains(entry.key)) continue;
        if (recsStale ||
            !(cached?.fetchedSections.contains(entry.value) ?? false)) {
          sections.add(entry.value);
        }
      }
    }

    return sections;
  }

  /// Merges [incoming] response sections into [existing] for [requestedSections].
  static pb_api.GetHomeDiscoveryResponse mergeHomeDiscoveryResponse({
    pb_api.GetHomeDiscoveryResponse? existing,
    required pb_api.GetHomeDiscoveryResponse incoming,
    required Set<String> requestedSections,
    required int nowEpoch,
    required bool catalogWasStale,
    required bool recsWasStale,
  }) {
    final merged = existing?.deepCopy() ?? pb_api.GetHomeDiscoveryResponse();

    if (requestedSections.contains(sectionStories)) {
      merged.stories
        ..clear()
        ..addAll(incoming.stories);
    }
    if (requestedSections.contains(sectionAiringSoon)) {
      merged.airingSoon
        ..clear()
        ..addAll(incoming.airingSoon);
    }
    if (requestedSections.contains('current_season_anime')) {
      merged.currentSeasonAnime
        ..clear()
        ..addAll(incoming.currentSeasonAnime);
      merged.currentSeasonAnimeHasNextPage =
          incoming.currentSeasonAnimeHasNextPage;
    }
    if (requestedSections.contains('trending_anime')) {
      merged.trendingAnime
        ..clear()
        ..addAll(incoming.trendingAnime);
      merged.trendingAnimeHasNextPage = incoming.trendingAnimeHasNextPage;
    }
    if (requestedSections.contains('trending_manga')) {
      merged.trendingManga
        ..clear()
        ..addAll(incoming.trendingManga);
      merged.trendingMangaHasNextPage = incoming.trendingMangaHasNextPage;
    }
    if (requestedSections.contains('next_season_anime')) {
      merged.nextSeasonAnime
        ..clear()
        ..addAll(incoming.nextSeasonAnime);
      merged.nextSeasonAnimeHasNextPage = incoming.nextSeasonAnimeHasNextPage;
    }
    if (requestedSections.contains('new_this_year_manga')) {
      merged.newThisYearManga
        ..clear()
        ..addAll(incoming.newThisYearManga);
      merged.newThisYearMangaHasNextPage = incoming.newThisYearMangaHasNextPage;
    }
    if (requestedSections.contains('recently_finished_manga')) {
      merged.recentlyFinishedManga
        ..clear()
        ..addAll(incoming.recentlyFinishedManga);
      merged.recentlyFinishedMangaHasNextPage =
          incoming.recentlyFinishedMangaHasNextPage;
    }
    if (requestedSections.contains('newly_added_anime')) {
      merged.newlyAddedAnime
        ..clear()
        ..addAll(incoming.newlyAddedAnime);
      merged.newlyAddedAnimeHasNextPage = incoming.newlyAddedAnimeHasNextPage;
    }
    if (requestedSections.contains('newly_added_manga')) {
      merged.newlyAddedManga
        ..clear()
        ..addAll(incoming.newlyAddedManga);
      merged.newlyAddedMangaHasNextPage = incoming.newlyAddedMangaHasNextPage;
    }
    if (requestedSections.contains('recommended_anime')) {
      merged.recommendedAnime
        ..clear()
        ..addAll(incoming.recommendedAnime);
    }
    if (requestedSections.contains('recommended_manga')) {
      merged.recommendedManga
        ..clear()
        ..addAll(incoming.recommendedManga);
    }

    final fetched = <String>{
      ...?existing?.fetchedSections,
      ...requestedSections,
    }.toList()..sort();
    merged.fetchedSections
      ..clear()
      ..addAll(fetched);

    final requestedCatalog = requestedSections.any(_catalogKeySet.contains);
    if (requestedCatalog &&
        (catalogWasStale || (existing?.catalogUpdatedAt ?? 0) <= 0)) {
      merged.catalogUpdatedAt = nowEpoch;
    } else if (existing != null) {
      merged.catalogUpdatedAt = existing.catalogUpdatedAt;
    }

    final requestedRecs = requestedSections.any(_recommendationKeySet.contains);
    if (requestedRecs &&
        (recsWasStale || (existing?.recommendationsUpdatedAt ?? 0) <= 0)) {
      merged.recommendationsUpdatedAt = nowEpoch;
    } else if (existing != null) {
      merged.recommendationsUpdatedAt = existing.recommendationsUpdatedAt;
    }

    return merged;
  }

  static List<int> _sanitizeIds(List<int> airingMediaIds) {
    final ids = <int>{
      for (final id in airingMediaIds)
        if (id > 0) id,
    }.toList()..sort();
    return ids;
  }

  static int _computeMangaEndDateGreater(DateTime targetNow) {
    final oneYearAgo = DateTime.utc(
      targetNow.year - 1,
      targetNow.month,
      targetNow.day,
    );
    return oneYearAgo.year * 10000 + oneYearAgo.month * 100 + oneYearAgo.day;
  }

  static Future<String> _homeDiscoveryKey({
    int? viewerId,
    required DateTime targetNow,
    required bool allowAdult,
  }) async {
    final resolvedViewerId = viewerId ?? await UserService.getCachedUserId();
    final currentSeason = SeasonUtils.currentSeason(targetNow);
    final upcomingSeason = SeasonUtils.nextSeason(targetNow);
    final mangaEndDateGreater = _computeMangaEndDateGreater(targetNow);
    return 'v8:${resolvedViewerId ?? 0}:${allowAdult ? 'adult' : 'sfw'}:'
        '${currentSeason.season.apiValue}:${currentSeason.year}:'
        '${upcomingSeason.season.apiValue}:${upcomingSeason.year}:'
        '${targetNow.year}:$mangaEndDateGreater';
  }

  /// Reads cached Home Discovery payload from [CacheStore] if present.
  static Future<CachedRead<HomeDiscoveryData>?> getCachedHomeDiscovery({
    int? viewerId,
    DateTime? now,
    bool? allowAdult,
  }) async {
    final resolvedAllowAdult =
        allowAdult ?? AppSettingsService.effectiveIncludeAdultInDiscover;
    final targetNow = (now ?? DateTime.now()).toUtc();
    final key = await _homeDiscoveryKey(
      viewerId: viewerId,
      targetNow: targetNow,
      allowAdult: resolvedAllowAdult,
    );
    final cached = await CacheStore.instance.readProto(
      CacheNamespace.discovery,
      key,
      pb_api.GetHomeDiscoveryResponse.fromBuffer,
    );
    if (cached == null) return null;
    return CachedRead<HomeDiscoveryData>(
      value: HomeDiscoveryData.fromProto(
        cached.value,
        allowAdult: resolvedAllowAdult,
      ),
      updatedAt: cached.updatedAt,
      isFresh: cached.isFresh,
    );
  }

  /// Fetches the Home Discovery feed computed relative to [now] (or current UTC time).
  static Future<HomeDiscoveryData> getHomeDiscovery({
    int? viewerId,
    DateTime? now,
    List<int> airingMediaIds = const <int>[],
    bool forceRefresh = false,
    bool? allowAdult,
    DiscoverLayoutState? layout,
    bool includeLive = true,
  }) async {
    final resolvedAllowAdult =
        allowAdult ?? AppSettingsService.effectiveIncludeAdultInDiscover;
    final resolvedLayout = layout ?? AppSettingsService.discoverLayout.value;
    final resolvedViewerId =
        viewerId ??
        await UserService.getCachedUserId() ??
        await UserService.getUserId();
    final effectiveViewerId = resolvedViewerId ?? 0;
    final targetNow = (now ?? DateTime.now()).toUtc();
    final nowEpoch = targetNow.millisecondsSinceEpoch ~/ 1000;
    final sanitizedIds = _sanitizeIds(airingMediaIds);
    final key = await _homeDiscoveryKey(
      viewerId: effectiveViewerId,
      targetNow: targetNow,
      allowAdult: resolvedAllowAdult,
    );

    if (!forceRefresh) {
      final cached = await CacheStore.instance.readProto(
        CacheNamespace.discovery,
        key,
        pb_api.GetHomeDiscoveryResponse.fromBuffer,
      );
      if (cached != null && cached.isFresh) {
        final missing = resolveSectionsToFetch(
          layout: resolvedLayout,
          nowEpoch: nowEpoch,
          hasAiringIds: sanitizedIds.isNotEmpty,
          hasViewerId: effectiveViewerId > 0,
          cached: cached.value,
          includeLive: false,
        );
        if (missing.isEmpty) {
          return HomeDiscoveryData.fromProto(
            cached.value,
            allowAdult: resolvedAllowAdult,
          );
        }
      }
    }

    Future<({pb_api.GetHomeDiscoveryResponse proto, bool didFetchLive})>
    runFlight({required bool forceLive}) {
      return CacheStore.instance.singleflight('discovery:$key', () async {
        final epoch = CacheStore.instance.clearEpoch;
        final existingCached = await CacheStore.instance.readProto(
          CacheNamespace.discovery,
          key,
          pb_api.GetHomeDiscoveryResponse.fromBuffer,
        );
        final effectiveIncludeLive =
            forceLive ||
            (includeLive &&
                (existingCached == null || !existingCached.isFresh));
        final sectionsToFetch = resolveSectionsToFetch(
          layout: resolvedLayout,
          nowEpoch: nowEpoch,
          hasAiringIds: sanitizedIds.isNotEmpty,
          hasViewerId: effectiveViewerId > 0,
          cached: existingCached?.value,
          includeLive: effectiveIncludeLive,
        );
        if (sectionsToFetch.isEmpty && existingCached != null) {
          return (proto: existingCached.value, didFetchLive: false);
        }

        final catalogWasStale = _isCatalogStale(
          existingCached?.value,
          nowEpoch,
        );
        final recsWasStale = _isRecommendationsStale(
          existingCached?.value,
          nowEpoch,
        );
        final currentSeason = SeasonUtils.currentSeason(targetNow);
        final upcomingSeason = SeasonUtils.nextSeason(targetNow);
        final mangaStartDateGreater = (targetNow.year - 1) * 10000 + 1231;
        final mangaStartDateLesser = (targetNow.year + 1) * 10000;
        final mangaEndDateGreater = _computeMangaEndDateGreater(targetNow);
        final token = await AuthService.getRawToken() ?? '';
        final incoming = await DiscoveryApi.getHomeDiscoveryResponse(
          airingAtGreater: nowEpoch,
          airingAtLesser: nowEpoch + airingWindowSeconds,
          currentSeason: currentSeason.season.apiValue,
          currentSeasonYear: currentSeason.year,
          nextSeason: upcomingSeason.season.apiValue,
          nextSeasonYear: upcomingSeason.year,
          mangaStartDateGreater: mangaStartDateGreater,
          mangaStartDateLesser: mangaStartDateLesser,
          mangaEndDateGreater: mangaEndDateGreater,
          viewerId: effectiveViewerId,
          isAdult: resolvedAllowAdult,
          storiesMinCreatedAt: nowEpoch - storiesWindowSeconds,
          airingMediaIds: sanitizedIds,
          sections: sectionsToFetch,
          token: token,
        );
        final merged = mergeHomeDiscoveryResponse(
          existing: existingCached?.value,
          incoming: incoming,
          requestedSections: sectionsToFetch.toSet(),
          nowEpoch: nowEpoch,
          catalogWasStale: catalogWasStale,
          recsWasStale: recsWasStale,
        );
        await CacheStore.instance.writeProto(
          CacheNamespace.discovery,
          key,
          merged,
          now: effectiveIncludeLive ? null : existingCached?.updatedAt,
          expectedEpoch: epoch,
        );
        return (proto: merged, didFetchLive: effectiveIncludeLive);
      });
    }

    var outcome = await runFlight(forceLive: forceRefresh);
    final needsLiveFollowUp = forceRefresh && !outcome.didFetchLive;
    final missingAfterJoin = resolveSectionsToFetch(
      layout: resolvedLayout,
      nowEpoch: nowEpoch,
      hasAiringIds: sanitizedIds.isNotEmpty,
      hasViewerId: effectiveViewerId > 0,
      cached: outcome.proto,
      includeLive: false,
    );
    if (needsLiveFollowUp || missingAfterJoin.isNotEmpty) {
      outcome = await runFlight(forceLive: needsLiveFollowUp);
    }

    return HomeDiscoveryData.fromProto(
      outcome.proto,
      allowAdult: resolvedAllowAdult,
    );
  }

  static Future<void> _patchCachedStories(
    bool Function(List<pb_user.UserActivity> stories) transform, {
    DateTime? now,
    int? viewerId,
    bool? allowAdult,
  }) async {
    final resolvedAllowAdult =
        allowAdult ?? AppSettingsService.effectiveIncludeAdultInDiscover;
    final targetNow = (now ?? DateTime.now()).toUtc();
    final key = await _homeDiscoveryKey(
      viewerId: viewerId,
      targetNow: targetNow,
      allowAdult: resolvedAllowAdult,
    );
    await CacheStore.instance.patchProto(
      CacheNamespace.discovery,
      key,
      pb_api.GetHomeDiscoveryResponse.fromBuffer,
      (current) {
        final next = current.deepCopy();
        if (!transform(next.stories)) return null;
        return next;
      },
    );
  }

  /// Patches a story matching [activityId] in cached Home Discovery using [transform].
  static Future<void> patchCachedStoryWhere(
    int activityId,
    UserActivity Function(UserActivity current) transform, {
    DateTime? now,
    int? viewerId,
    bool? allowAdult,
  }) {
    return _patchCachedStories(
      (stories) {
        var updated = false;
        for (var i = 0; i < stories.length; i++) {
          if (stories[i].id == activityId) {
            stories[i] = transform(
              UserActivity.fromProto(stories[i]),
            ).toProto();
            updated = true;
          }
        }
        return updated;
      },
      now: now,
      viewerId: viewerId,
      allowAdult: allowAdult,
    );
  }

  /// Patches a single story entry in the cached Home Discovery payload.
  static Future<void> patchCachedStoryActivity(
    UserActivity updatedActivity, {
    DateTime? now,
    int? viewerId,
    bool? allowAdult,
  }) {
    return _patchCachedStories(
      (stories) {
        var updated = false;
        for (var i = 0; i < stories.length; i++) {
          if (stories[i].id == updatedActivity.id) {
            stories[i] = updatedActivity.toProto();
            updated = true;
          }
        }
        return updated;
      },
      now: now,
      viewerId: viewerId,
      allowAdult: allowAdult,
    );
  }

  /// Adjusts `replyCount` by [delta] for any story matching [activityId].
  static Future<void> patchCachedStoryReplyCount(
    int activityId,
    int delta, {
    DateTime? now,
    int? viewerId,
    bool? allowAdult,
  }) {
    if (delta == 0) return Future<void>.value();
    return _patchCachedStories(
      (stories) {
        var updated = false;
        for (var i = 0; i < stories.length; i++) {
          if (stories[i].id == activityId) {
            final current = UserActivity.fromProto(stories[i]);
            final nextCount = (current.replyCount + delta).clamp(0, 1 << 30);
            stories[i] = current.copyWith(replyCount: nextCount).toProto();
            updated = true;
          }
        }
        return updated;
      },
      now: now,
      viewerId: viewerId,
      allowAdult: allowAdult,
    );
  }

  /// Removes any story matching [activityId] from the cached Home Discovery payload.
  static Future<void> patchCachedStoryDelete(
    int activityId, {
    DateTime? now,
    int? viewerId,
    bool? allowAdult,
  }) {
    return _patchCachedStories(
      (stories) {
        final hasMatch = stories.any((s) => s.id == activityId);
        if (!hasMatch) return false;
        stories.removeWhere((s) => s.id == activityId);
        return true;
      },
      now: now,
      viewerId: viewerId,
      allowAdult: allowAdult,
    );
  }

  /// Fetches page [page] for a single paginated discovery carousel [section] with SWR.
  static Future<DiscoverySectionPageResult> getDiscoverySectionPage({
    required DiscoveryCarouselSectionType section,
    required int page,
    int perPage = 15,
    DateTime? now,
    bool forceRefresh = false,
    bool? allowAdult,
    void Function(DiscoverySectionPageResult fresh)? onBackgroundUpdated,
    void Function(Object error)? onBackgroundError,
  }) async {
    final resolvedAllowAdult =
        allowAdult ?? AppSettingsService.effectiveIncludeAdultInDiscover;
    final targetNow = (now ?? DateTime.now()).toUtc();
    final currentSeason = SeasonUtils.currentSeason(targetNow);
    final upcomingSeason = SeasonUtils.nextSeason(targetNow);
    final isCurrentSeason =
        section == DiscoveryCarouselSectionType.currentSeasonAnime;
    final isNextSeason =
        section == DiscoveryCarouselSectionType.nextSeasonAnime;
    final isNewThisYearManga =
        section == DiscoveryCarouselSectionType.newThisYearManga;
    final isRecentlyFinishedManga =
        section == DiscoveryCarouselSectionType.recentlyFinishedManga;
    final mangaStartDateGreater = (targetNow.year - 1) * 10000 + 1231;
    final mangaStartDateLesser = (targetNow.year + 1) * 10000;
    final mangaEndDateGreater = _computeMangaEndDateGreater(targetNow);
    final scopeKey = switch (section) {
      DiscoveryCarouselSectionType.currentSeasonAnime =>
        '${currentSeason.season.apiValue}:${currentSeason.year}',
      DiscoveryCarouselSectionType.newThisYearManga =>
        '${targetNow.year}:$mangaStartDateGreater:$mangaStartDateLesser',
      DiscoveryCarouselSectionType.recentlyFinishedManga =>
        'v2:$mangaEndDateGreater',
      _ => '${upcomingSeason.season.apiValue}:${upcomingSeason.year}',
    };
    final key =
        '${section.apiValue}:$page:$perPage:$scopeKey:'
        '${resolvedAllowAdult ? 'adult' : 'sfw'}';

    return SwrCache.getOrFetchProto<
      pb_api.GetDiscoverySectionPageResponse,
      DiscoverySectionPageResult
    >(
      namespace: CacheNamespace.discoverySection,
      key: key,
      singleflightKey: 'discoverySection:$key',
      decoder: pb_api.GetDiscoverySectionPageResponse.fromBuffer,
      fromProto: (proto) => DiscoverySectionPageResult.fromProto(
        proto,
        allowAdult: resolvedAllowAdult,
      ),
      fetcher: (token) => DiscoveryApi.getDiscoverySectionPageResponse(
        section: section.apiValue,
        page: page,
        perPage: perPage,
        currentSeason: isCurrentSeason ? currentSeason.season.apiValue : '',
        currentSeasonYear: isCurrentSeason ? currentSeason.year : 0,
        nextSeason: isNextSeason ? upcomingSeason.season.apiValue : '',
        nextSeasonYear: isNextSeason ? upcomingSeason.year : 0,
        startDateGreater: isNewThisYearManga ? mangaStartDateGreater : 0,
        startDateLesser: isNewThisYearManga ? mangaStartDateLesser : 0,
        endDateGreater: isRecentlyFinishedManga ? mangaEndDateGreater : 0,
        isAdult: resolvedAllowAdult,
        token: token,
      ),
      forceRefresh: forceRefresh,
      onBackgroundUpdated: onBackgroundUpdated,
      onBackgroundError: onBackgroundError,
    );
  }

  /// Loads the persisted map of `userId -> maxSeenActivityId` from local storage.
  static Future<Map<int, int>> getSeenStoryActivityIds() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(keySeenStoryActivityIds);
    if (raw == null || raw.trim().isEmpty) {
      return <int, int>{};
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return <int, int>{};
      }
      final result = <int, int>{};
      for (final entry in decoded.entries) {
        final key = entry.key;
        final value = entry.value;
        final userId = key is String ? int.tryParse(key) : null;
        if (userId != null && userId > 0 && value is int && value > 0) {
          result[userId] = value;
        }
      }
      return result;
    } catch (_) {
      return <int, int>{};
    }
  }

  /// Records [activityId] as seen for [userId] using a monotonic high-water mark.
  static Future<Map<int, int>> markStorySeen({
    required int userId,
    required int activityId,
  }) async {
    final seen = await getSeenStoryActivityIds();
    if (userId <= 0 || activityId <= 0) {
      return seen;
    }

    final currentMax = seen[userId] ?? 0;
    if (activityId > currentMax) {
      seen[userId] = activityId;
      final prefs = await SharedPreferences.getInstance();
      final serializable = <String, int>{
        for (final entry in seen.entries) '${entry.key}': entry.value,
      };
      await prefs.setString(keySeenStoryActivityIds, jsonEncode(serializable));
    }
    return seen;
  }
}

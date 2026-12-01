import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/discovery/discovery.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/discovery_api.dart';
import '../api/user_api.dart';
import '../proto/api.pb.dart' as pb_api;
import '../utils/season_utils.dart';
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

  /// Maximum number of stories retained per user in the story viewer.
  static const int maxStoriesPerUser = 50;

  /// Optional test override for fetching user story activities.
  @visibleForTesting
  static Future<pb_api.GetUserActivitiesResponse> Function(
    int userId,
    String token,
  )?
  fetchUserActivitiesOverride;

  static List<int> _sanitizeIds(List<int> airingMediaIds) {
    final ids = <int>{
      for (final id in airingMediaIds)
        if (id > 0) id,
    }.toList()..sort();
    return ids;
  }

  static String _hashMediaIds(List<int> sortedIds) {
    if (sortedIds.isEmpty) return 'empty';
    var h = 0x811c9dc5;
    for (final id in sortedIds) {
      h ^= id;
      h = (h * 0x01000193) & 0xffffffff;
    }
    return '${h.toRadixString(16).padLeft(8, '0')}_${sortedIds.length}';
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
    required List<int> sortedIds,
  }) async {
    final resolvedViewerId = viewerId ?? await UserService.getCachedUserId();
    final currentSeason = SeasonUtils.currentSeason(targetNow);
    final upcomingSeason = SeasonUtils.nextSeason(targetNow);
    final mangaEndDateGreater = _computeMangaEndDateGreater(targetNow);
    final airingHash = _hashMediaIds(sortedIds);
    return 'v5:${resolvedViewerId ?? 0}:'
        '${currentSeason.season.apiValue}:${currentSeason.year}:'
        '${upcomingSeason.season.apiValue}:${upcomingSeason.year}:'
        '${targetNow.year}:$mangaEndDateGreater:$airingHash';
  }

  /// Reads cached Home Discovery payload from [CacheStore] if present.
  static Future<CachedRead<HomeDiscoveryData>?> getCachedHomeDiscovery({
    int? viewerId,
    DateTime? now,
    List<int> airingMediaIds = const <int>[],
  }) async {
    final targetNow = (now ?? DateTime.now()).toUtc();
    final sortedIds = _sanitizeIds(airingMediaIds);
    final key = await _homeDiscoveryKey(
      viewerId: viewerId,
      targetNow: targetNow,
      sortedIds: sortedIds,
    );
    final cached = await CacheStore.instance.readProto(
      CacheNamespace.discovery,
      key,
      pb_api.GetHomeDiscoveryResponse.fromBuffer,
    );
    if (cached == null) return null;
    return CachedRead<HomeDiscoveryData>(
      value: HomeDiscoveryData.fromProto(cached.value),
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
  }) async {
    final resolvedViewerId =
        viewerId ??
        await UserService.getCachedUserId() ??
        await UserService.getUserId();
    final targetNow = (now ?? DateTime.now()).toUtc();
    final sanitizedIds = _sanitizeIds(airingMediaIds);
    final key = await _homeDiscoveryKey(
      viewerId: resolvedViewerId ?? 0,
      targetNow: targetNow,
      sortedIds: sanitizedIds,
    );

    if (!forceRefresh) {
      final cached = await CacheStore.instance.readProto(
        CacheNamespace.discovery,
        key,
        pb_api.GetHomeDiscoveryResponse.fromBuffer,
      );
      if (cached != null && cached.isFresh) {
        return HomeDiscoveryData.fromProto(cached.value);
      }
    }

    return CacheStore.instance.singleflight('discovery:$key', () async {
      final epoch = CacheStore.instance.clearEpoch;
      final nowEpoch = targetNow.millisecondsSinceEpoch ~/ 1000;
      final currentSeason = SeasonUtils.currentSeason(targetNow);
      final upcomingSeason = SeasonUtils.nextSeason(targetNow);
      final mangaStartDateGreater = (targetNow.year - 1) * 10000 + 1231;
      final mangaStartDateLesser = (targetNow.year + 1) * 10000;
      final mangaEndDateGreater = _computeMangaEndDateGreater(targetNow);
      final token = await AuthService.getRawToken() ?? '';
      final response = await DiscoveryApi.getHomeDiscoveryResponse(
        airingAtGreater: nowEpoch,
        airingAtLesser: nowEpoch + airingWindowSeconds,
        currentSeason: currentSeason.season.apiValue,
        currentSeasonYear: currentSeason.year,
        nextSeason: upcomingSeason.season.apiValue,
        nextSeasonYear: upcomingSeason.year,
        mangaStartDateGreater: mangaStartDateGreater,
        mangaStartDateLesser: mangaStartDateLesser,
        mangaEndDateGreater: mangaEndDateGreater,
        viewerId: resolvedViewerId ?? 0,
        storiesMinCreatedAt: nowEpoch - storiesWindowSeconds,
        airingMediaIds: sanitizedIds,
        token: token,
      );
      await CacheStore.instance.writeProto(
        CacheNamespace.discovery,
        key,
        response,
        expectedEpoch: epoch,
      );
      return HomeDiscoveryData.fromProto(response);
    });
  }

  /// Fetches page [page] for a single paginated discovery carousel [section].
  static Future<DiscoverySectionPageResult> getDiscoverySectionPage({
    required DiscoveryCarouselSectionType section,
    required int page,
    int perPage = 15,
    DateTime? now,
    bool forceRefresh = false,
  }) async {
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
    final key = '${section.apiValue}:$page:$perPage:$scopeKey';

    if (!forceRefresh) {
      final cached = await CacheStore.instance.readProto(
        CacheNamespace.discoverySection,
        key,
        pb_api.GetDiscoverySectionPageResponse.fromBuffer,
      );
      if (cached != null && cached.isFresh) {
        return DiscoverySectionPageResult.fromProto(cached.value);
      }
    }

    return CacheStore.instance.singleflight('discoverySection:$key', () async {
      final epoch = CacheStore.instance.clearEpoch;
      final token = await AuthService.getRawToken() ?? '';
      final response = await DiscoveryApi.getDiscoverySectionPageResponse(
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
        token: token,
      );
      await CacheStore.instance.writeProto(
        CacheNamespace.discoverySection,
        key,
        response,
        expectedEpoch: epoch,
      );
      return DiscoverySectionPageResult.fromProto(response);
    });
  }

  /// Fetches and caches up to 50 chronological 7-day media list stories for [userId].
  static Future<List<UserActivity>> getUserStories(
    int userId, {
    int? nowEpoch,
    bool forceRefresh = false,
  }) async {
    final targetNow =
        nowEpoch ?? (DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000);
    final minCreatedAt = targetNow - storiesWindowSeconds;
    final key = 'stories:$userId';

    if (!forceRefresh) {
      final cached = await CacheStore.instance.readProto(
        CacheNamespace.userStories,
        key,
        pb_api.GetUserActivitiesResponse.fromBuffer,
      );
      if (cached != null && cached.isFresh) {
        return mergeUserStoriesForViewer(
          const <UserActivity>[],
          cached.value.activities.map(UserActivity.fromProto).toList(),
          minCreatedAt: minCreatedAt,
        );
      }
    }

    return CacheStore.instance.singleflight('userStories:$userId', () async {
      final epoch = CacheStore.instance.clearEpoch;
      final token = await AuthService.getRawToken() ?? '';
      final response = fetchUserActivitiesOverride != null
          ? await fetchUserActivitiesOverride!(userId, token)
          : await UserApi.getUserActivitiesResponse(
              userId: userId,
              perPage: maxStoriesPerUser,
              typeIn: const <String>['MEDIA_LIST'],
              token: token,
            );
      await CacheStore.instance.writeProto(
        CacheNamespace.userStories,
        key,
        response,
        expectedEpoch: epoch,
      );
      return mergeUserStoriesForViewer(
        const <UserActivity>[],
        response.activities.map(UserActivity.fromProto).toList(),
        minCreatedAt: minCreatedAt,
      );
    });
  }

  /// Merges, filters, deduplicates, and chronologically caps up to 50 user stories.
  static List<UserActivity> mergeUserStoriesForViewer(
    List<UserActivity> discovered,
    List<UserActivity> fetched, {
    int? minCreatedAt,
  }) {
    final byId = <int, UserActivity>{};

    void addList(List<UserActivity> source) {
      for (final activity in source) {
        if (activity.id <= 0) continue;
        if (activity.kind != UserActivityKind.list) continue;
        final media = activity.media;
        if (media == null || media.id <= 0) continue;
        if (minCreatedAt != null && activity.createdAt < minCreatedAt) {
          continue;
        }
        byId[activity.id] = activity;
      }
    }

    addList(discovered);
    addList(fetched);

    final merged = byId.values.toList()
      ..sort((a, b) {
        final cmp = a.createdAt.compareTo(b.createdAt);
        if (cmp != 0) return cmp;
        return a.id.compareTo(b.id);
      });

    if (merged.length > maxStoriesPerUser) {
      return merged.sublist(merged.length - maxStoriesPerUser);
    }
    return merged;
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

  /// Clears all persisted seen story activity markers.
  static Future<void> clearSeenStoryActivityIds() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(keySeenStoryActivityIds);
  }
}

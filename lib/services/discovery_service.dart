import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../api/discovery_api.dart';
import '../models/home_discovery.dart';
import '../utils/season_utils.dart';
import 'auth_service.dart';

/// Service coordinating Home Discovery data fetching and story seen-state persistence.
class DiscoveryService {
  /// SharedPreferences key storing the user-to-activity high-water mark JSON map.
  static const String keySeenStoryActivityIds = 'seen_story_activity_ids_v1';

  /// Lookback window in seconds for followed users' story activities (7 days).
  static const int storiesWindowSeconds = 7 * 86400;

  /// Fetches the Home Discovery feed computed relative to [now] (or current UTC time).
  static Future<HomeDiscoveryData> getHomeDiscovery({
    bool isAdult = false,
    DateTime? now,
    List<int> airingMediaIds = const <int>[],
  }) async {
    final targetNow = (now ?? DateTime.now()).toUtc();
    final nowEpoch = targetNow.millisecondsSinceEpoch ~/ 1000;
    final upcomingSeason = SeasonUtils.nextSeason(targetNow);
    final token = await AuthService.getRawToken() ?? '';
    final sanitizedIds = <int>{
      for (final id in airingMediaIds)
        if (id > 0) id,
    }.toList();

    return DiscoveryApi.getHomeDiscovery(
      airingAtGreater: nowEpoch,
      nextSeason: upcomingSeason.season.apiValue,
      nextSeasonYear: upcomingSeason.year,
      isAdult: isAdult,
      storiesMinCreatedAt: nowEpoch - storiesWindowSeconds,
      airingMediaIds: sanitizedIds,
      token: token,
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

  /// Clears all persisted seen story activity markers.
  static Future<void> clearSeenStoryActivityIds() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(keySeenStoryActivityIds);
  }
}

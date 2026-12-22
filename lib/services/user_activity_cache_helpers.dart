import 'package:goodanime/models/activity/activity.dart';

import '../proto/api.pb.dart';
import 'cache/cache.dart';

/// Metadata for a cached user activity page entry.
typedef UserActivityCacheMeta = ({int userId, int page, List<String> typeIn});

/// Default page size for cached user activity requests.
const int defaultUserActivitiesPerPage = 25;

final Map<String, UserActivityCacheMeta> _activityCacheKeys =
    <String, UserActivityCacheMeta>{};

/// Clears tracked user activity cache keys from memory.
void clearTrackedUserActivityCacheKeys() {
  _activityCacheKeys.clear();
}

/// Builds the cache key for a user activity page request.
String userActivitiesCacheKey(
  int userId,
  int page,
  int perPage,
  List<String> typeIn,
) => 'v2:$userId:$page:$perPage:${typeIn.join(",")}';

/// Records a user activity cache entry for subsequent in-place patching.
void trackUserActivityCacheKey(
  String key,
  int userId,
  int page,
  List<String> typeIn,
) {
  _activityCacheKeys[key] = (
    userId: userId,
    page: page,
    typeIn: List<String>.unmodifiable(typeIn),
  );
}

Map<String, UserActivityCacheMeta> _canonicalPageOneEntries(
  int userId,
  List<List<String>> typeFilters,
) {
  final entries = <String, UserActivityCacheMeta>{};
  for (final typeIn in typeFilters) {
    final key = userActivitiesCacheKey(
      userId,
      1,
      defaultUserActivitiesPerPage,
      typeIn,
    );
    entries[key] = (
      userId: userId,
      page: 1,
      typeIn: List<String>.unmodifiable(typeIn),
    );
  }
  return entries;
}

Future<void> _patchTrackedActivityPages(
  UserActivityPage Function(
    UserActivityCacheMeta meta,
    UserActivityPage currentPage,
  )
  transform, {
  Map<String, UserActivityCacheMeta> extraEntries = const {},
}) async {
  final candidates = <String, UserActivityCacheMeta>{
    ...extraEntries,
    ..._activityCacheKeys,
  };
  for (final entry in candidates.entries) {
    await CacheStore.instance.patchProto<GetUserActivitiesResponse>(
      CacheNamespace.activities,
      entry.key,
      GetUserActivitiesResponse.fromBuffer,
      (proto) {
        final currentPage = UserActivityPage.fromProto(proto);
        final updatedPage = transform(entry.value, currentPage);
        return identical(updatedPage, currentPage)
            ? null
            : updatedPage.toProto();
      },
    );
  }
}

/// Inserts or updates [activity] in tracked and canonical page-1 user activity caches.
Future<void> upsertCachedUserActivityEntry(
  UserActivity activity, {
  bool isCreate = true,
}) async {
  final targetUserId = activity.kind == UserActivityKind.message
      ? (activity.recipient?.id ?? activity.user?.id)
      : activity.user?.id;
  if (targetUserId == null || targetUserId <= 0) return;

  final activityType = activity.type.toUpperCase();
  final extraEntries = _canonicalPageOneEntries(targetUserId, [
    const <String>[],
    <String>[activityType],
    if (activity.kind == UserActivityKind.list)
      const <String>['ANIME_LIST', 'MANGA_LIST'],
  ]);
  await _patchTrackedActivityPages((meta, currentPage) {
    if (meta.userId != targetUserId) return currentPage;
    if (meta.page == 1) {
      final typeMatches =
          meta.typeIn.isEmpty ||
          meta.typeIn.any((t) => t.toUpperCase() == activityType);
      if (!typeMatches) return currentPage;
      return currentPage.upsertTop(activity, prependIfMissing: isCreate);
    }
    return currentPage.upsertTop(activity, prependIfMissing: false);
  }, extraEntries: extraEntries);
}

/// Removes any cached activity matching [activityId] from tracked and canonical page-1 caches.
Future<void> removeCachedUserActivityEntry(
  int activityId,
  int? viewerId,
) async {
  final extraEntries = (viewerId != null && viewerId > 0)
      ? _canonicalPageOneEntries(viewerId, [
          for (final filter in UserActivityTypeFilter.values) filter.apiTypes,
        ])
      : const <String, UserActivityCacheMeta>{};
  await _patchTrackedActivityPages((_, currentPage) {
    return currentPage.removeById(activityId);
  }, extraEntries: extraEntries);
}

/// Adjusts `replyCount` by [delta] for [activityId] across tracked and canonical page-1 caches.
Future<void> patchCachedUserActivityReplyCountEntry(
  int activityId,
  int delta,
  int? viewerId,
) async {
  if (delta == 0) return;
  final extraEntries = (viewerId != null && viewerId > 0)
      ? _canonicalPageOneEntries(viewerId, [
          for (final filter in UserActivityTypeFilter.values) filter.apiTypes,
        ])
      : const <String, UserActivityCacheMeta>{};
  await _patchTrackedActivityPages((_, currentPage) {
    final idx = currentPage.activities.indexWhere((a) => a.id == activityId);
    if (idx == -1) return currentPage;
    final target = currentPage.activities[idx];
    final nextCount = (target.replyCount + delta).clamp(0, 1 << 30);
    return currentPage.upsertTop(
      target.copyWith(replyCount: nextCount),
      prependIfMissing: false,
    );
  }, extraEntries: extraEntries);
}

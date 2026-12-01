import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:protobuf/protobuf.dart';

import '../api/activity_api.dart';
import '../proto/api.pb.dart';
import '../proto/user.pb.dart' as pb_user;
import 'auth_service.dart';
import 'cache/cache.dart';
import 'user_service.dart';

/// High-level service handling activity and reply caching and mutations.
class ActivityService {
  static const int _defaultRepliesPerPage = 25;
  static final VoidCallback _clearHook = _clearMemoryCache;
  static final Map<int, ({int activityId, int page, int perPage})>
  _replyLocations = <int, ({int activityId, int page, int perPage})>{};
  static final Set<String> _feedCacheKeys = <String>{};

  /// Optional test override for fetching global or following activity feed pages.
  @visibleForTesting
  static Future<UserActivityPage> Function({
    required bool isFollowing,
    required bool hasReplies,
    required List<String> typeIn,
    required int page,
    required int perPage,
    required String token,
  })?
  fetchActivityFeedOverride;

  /// Optional test override for fetching a single activity by ID.
  @visibleForTesting
  static Future<UserActivity> Function({
    required int activityId,
    required String token,
  })?
  fetchActivityByIdOverride;

  /// Optional test override for fetching paginated activity replies.
  @visibleForTesting
  static Future<ActivityRepliesPage> Function({
    required int activityId,
    required int page,
    required int perPage,
    required String token,
  })?
  fetchActivityRepliesOverride;

  /// Optional test override for saving an activity reply.
  @visibleForTesting
  static Future<ActivityReply> Function({
    required int activityId,
    required String text,
    int? replyId,
    required String token,
  })?
  saveActivityReplyOverride;

  /// Optional test override for toggling reply like status.
  @visibleForTesting
  static Future<ToggleActivityReplyLikeResponse> Function({
    required int replyId,
    required String token,
  })?
  toggleActivityReplyLikeOverride;

  static void _clearMemoryCache() {
    _replyLocations.clear();
    _feedCacheKeys.clear();
  }

  /// Clears in-memory reply location mappings and test overrides.
  @visibleForTesting
  static void resetForTesting() {
    _clearMemoryCache();
    fetchActivityFeedOverride = null;
    fetchActivityByIdOverride = null;
    fetchActivityRepliesOverride = null;
    saveActivityReplyOverride = null;
    toggleActivityReplyLikeOverride = null;
  }

  static String _activityKey(int activityId) => 'v1:$activityId';

  static String _repliesKey(int activityId, int page, int perPage) =>
      'v1:$activityId:$page:$perPage';

  static void _trackReplyLocations(
    int activityId,
    int page,
    int perPage,
    List<ActivityReply> replies,
  ) {
    for (final reply in replies) {
      if (reply.id > 0) {
        _replyLocations[reply.id] = (
          activityId: activityId,
          page: page,
          perPage: perPage,
        );
      }
    }
  }

  static Future<TResult>
  _getOrFetchCached<TProto extends GeneratedMessage, TResult>({
    required CacheNamespace namespace,
    required String key,
    required String singleflightKey,
    required TProto Function(Uint8List bytes) decoder,
    required TResult Function(TProto proto) fromProto,
    required TProto Function(TResult value) toProto,
    required Future<TResult> Function(String token) fetcher,
    bool forceRefresh = false,
    void Function(TResult fresh)? onBackgroundUpdated,
    void Function(Object error)? onBackgroundError,
  }) async {
    CacheStore.instance.registerClearHook(_clearHook);

    if (!forceRefresh) {
      final cached = await CacheStore.instance.readProto(
        namespace,
        key,
        decoder,
      );
      if (cached != null) {
        final value = fromProto(cached.value);
        if (!cached.isFresh && RateLimitGuard.canRunBackgroundRefresh()) {
          unawaited(
            _fetchAndCache(
              namespace: namespace,
              key: key,
              singleflightKey: singleflightKey,
              toProto: toProto,
              fetcher: fetcher,
            ).then(
              (fresh) => onBackgroundUpdated?.call(fresh),
              onError: (Object error) => onBackgroundError?.call(error),
            ),
          );
        }
        return value;
      }
    }

    return _fetchAndCache(
      namespace: namespace,
      key: key,
      singleflightKey: singleflightKey,
      toProto: toProto,
      fetcher: fetcher,
    );
  }

  static Future<TResult>
  _fetchAndCache<TProto extends GeneratedMessage, TResult>({
    required CacheNamespace namespace,
    required String key,
    required String singleflightKey,
    required TProto Function(TResult value) toProto,
    required Future<TResult> Function(String token) fetcher,
  }) {
    return CacheStore.instance.singleflight(singleflightKey, () async {
      final epoch = CacheStore.instance.clearEpoch;
      final token = await AuthService.getRawToken() ?? '';
      final result = await fetcher(token);
      await CacheStore.instance.writeProto(
        namespace,
        key,
        toProto(result),
        expectedEpoch: epoch,
      );
      return result;
    });
  }

  /// Fetches paginated home activity feed entries with 5-minute caching and SWR.
  static Future<UserActivityPage> getActivityFeed({
    required ActivityFeedScope scope,
    ActivityFeedTypeFilter filter = ActivityFeedTypeFilter.all,
    bool hasReplies = false,
    int page = 1,
    int perPage = 25,
    bool forceRefresh = false,
    void Function(UserActivityPage fresh)? onBackgroundUpdated,
    void Function(Object error)? onBackgroundError,
  }) async {
    final viewerId = scope.isFollowing
        ? (await UserService.getCachedUserId() ?? await UserService.getUserId())
        : null;
    final scopeOwner = scope.isFollowing ? '${viewerId ?? 0}' : 'all';
    final key =
        'v1:${scope.name}:$scopeOwner:${filter.name}:r${hasReplies ? 1 : 0}:$page:$perPage';
    _feedCacheKeys.add(key);

    return _getOrFetchCached<GetActivityFeedResponse, UserActivityPage>(
      namespace: CacheNamespace.activityFeed,
      key: key,
      singleflightKey: 'activityFeed:$key',
      decoder: GetActivityFeedResponse.fromBuffer,
      fromProto: UserActivityPage.fromFeedProto,
      toProto: (feedPage) => feedPage.toFeedProto(),
      fetcher: (token) {
        if (fetchActivityFeedOverride != null) {
          return fetchActivityFeedOverride!(
            isFollowing: scope.isFollowing,
            hasReplies: hasReplies,
            typeIn: filter.apiTypes,
            page: page,
            perPage: perPage,
            token: token,
          );
        }
        return ActivityApi.getActivityFeed(
          isFollowing: scope.isFollowing,
          hasReplies: hasReplies,
          typeIn: filter.apiTypes,
          page: page,
          perPage: perPage,
          token: token,
        );
      },
      forceRefresh: forceRefresh,
      onBackgroundUpdated: onBackgroundUpdated,
      onBackgroundError: onBackgroundError,
    );
  }

  /// Fetches a single activity by [activityId] with 5-minute caching and SWR.
  static Future<UserActivity> getActivityById(
    int activityId, {
    bool forceRefresh = false,
    void Function(UserActivity fresh)? onBackgroundUpdated,
    void Function(Object error)? onBackgroundError,
  }) {
    final key = _activityKey(activityId);
    return _getOrFetchCached<pb_user.UserActivity, UserActivity>(
      namespace: CacheNamespace.activityDetail,
      key: key,
      singleflightKey: 'activityDetail:$activityId',
      decoder: pb_user.UserActivity.fromBuffer,
      fromProto: UserActivity.fromProto,
      toProto: (activity) => activity.toProto(),
      fetcher: (token) {
        if (fetchActivityByIdOverride != null) {
          return fetchActivityByIdOverride!(
            activityId: activityId,
            token: token,
          );
        }
        return ActivityApi.getActivityById(
          activityId: activityId,
          token: token,
        );
      },
      forceRefresh: forceRefresh,
      onBackgroundUpdated: onBackgroundUpdated,
      onBackgroundError: onBackgroundError,
    );
  }

  /// Fetches paginated replies for [activityId] with 5-minute caching and SWR.
  static Future<ActivityRepliesPage> getActivityReplies(
    int activityId, {
    int page = 1,
    int perPage = _defaultRepliesPerPage,
    bool forceRefresh = false,
    void Function(ActivityRepliesPage fresh)? onBackgroundUpdated,
    void Function(Object error)? onBackgroundError,
  }) async {
    final key = _repliesKey(activityId, page, perPage);
    final result =
        await _getOrFetchCached<
          GetActivityRepliesResponse,
          ActivityRepliesPage
        >(
          namespace: CacheNamespace.activityReplies,
          key: key,
          singleflightKey: 'activityReplies:$key',
          decoder: GetActivityRepliesResponse.fromBuffer,
          fromProto: ActivityRepliesPage.fromProto,
          toProto: (repliesPage) => repliesPage.toProto(),
          fetcher: (token) {
            if (fetchActivityRepliesOverride != null) {
              return fetchActivityRepliesOverride!(
                activityId: activityId,
                page: page,
                perPage: perPage,
                token: token,
              );
            }
            return ActivityApi.getActivityReplies(
              activityId: activityId,
              page: page,
              perPage: perPage,
              token: token,
            );
          },
          forceRefresh: forceRefresh,
          onBackgroundUpdated: (fresh) {
            _trackReplyLocations(activityId, page, perPage, fresh.replies);
            onBackgroundUpdated?.call(fresh);
          },
          onBackgroundError: onBackgroundError,
        );
    _trackReplyLocations(activityId, page, perPage, result.replies);
    return result;
  }

  /// Posts a new reply or edits an existing reply and patches cached pages.
  static Future<ActivityReply> saveActivityReply({
    required int activityId,
    required String text,
    int? replyId,
  }) async {
    final ActivityReply reply;
    if (saveActivityReplyOverride != null) {
      final token = await AuthService.getRawToken() ?? '';
      reply = await saveActivityReplyOverride!(
        activityId: activityId,
        text: text,
        replyId: replyId,
        token: token,
      );
    } else {
      final token = await AuthService.getValidToken();
      reply = await ActivityApi.saveActivityReply(
        activityId: activityId,
        text: text,
        replyId: replyId,
        token: token,
      );
    }

    CacheStore.instance.registerClearHook(_clearHook);
    if (reply.id > 0) {
      _replyLocations[reply.id] = (
        activityId: activityId,
        page: 1,
        perPage: _defaultRepliesPerPage,
      );
    }

    final repliesKey = _repliesKey(activityId, 1, _defaultRepliesPerPage);
    final cachedReplies = await CacheStore.instance.readProto(
      CacheNamespace.activityReplies,
      repliesKey,
      GetActivityRepliesResponse.fromBuffer,
    );
    if (cachedReplies != null) {
      final currentPage = ActivityRepliesPage.fromProto(cachedReplies.value);
      final updatedReplies = List<ActivityReply>.of(currentPage.replies);
      final targetId = replyId ?? reply.id;
      final existingIdx = updatedReplies.indexWhere((r) => r.id == targetId);
      var nextTotal = currentPage.total;

      if (existingIdx != -1) {
        updatedReplies[existingIdx] = reply;
      } else {
        updatedReplies.add(reply);
        nextTotal = currentPage.total + 1;
      }

      final patchedPage = ActivityRepliesPage(
        pageInfo: currentPage.pageInfo,
        total: nextTotal,
        replies: updatedReplies,
      );
      await CacheStore.instance.writeProto(
        CacheNamespace.activityReplies,
        repliesKey,
        patchedPage.toProto(),
      );
    }

    if (replyId == null) {
      final activityKey = _activityKey(activityId);
      final cachedActivity = await CacheStore.instance.readProto(
        CacheNamespace.activityDetail,
        activityKey,
        pb_user.UserActivity.fromBuffer,
      );
      if (cachedActivity != null) {
        final currentActivity = UserActivity.fromProto(cachedActivity.value);
        final updatedActivity = currentActivity.copyWith(
          replyCount: currentActivity.replyCount + 1,
        );
        await CacheStore.instance.writeProto(
          CacheNamespace.activityDetail,
          activityKey,
          updatedActivity.toProto(),
        );
      }
      await _patchCachedFeedEntries(
        activityId,
        (current) => current.copyWith(replyCount: current.replyCount + 1),
      );
    }

    return reply;
  }

  /// Toggles the like status of an activity reply and patches cached replies.
  static Future<ToggleActivityReplyLikeResponse> toggleActivityReplyLike(
    int replyId, {
    int? activityId,
    int page = 1,
    int perPage = _defaultRepliesPerPage,
  }) async {
    final ToggleActivityReplyLikeResponse res;
    if (toggleActivityReplyLikeOverride != null) {
      final token = await AuthService.getRawToken() ?? '';
      res = await toggleActivityReplyLikeOverride!(
        replyId: replyId,
        token: token,
      );
    } else {
      final token = await AuthService.getValidToken();
      res = await ActivityApi.toggleActivityReplyLike(
        replyId: replyId,
        token: token,
      );
    }

    final location = activityId != null
        ? (activityId: activityId, page: page, perPage: perPage)
        : _replyLocations[replyId];
    if (location != null) {
      final repliesKey = _repliesKey(
        location.activityId,
        location.page,
        location.perPage,
      );
      final cached = await CacheStore.instance.readProto(
        CacheNamespace.activityReplies,
        repliesKey,
        GetActivityRepliesResponse.fromBuffer,
      );
      if (cached != null) {
        final currentPage = ActivityRepliesPage.fromProto(cached.value);
        final updatedReplies = List<ActivityReply>.of(currentPage.replies);
        final idx = updatedReplies.indexWhere((r) => r.id == replyId);
        if (idx != -1) {
          final existing = updatedReplies[idx];
          final viewerId = await UserService.getCachedUserId();
          final nextLiked = viewerId != null
              ? res.likedUserIds.contains(viewerId)
              : !existing.isLiked;
          final nextCount = res.likedUserIds.isNotEmpty
              ? res.likedUserIds.length
              : (nextLiked ? existing.likeCount + 1 : 0);
          updatedReplies[idx] = existing.copyWith(
            isLiked: nextLiked,
            likeCount: nextCount,
          );
          final patchedPage = ActivityRepliesPage(
            pageInfo: currentPage.pageInfo,
            total: currentPage.total,
            replies: updatedReplies,
          );
          await CacheStore.instance.writeProto(
            CacheNamespace.activityReplies,
            repliesKey,
            patchedPage.toProto(),
          );
        }
      }
    }

    return res;
  }

  static UserActivity _applyActivityLikeUpdate(
    UserActivity current,
    List<int> likedUserIds,
    int? resolvedViewerId,
  ) {
    final nextLiked = resolvedViewerId != null
        ? likedUserIds.contains(resolvedViewerId)
        : !current.isLiked;
    final nextCount = likedUserIds.isNotEmpty
        ? likedUserIds.length
        : (nextLiked ? current.likeCount + 1 : 0);
    return current.copyWith(isLiked: nextLiked, likeCount: nextCount);
  }

  static Future<void> _patchCachedFeedEntries(
    int activityId,
    UserActivity Function(UserActivity current) transform,
  ) async {
    for (final feedKey in _feedCacheKeys.toList()) {
      final cachedFeed = await CacheStore.instance.readProto(
        CacheNamespace.activityFeed,
        feedKey,
        GetActivityFeedResponse.fromBuffer,
      );
      if (cachedFeed == null) continue;
      final feedPage = UserActivityPage.fromFeedProto(cachedFeed.value);
      final idx = feedPage.activities.indexWhere((a) => a.id == activityId);
      if (idx == -1) continue;
      final updatedActivities = List<UserActivity>.of(feedPage.activities);
      updatedActivities[idx] = transform(updatedActivities[idx]);
      final updatedFeed = UserActivityPage(
        pageInfo: feedPage.pageInfo,
        activities: updatedActivities,
      );
      await CacheStore.instance.writeProto(
        CacheNamespace.activityFeed,
        feedKey,
        updatedFeed.toFeedProto(),
      );
    }
  }

  /// Patches cached activity like state after [MediaService.toggleActivityLike].
  static Future<void> patchCachedActivityLike(
    int activityId,
    List<int> likedUserIds, {
    int? viewerId,
  }) async {
    final resolvedViewerId = viewerId ?? await UserService.getCachedUserId();
    final activityKey = _activityKey(activityId);
    final cached = await CacheStore.instance.readProto(
      CacheNamespace.activityDetail,
      activityKey,
      pb_user.UserActivity.fromBuffer,
    );
    if (cached != null) {
      final updated = _applyActivityLikeUpdate(
        UserActivity.fromProto(cached.value),
        likedUserIds,
        resolvedViewerId,
      );
      await CacheStore.instance.writeProto(
        CacheNamespace.activityDetail,
        activityKey,
        updated.toProto(),
      );
    }

    await _patchCachedFeedEntries(
      activityId,
      (current) =>
          _applyActivityLikeUpdate(current, likedUserIds, resolvedViewerId),
    );
  }
}

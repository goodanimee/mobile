import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:protobuf/protobuf.dart';

import '../api/activity_api.dart';
import '../proto/api.pb.dart';
import '../proto/user.pb.dart' as pb_user;
import 'auth_service.dart';
import 'cache/cache.dart';
import 'discovery_service.dart';
import 'user_service.dart';

/// Event emitted when an activity is created or edited.
typedef ActivityUpdateEvent = ({UserActivity activity, bool isCreate});

/// High-level service handling activity and reply caching and mutations.
class ActivityService {
  static const int _defaultFeedPerPage = 25;
  static const int _defaultRepliesPerPage = 25;
  static final VoidCallback _clearHook = _clearMemoryCache;
  static final Map<int, ({int activityId, int page, int perPage})>
  _replyLocations = <int, ({int activityId, int page, int perPage})>{};
  static final Map<int, Set<String>> _replyPageKeys = <int, Set<String>>{};
  static final StreamController<int> _deletedActivityController =
      StreamController<int>.broadcast();
  static final StreamController<ActivityUpdateEvent>
  _updatedActivityController =
      StreamController<ActivityUpdateEvent>.broadcast();

  /// Broadcast stream of deleted activity IDs after successful deletion.
  static Stream<int> get deletedActivityStream =>
      _deletedActivityController.stream;

  /// Broadcast stream of created or edited activities after successful save.
  static Stream<ActivityUpdateEvent> get updatedActivityStream =>
      _updatedActivityController.stream;
  static final Map<
    String,
    ({
      ActivityFeedScope scope,
      ActivityFeedTypeFilter filter,
      bool hasReplies,
      int page,
    })
  >
  _feedCacheKeys =
      <
        String,
        ({
          ActivityFeedScope scope,
          ActivityFeedTypeFilter filter,
          bool hasReplies,
          int page,
        })
      >{};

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

  /// Optional test override for saving a text status activity.
  @visibleForTesting
  static Future<UserActivity> Function({
    int? id,
    required String text,
    required String token,
  })?
  saveTextActivityOverride;

  /// Optional test override for saving a profile message activity.
  @visibleForTesting
  static Future<UserActivity> Function({
    int? id,
    required int recipientId,
    required String message,
    required bool isPrivate,
    required String token,
  })?
  saveMessageActivityOverride;

  /// Optional test override for deleting an activity.
  @visibleForTesting
  static Future<bool> Function({
    required int activityId,
    required String token,
  })?
  deleteActivityOverride;

  /// Optional test override for deleting an activity reply.
  @visibleForTesting
  static Future<bool> Function({required int replyId, required String token})?
  deleteActivityReplyOverride;

  static void _clearMemoryCache() {
    _replyLocations.clear();
    _replyPageKeys.clear();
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
    saveTextActivityOverride = null;
    saveMessageActivityOverride = null;
    deleteActivityOverride = null;
    deleteActivityReplyOverride = null;
  }

  static String _activityKey(int activityId) => 'v2:$activityId';

  static String _repliesKey(int activityId, int page, int perPage) =>
      'v2:$activityId:$page:$perPage';

  static Set<String> _candidateReplyKeys(int activityId, [int? replyId]) {
    final keys = <String>{
      ...?_replyPageKeys[activityId],
      _repliesKey(activityId, 1, _defaultRepliesPerPage),
    };
    if (replyId != null) {
      final loc = _replyLocations[replyId];
      if (loc != null && loc.activityId == activityId) {
        keys.add(_repliesKey(loc.activityId, loc.page, loc.perPage));
      }
    }
    return keys;
  }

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

  static String _feedKey(
    ActivityFeedScope scope,
    String scopeOwner,
    ActivityFeedTypeFilter filter,
    bool hasReplies,
    int page,
    int perPage,
  ) =>
      'v2:${scope.name}:$scopeOwner:${filter.name}:r${hasReplies ? 1 : 0}:$page:$perPage';

  /// Fetches paginated home activity feed entries with 5-minute caching and SWR.
  static Future<UserActivityPage> getActivityFeed({
    required ActivityFeedScope scope,
    ActivityFeedTypeFilter filter = ActivityFeedTypeFilter.all,
    bool hasReplies = false,
    int page = 1,
    int perPage = _defaultFeedPerPage,
    bool forceRefresh = false,
    void Function(UserActivityPage fresh)? onBackgroundUpdated,
    void Function(Object error)? onBackgroundError,
  }) async {
    final viewerId = scope.isFollowing
        ? (await UserService.getCachedUserId() ?? await UserService.getUserId())
        : null;
    final scopeOwner = scope.isFollowing ? '${viewerId ?? 0}' : 'all';
    final key = _feedKey(scope, scopeOwner, filter, hasReplies, page, perPage);
    _feedCacheKeys[key] = (
      scope: scope,
      filter: filter,
      hasReplies: hasReplies,
      page: page,
    );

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
    _replyPageKeys.putIfAbsent(activityId, () => <String>{}).add(key);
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
    final isEditing = replyId != null;

    if (isEditing) {
      final candidateKeys = _candidateReplyKeys(activityId, replyId);
      for (final repliesKey in candidateKeys) {
        final cachedReplies = await CacheStore.instance.readProto(
          CacheNamespace.activityReplies,
          repliesKey,
          GetActivityRepliesResponse.fromBuffer,
        );
        if (cachedReplies == null) continue;
        final currentPage = ActivityRepliesPage.fromProto(cachedReplies.value);
        final idx = currentPage.replies.indexWhere(
          (r) => r.id == replyId || (reply.id > 0 && r.id == reply.id),
        );
        if (idx == -1) continue;
        final updatedReplies = List<ActivityReply>.of(currentPage.replies);
        updatedReplies[idx] = reply;
        final patchedPage = ActivityRepliesPage(
          pageInfo: currentPage.pageInfo,
          total: currentPage.total,
          replies: updatedReplies,
        );
        await CacheStore.instance.writeProto(
          CacheNamespace.activityReplies,
          repliesKey,
          patchedPage.toProto(),
          now: cachedReplies.updatedAt,
        );
      }
      return reply;
    }

    if (reply.id > 0) {
      _replyLocations[reply.id] = (
        activityId: activityId,
        page: 1,
        perPage: _defaultRepliesPerPage,
      );
    }

    final page1Key = _repliesKey(activityId, 1, _defaultRepliesPerPage);
    for (final repliesKey in _candidateReplyKeys(activityId)) {
      final cachedReplies = await CacheStore.instance.readProto(
        CacheNamespace.activityReplies,
        repliesKey,
        GetActivityRepliesResponse.fromBuffer,
      );
      if (cachedReplies == null) continue;
      final currentPage = ActivityRepliesPage.fromProto(cachedReplies.value);
      final updatedReplies = List<ActivityReply>.of(currentPage.replies);
      var nextTotal = currentPage.total;

      if (repliesKey == page1Key) {
        final existingIdx = reply.id > 0
            ? updatedReplies.indexWhere((r) => r.id == reply.id)
            : -1;
        if (existingIdx != -1) {
          updatedReplies[existingIdx] = reply;
        } else {
          updatedReplies.add(reply);
          nextTotal = currentPage.total + 1;
        }
      } else {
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
        now: cachedReplies.updatedAt,
      );
    }

    final updatedActivity = await _patchActivityDetail(
      activityId,
      (current) => current.copyWith(replyCount: current.replyCount + 1),
    );
    await _patchCachedFeedEntries(
      activityId,
      (current) => current.copyWith(replyCount: current.replyCount + 1),
    );
    await UserService.patchCachedUserActivityReplyCount(activityId, 1);
    if (updatedActivity != null) {
      await DiscoveryService.patchCachedStoryActivity(updatedActivity);
    } else {
      await DiscoveryService.patchCachedStoryReplyCount(activityId, 1);
    }

    return reply;
  }

  /// Creates or updates a text status activity and patches cached pages.
  static Future<UserActivity> saveTextActivity({
    int? id,
    required String text,
  }) async {
    final UserActivity activity;
    if (saveTextActivityOverride != null) {
      final token = await AuthService.getRawToken() ?? '';
      activity = await saveTextActivityOverride!(
        id: id,
        text: text,
        token: token,
      );
    } else {
      final token = await AuthService.getValidToken();
      activity = await ActivityApi.saveTextActivity(
        id: id,
        text: text,
        token: token,
      );
    }

    final isCreate = id == null || id <= 0;
    await _syncSavedActivityCaches(activity, isCreate: isCreate);
    return activity;
  }

  /// Creates or updates a profile wall message activity and patches cached pages.
  static Future<UserActivity> saveMessageActivity({
    int? id,
    required int recipientId,
    required String message,
    bool isPrivate = false,
  }) async {
    final UserActivity activity;
    if (saveMessageActivityOverride != null) {
      final token = await AuthService.getRawToken() ?? '';
      activity = await saveMessageActivityOverride!(
        id: id,
        recipientId: recipientId,
        message: message,
        isPrivate: isPrivate,
        token: token,
      );
    } else {
      final token = await AuthService.getValidToken();
      activity = await ActivityApi.saveMessageActivity(
        id: id,
        recipientId: recipientId,
        message: message,
        isPrivate: isPrivate,
        token: token,
      );
    }

    final isCreate = id == null || id <= 0;
    await _syncSavedActivityCaches(activity, isCreate: isCreate);
    return activity;
  }

  /// Deletes an activity by [activityId] and removes it from all cached pages.
  static Future<bool> deleteActivity(int activityId) async {
    final bool deleted;
    if (deleteActivityOverride != null) {
      final token = await AuthService.getRawToken() ?? '';
      deleted = await deleteActivityOverride!(
        activityId: activityId,
        token: token,
      );
    } else {
      final token = await AuthService.getValidToken();
      deleted = await ActivityApi.deleteActivity(activityId, token: token);
    }
    if (!deleted) return false;

    CacheStore.instance.registerClearHook(_clearHook);
    await CacheStore.instance.delete(
      CacheNamespace.activityDetail,
      _activityKey(activityId),
    );
    final replyKeys = <String>{
      ...?_replyPageKeys.remove(activityId),
      _repliesKey(activityId, 1, _defaultRepliesPerPage),
    };
    for (final replyKey in replyKeys) {
      await CacheStore.instance.delete(
        CacheNamespace.activityReplies,
        replyKey,
      );
    }
    _replyLocations.removeWhere((_, loc) => loc.activityId == activityId);

    await _patchCachedFeedPages(
      (_, feedPage) => feedPage.removeById(activityId),
    );
    await UserService.removeCachedUserActivity(activityId);
    await DiscoveryService.patchCachedStoryDelete(activityId);
    _deletedActivityController.add(activityId);
    return true;
  }

  /// Deletes an activity reply and updates reply caches and counts in-place.
  static Future<bool> deleteActivityReply({
    required int activityId,
    required int replyId,
  }) async {
    final bool deleted;
    if (deleteActivityReplyOverride != null) {
      final token = await AuthService.getRawToken() ?? '';
      deleted = await deleteActivityReplyOverride!(
        replyId: replyId,
        token: token,
      );
    } else {
      final token = await AuthService.getValidToken();
      deleted = await ActivityApi.deleteActivityReply(replyId, token: token);
    }
    if (!deleted) return false;

    CacheStore.instance.registerClearHook(_clearHook);
    for (final repliesKey in _candidateReplyKeys(activityId, replyId)) {
      final cachedReplies = await CacheStore.instance.readProto(
        CacheNamespace.activityReplies,
        repliesKey,
        GetActivityRepliesResponse.fromBuffer,
      );
      if (cachedReplies == null) continue;
      final currentPage = ActivityRepliesPage.fromProto(cachedReplies.value);
      final removedPage = currentPage.removeById(replyId);
      final patchedPage = identical(removedPage, currentPage)
          ? ActivityRepliesPage(
              pageInfo: currentPage.pageInfo,
              total: (currentPage.total - 1).clamp(0, currentPage.total),
              replies: currentPage.replies,
            )
          : removedPage;
      await CacheStore.instance.writeProto(
        CacheNamespace.activityReplies,
        repliesKey,
        patchedPage.toProto(),
        now: cachedReplies.updatedAt,
      );
    }
    _replyLocations.remove(replyId);

    final updatedActivity = await _patchActivityDetail(
      activityId,
      (current) => current.copyWith(
        replyCount: current.replyCount > 0 ? current.replyCount - 1 : 0,
      ),
    );
    await _patchCachedFeedEntries(
      activityId,
      (current) => current.copyWith(
        replyCount: current.replyCount > 0 ? current.replyCount - 1 : 0,
      ),
    );
    await UserService.patchCachedUserActivityReplyCount(activityId, -1);
    if (updatedActivity != null) {
      await DiscoveryService.patchCachedStoryActivity(updatedActivity);
    } else {
      await DiscoveryService.patchCachedStoryReplyCount(activityId, -1);
    }
    return true;
  }

  static Future<void> _syncSavedActivityCaches(
    UserActivity activity, {
    required bool isCreate,
  }) async {
    CacheStore.instance.registerClearHook(_clearHook);
    await CacheStore.instance.writeProto(
      CacheNamespace.activityDetail,
      _activityKey(activity.id),
      activity.toProto(),
    );
    final activityType = activity.type.toUpperCase();
    await _patchCachedFeedPages((meta, feedPage) {
      final shouldPrepend =
          isCreate &&
          activity.kind != UserActivityKind.message &&
          meta.page == 1 &&
          !meta.hasReplies &&
          meta.filter.apiTypes.contains(activityType);
      return feedPage.upsertTop(activity, prependIfMissing: shouldPrepend);
    });
    await UserService.upsertCachedUserActivity(activity, isCreate: isCreate);
    await DiscoveryService.patchCachedStoryActivity(activity);
    _updatedActivityController.add((activity: activity, isCreate: isCreate));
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
            now: cached.updatedAt,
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

  static Future<UserActivity?> _patchActivityDetail(
    int activityId,
    UserActivity Function(UserActivity current) transform,
  ) async {
    final activityKey = _activityKey(activityId);
    final cached = await CacheStore.instance.readProto(
      CacheNamespace.activityDetail,
      activityKey,
      pb_user.UserActivity.fromBuffer,
    );
    if (cached == null) return null;
    final updated = transform(UserActivity.fromProto(cached.value));
    await CacheStore.instance.writeProto(
      CacheNamespace.activityDetail,
      activityKey,
      updated.toProto(),
      now: cached.updatedAt,
    );
    return updated;
  }

  static Future<void> _patchCachedFeedPages(
    UserActivityPage Function(
      ({
        ActivityFeedScope scope,
        ActivityFeedTypeFilter filter,
        bool hasReplies,
        int page,
      })
      meta,
      UserActivityPage feedPage,
    )
    transform,
  ) async {
    final candidates =
        <
          String,
          ({
            ActivityFeedScope scope,
            ActivityFeedTypeFilter filter,
            bool hasReplies,
            int page,
          })
        >{};

    final viewerId = await UserService.getCachedUserId();
    for (final filter in ActivityFeedTypeFilter.values) {
      final globalKey = _feedKey(
        ActivityFeedScope.global,
        'all',
        filter,
        false,
        1,
        _defaultFeedPerPage,
      );
      candidates[globalKey] = (
        scope: ActivityFeedScope.global,
        filter: filter,
        hasReplies: false,
        page: 1,
      );
      if (viewerId != null && viewerId > 0) {
        final followingKey = _feedKey(
          ActivityFeedScope.following,
          '$viewerId',
          filter,
          false,
          1,
          _defaultFeedPerPage,
        );
        candidates[followingKey] = (
          scope: ActivityFeedScope.following,
          filter: filter,
          hasReplies: false,
          page: 1,
        );
      }
    }
    candidates.addAll(_feedCacheKeys);

    for (final entry in candidates.entries) {
      final cachedFeed = await CacheStore.instance.readProto(
        CacheNamespace.activityFeed,
        entry.key,
        GetActivityFeedResponse.fromBuffer,
      );
      if (cachedFeed == null) continue;
      final feedPage = UserActivityPage.fromFeedProto(cachedFeed.value);
      final updatedFeed = transform(entry.value, feedPage);
      if (identical(updatedFeed, feedPage)) continue;
      await CacheStore.instance.writeProto(
        CacheNamespace.activityFeed,
        entry.key,
        updatedFeed.toFeedProto(),
        now: cachedFeed.updatedAt,
      );
    }
  }

  static Future<void> _patchCachedFeedEntries(
    int activityId,
    UserActivity Function(UserActivity current) transform,
  ) {
    return _patchCachedFeedPages((_, feedPage) {
      final idx = feedPage.activities.indexWhere((a) => a.id == activityId);
      if (idx == -1) return feedPage;
      final target = feedPage.activities[idx];
      return feedPage.upsertTop(transform(target), prependIfMissing: false);
    });
  }

  /// Patches cached activity like state after [MediaService.toggleActivityLike].
  static Future<void> patchCachedActivityLike(
    int activityId,
    List<int> likedUserIds, {
    int? viewerId,
  }) async {
    final resolvedViewerId = viewerId ?? await UserService.getCachedUserId();
    await _patchActivityDetail(
      activityId,
      (current) =>
          _applyActivityLikeUpdate(current, likedUserIds, resolvedViewerId),
    );
    await _patchCachedFeedEntries(
      activityId,
      (current) =>
          _applyActivityLikeUpdate(current, likedUserIds, resolvedViewerId),
    );
  }
}

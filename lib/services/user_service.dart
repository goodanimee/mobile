import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/ffi_core.dart';
import '../api/user_api.dart';
import '../proto/api.pb.dart';
import '../proto/user.pb.dart' as pb_user;
import '../proto/viewer.pb.dart' as pb_viewer;
import 'app_settings_service.dart';
import 'auth_service.dart';
import 'cache/cache.dart';
import 'notification_service.dart';

typedef _UserActivityMeta = ({int userId, int page, List<String> typeIn});

/// Service for managing user/viewer accounts, profiles, social lists, and stats.
class UserService {
  static const String _viewerCacheKey = 'v1:viewer';
  static const String _legacyCachedUserKey = 'cached_viewer';
  static const String _legacyCachedAtKey = 'cached_viewer_at';
  static const int _defaultActivitiesPerPage = 25;
  static final VoidCallback _clearHook = _clearMemoryCache;
  static final Map<String, _UserActivityMeta> _activityCacheKeys =
      <String, _UserActivityMeta>{};

  static void _clearMemoryCache() {
    _activityCacheKeys.clear();
  }

  /// Optional test override for fetching the authenticated viewer.
  @visibleForTesting
  static Future<Viewer> Function(String token)? fetchViewerOverride;

  /// Optional test override for fetching a user profile.
  @visibleForTesting
  static Future<UserProfile> Function({
    int? userId,
    String? username,
    required String token,
  })?
  fetchUserProfileOverride;

  /// Optional test override for toggling follow status.
  @visibleForTesting
  static Future<ToggleFollowResponse> Function(int userId, String token)?
  toggleFollowOverride;

  /// Optional test override for fetching user activities.
  @visibleForTesting
  static Future<UserActivityPage> Function({
    required int userId,
    required int page,
    required int perPage,
    required List<String> typeIn,
    required String token,
  })?
  fetchUserActivitiesOverride;

  /// Optional test override for fetching user favourites.
  @visibleForTesting
  static Future<UserFavourites> Function({
    required int userId,
    required String category,
    required int page,
    required int perPage,
    required String token,
  })?
  fetchUserFavouritesOverride;

  /// Optional test override for fetching user followers or following lists.
  @visibleForTesting
  static Future<SocialUserPage> Function({
    required int userId,
    required bool isFollowers,
    required int page,
    required int perPage,
    required String token,
  })?
  fetchUserSocialOverride;

  /// Optional test override for fetching user statistics.
  @visibleForTesting
  static Future<UserStatistics> Function({
    required int userId,
    required String token,
  })?
  fetchUserStatisticsOverride;

  /// Optional test override for updating user options.
  @visibleForTesting
  static Future<UpdateUserOptionsResponse> Function({
    String? titleLanguage,
    String? staffNameLanguage,
    bool? displayAdultContent,
    bool? includeAdultContentInSearch,
    bool? displayAdultActivities,
    bool? restrictMessagesToFollowing,
    required String token,
  })?
  updateUserOptionsOverride;

  /// Restores test overrides to defaults.
  @visibleForTesting
  static void resetForTesting() {
    _clearMemoryCache();
    fetchViewerOverride = null;
    fetchUserProfileOverride = null;
    toggleFollowOverride = null;
    fetchUserActivitiesOverride = null;
    fetchUserFavouritesOverride = null;
    fetchUserSocialOverride = null;
    fetchUserStatisticsOverride = null;
    updateUserOptionsOverride = null;
  }

  static String _profileKey({int? userId, String? username}) {
    if (userId != null && userId > 0) {
      return 'v1:id:$userId';
    }
    return 'v1:name:${username!.trim().toLowerCase()}';
  }

  /// Returns the cached viewer ID from local storage without network calls.
  static Future<int?> getCachedUserId() async {
    final cached = await CacheStore.instance.readProto(
      CacheNamespace.viewer,
      _viewerCacheKey,
      pb_viewer.Viewer.fromBuffer,
    );
    if (cached == null || cached.value.id <= 0) return null;
    return cached.value.id;
  }

  /// Retrieves the cached or remote user ID.
  static Future<int?> getUserId() async {
    final viewer = await getViewer();
    return viewer?.id;
  }

  static void _seedViewerSettings(
    Viewer viewer, {
    bool fromFreshNetwork = false,
  }) {
    NotificationService.seedUnreadCount(
      viewer.unreadNotificationCount,
      fromFreshNetwork: fromFreshNetwork,
    );
    unawaited(
      AppSettingsService.seedTitleLanguageFromViewer(
        viewer.titleLanguage,
        fromFreshNetwork: fromFreshNetwork,
      ),
    );
    unawaited(
      AppSettingsService.seedStaffNameLanguageFromViewer(
        viewer.staffNameLanguage,
        fromFreshNetwork: fromFreshNetwork,
      ),
    );
    unawaited(
      AppSettingsService.seedDisplayAdultContentFromViewer(
        viewer.displayAdultContent,
        fromFreshNetwork: fromFreshNetwork,
      ),
    );
    unawaited(
      AppSettingsService.seedIncludeAdultContentInSearchFromViewer(
        viewer.includeAdultContentInSearch,
        fromFreshNetwork: fromFreshNetwork,
      ),
    );
    unawaited(
      AppSettingsService.seedDisplayAdultActivitiesFromViewer(
        viewer.displayAdultActivities,
        fromFreshNetwork: fromFreshNetwork,
      ),
    );
    unawaited(
      AppSettingsService.seedRestrictMessagesToFollowingFromViewer(
        viewer.restrictMessagesToFollowing,
        fromFreshNetwork: fromFreshNetwork,
      ),
    );
  }

  /// Retrieves the viewer profile from [CacheStore] or network with SWR.
  static Future<Viewer?> getViewer({bool forceRefresh = false}) async {
    if (!forceRefresh) {
      final cached = await CacheStore.instance.readProto(
        CacheNamespace.viewer,
        _viewerCacheKey,
        pb_viewer.Viewer.fromBuffer,
      );
      if (cached != null) {
        final viewer = Viewer.fromProto(cached.value);
        _seedViewerSettings(viewer);
        if (!cached.isFresh && RateLimitGuard.canRunBackgroundRefresh()) {
          unawaited(_fetchAndCacheViewer().then((_) {}, onError: (_) {}));
        }
        return viewer;
      }
    }

    try {
      return await _fetchAndCacheViewer();
    } on RateLimitException {
      final stale = await CacheStore.instance.readProto(
        CacheNamespace.viewer,
        _viewerCacheKey,
        pb_viewer.Viewer.fromBuffer,
      );
      if (stale != null) {
        final viewer = Viewer.fromProto(stale.value);
        _seedViewerSettings(viewer);
        return viewer;
      }
      rethrow;
    } catch (_) {
      final stale = await CacheStore.instance.readProto(
        CacheNamespace.viewer,
        _viewerCacheKey,
        pb_viewer.Viewer.fromBuffer,
      );
      if (stale != null) {
        final viewer = Viewer.fromProto(stale.value);
        _seedViewerSettings(viewer);
        return viewer;
      }
      return null;
    }
  }

  static Future<Viewer> _fetchAndCacheViewer() {
    return CacheStore.instance.singleflight('viewer:v1', () async {
      final epoch = CacheStore.instance.clearEpoch;
      final String token;
      final Viewer viewer;
      if (fetchViewerOverride != null) {
        token = await AuthService.getRawToken() ?? '';
        viewer = await fetchViewerOverride!(token);
      } else {
        token = await AuthService.getValidToken();
        viewer = await UserApi.fetchViewer(token);
      }
      await CacheStore.instance.writeProto(
        CacheNamespace.viewer,
        _viewerCacheKey,
        viewer.toProto(),
        expectedEpoch: epoch,
      );
      _seedViewerSettings(viewer, fromFreshNetwork: true);
      return viewer;
    });
  }

  /// Updates user options on AniList and patches the cached viewer profile.
  static Future<void> updateUserOptions({
    TitleLanguage? titleLanguage,
    StaffNameLanguage? staffNameLanguage,
    bool? displayAdultContent,
    bool? includeAdultContentInSearch,
    bool? displayAdultActivities,
    bool? restrictMessagesToFollowing,
  }) async {
    if (titleLanguage == null &&
        staffNameLanguage == null &&
        displayAdultContent == null &&
        includeAdultContentInSearch == null &&
        displayAdultActivities == null &&
        restrictMessagesToFollowing == null) {
      return;
    }
    final token = updateUserOptionsOverride != null
        ? (await AuthService.getRawToken() ?? '')
        : await AuthService.getValidToken();
    final resp = updateUserOptionsOverride != null
        ? await updateUserOptionsOverride!(
            titleLanguage: titleLanguage?.anilistValue,
            staffNameLanguage: staffNameLanguage?.anilistValue,
            displayAdultContent: displayAdultContent,
            includeAdultContentInSearch: includeAdultContentInSearch,
            displayAdultActivities: displayAdultActivities,
            restrictMessagesToFollowing: restrictMessagesToFollowing,
            token: token,
          )
        : await UserApi.updateUserOptions(
            titleLanguage: titleLanguage?.anilistValue,
            staffNameLanguage: staffNameLanguage?.anilistValue,
            displayAdultContent: displayAdultContent,
            includeAdultContentInSearch: includeAdultContentInSearch,
            displayAdultActivities: displayAdultActivities,
            restrictMessagesToFollowing: restrictMessagesToFollowing,
            token: token,
          );
    await CacheStore.instance.patchProto<pb_viewer.Viewer>(
      CacheNamespace.viewer,
      _viewerCacheKey,
      pb_viewer.Viewer.fromBuffer,
      (current) {
        final updated = current.deepCopy();
        var changed = false;
        if (titleLanguage != null || resp.titleLanguage.isNotEmpty) {
          final nextTitle = resp.titleLanguage.isNotEmpty
              ? resp.titleLanguage
              : titleLanguage!.anilistValue;
          if (updated.titleLanguage != nextTitle) {
            updated.titleLanguage = nextTitle;
            changed = true;
          }
        }
        if (staffNameLanguage != null || resp.staffNameLanguage.isNotEmpty) {
          final nextStaff = resp.staffNameLanguage.isNotEmpty
              ? resp.staffNameLanguage
              : staffNameLanguage!.anilistValue;
          if (updated.staffNameLanguage != nextStaff) {
            updated.staffNameLanguage = nextStaff;
            changed = true;
          }
        }
        if (displayAdultContent != null || resp.hasDisplayAdultContent()) {
          final nextAdult = resp.hasDisplayAdultContent()
              ? resp.displayAdultContent
              : displayAdultContent!;
          if (updated.displayAdultContent != nextAdult) {
            updated.displayAdultContent = nextAdult;
            changed = true;
          }
        }
        if (includeAdultContentInSearch != null ||
            resp.hasIncludeAdultContentInSearch()) {
          final nextSearch = resp.hasIncludeAdultContentInSearch()
              ? resp.includeAdultContentInSearch
              : includeAdultContentInSearch!;
          if (updated.includeAdultContentInSearch != nextSearch) {
            updated.includeAdultContentInSearch = nextSearch;
            changed = true;
          }
        }
        if (displayAdultActivities != null ||
            resp.hasDisplayAdultActivities()) {
          final nextActivities = resp.hasDisplayAdultActivities()
              ? resp.displayAdultActivities
              : displayAdultActivities!;
          if (updated.displayAdultActivities != nextActivities) {
            updated.displayAdultActivities = nextActivities;
            changed = true;
          }
        }
        if (restrictMessagesToFollowing != null ||
            resp.hasRestrictMessagesToFollowing()) {
          final nextRestrict = resp.hasRestrictMessagesToFollowing()
              ? resp.restrictMessagesToFollowing
              : restrictMessagesToFollowing!;
          if (updated.restrictMessagesToFollowing != nextRestrict) {
            updated.restrictMessagesToFollowing = nextRestrict;
            changed = true;
          }
        }
        return changed ? updated : null;
      },
    );
  }

  /// Fetches a user profile by [userId] or [username] with 30m caching and SWR.
  static Future<UserProfile?> getUserProfile({
    int? userId,
    String? username,
    bool forceRefresh = false,
    void Function(UserProfile fresh)? onBackgroundUpdated,
    void Function(Object error)? onBackgroundError,
  }) async {
    final hasId = userId != null && userId > 0;
    final trimmedName = username?.trim() ?? '';
    if (!hasId && trimmedName.isEmpty) {
      return null;
    }

    final key = _profileKey(userId: userId, username: trimmedName);
    try {
      return await SwrCache.getOrFetchModel<pb_user.UserProfile, UserProfile>(
        namespace: CacheNamespace.userProfile,
        key: key,
        singleflightKey: 'userProfile:$key',
        decoder: pb_user.UserProfile.fromBuffer,
        fromProto: UserProfile.fromProto,
        toProto: (profile) => profile.toProto(),
        fetcher: (token) {
          if (fetchUserProfileOverride != null) {
            return fetchUserProfileOverride!(
              userId: userId,
              username: username,
              token: token,
            );
          }
          return UserApi.getUserProfile(
            userId: userId,
            username: username,
            token: token,
          );
        },
        forceRefresh: forceRefresh,
        onBackgroundUpdated: onBackgroundUpdated,
        onBackgroundError: onBackgroundError,
      );
    } on RateLimitException {
      rethrow;
    } catch (_) {
      return null;
    }
  }

  /// Toggles follow status for [userId] and patches cached profile if present.
  static Future<bool> toggleFollow(int userId) async {
    final ToggleFollowResponse res;
    if (toggleFollowOverride != null) {
      final token = await AuthService.getRawToken() ?? '';
      res = await toggleFollowOverride!(userId, token);
    } else {
      final token = await AuthService.getValidToken();
      res = await UserApi.toggleFollow(userId, token);
    }

    final patched = await CacheStore.instance.patchProto(
      CacheNamespace.userProfile,
      _profileKey(userId: userId),
      pb_user.UserProfile.fromBuffer,
      (pbCurrent) => UserProfile.fromProto(
        pbCurrent,
      ).copyWith(isFollowing: res.isFollowing).toProto(),
    );
    if (patched != null && patched.name.trim().isNotEmpty) {
      await CacheStore.instance.patchProto(
        CacheNamespace.userProfile,
        _profileKey(username: patched.name),
        pb_user.UserProfile.fromBuffer,
        (_) => patched,
      );
    }

    return res.isFollowing;
  }

  static String _userActivitiesKey(
    int userId,
    int page,
    int perPage,
    List<String> typeIn,
  ) => 'v2:$userId:$page:$perPage:${typeIn.join(",")}';

  static _UserActivityMeta _userActivityMeta(
    int userId,
    int page,
    List<String> typeIn,
  ) => (userId: userId, page: page, typeIn: List<String>.unmodifiable(typeIn));

  static Map<String, _UserActivityMeta> _canonicalPageOneEntries(
    int userId,
    List<List<String>> typeFilters,
  ) {
    final entries = <String, _UserActivityMeta>{};
    for (final typeIn in typeFilters) {
      final key = _userActivitiesKey(
        userId,
        1,
        _defaultActivitiesPerPage,
        typeIn,
      );
      entries[key] = _userActivityMeta(userId, 1, typeIn);
    }
    return entries;
  }

  /// Fetches paginated activities for [userId] with 5m caching and SWR.
  static Future<UserActivityPage> getUserActivities({
    required int userId,
    int page = 1,
    int perPage = _defaultActivitiesPerPage,
    List<String> typeIn = const [],
    bool forceRefresh = false,
    void Function(UserActivityPage fresh)? onBackgroundUpdated,
    void Function(Object error)? onBackgroundError,
  }) {
    final key = _userActivitiesKey(userId, page, perPage, typeIn);
    _activityCacheKeys[key] = _userActivityMeta(userId, page, typeIn);
    return SwrCache.getOrFetchModel<
      GetUserActivitiesResponse,
      UserActivityPage
    >(
      namespace: CacheNamespace.activities,
      key: key,
      singleflightKey: 'userActivities:$key',
      decoder: GetUserActivitiesResponse.fromBuffer,
      fromProto: UserActivityPage.fromProto,
      toProto: (activityPage) => activityPage.toProto(),
      fetcher: (token) {
        if (fetchUserActivitiesOverride != null) {
          return fetchUserActivitiesOverride!(
            userId: userId,
            page: page,
            perPage: perPage,
            typeIn: typeIn,
            token: token,
          );
        }
        return UserApi.getUserActivities(
          userId: userId,
          page: page,
          perPage: perPage,
          typeIn: typeIn,
          token: token,
        );
      },
      forceRefresh: forceRefresh,
      clearHook: _clearHook,
      onBackgroundUpdated: onBackgroundUpdated,
      onBackgroundError: onBackgroundError,
    );
  }

  static Future<void> _patchTrackedActivityPages(
    UserActivityPage Function(
      _UserActivityMeta meta,
      UserActivityPage currentPage,
    )
    transform, {
    Map<String, _UserActivityMeta> extraEntries = const {},
  }) async {
    final candidates = <String, _UserActivityMeta>{
      ...extraEntries,
      ..._activityCacheKeys,
    };
    for (final entry in candidates.entries) {
      final cached = await CacheStore.instance.readProto(
        CacheNamespace.activities,
        entry.key,
        GetUserActivitiesResponse.fromBuffer,
      );
      if (cached == null) continue;
      final currentPage = UserActivityPage.fromProto(cached.value);
      final updatedPage = transform(entry.value, currentPage);
      if (identical(updatedPage, currentPage)) continue;
      await CacheStore.instance.writeProto(
        CacheNamespace.activities,
        entry.key,
        updatedPage.toProto(),
        now: cached.updatedAt,
      );
    }
  }

  /// Inserts or updates [activity] in tracked and canonical page-1 user activity caches.
  static Future<void> upsertCachedUserActivity(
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
  static Future<void> removeCachedUserActivity(int activityId) async {
    final viewerId = await getCachedUserId();
    final extraEntries = (viewerId != null && viewerId > 0)
        ? _canonicalPageOneEntries(viewerId, [
            for (final filter in UserActivityTypeFilter.values) filter.apiTypes,
          ])
        : const <String, _UserActivityMeta>{};
    await _patchTrackedActivityPages((_, currentPage) {
      return currentPage.removeById(activityId);
    }, extraEntries: extraEntries);
  }

  /// Adjusts `replyCount` by [delta] for [activityId] across tracked and canonical page-1 caches.
  static Future<void> patchCachedUserActivityReplyCount(
    int activityId,
    int delta,
  ) async {
    if (delta == 0) return;
    final viewerId = await getCachedUserId();
    final extraEntries = (viewerId != null && viewerId > 0)
        ? _canonicalPageOneEntries(viewerId, [
            for (final filter in UserActivityTypeFilter.values) filter.apiTypes,
          ])
        : const <String, _UserActivityMeta>{};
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

  /// Resolves multiple AniList entity previews in bulk.
  static Future<ResolveAnilistPreviewsResponse> resolveAnilistPreviews(
    ResolveAnilistPreviewsRequest request,
  ) async {
    final token = await AuthService.getRawToken() ?? '';
    return UserApi.resolveAnilistPreviews(request: request, token: token);
  }

  /// Fetches initial or paginated favourites for [userId] with 30m caching and SWR.
  static Future<UserFavourites> getUserFavourites({
    required int userId,
    FavouriteCategory? category,
    int page = 1,
    int perPage = 25,
    bool forceRefresh = false,
    void Function(UserFavourites fresh)? onBackgroundUpdated,
    void Function(Object error)? onBackgroundError,
  }) {
    final categoryKey = category?.apiKey ?? 'all';
    final key = 'v1:$userId:$categoryKey:$page:$perPage';
    return SwrCache.getOrFetchModel<pb_user.UserFavourites, UserFavourites>(
      namespace: CacheNamespace.userFavourites,
      key: key,
      singleflightKey: 'userFavourites:$key',
      decoder: pb_user.UserFavourites.fromBuffer,
      fromProto: UserFavourites.fromProto,
      toProto: (favs) => favs.toProto(),
      fetcher: (token) {
        if (fetchUserFavouritesOverride != null) {
          return fetchUserFavouritesOverride!(
            userId: userId,
            category: category?.apiKey ?? '',
            page: page,
            perPage: perPage,
            token: token,
          );
        }
        return UserApi.getUserFavourites(
          userId: userId,
          category: category?.apiKey ?? '',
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

  /// Fetches paginated following or followers for [userId] with 30m caching and SWR.
  static Future<SocialUserPage> getUserSocial({
    required int userId,
    required bool isFollowers,
    int page = 1,
    int perPage = 30,
    bool forceRefresh = false,
    void Function(SocialUserPage fresh)? onBackgroundUpdated,
    void Function(Object error)? onBackgroundError,
  }) {
    final segmentKey = isFollowers ? 'followers' : 'following';
    final key = 'v1:$userId:$segmentKey:$page:$perPage';
    return SwrCache.getOrFetchModel<GetUserSocialResponse, SocialUserPage>(
      namespace: CacheNamespace.userSocial,
      key: key,
      singleflightKey: 'userSocial:$key',
      decoder: GetUserSocialResponse.fromBuffer,
      fromProto: SocialUserPage.fromProto,
      toProto: (socialPage) => socialPage.toProto(),
      fetcher: (token) {
        if (fetchUserSocialOverride != null) {
          return fetchUserSocialOverride!(
            userId: userId,
            isFollowers: isFollowers,
            page: page,
            perPage: perPage,
            token: token,
          );
        }
        return UserApi.getUserSocial(
          userId: userId,
          isFollowers: isFollowers,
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

  /// Fetches statistics breakdown for [userId] with 30m caching and SWR.
  static Future<UserStatistics> getUserStatistics({
    required int userId,
    bool forceRefresh = false,
    void Function(UserStatistics fresh)? onBackgroundUpdated,
    void Function(Object error)? onBackgroundError,
  }) {
    final key = 'v1:$userId';
    return SwrCache.getOrFetchModel<pb_user.UserStatistics, UserStatistics>(
      namespace: CacheNamespace.userStatistics,
      key: key,
      singleflightKey: 'userStatistics:$key',
      decoder: pb_user.UserStatistics.fromBuffer,
      fromProto: UserStatistics.fromProto,
      toProto: (stats) => stats.toProto(),
      fetcher: (token) {
        if (fetchUserStatisticsOverride != null) {
          return fetchUserStatisticsOverride!(userId: userId, token: token);
        }
        return UserApi.getUserStatistics(userId: userId, token: token);
      },
      forceRefresh: forceRefresh,
      onBackgroundUpdated: onBackgroundUpdated,
      onBackgroundError: onBackgroundError,
    );
  }

  /// Clears cached viewer identity from [CacheStore] and legacy preferences.
  static Future<void> clearCache() async {
    await CacheStore.instance.delete(CacheNamespace.viewer, _viewerCacheKey);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_legacyCachedUserKey);
      await prefs.remove(_legacyCachedAtKey);
    } catch (_) {}
  }
}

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
import 'profile_cache_helpers.dart';
import 'user_activity_cache_helpers.dart';
import 'viewer_options_sync.dart';

/// Service for managing user/viewer accounts, profiles, social lists, and stats.
class UserService {
  static const String _viewerCacheKey = 'v1:viewer';
  static const String _legacyCachedUserKey = 'cached_viewer';
  static const String _legacyCachedAtKey = 'cached_viewer_at';
  static final VoidCallback _clearHook = clearTrackedUserActivityCacheKeys;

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
    String? timezone,
    int? activityMergeTime,
    bool? airingNotifications,
    Map<String, bool>? notificationOptions,
    String? about,
    required String token,
  })?
  updateUserOptionsOverride;

  /// Restores test overrides to defaults.
  @visibleForTesting
  static void resetForTesting() {
    clearTrackedUserActivityCacheKeys();
    fetchViewerOverride = null;
    fetchUserProfileOverride = null;
    toggleFollowOverride = null;
    fetchUserActivitiesOverride = null;
    fetchUserFavouritesOverride = null;
    fetchUserSocialOverride = null;
    fetchUserStatisticsOverride = null;
    updateUserOptionsOverride = null;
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

  /// Retrieves the viewer profile from [CacheStore] or network with SWR.
  static Future<Viewer?> getViewer({bool forceRefresh = false}) async {
    final epoch = CacheStore.instance.clearEpoch;
    if (!forceRefresh) {
      final cached = await CacheStore.instance.readProto(
        CacheNamespace.viewer,
        _viewerCacheKey,
        pb_viewer.Viewer.fromBuffer,
      );
      if (cached != null) {
        final viewer = Viewer.fromProto(cached.value);
        if (CacheStore.instance.clearEpoch == epoch) {
          NotificationService.seedUnreadCount(viewer.unreadNotificationCount);
        }
        unawaited(
          seedViewerSettings(
            viewer,
            expectedEpoch: epoch,
          ).then((_) {}, onError: (_) {}),
        );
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
        if (CacheStore.instance.clearEpoch == epoch) {
          NotificationService.seedUnreadCount(viewer.unreadNotificationCount);
        }
        unawaited(
          seedViewerSettings(
            viewer,
            expectedEpoch: epoch,
          ).then((_) {}, onError: (_) {}),
        );
        return viewer;
      }
      rethrow;
    } on AuthExpiredException {
      rethrow;
    } catch (_) {
      final stale = await CacheStore.instance.readProto(
        CacheNamespace.viewer,
        _viewerCacheKey,
        pb_viewer.Viewer.fromBuffer,
      );
      if (stale != null) {
        final viewer = Viewer.fromProto(stale.value);
        if (CacheStore.instance.clearEpoch == epoch) {
          NotificationService.seedUnreadCount(viewer.unreadNotificationCount);
        }
        unawaited(
          seedViewerSettings(
            viewer,
            expectedEpoch: epoch,
          ).then((_) {}, onError: (_) {}),
        );
        return viewer;
      }
      return null;
    }
  }

  /// Fetches fresh viewer data from AniList and updates local AniList-synced settings.
  static Future<Viewer?> refreshViewerSettings({
    bool Function()? shouldApply,
  }) => _fetchAndCacheViewer(shouldApply: shouldApply);

  static Future<Viewer?> _fetchAndCacheViewer({
    bool Function()? shouldApply,
  }) async {
    final fetched = await CacheStore.instance.singleflight(
      'viewer:v1',
      () async {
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
        if (CacheStore.instance.clearEpoch != epoch) return null;
        await CacheStore.instance.writeProto(
          CacheNamespace.viewer,
          _viewerCacheKey,
          viewer.toProto(),
          expectedEpoch: epoch,
        );
        if (CacheStore.instance.clearEpoch != epoch) return null;
        return (viewer: viewer, epoch: epoch);
      },
    );
    if (fetched == null) return null;
    final applied = await seedViewerSettings(
      fetched.viewer,
      fromFreshNetwork: true,
      expectedEpoch: fetched.epoch,
      shouldApply: shouldApply,
    );
    return applied ? fetched.viewer : null;
  }

  static Future<UpdateUserOptionsResponse> _callUpdateUserOptions({
    String? titleLanguage,
    String? staffNameLanguage,
    bool? displayAdultContent,
    bool? includeAdultContentInSearch,
    bool? displayAdultActivities,
    bool? restrictMessagesToFollowing,
    String? timezone,
    int? activityMergeTime,
    bool? airingNotifications,
    Map<String, bool>? notificationOptions,
    String? about,
  }) async {
    final token = updateUserOptionsOverride != null
        ? (await AuthService.getRawToken() ?? '')
        : await AuthService.getValidToken();
    if (updateUserOptionsOverride != null) {
      return updateUserOptionsOverride!(
        titleLanguage: titleLanguage,
        staffNameLanguage: staffNameLanguage,
        displayAdultContent: displayAdultContent,
        includeAdultContentInSearch: includeAdultContentInSearch,
        displayAdultActivities: displayAdultActivities,
        restrictMessagesToFollowing: restrictMessagesToFollowing,
        timezone: timezone,
        activityMergeTime: activityMergeTime,
        airingNotifications: airingNotifications,
        notificationOptions: notificationOptions,
        about: about,
        token: token,
      );
    }
    return UserApi.updateUserOptions(
      titleLanguage: titleLanguage,
      staffNameLanguage: staffNameLanguage,
      displayAdultContent: displayAdultContent,
      includeAdultContentInSearch: includeAdultContentInSearch,
      displayAdultActivities: displayAdultActivities,
      restrictMessagesToFollowing: restrictMessagesToFollowing,
      timezone: timezone,
      activityMergeTime: activityMergeTime,
      airingNotifications: airingNotifications,
      notificationOptions: notificationOptions,
      about: about,
      token: token,
    );
  }

  /// Updates user options on AniList and patches the cached viewer profile.
  static Future<void> updateUserOptions({
    TitleLanguage? titleLanguage,
    StaffNameLanguage? staffNameLanguage,
    bool? displayAdultContent,
    bool? includeAdultContentInSearch,
    bool? displayAdultActivities,
    bool? restrictMessagesToFollowing,
    String? timezone,
    int? activityMergeTime,
    bool? airingNotifications,
    Map<String, bool>? notificationOptions,
  }) async {
    final hasTimezone = timezone != null && timezone.isNotEmpty;
    final knownNotificationOptions = notificationOptions == null
        ? null
        : <String, bool>{
            for (final entry in notificationOptions.entries)
              if (NotificationPreferencesState.knownTypes.contains(entry.key))
                entry.key: entry.value,
          };
    final hasNotificationOptions =
        knownNotificationOptions != null && knownNotificationOptions.isNotEmpty;
    if (titleLanguage == null &&
        staffNameLanguage == null &&
        displayAdultContent == null &&
        includeAdultContentInSearch == null &&
        displayAdultActivities == null &&
        restrictMessagesToFollowing == null &&
        !hasTimezone &&
        activityMergeTime == null &&
        airingNotifications == null &&
        !hasNotificationOptions) {
      return;
    }
    final resp = await _callUpdateUserOptions(
      titleLanguage: titleLanguage?.anilistValue,
      staffNameLanguage: staffNameLanguage?.anilistValue,
      displayAdultContent: displayAdultContent,
      includeAdultContentInSearch: includeAdultContentInSearch,
      displayAdultActivities: displayAdultActivities,
      restrictMessagesToFollowing: restrictMessagesToFollowing,
      timezone: hasTimezone ? timezone : null,
      activityMergeTime: activityMergeTime,
      airingNotifications: airingNotifications,
      notificationOptions: hasNotificationOptions
          ? knownNotificationOptions
          : null,
    );
    await CacheStore.instance.patchProto<pb_viewer.Viewer>(
      CacheNamespace.viewer,
      _viewerCacheKey,
      pb_viewer.Viewer.fromBuffer,
      (current) => patchViewerOptionsProto(
        current,
        resp,
        titleLanguage: titleLanguage,
        staffNameLanguage: staffNameLanguage,
        displayAdultContent: displayAdultContent,
        includeAdultContentInSearch: includeAdultContentInSearch,
        displayAdultActivities: displayAdultActivities,
        restrictMessagesToFollowing: restrictMessagesToFollowing,
        timezone: hasTimezone ? timezone : null,
        activityMergeTime: activityMergeTime,
        airingNotifications: airingNotifications,
        notificationOptions: hasNotificationOptions
            ? knownNotificationOptions
            : null,
      ),
    );
  }

  /// Updates the authenticated user's profile bio and patches cached profiles.
  static Future<String> updateUserBio(
    String about, {
    int? userId,
    String? username,
  }) async {
    final resp = await _callUpdateUserOptions(about: about);
    final savedBio = resp.hasAbout() ? resp.about : about;
    final resolvedUserId = (userId != null && userId > 0)
        ? userId
        : await getCachedUserId();
    await patchCachedProfileBio(
      about: savedBio,
      userId: resolvedUserId,
      username: username,
    );
    return savedBio;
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

    final key = profileCacheKey(userId: userId, username: trimmedName);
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

    await patchCachedProfile(
      userId: userId,
      patcher: (current) {
        if (current.isFollowing == res.isFollowing) return null;
        return current.deepCopy()..isFollowing = res.isFollowing;
      },
    );

    return res.isFollowing;
  }

  /// Fetches paginated activities for [userId] with 5m caching and SWR.
  static Future<UserActivityPage> getUserActivities({
    required int userId,
    int page = 1,
    int perPage = defaultUserActivitiesPerPage,
    List<String> typeIn = const [],
    bool forceRefresh = false,
    void Function(UserActivityPage fresh)? onBackgroundUpdated,
    void Function(Object error)? onBackgroundError,
  }) {
    final key = userActivitiesCacheKey(userId, page, perPage, typeIn);
    trackUserActivityCacheKey(key, userId, page, typeIn);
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

  /// Inserts or updates [activity] in tracked and canonical page-1 user activity caches.
  static Future<void> upsertCachedUserActivity(
    UserActivity activity, {
    bool isCreate = true,
  }) => upsertCachedUserActivityEntry(activity, isCreate: isCreate);

  /// Removes any cached activity matching [activityId] from tracked and canonical page-1 caches.
  static Future<void> removeCachedUserActivity(int activityId) async {
    await removeCachedUserActivityEntry(activityId, await getCachedUserId());
  }

  /// Adjusts `replyCount` by [delta] for [activityId] across tracked and canonical page-1 caches.
  static Future<void> patchCachedUserActivityReplyCount(
    int activityId,
    int delta,
  ) async {
    await patchCachedUserActivityReplyCountEntry(
      activityId,
      delta,
      await getCachedUserId(),
    );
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

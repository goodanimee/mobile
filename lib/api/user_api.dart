import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/user/user.dart';

import '../proto/api.pb.dart';
import '../proto/viewer.pb.dart' as pb_viewer;
import 'ffi_core.dart';

/// API class for user profile and social operations.
class UserApi {
  /// Fetches viewer information using the provided token.
  static Future<Viewer> fetchViewer(String token) async {
    final response = await FfiCore.callToken(
      'FetchViewer',
      token,
      FetchViewerResponse.fromBuffer,
      (r) => r.error,
      errorContextPrefix: 'Error fetching viewer',
    );
    return Viewer.fromProto(response.viewer);
  }

  /// Fetches a user profile by ID or username.
  static Future<UserProfile> getUserProfile({
    int? userId,
    String? username,
    required String token,
  }) async {
    final request = GetUserProfileRequest();
    if (userId != null && userId > 0) {
      request.userId = userId;
    }
    if (username != null && username.isNotEmpty) {
      request.username = username;
    }

    final response = await FfiCore.callProto(
      'GetUserProfile',
      request,
      token,
      GetUserProfileResponse.fromBuffer,
      (r) => r.error,
    );
    return UserProfile.fromProto(response.profile);
  }

  /// Toggles follow status for a user.
  static Future<ToggleFollowResponse> toggleFollow(int userId, String token) {
    final request = ToggleFollowRequest(userId: userId);
    return FfiCore.callProto(
      'ToggleFollow',
      request,
      token,
      ToggleFollowResponse.fromBuffer,
      (r) => r.error,
    );
  }

  /// Fetches paginated activities for [userId].
  static Future<UserActivityPage> getUserActivities({
    required int userId,
    int page = 1,
    int perPage = 25,
    List<String> typeIn = const [],
    required String token,
  }) async {
    final request = GetUserActivitiesRequest(
      userId: userId,
      page: page,
      perPage: perPage,
      typeIn: typeIn,
    );
    final response = await FfiCore.callProto(
      'GetUserActivities',
      request,
      token,
      GetUserActivitiesResponse.fromBuffer,
      (r) => r.error,
    );
    return UserActivityPage.fromProto(response);
  }

  /// Resolves multiple AniList entity previews in bulk.
  static Future<ResolveAnilistPreviewsResponse> resolveAnilistPreviews({
    required ResolveAnilistPreviewsRequest request,
    required String token,
  }) {
    return FfiCore.callProto(
      'ResolveAnilistPreviews',
      request,
      token,
      ResolveAnilistPreviewsResponse.fromBuffer,
      (r) => r.error,
    );
  }

  /// Fetches all or single-category paginated favourites for [userId].
  static Future<UserFavourites> getUserFavourites({
    required int userId,
    String category = '',
    int page = 1,
    int perPage = 25,
    required String token,
  }) async {
    final request = GetUserFavouritesRequest(
      userId: userId,
      category: category,
      page: page,
      perPage: perPage,
    );
    final response = await FfiCore.callProto(
      'GetUserFavourites',
      request,
      token,
      GetUserFavouritesResponse.fromBuffer,
      (r) => r.error,
    );
    return response.hasFavourites()
        ? UserFavourites.fromProto(response.favourites)
        : const UserFavourites();
  }

  /// Fetches paginated following or followers for [userId].
  static Future<SocialUserPage> getUserSocial({
    required int userId,
    required bool isFollowers,
    int page = 1,
    int perPage = 30,
    required String token,
  }) async {
    final request = GetUserSocialRequest(
      userId: userId,
      isFollowers: isFollowers,
      page: page,
      perPage: perPage,
    );
    final response = await FfiCore.callProto(
      'GetUserSocial',
      request,
      token,
      GetUserSocialResponse.fromBuffer,
      (r) => r.error,
    );
    return SocialUserPage.fromProto(response);
  }

  /// Fetches statistics breakdown for [userId].
  static Future<UserStatistics> getUserStatistics({
    required int userId,
    required String token,
  }) async {
    final request = GetUserStatisticsRequest(userId: userId);
    final response = await FfiCore.callProto(
      'GetUserStatistics',
      request,
      token,
      GetUserStatisticsResponse.fromBuffer,
      (r) => r.error,
    );
    return response.hasStatistics()
        ? UserStatistics.fromProto(response.statistics)
        : const UserStatistics();
  }

  /// Updates the authenticated user's options on AniList.
  static Future<UpdateUserOptionsResponse> updateUserOptions({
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
  }) {
    final request = UpdateUserOptionsRequest();
    if (titleLanguage != null && titleLanguage.isNotEmpty) {
      request.titleLanguage = titleLanguage;
    }
    if (staffNameLanguage != null && staffNameLanguage.isNotEmpty) {
      request.staffNameLanguage = staffNameLanguage;
    }
    if (displayAdultContent != null) {
      request.displayAdultContent = displayAdultContent;
    }
    if (includeAdultContentInSearch != null) {
      request.includeAdultContentInSearch = includeAdultContentInSearch;
    }
    if (displayAdultActivities != null) {
      request.displayAdultActivities = displayAdultActivities;
    }
    if (restrictMessagesToFollowing != null) {
      request.restrictMessagesToFollowing = restrictMessagesToFollowing;
    }
    if (timezone != null && timezone.isNotEmpty) {
      request.timezone = timezone;
    }
    if (activityMergeTime != null) {
      request.activityMergeTime = activityMergeTime;
    }
    if (airingNotifications != null) {
      request.airingNotifications = airingNotifications;
    }
    if (notificationOptions != null && notificationOptions.isNotEmpty) {
      for (final group in anilistNotificationPreferenceGroups) {
        for (final item in group.items) {
          final enabled = notificationOptions[item.type];
          if (enabled != null) {
            request.notificationOptions.add(
              pb_viewer.NotificationOption(type: item.type, enabled: enabled),
            );
          }
        }
      }
    }
    if (about != null) {
      request.about = about;
    }
    return FfiCore.callProto(
      'UpdateUserOptions',
      request,
      token,
      UpdateUserOptionsResponse.fromBuffer,
      (r) => r.error,
    );
  }
}

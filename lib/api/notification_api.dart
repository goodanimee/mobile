import 'package:goodanime/models/notification/app_notification.dart';

import '../proto/api.pb.dart';
import 'ffi_core.dart';

/// API client for AniList notification operations.
class NotificationApi {
  /// Fetches paginated notifications optionally filtered by [typeIn].
  static Future<NotificationPage> getNotifications({
    required int page,
    int perPage = 25,
    List<String> typeIn = const <String>[],
    bool resetNotificationCount = false,
    required String token,
  }) async {
    final request = GetNotificationsRequest(
      page: page,
      perPage: perPage,
      typeIn: typeIn,
      resetNotificationCount: resetNotificationCount,
    );
    final response = await FfiCore.callProto(
      'GetNotifications',
      request,
      token,
      GetNotificationsResponse.fromBuffer,
      (r) => r.error,
    );
    return NotificationPage.fromProto(response);
  }

  /// Fetches the current unread notification count for the authenticated user.
  static Future<int> getUnreadNotificationCount({required String token}) async {
    final response = await FfiCore.callToken(
      'GetUnreadNotificationCount',
      token,
      GetUnreadNotificationCountResponse.fromBuffer,
      (r) => r.error,
    );
    return response.unreadCount;
  }

  /// Accepts or declines a follow request from [userId].
  static Future<RespondFollowRequestResponse> respondFollowRequest({
    required int userId,
    required bool approve,
    required String token,
  }) {
    final request = RespondFollowRequestRequest(
      userId: userId,
      approve: approve,
    );
    return FfiCore.callProto(
      'RespondFollowRequest',
      request,
      token,
      RespondFollowRequestResponse.fromBuffer,
      (r) => r.error,
    );
  }
}

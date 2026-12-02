import 'package:goodanime/models/activity/activity.dart';
import '../proto/api.pb.dart';
import 'ffi_core.dart';

/// API client for AniList activities and comments operations.
class ActivityApi {
  /// Fetches paginated global or following activity feed entries.
  static Future<UserActivityPage> getActivityFeed({
    required bool isFollowing,
    bool hasReplies = false,
    List<String> typeIn = const <String>[],
    int page = 1,
    int perPage = 25,
    required String token,
  }) async {
    final request = GetActivityFeedRequest(
      page: page,
      perPage: perPage,
      isFollowing: isFollowing,
      hasReplies: hasReplies,
      typeIn: typeIn,
    );
    final response = await FfiCore.callProto(
      'GetActivityFeed',
      request,
      token,
      GetActivityFeedResponse.fromBuffer,
      (r) => r.error,
    );
    return UserActivityPage.fromFeedProto(response);
  }

  /// Fetches a single activity by its [activityId].
  static Future<UserActivity> getActivityById({
    required int activityId,
    required String token,
  }) async {
    final request = GetActivityByIdRequest(activityId: activityId);
    final response = await FfiCore.callProto(
      'GetActivityById',
      request,
      token,
      GetActivityByIdResponse.fromBuffer,
      (r) => r.error,
    );
    return UserActivity.fromProto(response.activity);
  }

  /// Fetches paginated replies for [activityId].
  static Future<ActivityRepliesPage> getActivityReplies({
    required int activityId,
    int page = 1,
    int perPage = 25,
    required String token,
  }) async {
    final request = GetActivityRepliesRequest(
      activityId: activityId,
      page: page,
      perPage: perPage,
    );
    final response = await FfiCore.callProto(
      'GetActivityReplies',
      request,
      token,
      GetActivityRepliesResponse.fromBuffer,
      (r) => r.error,
    );
    return ActivityRepliesPage.fromProto(response);
  }

  /// Posts or edits an activity reply.
  static Future<ActivityReply> saveActivityReply({
    required int activityId,
    required String text,
    int? replyId,
    required String token,
  }) async {
    final request = SaveActivityReplyRequest(
      activityId: activityId,
      text: text,
      replyId: replyId,
    );
    final response = await FfiCore.callProto(
      'SaveActivityReply',
      request,
      token,
      SaveActivityReplyResponse.fromBuffer,
      (r) => r.error,
    );
    return ActivityReply.fromProto(response.reply);
  }

  /// Toggles like status for an activity reply.
  static Future<ToggleActivityReplyLikeResponse> toggleActivityReplyLike({
    required int replyId,
    required String token,
  }) {
    final request = ToggleActivityReplyLikeRequest(replyId: replyId);
    return FfiCore.callProto(
      'ToggleActivityReplyLike',
      request,
      token,
      ToggleActivityReplyLikeResponse.fromBuffer,
      (r) => r.error,
    );
  }

  /// Creates or updates a text status activity.
  static Future<UserActivity> saveTextActivity({
    int? id,
    required String text,
    required String token,
  }) async {
    final request = SaveTextActivityRequest(
      id: (id != null && id > 0) ? id : null,
      text: text,
    );
    final response = await FfiCore.callProto(
      'SaveTextActivity',
      request,
      token,
      SaveTextActivityResponse.fromBuffer,
      (r) => r.error,
    );
    return UserActivity.fromProto(response.activity);
  }

  /// Creates or updates a profile wall message activity.
  static Future<UserActivity> saveMessageActivity({
    int? id,
    required int recipientId,
    required String message,
    bool isPrivate = false,
    required String token,
  }) async {
    final request = SaveMessageActivityRequest(
      id: (id != null && id > 0) ? id : null,
      recipientId: recipientId,
      message: message,
      isPrivate: isPrivate,
    );
    final response = await FfiCore.callProto(
      'SaveMessageActivity',
      request,
      token,
      SaveMessageActivityResponse.fromBuffer,
      (r) => r.error,
    );
    return UserActivity.fromProto(response.activity);
  }

  /// Deletes an activity by [id].
  static Future<bool> deleteActivity(int id, {required String token}) async {
    final request = DeleteActivityRequest(id: id);
    final response = await FfiCore.callProto(
      'DeleteActivity',
      request,
      token,
      DeleteActivityResponse.fromBuffer,
      (r) => r.error,
    );
    return response.deleted;
  }

  /// Deletes an activity reply by [id].
  static Future<bool> deleteActivityReply(
    int id, {
    required String token,
  }) async {
    final request = DeleteActivityReplyRequest(id: id);
    final response = await FfiCore.callProto(
      'DeleteActivityReply',
      request,
      token,
      DeleteActivityReplyResponse.fromBuffer,
      (r) => r.error,
    );
    return response.deleted;
  }
}

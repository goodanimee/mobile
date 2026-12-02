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
    final bytes = await FfiCore.executeProtoCall(
      'GetActivityFeed',
      request.writeToBuffer(),
      token,
    );
    final response = GetActivityFeedResponse.fromBuffer(bytes);
    FfiCore.throwIfError(response.error);
    return UserActivityPage.fromFeedProto(response);
  }

  /// Fetches a single activity by its [activityId].
  static Future<UserActivity> getActivityById({
    required int activityId,
    required String token,
  }) async {
    final request = GetActivityByIdRequest(activityId: activityId);
    final bytes = await FfiCore.executeProtoCall(
      'GetActivityById',
      request.writeToBuffer(),
      token,
    );
    final response = GetActivityByIdResponse.fromBuffer(bytes);
    FfiCore.throwIfError(response.error);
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
    final bytes = await FfiCore.executeProtoCall(
      'GetActivityReplies',
      request.writeToBuffer(),
      token,
    );
    final response = GetActivityRepliesResponse.fromBuffer(bytes);
    FfiCore.throwIfError(response.error);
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
    final bytes = await FfiCore.executeProtoCall(
      'SaveActivityReply',
      request.writeToBuffer(),
      token,
    );
    final response = SaveActivityReplyResponse.fromBuffer(bytes);
    FfiCore.throwIfError(response.error);
    return ActivityReply.fromProto(response.reply);
  }

  /// Toggles like status for an activity reply.
  static Future<ToggleActivityReplyLikeResponse> toggleActivityReplyLike({
    required int replyId,
    required String token,
  }) async {
    final request = ToggleActivityReplyLikeRequest(replyId: replyId);
    final bytes = await FfiCore.executeProtoCall(
      'ToggleActivityReplyLike',
      request.writeToBuffer(),
      token,
    );
    final response = ToggleActivityReplyLikeResponse.fromBuffer(bytes);
    FfiCore.throwIfError(response.error);
    return response;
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
    final bytes = await FfiCore.executeProtoCall(
      'SaveTextActivity',
      request.writeToBuffer(),
      token,
    );
    final response = SaveTextActivityResponse.fromBuffer(bytes);
    FfiCore.throwIfError(response.error);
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
    final bytes = await FfiCore.executeProtoCall(
      'SaveMessageActivity',
      request.writeToBuffer(),
      token,
    );
    final response = SaveMessageActivityResponse.fromBuffer(bytes);
    FfiCore.throwIfError(response.error);
    return UserActivity.fromProto(response.activity);
  }

  /// Deletes an activity by [id].
  static Future<bool> deleteActivity(int id, {required String token}) async {
    final request = DeleteActivityRequest(id: id);
    final bytes = await FfiCore.executeProtoCall(
      'DeleteActivity',
      request.writeToBuffer(),
      token,
    );
    final response = DeleteActivityResponse.fromBuffer(bytes);
    FfiCore.throwIfError(response.error);
    return response.deleted;
  }

  /// Deletes an activity reply by [id].
  static Future<bool> deleteActivityReply(
    int id, {
    required String token,
  }) async {
    final request = DeleteActivityReplyRequest(id: id);
    final bytes = await FfiCore.executeProtoCall(
      'DeleteActivityReply',
      request.writeToBuffer(),
      token,
    );
    final response = DeleteActivityReplyResponse.fromBuffer(bytes);
    FfiCore.throwIfError(response.error);
    return response.deleted;
  }
}

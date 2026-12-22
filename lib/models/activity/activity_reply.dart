import '../../proto/api.pb.dart' as pb_api;
import '../../proto/user.pb.dart' as pb;
import '../common/common.dart';
import 'user_activity.dart';

/// Represents a single reply left on an activity.
class ActivityReply {
  /// Unique ID of the reply.
  final int id;

  /// User ID of the reply author.
  final int userId;

  /// ID of the parent activity.
  final int activityId;

  /// Rendered text body (HTML format).
  final String text;

  /// Raw Markdown source body.
  final String textMarkdown;

  /// Creation timestamp in epoch seconds.
  final int createdAt;

  /// Total number of likes on this reply.
  final int likeCount;

  /// Whether the current authenticated viewer liked this reply.
  final bool isLiked;

  /// Author of the reply.
  final UserActivityAuthor? user;

  /// Creates an activity reply.
  const ActivityReply({
    required this.id,
    required this.userId,
    required this.activityId,
    required this.text,
    this.textMarkdown = '',
    this.createdAt = 0,
    this.likeCount = 0,
    this.isLiked = false,
    this.user,
  });

  /// Preferred Markdown content falling back to plain/HTML text.
  String get displayMarkdown =>
      textMarkdown.trim().isNotEmpty ? textMarkdown : text;

  /// Best available editable source text, preferring [textMarkdown] over stripped [text].
  String get editableText {
    if (textMarkdown.trim().isNotEmpty) {
      return textMarkdown;
    }
    return stripHtmlToEditableText(text);
  }

  bool _isOwnedBy(int? currentUserId) {
    if (currentUserId == null || currentUserId <= 0) return false;
    return userId == currentUserId || user?.id == currentUserId;
  }

  /// Whether [currentUserId] is allowed to edit this reply.
  bool canEdit(int? currentUserId) => _isOwnedBy(currentUserId);

  /// Whether [currentUserId] is allowed to delete this reply.
  bool canDelete(int? currentUserId) => _isOwnedBy(currentUserId);

  /// Returns a copy with [isLiked] flipped and [likeCount] adjusted safely.
  ActivityReply toggleLikeOptimistic() {
    final nextLiked = !isLiked;
    final nextCount = nextLiked
        ? likeCount + 1
        : (likeCount > 0 ? likeCount - 1 : 0);
    return copyWith(isLiked: nextLiked, likeCount: nextCount);
  }

  /// Creates an [ActivityReply] from its protobuf representation.
  factory ActivityReply.fromProto(pb.ActivityReply pbObj) {
    return ActivityReply(
      id: pbObj.id,
      userId: pbObj.userId,
      activityId: pbObj.activityId,
      text: pbObj.text,
      textMarkdown: pbObj.textMarkdown,
      createdAt: pbObj.createdAt,
      likeCount: pbObj.likeCount,
      isLiked: pbObj.isLiked,
      user: pbObj.hasUser() ? UserActivityAuthor.fromProto(pbObj.user) : null,
    );
  }

  /// Converts this reply to its protobuf representation.
  pb.ActivityReply toProto() {
    final pbObj = pb.ActivityReply(
      id: id,
      userId: userId,
      activityId: activityId,
      text: text,
      textMarkdown: textMarkdown,
      createdAt: createdAt,
      likeCount: likeCount,
      isLiked: isLiked,
    );
    if (user != null) {
      pbObj.user = user!.toProto();
    }
    return pbObj;
  }

  /// Creates a copy with updated fields.
  ActivityReply copyWith({
    int? id,
    int? userId,
    int? activityId,
    String? text,
    String? textMarkdown,
    int? createdAt,
    int? likeCount,
    bool? isLiked,
    UserActivityAuthor? user,
  }) {
    return ActivityReply(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      activityId: activityId ?? this.activityId,
      text: text ?? this.text,
      textMarkdown: textMarkdown ?? this.textMarkdown,
      createdAt: createdAt ?? this.createdAt,
      likeCount: likeCount ?? this.likeCount,
      isLiked: isLiked ?? this.isLiked,
      user: user ?? this.user,
    );
  }
}

/// Represents a paginated list of activity replies.
class ActivityRepliesPage {
  /// Pagination metadata.
  final PageInfo pageInfo;

  /// Total count of replies available.
  final int total;

  /// Replies in the current page.
  final List<ActivityReply> replies;

  /// Creates an activity replies page.
  const ActivityRepliesPage({
    required this.pageInfo,
    required this.total,
    required this.replies,
  });

  /// Returns a copy with any reply matching [replyId] removed and [total] decremented.
  ActivityRepliesPage removeById(int replyId) {
    final remaining = replies
        .where((r) => r.id != replyId)
        .toList(growable: false);
    if (remaining.length == replies.length) return this;
    final removedCount = replies.length - remaining.length;
    final nextTotal = (total - removedCount).clamp(0, total);
    return ActivityRepliesPage(
      pageInfo: pageInfo,
      total: nextTotal,
      replies: remaining,
    );
  }

  /// Creates an [ActivityRepliesPage] from its protobuf representation.
  factory ActivityRepliesPage.fromProto(
    pb_api.GetActivityRepliesResponse pbObj,
  ) {
    return ActivityRepliesPage(
      pageInfo: PageInfo.fromProto(pbObj.hasPageInfo() ? pbObj.pageInfo : null),
      total: pbObj.total,
      replies: pbObj.replies
          .map(ActivityReply.fromProto)
          .toList(growable: false),
    );
  }

  /// Converts this replies page to its protobuf representation.
  pb_api.GetActivityRepliesResponse toProto() {
    return pb_api.GetActivityRepliesResponse(
      pageInfo: pageInfo.toProto(),
      total: total,
      replies: replies.map((r) => r.toProto()),
    );
  }
}

import '../../proto/api.pb.dart' as pb_api;
import '../../proto/media_min.pb.dart' as pb_media;
import '../../proto/user.pb.dart' as pb;
import '../common/common.dart';
import '../media/media.dart';

/// Filter options for querying a user's activity stream.
enum UserActivityTypeFilter {
  /// All activity types.
  all(label: 'All', apiTypes: <String>[]),

  /// Anime and manga list updates.
  listUpdates(label: 'Lists', apiTypes: <String>['ANIME_LIST', 'MANGA_LIST']),

  /// Text status posts.
  statusPosts(label: 'Posts', apiTypes: <String>['TEXT']),

  /// Profile wall messages.
  messages(label: 'Messages', apiTypes: <String>['MESSAGE']);

  /// Display label for the filter pill.
  final String label;

  /// AniList `ActivityType` enum strings passed to `type_in`.
  final List<String> apiTypes;

  const UserActivityTypeFilter({required this.label, required this.apiTypes});
}

/// Audience scope for the home activity feed.
enum ActivityFeedScope {
  /// Activities from followed users and the signed-in viewer.
  following(label: 'Following', isFollowing: true),

  /// Public global AniList activity stream.
  global(label: 'Global', isFollowing: false);

  /// Display label for the scope toggle.
  final String label;

  /// Whether requests filter to followed users.
  final bool isFollowing;

  const ActivityFeedScope({required this.label, required this.isFollowing});
}

/// Activity type filter options for the home activity feed.
enum ActivityFeedTypeFilter {
  /// Text posts and anime/manga list updates.
  all(label: 'All', apiTypes: <String>['TEXT', 'ANIME_LIST', 'MANGA_LIST']),

  /// Anime and manga list updates only.
  list(label: 'List', apiTypes: <String>['ANIME_LIST', 'MANGA_LIST']),

  /// Text status posts only.
  posts(label: 'Posts', apiTypes: <String>['TEXT']);

  /// Display label for the filter pill.
  final String label;

  /// AniList `ActivityType` enum strings passed to `type_in`.
  final List<String> apiTypes;

  const ActivityFeedTypeFilter({required this.label, required this.apiTypes});
}

/// Discriminator for rendering a [UserActivity] card.
enum UserActivityKind {
  /// Media progress or status update (`ListActivity`).
  list,

  /// Free-form text post (`TextActivity`).
  text,

  /// Wall message from a messenger to a recipient (`MessageActivity`).
  message,
}

/// Minimal user identity attached to an activity entry.
class UserActivityAuthor {
  /// Unique AniList user ID.
  final int id;

  /// Display username.
  final String name;

  /// Large avatar image URL.
  final String avatarLarge;

  /// Medium avatar image URL.
  final String avatarMedium;

  /// Creates an activity author.
  const UserActivityAuthor({
    required this.id,
    required this.name,
    this.avatarLarge = '',
    this.avatarMedium = '',
  });

  /// Preferred non-empty avatar URL.
  String get avatarUrl => avatarLarge.isNotEmpty ? avatarLarge : avatarMedium;

  /// Creates a [UserActivityAuthor] from its protobuf representation.
  factory UserActivityAuthor.fromProto(pb.UserActivityUser pbObj) {
    return UserActivityAuthor(
      id: pbObj.id,
      name: pbObj.name,
      avatarLarge: pbObj.hasAvatar() ? pbObj.avatar.large : '',
      avatarMedium: pbObj.hasAvatar() ? pbObj.avatar.medium : '',
    );
  }

  /// Converts this author to its protobuf representation.
  pb.UserActivityUser toProto() {
    final pbObj = pb.UserActivityUser(id: id, name: name);
    if (avatarLarge.isNotEmpty || avatarMedium.isNotEmpty) {
      pbObj.avatar = pb.UserAvatar(large: avatarLarge, medium: avatarMedium);
    }
    return pbObj;
  }

  /// Creates a copy with updated fields.
  UserActivityAuthor copyWith({
    int? id,
    String? name,
    String? avatarLarge,
    String? avatarMedium,
  }) {
    return UserActivityAuthor(
      id: id ?? this.id,
      name: name ?? this.name,
      avatarLarge: avatarLarge ?? this.avatarLarge,
      avatarMedium: avatarMedium ?? this.avatarMedium,
    );
  }
}

/// Strips simple HTML markup from activity/reply bodies for legacy edit fallback.
String stripHtmlToEditableText(String html) {
  if (html.trim().isEmpty) return '';
  var text = html
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(
        RegExp(r'</(p|div|li|blockquote)>', caseSensitive: false),
        '\n',
      )
      .replaceAll(RegExp(r'<[^>]*>'), '');
  text = text
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&#x27;', "'");
  return text.replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
}

/// Unified model representing a user's list update, status post, or message.
class UserActivity {
  /// Minimum trimmed character length for a text status post.
  static const int textActivityMinLength = 5;

  /// Minimum trimmed character length for a profile message.
  static const int messageActivityMinLength = 2;

  /// Maximum trimmed character length for any status post or message.
  static const int activityMaxLength = 10000;

  /// Activity ID.
  final int id;

  /// AniList activity type (`ANIME_LIST`, `MANGA_LIST`, `TEXT`, `MESSAGE`).
  final String type;

  /// Creation timestamp in epoch seconds.
  final int createdAt;

  /// Whether the authenticated viewer liked this activity.
  final bool isLiked;

  /// Total number of likes.
  final int likeCount;

  /// Total number of replies.
  final int replyCount;

  /// List update status phrase (for `ListActivity`).
  final String status;

  /// List update progress range or number (for `ListActivity`).
  final String progress;

  /// Rendered HTML body (for `TextActivity` and `MessageActivity`).
  final String textHtml;

  /// Raw Markdown source (for `TextActivity` and `MessageActivity`).
  final String textMarkdown;

  /// Whether a message activity is private.
  final bool isPrivate;

  /// Author or messenger of the activity.
  final UserActivityAuthor? user;

  /// Recipient user (for `MessageActivity`).
  final UserActivityAuthor? recipient;

  /// Associated media entry (for `ListActivity`).
  final MediaMin? media;

  /// Creates a user activity.
  const UserActivity({
    required this.id,
    required this.type,
    this.createdAt = 0,
    this.isLiked = false,
    this.likeCount = 0,
    this.replyCount = 0,
    this.status = '',
    this.progress = '',
    this.textHtml = '',
    this.textMarkdown = '',
    this.isPrivate = false,
    this.user,
    this.recipient,
    this.media,
  });

  static String? _validateLength(
    String raw, {
    required int minLength,
    required String label,
  }) {
    final length = raw.trim().runes.length;
    if (length < minLength) {
      return '$label must be at least $minLength characters.';
    }
    if (length > activityMaxLength) {
      return '$label must be at most $activityMaxLength characters.';
    }
    return null;
  }

  /// Validates trimmed status text length (`5..10000`), returning an error or `null`.
  static String? validateStatusText(String raw) {
    return _validateLength(
      raw,
      minLength: textActivityMinLength,
      label: 'Status',
    );
  }

  /// Validates trimmed message text length (`2..10000`), returning an error or `null`.
  static String? validateMessageText(String raw) {
    return _validateLength(
      raw,
      minLength: messageActivityMinLength,
      label: 'Message',
    );
  }

  /// Resolved card kind based on [type].
  UserActivityKind get kind {
    return switch (type.toUpperCase()) {
      'TEXT' => UserActivityKind.text,
      'MESSAGE' => UserActivityKind.message,
      _ => UserActivityKind.list,
    };
  }

  /// Best available editable source text, preferring [textMarkdown] over stripped [textHtml].
  String get editableText {
    if (textMarkdown.trim().isNotEmpty) {
      return textMarkdown;
    }
    return stripHtmlToEditableText(textHtml);
  }

  /// Whether [currentUserId] is allowed to edit this activity.
  bool canEdit(int? currentUserId) {
    if (currentUserId == null || currentUserId <= 0) return false;
    if (kind != UserActivityKind.text && kind != UserActivityKind.message) {
      return false;
    }
    return user?.id == currentUserId;
  }

  /// Whether [currentUserId] is allowed to delete this activity.
  bool canDelete(int? currentUserId) {
    if (currentUserId == null || currentUserId <= 0) return false;
    if (user?.id == currentUserId) return true;
    return kind == UserActivityKind.message && recipient?.id == currentUserId;
  }

  /// Best available display title for [media].
  String get mediaDisplayTitle {
    final title = media?.title;
    if (title == null) return '';
    if (title.userPreferred.isNotEmpty) return title.userPreferred;
    if (title.english.isNotEmpty) return title.english;
    if (title.romaji.isNotEmpty) return title.romaji;
    if (title.native.isNotEmpty) return title.native;
    return '';
  }

  /// Capitalized action prefix before the media title for list activities.
  String get formattedListPrefix {
    final trimmedStatus = status.trim();
    final trimmedProgress = progress.trim();
    if (trimmedStatus.isEmpty) {
      return trimmedProgress.isNotEmpty
          ? 'Updated $trimmedProgress of'
          : 'Updated';
    }
    final capitalized =
        '${trimmedStatus[0].toUpperCase()}${trimmedStatus.substring(1)}';
    if (trimmedProgress.isNotEmpty) {
      return '$capitalized $trimmedProgress of';
    }
    return capitalized;
  }

  /// Full single-string summary for a list activity.
  String get formattedListSummary {
    final prefix = formattedListPrefix;
    final mediaTitle = mediaDisplayTitle;
    if (mediaTitle.isEmpty) return prefix;
    return '$prefix $mediaTitle';
  }

  /// Returns a copy with [isLiked] flipped and [likeCount] adjusted safely.
  UserActivity toggleLikeOptimistic() {
    final nextLiked = !isLiked;
    final nextCount = nextLiked
        ? likeCount + 1
        : (likeCount > 0 ? likeCount - 1 : 0);
    return copyWith(isLiked: nextLiked, likeCount: nextCount);
  }

  /// Creates a [UserActivity] from its protobuf representation.
  factory UserActivity.fromProto(pb.UserActivity pbObj) {
    return UserActivity(
      id: pbObj.id,
      type: pbObj.type,
      createdAt: pbObj.createdAt,
      isLiked: pbObj.isLiked,
      likeCount: pbObj.likeCount,
      replyCount: pbObj.replyCount,
      status: pbObj.status,
      progress: pbObj.progress,
      textHtml: pbObj.textHtml,
      textMarkdown: pbObj.textMarkdown,
      isPrivate: pbObj.isPrivate,
      user: pbObj.hasUser() ? UserActivityAuthor.fromProto(pbObj.user) : null,
      recipient: pbObj.hasRecipient()
          ? UserActivityAuthor.fromProto(pbObj.recipient)
          : null,
      media: pbObj.hasMedia() ? MediaMin.fromProto(pbObj.media) : null,
    );
  }

  /// Converts this activity to its protobuf representation.
  pb.UserActivity toProto() {
    final pbObj = pb.UserActivity(
      id: id,
      type: type,
      createdAt: createdAt,
      isLiked: isLiked,
      likeCount: likeCount,
      replyCount: replyCount,
      status: status,
      progress: progress,
      textHtml: textHtml,
      textMarkdown: textMarkdown,
      isPrivate: isPrivate,
    );
    if (user != null) {
      pbObj.user = user!.toProto();
    }
    if (recipient != null) {
      pbObj.recipient = recipient!.toProto();
    }
    if (media != null) {
      pbObj.media = media!.toProto() as pb_media.MediaMin;
    }
    return pbObj;
  }

  /// Creates a copy of this activity with updated fields.
  UserActivity copyWith({
    int? id,
    String? type,
    int? createdAt,
    bool? isLiked,
    int? likeCount,
    int? replyCount,
    String? status,
    String? progress,
    String? textHtml,
    String? textMarkdown,
    bool? isPrivate,
    UserActivityAuthor? user,
    UserActivityAuthor? recipient,
    MediaMin? media,
  }) {
    return UserActivity(
      id: id ?? this.id,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      isLiked: isLiked ?? this.isLiked,
      likeCount: likeCount ?? this.likeCount,
      replyCount: replyCount ?? this.replyCount,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      textHtml: textHtml ?? this.textHtml,
      textMarkdown: textMarkdown ?? this.textMarkdown,
      isPrivate: isPrivate ?? this.isPrivate,
      user: user ?? this.user,
      recipient: recipient ?? this.recipient,
      media: media ?? this.media,
    );
  }
}

/// Paginated response container for user activities.
class UserActivityPage {
  /// Pagination metadata.
  final PageInfo pageInfo;

  /// Chronological list of activities in this page.
  final List<UserActivity> activities;

  /// Creates a paginated user activity result.
  const UserActivityPage({required this.pageInfo, required this.activities});

  /// Updates an existing matching item in place, or prepends [item] when [prependIfMissing] is true.
  UserActivityPage upsertTop(
    UserActivity item, {
    bool prependIfMissing = true,
  }) {
    final idx = activities.indexWhere((a) => a.id == item.id);
    if (idx != -1) {
      final updated = List<UserActivity>.of(activities);
      updated[idx] = item;
      return UserActivityPage(pageInfo: pageInfo, activities: updated);
    }
    if (!prependIfMissing) return this;
    return UserActivityPage(
      pageInfo: pageInfo,
      activities: <UserActivity>[item, ...activities],
    );
  }

  /// Returns a copy with any activity matching [activityId] removed.
  UserActivityPage removeById(int activityId) {
    final remaining = activities
        .where((a) => a.id != activityId)
        .toList(growable: false);
    if (remaining.length == activities.length) return this;
    return UserActivityPage(pageInfo: pageInfo, activities: remaining);
  }

  /// Creates a [UserActivityPage] from a `GetUserActivitiesResponse` protobuf.
  factory UserActivityPage.fromProto(pb_api.GetUserActivitiesResponse pbObj) {
    return UserActivityPage(
      pageInfo: pbObj.hasPageInfo()
          ? PageInfo.fromProto(pbObj.pageInfo)
          : const PageInfo(hasNextPage: false, currentPage: 1),
      activities: pbObj.activities.map(UserActivity.fromProto).toList(),
    );
  }

  /// Converts this page to a `GetUserActivitiesResponse` protobuf.
  pb_api.GetUserActivitiesResponse toProto() {
    return pb_api.GetUserActivitiesResponse(
      pageInfo: pageInfo.toProto(),
      activities: activities.map((a) => a.toProto()),
    );
  }

  /// Creates a [UserActivityPage] from a `GetActivityFeedResponse` protobuf.
  factory UserActivityPage.fromFeedProto(pb_api.GetActivityFeedResponse pbObj) {
    return UserActivityPage(
      pageInfo: pbObj.hasPageInfo()
          ? PageInfo.fromProto(pbObj.pageInfo)
          : const PageInfo(hasNextPage: false, currentPage: 1),
      activities: pbObj.activities.map(UserActivity.fromProto).toList(),
    );
  }

  /// Converts this page to a `GetActivityFeedResponse` protobuf.
  pb_api.GetActivityFeedResponse toFeedProto() {
    return pb_api.GetActivityFeedResponse(
      pageInfo: pageInfo.toProto(),
      activities: activities.map((a) => a.toProto()),
    );
  }
}

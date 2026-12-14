import '../../proto/api.pb.dart' as pb_api;
import '../../proto/notification.pb.dart' as pb;
import '../activity/user_activity.dart';
import '../common/common.dart';
import '../media/media.dart';

/// Filter category for grouping AniList notification types.
enum NotificationCategory {
  /// All notification types.
  all('All', <String>[]),

  /// Episode airing notifications.
  airing('Airing', <String>['AIRING']),

  /// Social activity notifications.
  activity('Activity', <String>[
    'ACTIVITY_MESSAGE',
    'ACTIVITY_MENTION',
    'ACTIVITY_REPLY',
    'ACTIVITY_REPLY_SUBSCRIBED',
    'ACTIVITY_LIKE',
    'ACTIVITY_REPLY_LIKE',
  ]),

  /// Forum thread and comment notifications.
  forum('Forum', <String>[
    'THREAD_COMMENT_MENTION',
    'THREAD_COMMENT_REPLY',
    'THREAD_SUBSCRIBED',
    'THREAD_COMMENT_LIKE',
    'THREAD_LIKE',
  ]),

  /// Follow and follow-request notifications.
  follows('Follows', <String>[
    'FOLLOWING',
    'FOLLOW_REQUEST',
    'FOLLOW_REQUEST_ACCEPTED',
  ]),

  /// Media database change and deletion notifications.
  media('Media', <String>[
    'RELATED_MEDIA_ADDITION',
    'MEDIA_DATA_CHANGE',
    'MEDIA_MERGE',
    'MEDIA_DELETION',
  ]),

  /// Submission approval and rejection notifications.
  submissions('Submissions', <String>[
    'MEDIA_SUBMISSION_UPDATE',
    'STAFF_SUBMISSION_UPDATE',
    'CHARACTER_SUBMISSION_UPDATE',
  ]);

  /// Display label for the category filter chip.
  final String label;

  /// AniList `NotificationType` values belonging to this category.
  final List<String> apiTypes;

  /// Creates a notification category.
  const NotificationCategory(this.label, this.apiTypes);

  /// Maps an AniList `NotificationType` string to its [NotificationCategory].
  static NotificationCategory fromApiType(String type) {
    final normalized = type.trim().toUpperCase();
    for (final category in NotificationCategory.values) {
      if (category != NotificationCategory.all &&
          category.apiTypes.contains(normalized)) {
        return category;
      }
    }
    return NotificationCategory.all;
  }
}

/// Destination type when opening a notification.
enum NotificationRouteKind {
  /// Media detail page.
  media,

  /// User profile page.
  profile,

  /// Activity detail page.
  activity,

  /// Character detail page.
  character,

  /// Staff detail page.
  staff,

  /// External browser link.
  externalUrl,

  /// No navigation target.
  none,
}

/// Resolved navigation target for a notification tap.
class NotificationRouteTarget {
  /// Destination kind.
  final NotificationRouteKind kind;

  /// Target entity ID when applicable.
  final int? id;

  /// Target username for profile routes.
  final String? username;

  /// External URL for browser routes.
  final String? url;

  /// Minimal staff payload for staff routes.
  final StaffMin? staff;

  /// Minimal character payload for character routes.
  final CharacterMin? character;

  /// Creates a notification route target.
  const NotificationRouteTarget({
    required this.kind,
    this.id,
    this.username,
    this.url,
    this.staff,
    this.character,
  });
}

/// Styled segment of a formatted notification message.
typedef NotificationTextSegment = ({String text, bool emphasized});

/// Forum thread summary attached to a forum notification.
class NotificationThread {
  /// Thread ID.
  final int id;

  /// Thread title.
  final String title;

  /// AniList thread URL.
  final String siteUrl;

  /// Creates a notification thread summary.
  const NotificationThread({this.id = 0, this.title = '', this.siteUrl = ''});

  /// Creates a [NotificationThread] from its protobuf representation.
  factory NotificationThread.fromProto(pb.NotificationThread pbObj) {
    return NotificationThread(
      id: pbObj.id,
      title: pbObj.title,
      siteUrl: pbObj.siteUrl,
    );
  }

  /// Converts this thread summary to its protobuf representation.
  pb.NotificationThread toProto() {
    return pb.NotificationThread(id: id, title: title, siteUrl: siteUrl);
  }
}

/// Domain model representing an AniList user notification.
class AppNotification {
  /// Unique notification ID.
  final int id;

  /// AniList `NotificationType` string.
  final String type;

  /// Creation timestamp in epoch seconds.
  final int createdAt;

  /// Primary context phrase from AniList.
  final String context;

  /// Multi-part context phrases for airing and submission notifications.
  final List<String> contexts;

  /// Moderator reason for media changes, merges, or deletions.
  final String reason;

  /// Submission outcome status.
  final String status;

  /// Reviewer notes for submission updates.
  final String notes;

  /// Aired episode number for `AIRING` notifications.
  final int episode;

  /// Whether a `FOLLOW_REQUEST` is still awaiting action.
  final bool pending;

  /// Associated user ID.
  final int userId;

  /// Associated activity ID.
  final int activityId;

  /// Associated thread comment ID.
  final int commentId;

  /// Associated forum thread ID.
  final int threadId;

  /// Associated media ID.
  final int mediaId;

  /// Associated anime ID for `AIRING` notifications.
  final int animeId;

  /// Submitted media title fallback for media submission updates.
  final String submittedTitle;

  /// Deleted media title for `MEDIA_DELETION` notifications.
  final String deletedMediaTitle;

  /// Merged media titles for `MEDIA_MERGE` notifications.
  final List<String> deletedMediaTitles;

  /// Associated actor user.
  final UserActivityAuthor? user;

  /// Associated media item.
  final MediaMin? media;

  /// Associated staff member.
  final StaffMin? staff;

  /// Associated character.
  final CharacterMin? character;

  /// Associated forum thread.
  final NotificationThread? thread;

  /// Direct URL to the forum comment when available.
  final String commentSiteUrl;

  /// Creates an [AppNotification].
  const AppNotification({
    required this.id,
    required this.type,
    this.createdAt = 0,
    this.context = '',
    this.contexts = const <String>[],
    this.reason = '',
    this.status = '',
    this.notes = '',
    this.episode = 0,
    this.pending = false,
    this.userId = 0,
    this.activityId = 0,
    this.commentId = 0,
    this.threadId = 0,
    this.mediaId = 0,
    this.animeId = 0,
    this.submittedTitle = '',
    this.deletedMediaTitle = '',
    this.deletedMediaTitles = const <String>[],
    this.user,
    this.media,
    this.staff,
    this.character,
    this.thread,
    this.commentSiteUrl = '',
  });

  /// Creates an [AppNotification] from its protobuf representation.
  factory AppNotification.fromProto(pb.NotificationItem pbObj) {
    return AppNotification(
      id: pbObj.id,
      type: pbObj.type,
      createdAt: pbObj.createdAt,
      context: pbObj.context,
      contexts: List<String>.from(pbObj.contexts),
      reason: pbObj.reason,
      status: pbObj.status,
      notes: pbObj.notes,
      episode: pbObj.episode,
      pending: pbObj.pending,
      userId: pbObj.userId,
      activityId: pbObj.activityId,
      commentId: pbObj.commentId,
      threadId: pbObj.threadId,
      mediaId: pbObj.mediaId,
      animeId: pbObj.animeId,
      submittedTitle: pbObj.submittedTitle,
      deletedMediaTitle: pbObj.deletedMediaTitle,
      deletedMediaTitles: List<String>.from(pbObj.deletedMediaTitles),
      user: pbObj.hasUser() ? UserActivityAuthor.fromProto(pbObj.user) : null,
      media: pbObj.hasMedia() ? MediaMin.fromProto(pbObj.media) : null,
      staff: pbObj.hasStaff() ? StaffMin.fromProto(pbObj.staff) : null,
      character: pbObj.hasCharacter()
          ? CharacterMin.fromProto(pbObj.character)
          : null,
      thread: pbObj.hasThread()
          ? NotificationThread.fromProto(pbObj.thread)
          : null,
      commentSiteUrl: pbObj.commentSiteUrl,
    );
  }

  /// Converts this notification to its protobuf representation.
  pb.NotificationItem toProto() {
    final pbObj = pb.NotificationItem(
      id: id,
      type: type,
      createdAt: createdAt,
      context: context,
      contexts: contexts,
      reason: reason,
      status: status,
      notes: notes,
      episode: episode,
      pending: pending,
      userId: userId,
      activityId: activityId,
      commentId: commentId,
      threadId: threadId,
      mediaId: mediaId,
      animeId: animeId,
      submittedTitle: submittedTitle,
      deletedMediaTitle: deletedMediaTitle,
      deletedMediaTitles: deletedMediaTitles,
      commentSiteUrl: commentSiteUrl,
    );
    if (user != null) pbObj.user = user!.toProto();
    if (media != null) pbObj.media = media!.toMinProto();
    if (staff != null) pbObj.staff = staff!.toProto();
    if (character != null) pbObj.character = character!.toProto();
    if (thread != null) pbObj.thread = thread!.toProto();
    return pbObj;
  }

  /// Returns a copy with updated follow-request pending state.
  AppNotification copyWith({bool? pending}) {
    return AppNotification(
      id: id,
      type: type,
      createdAt: createdAt,
      context: context,
      contexts: contexts,
      reason: reason,
      status: status,
      notes: notes,
      episode: episode,
      pending: pending ?? this.pending,
      userId: userId,
      activityId: activityId,
      commentId: commentId,
      threadId: threadId,
      mediaId: mediaId,
      animeId: animeId,
      submittedTitle: submittedTitle,
      deletedMediaTitle: deletedMediaTitle,
      deletedMediaTitles: deletedMediaTitles,
      user: user,
      media: media,
      staff: staff,
      character: character,
      thread: thread,
      commentSiteUrl: commentSiteUrl,
    );
  }

  /// Category bucket derived from [type].
  NotificationCategory get category => NotificationCategory.fromApiType(type);

  /// Whether accept/decline follow-request controls should be active.
  bool get canRespondFollowRequest =>
      type == 'FOLLOW_REQUEST' && pending && userId > 0;

  /// Whether this notification belongs to the forum category.
  bool get isForumType => category == NotificationCategory.forum;

  /// Whether tapping this notification opens an external URL.
  bool get isExternalRoute =>
      routeTarget.kind == NotificationRouteKind.externalUrl;

  /// Optional reason or reviewer notes shown below the main message.
  String? get secondaryText {
    final trimmedReason = reason.trim();
    if (trimmedReason.isNotEmpty) return trimmedReason;
    final trimmedNotes = notes.trim();
    if (trimmedNotes.isNotEmpty) return trimmedNotes;
    return null;
  }

  /// Best available thumbnail URL for this notification.
  String get thumbnailUrl {
    switch (category) {
      case NotificationCategory.follows:
      case NotificationCategory.activity:
      case NotificationCategory.forum:
        return user?.avatarUrl.trim() ?? '';
      case NotificationCategory.airing:
      case NotificationCategory.media:
        if (type == 'MEDIA_DELETION') return '';
        return _bestMediaCoverUrl();
      case NotificationCategory.submissions:
        if (type == 'STAFF_SUBMISSION_UPDATE') {
          return _bestStaffImageUrl();
        }
        if (type == 'CHARACTER_SUBMISSION_UPDATE') {
          return _bestCharacterImageUrl();
        }
        return _bestMediaCoverUrl();
      case NotificationCategory.all:
        return '';
    }
  }

  /// Whether [thumbnailUrl] represents a circular avatar or portrait.
  bool get isCircularThumbnail {
    switch (category) {
      case NotificationCategory.follows:
      case NotificationCategory.activity:
      case NotificationCategory.forum:
        return true;
      case NotificationCategory.submissions:
        return type == 'STAFF_SUBMISSION_UPDATE' ||
            type == 'CHARACTER_SUBMISSION_UPDATE';
      case NotificationCategory.airing:
      case NotificationCategory.media:
      case NotificationCategory.all:
        return false;
    }
  }

  /// Navigation target when tapping the notification body.
  NotificationRouteTarget get routeTarget {
    switch (type) {
      case 'AIRING':
      case 'RELATED_MEDIA_ADDITION':
      case 'MEDIA_DATA_CHANGE':
      case 'MEDIA_MERGE':
      case 'MEDIA_SUBMISSION_UPDATE':
        final resolvedMediaId = (media != null && media!.id > 0)
            ? media!.id
            : (animeId > 0 ? animeId : mediaId);
        if (resolvedMediaId > 0) {
          return NotificationRouteTarget(
            kind: NotificationRouteKind.media,
            id: resolvedMediaId,
          );
        }
        return const NotificationRouteTarget(kind: NotificationRouteKind.none);
      case 'FOLLOWING':
      case 'FOLLOW_REQUEST':
      case 'FOLLOW_REQUEST_ACCEPTED':
        return _profileTargetOrNone();
      case 'STAFF_SUBMISSION_UPDATE':
        if (staff != null && staff!.id > 0) {
          return NotificationRouteTarget(
            kind: NotificationRouteKind.staff,
            id: staff!.id,
            staff: staff,
          );
        }
        return const NotificationRouteTarget(kind: NotificationRouteKind.none);
      case 'CHARACTER_SUBMISSION_UPDATE':
        if (character != null && character!.id > 0) {
          return NotificationRouteTarget(
            kind: NotificationRouteKind.character,
            id: character!.id,
            character: character,
          );
        }
        return const NotificationRouteTarget(kind: NotificationRouteKind.none);
      case 'MEDIA_DELETION':
        return const NotificationRouteTarget(kind: NotificationRouteKind.none);
      default:
        if (category == NotificationCategory.activity) {
          if (activityId > 0) {
            return NotificationRouteTarget(
              kind: NotificationRouteKind.activity,
              id: activityId,
            );
          }
          return _profileTargetOrNone();
        }
        if (category == NotificationCategory.forum) {
          final resolvedUrl = _resolveForumUrl();
          if (resolvedUrl.isNotEmpty) {
            return NotificationRouteTarget(
              kind: NotificationRouteKind.externalUrl,
              url: resolvedUrl,
            );
          }
          return const NotificationRouteTarget(
            kind: NotificationRouteKind.none,
          );
        }
        return const NotificationRouteTarget(kind: NotificationRouteKind.none);
    }
  }

  /// Optional profile target when tapping the actor avatar on activity/forum items.
  NotificationRouteTarget? get avatarRouteTarget {
    if (category != NotificationCategory.activity &&
        category != NotificationCategory.forum) {
      return null;
    }
    final target = _profileTargetOrNone();
    return target.kind == NotificationRouteKind.profile ? target : null;
  }

  /// Structured message segments with emphasis flags for bold rendering.
  List<NotificationTextSegment> get messageSegments {
    if (type == 'AIRING') {
      return _airingSegments();
    }
    if (category == NotificationCategory.follows ||
        category == NotificationCategory.activity ||
        category == NotificationCategory.forum) {
      return _actorSegments();
    }
    if (category == NotificationCategory.media) {
      return _mediaSegments();
    }
    if (category == NotificationCategory.submissions) {
      return _submissionSegments();
    }
    final fallback = context.trim();
    if (fallback.isNotEmpty) {
      return <NotificationTextSegment>[(text: fallback, emphasized: false)];
    }
    return const <NotificationTextSegment>[
      (text: 'Notification', emphasized: false),
    ];
  }

  /// Plain-text formatted message joined from [messageSegments].
  String get formattedMessage =>
      messageSegments.map((segment) => segment.text).join();

  String _bestMediaCoverUrl() {
    final cover = media?.coverImage;
    if (cover == null) return '';
    if (cover.large.trim().isNotEmpty) return cover.large.trim();
    if (cover.extraLarge.trim().isNotEmpty) return cover.extraLarge.trim();
    if (cover.medium.trim().isNotEmpty) return cover.medium.trim();
    return '';
  }

  String _bestStaffImageUrl() {
    final image = staff?.image;
    if (image == null) return '';
    final large = image.large?.trim() ?? '';
    if (large.isNotEmpty) return large;
    final medium = image.medium?.trim() ?? '';
    if (medium.isNotEmpty) return medium;
    return '';
  }

  String _bestCharacterImageUrl() {
    final image = character?.image;
    if (image == null) return '';
    final large = image.large?.trim() ?? '';
    if (large.isNotEmpty) return large;
    final medium = image.medium?.trim() ?? '';
    if (medium.isNotEmpty) return medium;
    return '';
  }

  String _mediaDisplayTitleOrEmpty() {
    final title = media?.title;
    if (title == null) return '';
    if (title.userPreferred.trim().isNotEmpty ||
        title.romaji.trim().isNotEmpty ||
        title.english.trim().isNotEmpty) {
      return title.displayTitle;
    }
    return title.native.trim();
  }

  NotificationRouteTarget _profileTargetOrNone() {
    final uid = (user != null && user!.id > 0) ? user!.id : userId;
    final uname = user?.name.trim() ?? '';
    if (uid > 0 || uname.isNotEmpty) {
      return NotificationRouteTarget(
        kind: NotificationRouteKind.profile,
        id: uid > 0 ? uid : null,
        username: uname.isNotEmpty ? uname : null,
      );
    }
    return const NotificationRouteTarget(kind: NotificationRouteKind.none);
  }

  String _resolveForumUrl() {
    final trimmedCommentUrl = commentSiteUrl.trim();
    if (trimmedCommentUrl.isNotEmpty) return trimmedCommentUrl;
    final trimmedThreadUrl = thread?.siteUrl.trim() ?? '';
    if (trimmedThreadUrl.isNotEmpty) return trimmedThreadUrl;
    if (threadId > 0) {
      return 'https://anilist.co/forum/thread/$threadId';
    }
    final nestedThreadId = thread?.id ?? 0;
    if (nestedThreadId > 0) {
      return 'https://anilist.co/forum/thread/$nestedThreadId';
    }
    return '';
  }

  List<NotificationTextSegment> _airingSegments() {
    final mediaTitle = media?.title.displayTitle ?? 'Unknown';
    final episodeText = '$episode';
    if (contexts.length >= 3) {
      final segments = <NotificationTextSegment>[
        (text: contexts[0], emphasized: false),
        (text: episodeText, emphasized: true),
        (text: contexts[1], emphasized: false),
        (text: mediaTitle, emphasized: true),
        (text: contexts[2], emphasized: false),
      ];
      if (contexts.length > 3) {
        segments.add((text: contexts.skip(3).join(), emphasized: false));
      }
      return segments.where((s) => s.text.isNotEmpty).toList(growable: false);
    }
    return <NotificationTextSegment>[
      (text: 'Episode ', emphasized: false),
      (text: episodeText, emphasized: true),
      (text: ' of ', emphasized: false),
      (text: mediaTitle, emphasized: true),
      (text: ' aired.', emphasized: false),
    ];
  }

  List<NotificationTextSegment> _actorSegments() {
    final segments = <NotificationTextSegment>[];
    final actorName = user?.name.trim() ?? '';
    if (actorName.isNotEmpty) {
      segments.add((text: actorName, emphasized: true));
    }

    final threadTitle = isForumType ? (thread?.title.trim() ?? '') : '';
    final appendThreadTitle =
        threadTitle.isNotEmpty && !context.contains(threadTitle);

    var rawContext = context;
    if (actorName.isEmpty) {
      rawContext = rawContext.trimLeft();
    } else if (rawContext.isNotEmpty &&
        !RegExp(r'^\s').hasMatch(rawContext) &&
        !rawContext.startsWith(',') &&
        !rawContext.startsWith('.')) {
      rawContext = ' $rawContext';
    }

    if (appendThreadTitle) {
      if (rawContext.isNotEmpty && !RegExp(r'\s$').hasMatch(rawContext)) {
        rawContext = '$rawContext ';
      } else if (rawContext.isEmpty && actorName.isNotEmpty) {
        rawContext = ' ';
      }
    } else {
      rawContext = rawContext.trimRight();
    }

    if (rawContext.isNotEmpty) {
      segments.add((text: rawContext, emphasized: false));
    }
    if (appendThreadTitle) {
      segments.add((text: threadTitle, emphasized: true));
    }
    if (segments.isEmpty) {
      return const <NotificationTextSegment>[
        (text: 'Notification', emphasized: false),
      ];
    }
    return segments;
  }

  List<NotificationTextSegment> _mediaSegments() {
    if (type == 'MEDIA_DELETION') {
      final deletedTitle = deletedMediaTitle.trim().isNotEmpty
          ? deletedMediaTitle.trim()
          : 'Media';
      return _titlePlusContextSegments(deletedTitle);
    }

    final mediaTitle = _mediaDisplayTitleOrEmpty();
    if (type == 'MEDIA_MERGE') {
      final merged = deletedMediaTitles
          .map((t) => t.trim())
          .where((t) => t.isNotEmpty)
          .join(', ');
      if (merged.isNotEmpty) {
        final segments = <NotificationTextSegment>[
          (text: merged, emphasized: true),
        ];
        final trimmedContext = context.trim();
        final bridge = trimmedContext.isNotEmpty
            ? trimmedContext
            : 'was merged into';
        if (mediaTitle.isNotEmpty) {
          segments.add((text: ' $bridge ', emphasized: false));
          segments.add((text: mediaTitle, emphasized: true));
        } else {
          segments.add((text: ' $bridge', emphasized: false));
        }
        return segments;
      }
    }

    final fallbackTitle = mediaTitle.isNotEmpty ? mediaTitle : 'Media';
    return _titlePlusContextSegments(fallbackTitle);
  }

  List<NotificationTextSegment> _titlePlusContextSegments(String title) {
    final segments = <NotificationTextSegment>[(text: title, emphasized: true)];
    final trimmedRight = context.trimRight();
    if (trimmedRight.isNotEmpty) {
      final text = RegExp(r'^\s').hasMatch(trimmedRight)
          ? trimmedRight
          : ' $trimmedRight';
      segments.add((text: text, emphasized: false));
    }
    return segments;
  }

  String _submissionEntityTitle() {
    switch (type) {
      case 'MEDIA_SUBMISSION_UPDATE':
        final mediaTitle = _mediaDisplayTitleOrEmpty();
        if (mediaTitle.isNotEmpty) return mediaTitle;
        return submittedTitle.trim();
      case 'STAFF_SUBMISSION_UPDATE':
        final staffName = staff?.name;
        if (staffName == null) return '';
        final display = staffName.displayName;
        return display == 'Unknown' ? '' : display;
      case 'CHARACTER_SUBMISSION_UPDATE':
        final characterName = character?.name;
        if (characterName == null) return '';
        final display = characterName.displayName;
        return display == 'Unknown' ? '' : display;
      default:
        return '';
    }
  }

  List<NotificationTextSegment> _submissionSegments() {
    final title = _submissionEntityTitle();
    final rawStatus = status.trim();
    final statusText = rawStatus.isNotEmpty ? rawStatus.toLowerCase() : '';

    if (contexts.isNotEmpty) {
      final segments = <NotificationTextSegment>[];
      if (contexts.length >= 3) {
        segments.add((text: contexts[0], emphasized: false));
        if (title.isNotEmpty) {
          segments.add((text: title, emphasized: true));
        }
        var middle = contexts[1];
        if (title.isEmpty &&
            contexts[0].endsWith(' ') &&
            middle.startsWith(' ')) {
          middle = middle.substring(1);
        }
        if (middle.isNotEmpty) {
          segments.add((text: middle, emphasized: false));
        }
        if (statusText.isNotEmpty) {
          segments.add((text: statusText, emphasized: true));
        }
        var tail = contexts.skip(2).join();
        if (statusText.isEmpty &&
            middle.endsWith(' ') &&
            tail.startsWith(' ')) {
          tail = tail.substring(1);
        }
        if (tail.isNotEmpty) {
          segments.add((text: tail, emphasized: false));
        }
      } else if (contexts.length == 2) {
        segments.add((text: contexts[0], emphasized: false));
        if (title.isNotEmpty) {
          segments.add((text: title, emphasized: true));
        } else if (statusText.isNotEmpty) {
          segments.add((text: statusText, emphasized: true));
        }
        final tail = contexts[1];
        if (title.isNotEmpty && statusText.isNotEmpty) {
          if (tail.trim().isEmpty) {
            segments.add((text: ' ', emphasized: false));
            segments.add((text: statusText, emphasized: true));
          } else {
            segments.add((text: tail, emphasized: false));
          }
        } else if (tail.isNotEmpty) {
          segments.add((text: tail, emphasized: false));
        }
      } else {
        segments.add((text: contexts[0], emphasized: false));
        if (title.isNotEmpty) {
          segments.add((text: ' $title', emphasized: true));
        }
        if (statusText.isNotEmpty) {
          segments.add((text: ' ($statusText)', emphasized: false));
        }
      }
      return segments.where((s) => s.text.isNotEmpty).toList(growable: false);
    }

    final segments = <NotificationTextSegment>[
      (text: 'Your submission', emphasized: false),
    ];
    if (title.isNotEmpty) {
      segments.add((text: ' (', emphasized: false));
      segments.add((text: title, emphasized: true));
      segments.add((text: ')', emphasized: false));
    }
    segments.add((text: ' has been ', emphasized: false));
    if (statusText.isNotEmpty) {
      segments.add((text: statusText, emphasized: true));
    } else {
      segments.add((text: 'updated', emphasized: false));
    }
    segments.add((text: '.', emphasized: false));
    return segments;
  }
}

/// Paginated response container for user notifications.
class NotificationPage {
  /// Pagination metadata.
  final PageInfo pageInfo;

  /// Notifications returned in this page.
  final List<AppNotification> items;

  /// Creates a paginated notification response.
  const NotificationPage({required this.pageInfo, required this.items});

  /// Creates a [NotificationPage] from a `GetNotificationsResponse` protobuf.
  factory NotificationPage.fromProto(pb_api.GetNotificationsResponse pbObj) {
    return NotificationPage(
      pageInfo: PageInfo.fromProto(pbObj.hasPageInfo() ? pbObj.pageInfo : null),
      items: pbObj.notifications
          .where((item) => item.id > 0)
          .map(AppNotification.fromProto)
          .toList(),
    );
  }

  /// Converts this page to a `GetNotificationsResponse` protobuf.
  pb_api.GetNotificationsResponse toProto() {
    return pb_api.GetNotificationsResponse(
      pageInfo: pageInfo.toProto(),
      notifications: items.map((item) => item.toProto()),
    );
  }
}

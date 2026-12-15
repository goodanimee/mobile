import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/models/models.dart';
import 'package:goodanime/proto/api.pb.dart' as pb_api;
import 'package:goodanime/proto/common.pb.dart' as pb_common;
import 'package:goodanime/proto/notification.pb.dart' as pb;

void main() {
  const sampleMedia = MediaMin(
    id: 16498,
    type: 'ANIME',
    title: Title(
      english: 'Attack on Titan',
      native: '',
      romaji: 'Shingeki no Kyojin',
      userPreferred: 'Attack on Titan',
    ),
    averageScore: 85,
    coverImage: CoverImage(
      medium: 'https://img.com/aot_med.jpg',
      large: 'https://img.com/aot_lg.jpg',
      extraLarge: 'https://img.com/aot_xl.jpg',
      color: '#000000',
    ),
    episodes: 25,
    chapters: 0,
    volumes: 0,
    format: 'TV',
    isAdult: false,
    isFavourite: false,
    siteUrl: 'https://anilist.co/anime/16498',
  );

  const sampleUser = UserActivityAuthor(
    id: 42,
    name: 'Mikasa',
    avatarLarge: 'https://img.com/mikasa_lg.jpg',
    avatarMedium: 'https://img.com/mikasa_med.jpg',
  );

  const sampleStaff = StaffMin(
    id: 77,
    name: StaffName(full: 'Hiroyuki Sawano', userPreferred: 'Hiroyuki Sawano'),
    image: StaffImage(large: 'https://img.com/sawano_lg.jpg'),
  );

  const sampleCharacter = CharacterMin(
    id: 88,
    name: CharacterName(
      full: 'Levi Ackerman',
      userPreferred: 'Levi Ackerman',
      alternative: <String>[],
      alternativeSpoiler: <String>[],
    ),
    image: CharacterImage(medium: 'https://img.com/levi_med.jpg'),
  );

  group('NotificationCategory.fromApiType', () {
    test('maps all 22 AniList notification types and unknown fallback', () {
      const expected = <String, NotificationCategory>{
        'AIRING': NotificationCategory.airing,
        'ACTIVITY_MESSAGE': NotificationCategory.activity,
        'ACTIVITY_MENTION': NotificationCategory.activity,
        'ACTIVITY_REPLY': NotificationCategory.activity,
        'ACTIVITY_REPLY_SUBSCRIBED': NotificationCategory.activity,
        'ACTIVITY_LIKE': NotificationCategory.activity,
        'ACTIVITY_REPLY_LIKE': NotificationCategory.activity,
        'THREAD_COMMENT_MENTION': NotificationCategory.forum,
        'THREAD_COMMENT_REPLY': NotificationCategory.forum,
        'THREAD_SUBSCRIBED': NotificationCategory.forum,
        'THREAD_COMMENT_LIKE': NotificationCategory.forum,
        'THREAD_LIKE': NotificationCategory.forum,
        'FOLLOWING': NotificationCategory.follows,
        'FOLLOW_REQUEST': NotificationCategory.follows,
        'FOLLOW_REQUEST_ACCEPTED': NotificationCategory.follows,
        'RELATED_MEDIA_ADDITION': NotificationCategory.media,
        'MEDIA_DATA_CHANGE': NotificationCategory.media,
        'MEDIA_MERGE': NotificationCategory.media,
        'MEDIA_DELETION': NotificationCategory.media,
        'MEDIA_SUBMISSION_UPDATE': NotificationCategory.submissions,
        'STAFF_SUBMISSION_UPDATE': NotificationCategory.submissions,
        'CHARACTER_SUBMISSION_UPDATE': NotificationCategory.submissions,
      };

      expect(expected.length, 22);
      expected.forEach((apiType, category) {
        expect(NotificationCategory.fromApiType(apiType), category);
      });
      expect(
        NotificationCategory.fromApiType('UNKNOWN_FUTURE_TYPE'),
        NotificationCategory.all,
      );
    });
  });

  group('AppNotification message formatting', () {
    test('interleaves AIRING contexts and uses fallback when incomplete', () {
      const withContexts = AppNotification(
        id: 1,
        type: 'AIRING',
        episode: 12,
        contexts: <String>['Episode ', ' of ', ' aired.'],
        media: sampleMedia,
      );
      expect(
        withContexts.formattedMessage,
        'Episode 12 of Shingeki no Kyojin aired.',
      );
      expect(withContexts.messageSegments, const <NotificationTextSegment>[
        (text: 'Episode ', emphasized: false),
        (text: '12', emphasized: true),
        (text: ' of ', emphasized: false),
        (text: 'Shingeki no Kyojin', emphasized: true),
        (text: ' aired.', emphasized: false),
      ]);

      const fallback = AppNotification(
        id: 2,
        type: 'AIRING',
        episode: 5,
        contexts: <String>['Episode '],
        media: sampleMedia,
      );
      expect(
        fallback.formattedMessage,
        'Episode 5 of Shingeki no Kyojin aired.',
      );
    });

    test('formats actor and thread notifications without double spaces', () {
      const follow = AppNotification(
        id: 3,
        type: 'FOLLOWING',
        context: ' started following you.',
        user: sampleUser,
      );
      expect(follow.formattedMessage, 'Mikasa started following you.');
      expect(follow.messageSegments.first, (text: 'Mikasa', emphasized: true));

      const threadReplyTrailingSpace = AppNotification(
        id: 4,
        type: 'THREAD_COMMENT_REPLY',
        context: ' replied to your comment in ',
        user: sampleUser,
        thread: NotificationThread(id: 500, title: 'Best OSTs'),
      );
      expect(
        threadReplyTrailingSpace.formattedMessage,
        'Mikasa replied to your comment in Best OSTs',
      );
      expect(threadReplyTrailingSpace.messageSegments.last, (
        text: 'Best OSTs',
        emphasized: true,
      ));

      const threadAlreadyContainsTitle = AppNotification(
        id: 5,
        type: 'THREAD_LIKE',
        context: ' liked your thread Best OSTs.',
        user: sampleUser,
        thread: NotificationThread(id: 500, title: 'Best OSTs'),
      );
      expect(
        threadAlreadyContainsTitle.formattedMessage,
        'Mikasa liked your thread Best OSTs.',
      );
    });

    test('formats MEDIA_MERGE and MEDIA_DELETION cleanly', () {
      const merge = AppNotification(
        id: 6,
        type: 'MEDIA_MERGE',
        deletedMediaTitles: <String>['Duplicate A', 'Duplicate B'],
        context: ' were merged into ',
        media: sampleMedia,
        reason: 'Duplicate entries consolidated',
      );
      expect(
        merge.formattedMessage,
        'Duplicate A, Duplicate B were merged into Shingeki no Kyojin',
      );
      expect(merge.secondaryText, 'Duplicate entries consolidated');

      const deletion = AppNotification(
        id: 7,
        type: 'MEDIA_DELETION',
        deletedMediaTitle: 'Removed Entry',
        context: ' was deleted from the site.',
      );
      expect(
        deletion.formattedMessage,
        'Removed Entry was deleted from the site.',
      );

      const deletionFallback = AppNotification(
        id: 8,
        type: 'MEDIA_DELETION',
        context: 'was deleted.',
      );
      expect(deletionFallback.formattedMessage, 'Media was deleted.');
    });

    test(
      'formats submission updates with contexts, fallback, and secondaryText',
      () {
        const mediaSubmission = AppNotification(
          id: 9,
          type: 'MEDIA_SUBMISSION_UPDATE',
          contexts: <String>['Your media submission for ', ' has been ', '.'],
          status: 'APPROVED',
          notes: '  Looks good  ',
          submittedTitle: 'Fallback Title',
          media: sampleMedia,
        );
        expect(
          mediaSubmission.formattedMessage,
          'Your media submission for Shingeki no Kyojin has been approved.',
        );
        expect(mediaSubmission.secondaryText, 'Looks good');

        const staffSubmissionFallback = AppNotification(
          id: 10,
          type: 'STAFF_SUBMISSION_UPDATE',
          status: 'REJECTED',
          staff: sampleStaff,
        );
        expect(
          staffSubmissionFallback.formattedMessage,
          'Your submission (Hiroyuki Sawano) has been rejected.',
        );
        expect(staffSubmissionFallback.secondaryText, isNull);
      },
    );
  });

  group('AppNotification routing and state', () {
    test('resolves media routeTarget priority and deletion none', () {
      const fromMedia = AppNotification(
        id: 1,
        type: 'AIRING',
        animeId: 99,
        mediaId: 100,
        media: sampleMedia,
      );
      expect(fromMedia.routeTarget.kind, NotificationRouteKind.media);
      expect(fromMedia.routeTarget.id, 16498);
      expect(fromMedia.avatarRouteTarget, isNull);

      const fromAnimeId = AppNotification(
        id: 2,
        type: 'AIRING',
        animeId: 99,
        mediaId: 100,
      );
      expect(fromAnimeId.routeTarget.kind, NotificationRouteKind.media);
      expect(fromAnimeId.routeTarget.id, 99);

      const fromMediaId = AppNotification(
        id: 3,
        type: 'MEDIA_DATA_CHANGE',
        mediaId: 100,
      );
      expect(fromMediaId.routeTarget.kind, NotificationRouteKind.media);
      expect(fromMediaId.routeTarget.id, 100);

      const deletion = AppNotification(id: 4, type: 'MEDIA_DELETION');
      expect(deletion.routeTarget.kind, NotificationRouteKind.none);
    });

    test(
      'resolves activity, profile, staff, character, and avatarRouteTarget',
      () {
        const activity = AppNotification(
          id: 1,
          type: 'ACTIVITY_REPLY',
          activityId: 333,
          userId: 42,
          user: sampleUser,
        );
        expect(activity.routeTarget.kind, NotificationRouteKind.activity);
        expect(activity.routeTarget.id, 333);
        expect(activity.avatarRouteTarget?.kind, NotificationRouteKind.profile);
        expect(activity.avatarRouteTarget?.id, 42);
        expect(activity.avatarRouteTarget?.username, 'Mikasa');

        const activityProfileFallback = AppNotification(
          id: 2,
          type: 'ACTIVITY_LIKE',
          userId: 42,
          user: sampleUser,
        );
        expect(
          activityProfileFallback.routeTarget.kind,
          NotificationRouteKind.profile,
        );
        expect(activityProfileFallback.routeTarget.id, 42);

        const follow = AppNotification(
          id: 3,
          type: 'FOLLOWING',
          userId: 42,
          user: sampleUser,
        );
        expect(follow.routeTarget.kind, NotificationRouteKind.profile);
        expect(follow.routeTarget.id, 42);
        expect(follow.avatarRouteTarget, isNull);

        const staff = AppNotification(
          id: 4,
          type: 'STAFF_SUBMISSION_UPDATE',
          staff: sampleStaff,
        );
        expect(staff.routeTarget.kind, NotificationRouteKind.staff);
        expect(staff.routeTarget.id, 77);
        expect(staff.routeTarget.staff, sampleStaff);

        const character = AppNotification(
          id: 5,
          type: 'CHARACTER_SUBMISSION_UPDATE',
          character: sampleCharacter,
        );
        expect(character.routeTarget.kind, NotificationRouteKind.character);
        expect(character.routeTarget.id, 88);
        expect(character.routeTarget.character, sampleCharacter);
      },
    );

    test('resolves forum externalUrl fallback chain and avatarRouteTarget', () {
      const withCommentSiteUrl = AppNotification(
        id: 1,
        type: 'THREAD_COMMENT_MENTION',
        commentSiteUrl: 'https://anilist.co/forum/thread/10/comment/20',
        threadId: 10,
        thread: NotificationThread(
          id: 10,
          title: 'Thread',
          siteUrl: 'https://anilist.co/forum/thread/10',
        ),
        user: sampleUser,
      );
      expect(withCommentSiteUrl.isForumType, isTrue);
      expect(withCommentSiteUrl.isExternalRoute, isTrue);
      expect(
        withCommentSiteUrl.routeTarget.url,
        'https://anilist.co/forum/thread/10/comment/20',
      );
      expect(
        withCommentSiteUrl.avatarRouteTarget?.kind,
        NotificationRouteKind.profile,
      );

      const withThreadSiteUrl = AppNotification(
        id: 2,
        type: 'THREAD_LIKE',
        threadId: 10,
        thread: NotificationThread(
          id: 10,
          title: 'Thread',
          siteUrl: 'https://anilist.co/forum/thread/10',
        ),
      );
      expect(
        withThreadSiteUrl.routeTarget.url,
        'https://anilist.co/forum/thread/10',
      );

      const withThreadId = AppNotification(
        id: 3,
        type: 'THREAD_LIKE',
        threadId: 11,
      );
      expect(
        withThreadId.routeTarget.url,
        'https://anilist.co/forum/thread/11',
      );

      const withNestedThreadId = AppNotification(
        id: 4,
        type: 'THREAD_SUBSCRIBED',
        thread: NotificationThread(id: 12, title: 'Nested'),
      );
      expect(
        withNestedThreadId.routeTarget.url,
        'https://anilist.co/forum/thread/12',
      );

      const emptyForum = AppNotification(id: 5, type: 'THREAD_LIKE');
      expect(emptyForum.routeTarget.kind, NotificationRouteKind.none);
      expect(emptyForum.isExternalRoute, isFalse);
    });

    test('tracks canRespondFollowRequest and copyWith(pending: false)', () {
      const pendingRequest = AppNotification(
        id: 1,
        type: 'FOLLOW_REQUEST',
        pending: true,
        userId: 42,
      );
      expect(pendingRequest.canRespondFollowRequest, isTrue);

      final handled = pendingRequest.copyWith(pending: false);
      expect(handled.pending, isFalse);
      expect(handled.canRespondFollowRequest, isFalse);
      expect(handled.id, 1);
      expect(handled.userId, 42);

      const missingUser = AppNotification(
        id: 2,
        type: 'FOLLOW_REQUEST',
        pending: true,
      );
      expect(missingUser.canRespondFollowRequest, isFalse);
    });

    test(
      'NotificationPage.fromProto filters out items with non-positive IDs',
      () {
        final response = pb_api.GetNotificationsResponse(
          pageInfo: pb_common.PageInfo(currentPage: 1, hasNextPage: true),
          notifications: <pb.NotificationItem>[
            pb.NotificationItem(id: 0, type: 'FOLLOWING'),
            pb.NotificationItem(id: -5, type: 'FOLLOWING'),
            pb.NotificationItem(id: 101, type: 'FOLLOWING', userId: 42),
          ],
        );
        final page = NotificationPage.fromProto(response);
        expect(page.pageInfo.currentPage, 1);
        expect(page.pageInfo.hasNextPage, isTrue);
        expect(page.items.length, 1);
        expect(page.items.single.id, 101);
      },
    );
  });
}

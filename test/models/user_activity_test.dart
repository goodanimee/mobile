import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/proto/api.pb.dart' as pb_api;
import 'package:goodanime/proto/common.pb.dart' as pb_common;

void main() {
  const sampleMedia = MediaMin(
    id: 21,
    type: 'ANIME',
    title: Title(
      english: 'One Piece',
      native: 'ONE PIECE',
      romaji: 'One Piece',
      userPreferred: 'One Piece',
    ),
    averageScore: 88,
    coverImage: CoverImage(
      medium: 'https://img.com/op_med.jpg',
      large: 'https://img.com/op_lg.jpg',
      extraLarge: 'https://img.com/op_xl.jpg',
      color: '#e4a15d',
    ),
    episodes: 1100,
    chapters: 0,
    volumes: 0,
    format: 'TV',
    isAdult: false,
    isFavourite: true,
    siteUrl: 'https://anilist.co/anime/21',
    startYear: 1999,
  );

  group('UserActivity model & protobuf mapping', () {
    test('roundtrips ListActivity, TextActivity, and MessageActivity', () {
      const listAct = UserActivity(
        id: 1001,
        type: 'ANIME_LIST',
        createdAt: 1700000000,
        isLiked: true,
        likeCount: 5,
        replyCount: 2,
        status: 'watched episode',
        progress: '1 - 3',
        user: UserActivityAuthor(
          id: 10,
          name: 'thedrone7',
          avatarLarge: 'https://img.com/u10_lg.jpg',
          avatarMedium: 'https://img.com/u10_med.jpg',
        ),
        media: sampleMedia,
      );

      const textAct = UserActivity(
        id: 1002,
        type: 'TEXT',
        createdAt: 1700000100,
        likeCount: 12,
        replyCount: 4,
        textHtml: '<p>Hello AniList!</p>',
        textMarkdown: '**Hello** AniList!',
        user: UserActivityAuthor(
          id: 10,
          name: 'thedrone7',
          avatarMedium: 'https://img.com/u10_med.jpg',
        ),
      );

      const msgAct = UserActivity(
        id: 1003,
        type: 'MESSAGE',
        createdAt: 1700000200,
        isPrivate: true,
        textHtml: '<p>Hey there!</p>',
        textMarkdown: 'Hey there!',
        user: UserActivityAuthor(id: 20, name: 'friendUser'),
        recipient: UserActivityAuthor(id: 10, name: 'thedrone7'),
      );

      final restoredList = UserActivity.fromProto(listAct.toProto());
      expect(restoredList.id, 1001);
      expect(restoredList.kind, UserActivityKind.list);
      expect(restoredList.isLiked, isTrue);
      expect(restoredList.likeCount, 5);
      expect(restoredList.replyCount, 2);
      expect(restoredList.user?.avatarUrl, 'https://img.com/u10_lg.jpg');
      expect(restoredList.media?.id, 21);
      expect(restoredList.media?.startYear, 1999);

      final restoredText = UserActivity.fromProto(textAct.toProto());
      expect(restoredText.id, 1002);
      expect(restoredText.kind, UserActivityKind.text);
      expect(restoredText.textHtml, '<p>Hello AniList!</p>');
      expect(restoredText.textMarkdown, '**Hello** AniList!');
      expect(restoredText.user?.avatarUrl, 'https://img.com/u10_med.jpg');

      final restoredMsg = UserActivity.fromProto(msgAct.toProto());
      expect(restoredMsg.id, 1003);
      expect(restoredMsg.kind, UserActivityKind.message);
      expect(restoredMsg.isPrivate, isTrue);
      expect(restoredMsg.user?.name, 'friendUser');
      expect(restoredMsg.recipient?.name, 'thedrone7');

      final pageResp = pb_api.GetUserActivitiesResponse(
        pageInfo: pb_common.PageInfo(hasNextPage: true, currentPage: 1),
        activities: [listAct.toProto(), textAct.toProto(), msgAct.toProto()],
      );
      final page = UserActivityPage.fromProto(pageResp);
      expect(page.pageInfo.hasNextPage, isTrue);
      expect(page.pageInfo.currentPage, 1);
      expect(page.activities.length, 3);

      final feedPage = UserActivityPage.fromFeedProto(
        pb_api.GetActivityFeedResponse(
          pageInfo: pb_common.PageInfo(hasNextPage: true, currentPage: 2),
          activities: [listAct.toProto(), textAct.toProto()],
        ),
      );
      final feedRoundtrip = UserActivityPage.fromFeedProto(
        feedPage.toFeedProto(),
      );
      expect(feedRoundtrip.pageInfo.hasNextPage, isTrue);
      expect(feedRoundtrip.pageInfo.currentPage, 2);
      expect(feedRoundtrip.activities.length, 2);
      expect(feedRoundtrip.activities.first.id, 1001);
      expect(feedRoundtrip.activities.last.id, 1002);
    });

    test('formats list activity action prefixes and summaries cleanly', () {
      const watched = UserActivity(
        id: 1,
        type: 'ANIME_LIST',
        status: 'watched episode',
        progress: '4 - 6',
        media: sampleMedia,
      );
      expect(watched.formattedListPrefix, 'Watched episode 4 - 6 of');
      expect(
        watched.formattedListSummary,
        'Watched episode 4 - 6 of One Piece',
      );

      const completed = UserActivity(
        id: 2,
        type: 'ANIME_LIST',
        status: 'completed',
        media: sampleMedia,
      );
      expect(completed.formattedListPrefix, 'Completed');
      expect(completed.formattedListSummary, 'Completed One Piece');

      const planning = UserActivity(
        id: 3,
        type: 'MANGA_LIST',
        status: 'plans to read',
        media: sampleMedia,
      );
      expect(planning.formattedListSummary, 'Plans to read One Piece');
    });

    test(
      'toggleLikeOptimistic updates like state and clamps count at zero',
      () {
        const unliked = UserActivity(id: 50, type: 'TEXT');
        final liked = unliked.toggleLikeOptimistic();
        expect(liked.isLiked, isTrue);
        expect(liked.likeCount, 1);

        final backToUnliked = liked.toggleLikeOptimistic();
        expect(backToUnliked.isLiked, isFalse);
        expect(backToUnliked.likeCount, 0);

        const zeroCountLiked = UserActivity(
          id: 51,
          type: 'TEXT',
          isLiked: true,
        );
        final clamped = zeroCountLiked.toggleLikeOptimistic();
        expect(clamped.isLiked, isFalse);
        expect(clamped.likeCount, 0);
      },
    );

    test(
      'UserActivityTypeFilter maps filters to AniList API activity types',
      () {
        expect(UserActivityTypeFilter.all.apiTypes, isEmpty);
        expect(UserActivityTypeFilter.listUpdates.apiTypes, [
          'ANIME_LIST',
          'MANGA_LIST',
        ]);
        expect(UserActivityTypeFilter.statusPosts.apiTypes, ['TEXT']);
        expect(UserActivityTypeFilter.messages.apiTypes, ['MESSAGE']);
      },
    );

    test(
      'ActivityFeedScope and ActivityFeedTypeFilter map labels and API values',
      () {
        expect(ActivityFeedScope.following.label, 'Following');
        expect(ActivityFeedScope.following.isFollowing, isTrue);
        expect(ActivityFeedScope.global.label, 'Global');
        expect(ActivityFeedScope.global.isFollowing, isFalse);

        expect(ActivityFeedTypeFilter.all.label, 'All');
        expect(ActivityFeedTypeFilter.all.apiTypes, <String>[
          'TEXT',
          'ANIME_LIST',
          'MANGA_LIST',
        ]);
        expect(ActivityFeedTypeFilter.list.label, 'List');
        expect(ActivityFeedTypeFilter.list.apiTypes, <String>[
          'ANIME_LIST',
          'MANGA_LIST',
        ]);
        expect(ActivityFeedTypeFilter.posts.label, 'Posts');
        expect(ActivityFeedTypeFilter.posts.apiTypes, <String>['TEXT']);
      },
    );

    test('editableText prefers textMarkdown and strips HTML fallback', () {
      const withMarkdown = UserActivity(
        id: 1,
        type: 'TEXT',
        textHtml: '<p>Hello <b>world</b></p>',
        textMarkdown: 'Hello **world**',
      );
      expect(withMarkdown.editableText, 'Hello **world**');

      const legacyHtmlOnly = UserActivity(
        id: 2,
        type: 'TEXT',
        textHtml: '<p>Line one</p><p>Line &amp; two<br />Line three</p>',
      );
      expect(legacyHtmlOnly.editableText, 'Line one\nLine & two\nLine three');
    });

    test(
      'validates trimmed status and message lengths against AniList bounds',
      () {
        expect(UserActivity.textActivityMinLength, 5);
        expect(UserActivity.messageActivityMinLength, 2);
        expect(UserActivity.activityMaxLength, 10000);

        expect(UserActivity.validateStatusText('  abcd  '), isNotNull);
        expect(UserActivity.validateStatusText('  abcde  '), isNull);
        expect(UserActivity.validateStatusText('a' * 10000), isNull);
        expect(UserActivity.validateStatusText('a' * 10001), isNotNull);

        expect(UserActivity.validateMessageText('  a  '), isNotNull);
        expect(UserActivity.validateMessageText('  ab  '), isNull);
        expect(UserActivity.validateMessageText('m' * 10000), isNull);
        expect(UserActivity.validateMessageText('m' * 10001), isNotNull);
      },
    );

    test(
      'canEdit and canDelete enforce ownership and recipient permissions',
      () {
        const listAct = UserActivity(
          id: 1,
          type: 'ANIME_LIST',
          user: UserActivityAuthor(id: 10, name: 'author'),
        );
        expect(listAct.canEdit(10), isFalse);
        expect(listAct.canDelete(10), isTrue);
        expect(listAct.canDelete(20), isFalse);

        const textAct = UserActivity(
          id: 2,
          type: 'TEXT',
          user: UserActivityAuthor(id: 10, name: 'author'),
        );
        expect(textAct.canEdit(10), isTrue);
        expect(textAct.canDelete(10), isTrue);
        expect(textAct.canEdit(20), isFalse);
        expect(textAct.canDelete(20), isFalse);
        expect(textAct.canEdit(null), isFalse);
        expect(textAct.canDelete(0), isFalse);

        const msgAct = UserActivity(
          id: 3,
          type: 'MESSAGE',
          user: UserActivityAuthor(id: 10, name: 'author'),
          recipient: UserActivityAuthor(id: 20, name: 'recipient'),
        );
        expect(msgAct.canEdit(10), isTrue);
        expect(msgAct.canDelete(10), isTrue);
        expect(msgAct.canEdit(20), isFalse);
        expect(msgAct.canDelete(20), isTrue);
        expect(msgAct.canEdit(30), isFalse);
        expect(msgAct.canDelete(30), isFalse);
      },
    );

    test('UserActivityPage.upsertTop and removeById update immutably', () {
      const item1 = UserActivity(id: 1, type: 'TEXT', textMarkdown: 'one');
      const item2 = UserActivity(id: 2, type: 'TEXT', textMarkdown: 'two');
      const item3 = UserActivity(id: 3, type: 'TEXT', textMarkdown: 'three');
      const page = UserActivityPage(
        pageInfo: PageInfo(hasNextPage: false, currentPage: 1),
        activities: [item1, item2],
      );

      final prepended = page.upsertTop(item3);
      expect(prepended.activities.map((a) => a.id), [3, 1, 2]);
      expect(page.activities.map((a) => a.id), [1, 2]);

      final skipped = page.upsertTop(item3, prependIfMissing: false);
      expect(skipped.activities.map((a) => a.id), [1, 2]);

      final edited = prepended.upsertTop(
        item2.copyWith(textMarkdown: 'two updated'),
        prependIfMissing: false,
      );
      expect(edited.activities.map((a) => a.id), [3, 1, 2]);
      expect(edited.activities.last.textMarkdown, 'two updated');

      final removed = edited.removeById(1);
      expect(removed.activities.map((a) => a.id), [3, 2]);
    });
  });
}

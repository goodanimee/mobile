import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/proto/api.pb.dart' as pb_api;
import 'package:goodanime/proto/common.pb.dart' as pb_common;
import 'package:goodanime/proto/media_activity.pb.dart' as pb_media_act;
import 'package:goodanime/proto/user.pb.dart' as pb_user;

void main() {
  group('ActivityReply model & protobuf mapping', () {
    test('roundtrips ActivityReply through protobuf', () {
      const reply = ActivityReply(
        id: 501,
        userId: 42,
        activityId: 1001,
        text: '<p>Great update!</p>',
        textMarkdown: '**Great** update!',
        createdAt: 1700000000,
        likeCount: 3,
        isLiked: true,
        user: UserActivityAuthor(
          id: 42,
          name: 'animelover',
          avatarLarge: 'https://img.com/u42_lg.jpg',
          avatarMedium: 'https://img.com/u42_med.jpg',
        ),
      );

      final proto = reply.toProto();
      expect(proto.id, 501);
      expect(proto.userId, 42);
      expect(proto.activityId, 1001);
      expect(proto.text, '<p>Great update!</p>');
      expect(proto.textMarkdown, '**Great** update!');
      expect(proto.likeCount, 3);
      expect(proto.isLiked, isTrue);
      expect(proto.user.name, 'animelover');

      final restored = ActivityReply.fromProto(proto);
      expect(restored.id, reply.id);
      expect(restored.userId, reply.userId);
      expect(restored.activityId, reply.activityId);
      expect(restored.text, reply.text);
      expect(restored.textMarkdown, reply.textMarkdown);
      expect(restored.createdAt, reply.createdAt);
      expect(restored.likeCount, reply.likeCount);
      expect(restored.isLiked, reply.isLiked);
      expect(restored.user?.id, reply.user?.id);
      expect(restored.user?.name, reply.user?.name);
    });

    test('toggleLikeOptimistic flips like state and clamps count', () {
      const unliked = ActivityReply(
        id: 1,
        userId: 2,
        activityId: 3,
        text: 'Hello',
      );

      final liked = unliked.toggleLikeOptimistic();
      expect(liked.isLiked, isTrue);
      expect(liked.likeCount, 1);

      final toggledBack = liked.toggleLikeOptimistic();
      expect(toggledBack.isLiked, isFalse);
      expect(toggledBack.likeCount, 0);

      const zeroLiked = ActivityReply(
        id: 1,
        userId: 2,
        activityId: 3,
        text: 'Hello',
        isLiked: true,
      );
      expect(zeroLiked.toggleLikeOptimistic().likeCount, 0);
    });

    test('ActivityRepliesPage converts from protobuf response correctly', () {
      final pbResponse = pb_api.GetActivityRepliesResponse(
        total: 1,
        pageInfo: pb_common.PageInfo(currentPage: 1, hasNextPage: false),
        replies: [
          pb_user.ActivityReply(
            id: 10,
            userId: 20,
            activityId: 30,
            text: 'Test comment',
            createdAt: 1710000000,
            likeCount: 0,
            isLiked: false,
          ),
        ],
      );

      final page = ActivityRepliesPage.fromProto(pbResponse);
      expect(page.total, 1);
      expect(page.pageInfo.currentPage, 1);
      expect(page.pageInfo.hasNextPage, isFalse);
      expect(page.replies.length, 1);
      expect(page.replies.first.id, 10);
      expect(page.replies.first.text, 'Test comment');
    });

    test('ListActivity supports replyCount in protobuf mapping', () {
      final pbList = pb_media_act.ListActivity(
        id: 99,
        createdAt: 1700000000,
        isLiked: false,
        likeCount: 2,
        replyCount: 5,
        progress: '12',
        status: 'completed',
      );

      final listActivity = ListActivity.fromProto(pbList);
      expect(listActivity.replyCount, 5);

      final restoredProto = listActivity.toProto();
      expect(restoredProto.replyCount, 5);
    });

    test('editableText, canEdit, and canDelete behave correctly', () {
      const withMarkdown = ActivityReply(
        id: 1,
        userId: 42,
        activityId: 9,
        text: '<p>Hi</p>',
        textMarkdown: '**Hi**',
      );
      expect(withMarkdown.editableText, '**Hi**');
      expect(withMarkdown.canEdit(42), isTrue);
      expect(withMarkdown.canDelete(42), isTrue);
      expect(withMarkdown.canEdit(99), isFalse);
      expect(withMarkdown.canDelete(99), isFalse);
      expect(withMarkdown.canEdit(null), isFalse);
      expect(withMarkdown.canDelete(0), isFalse);

      const legacyHtml = ActivityReply(
        id: 2,
        userId: 0,
        activityId: 9,
        text: '<p>Reply &gt; one</p>',
        user: UserActivityAuthor(id: 77, name: 'owner'),
      );
      expect(legacyHtml.editableText, 'Reply > one');
      expect(legacyHtml.canEdit(77), isTrue);
      expect(legacyHtml.canDelete(77), isTrue);
    });

    test(
      'ActivityRepliesPage.removeById removes reply and clamps total >= 0',
      () {
        const r1 = ActivityReply(id: 1, userId: 10, activityId: 5, text: 'one');
        const r2 = ActivityReply(id: 2, userId: 11, activityId: 5, text: 'two');
        const page = ActivityRepliesPage(
          pageInfo: PageInfo(hasNextPage: false, currentPage: 1),
          total: 1,
          replies: [r1, r2],
        );

        final afterOne = page.removeById(1);
        expect(afterOne.replies.map((r) => r.id), [2]);
        expect(afterOne.total, 0);

        final afterTwo = afterOne.removeById(2);
        expect(afterTwo.replies, isEmpty);
        expect(afterTwo.total, 0);

        final unchanged = afterTwo.removeById(999);
        expect(unchanged.total, 0);
      },
    );
  });
}

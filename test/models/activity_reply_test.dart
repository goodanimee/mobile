import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/common/common.dart';

void main() {
  group('ActivityReply', () {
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

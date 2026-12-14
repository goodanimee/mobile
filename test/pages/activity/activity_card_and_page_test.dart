import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/pages/activity/page.dart';
import 'package:goodanime/pages/activity/widgets/user_activity_card.dart';
import 'package:material_ui/material_ui.dart' hide Title;

void main() {
  const dummyAuthor = UserActivityAuthor(id: 101, name: 'MakiseKurisu');

  final dummyTextActivity = UserActivity(
    id: 42,
    type: 'TEXT',
    createdAt: 1700000000,
    likeCount: 15,
    replyCount: 3,
    textHtml: '<p>Testing feed activity text</p>',
    user: dummyAuthor,
  );

  group('UserActivityCard interaction and layout tests', () {
    testWidgets('calls onOpenPost when content is tapped in feed mode', (
      tester,
    ) async {
      var postOpened = false;
      var likeToggled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: UserActivityCard(
              activity: dummyTextActivity,
              onToggleLike: () => likeToggled = true,
              onOpenPost: () => postOpened = true,
            ),
          ),
        ),
      );

      expect(find.text('Testing feed activity text'), findsOneWidget);

      await tester.tap(find.text('Testing feed activity text'));
      await tester.pump();

      expect(postOpened, isTrue);
      expect(likeToggled, isFalse);
    });

    testWidgets('omits footer actions when showFooterActions is false', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: UserActivityCard(
              activity: dummyTextActivity,
              isFeedMode: false,
              showFooterActions: false,
              onToggleLike: () {},
            ),
          ),
        ),
      );

      expect(find.byKey(const ValueKey('activity-like-42')), findsNothing);
      expect(find.byKey(const ValueKey('activity-comment-42')), findsNothing);
    });

    testWidgets(
      'renders redesigned large feed list card with full-height portrait, overlapping avatar, and metadata',
      (tester) async {
        final nowEpoch =
            DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000 - 180;
        final listActivity = UserActivity(
          id: 99,
          type: 'ANIME_LIST',
          createdAt: nowEpoch,
          status: 'watched episode',
          progress: '7',
          likeCount: 12,
          replyCount: 4,
          user: dummyAuthor,
          media: const MediaMin(
            id: 555,
            type: 'ANIME',
            title: Title(
              english: 'Steins;Gate',
              native: 'Steins;Gate',
              romaji: 'Steins;Gate',
              userPreferred: 'Steins;Gate',
            ),
            averageScore: 91,
            coverImage: CoverImage(
              medium: '',
              large: '',
              extraLarge: '',
              color: '#3B82F6',
            ),
            episodes: 24,
            chapters: 0,
            volumes: 0,
            format: 'TV',
            isAdult: false,
            isFavourite: false,
            siteUrl: 'https://anilist.co/anime/555',
            startYear: 2011,
          ),
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  UserActivityCard(
                    activity: listActivity,
                    isLargeFeedCard: true,
                    onToggleLike: () {},
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('MakiseKurisu'), findsOneWidget);
        expect(find.text('3 minutes ago'), findsOneWidget);
        expect(
          find.text('Watched episode 7 of Steins;Gate', findRichText: true),
          findsOneWidget,
        );
        expect(find.text('TV'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('activity-comment-99')),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('activity-like-99')), findsOneWidget);
        expect(find.text('4'), findsOneWidget);
        expect(find.text('12'), findsOneWidget);
      },
    );
  });

  group('ActivityPage layout and FAB tests', () {
    testWidgets('renders dedicated activity page with custom FAB stats', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(home: ActivityPage(initialActivity: dummyTextActivity)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Activity'), findsOneWidget);
      expect(find.text('Testing feed activity text'), findsOneWidget);

      expect(find.byKey(const ValueKey('activity-like-42')), findsNothing);
      expect(find.byKey(const ValueKey('activity-comment-42')), findsNothing);

      expect(
        find.byWidgetPredicate(
          (w) =>
              w is AppFab && (w.tooltip == 'Like' || w.tooltip == 'Comments'),
        ),
        findsNWidgets(2),
      );
      expect(find.text('15'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
    });
  });
}

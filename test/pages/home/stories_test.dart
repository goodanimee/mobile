import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/discovery/discovery.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/pages/home/widgets/season_badge.dart';
import 'package:goodanime/pages/home/widgets/stories_bar.dart';
import 'package:goodanime/utils/season_utils.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart' hide Title;

void main() {
  MediaMin buildMedia(int id, String title, {bool isAdult = false}) {
    return MediaMin(
      id: id,
      type: 'ANIME',
      title: Title(
        english: title,
        native: title,
        romaji: title,
        userPreferred: title,
      ),
      averageScore: 88,
      coverImage: const CoverImage(
        medium: '',
        large: '',
        extraLarge: '',
        color: '#32668C',
      ),
      episodes: 12,
      chapters: 0,
      volumes: 0,
      format: 'TV',
      isAdult: isAdult,
      isFavourite: false,
      siteUrl: 'https://anilist.co/anime/$id',
      startYear: 2026,
    );
  }

  const alice = UserActivityAuthor(id: 1, name: 'alice');
  const bob = UserActivityAuthor(id: 2, name: 'bob');
  final frieren = buildMedia(101, 'Frieren');
  final dandadan = buildMedia(102, 'Dandadan');

  final aliceGroup = UserStoryGroup(
    user: alice,
    stories: [
      UserActivity(
        id: 10,
        type: 'ANIME_LIST',
        createdAt: 1700000000,
        status: 'watched episode',
        progress: '1',
        likeCount: 4,
        replyCount: 2,
        user: alice,
        media: frieren,
      ),
      UserActivity(
        id: 11,
        type: 'ANIME_LIST',
        createdAt: 1700000600,
        status: 'watched episode',
        progress: '2',
        likeCount: 7,
        replyCount: 1,
        user: alice,
        media: dandadan,
      ),
    ],
  );

  final bobGroup = UserStoryGroup(
    user: bob,
    stories: [
      UserActivity(
        id: 20,
        type: 'ANIME_LIST',
        createdAt: 1700001200,
        status: 'completed',
        user: bob,
        media: frieren,
      ),
    ],
  );

  group('StoriesBar', () {
    testWidgets(
      'renders usernames without count badge overlay and triggers onTapGroup',
      (tester) async {
        int? tappedIndex;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: StoriesBar(
                groups: [aliceGroup, bobGroup],
                seenMaxActivityIdByUser: const <int, int>{2: 20},
                onTapGroup: (index) => tappedIndex = index,
              ),
            ),
          ),
        );

        expect(find.text('Friends'), findsOneWidget);
        expect(find.text('alice'), findsOneWidget);
        expect(find.text('bob'), findsOneWidget);
        expect(find.text('2'), findsNothing);
        expect(find.text('1'), findsNothing);

        await tester.tap(find.text('alice'));
        await tester.pump();
        expect(tappedIndex, 0);
      },
    );

    testWidgets(
      'renders empty state with tappable See full feed link and no See All button when groups is empty',
      (tester) async {
        var openedFeed = false;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: StoriesBar(
                groups: const <UserStoryGroup>[],
                seenMaxActivityIdByUser: const <int, int>{},
                onTapGroup: (_) {},
                onOpenFollowingFeed: () => openedFeed = true,
              ),
            ),
          ),
        );

        expect(find.text('Friends'), findsOneWidget);
        expect(find.text('No recent activity. '), findsOneWidget);
        expect(find.text('See full feed'), findsOneWidget);
        expect(find.text('See All'), findsNothing);

        await tester.tap(find.text('See full feed'));
        await tester.pump();
        expect(openedFeed, isTrue);
      },
    );

    testWidgets(
      'appends trailing See All chevron button when groups is non-empty and onOpenFollowingFeed is provided',
      (tester) async {
        var openedFeed = false;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: StoriesBar(
                groups: [aliceGroup],
                seenMaxActivityIdByUser: const <int, int>{},
                onTapGroup: (_) {},
                onOpenFollowingFeed: () => openedFeed = true,
              ),
            ),
          ),
        );

        expect(find.text('See All'), findsOneWidget);
        expect(find.byIcon(LucideIcons.chevronRight), findsOneWidget);

        await tester.tap(find.text('See All'));
        await tester.pump();
        expect(openedFeed, isTrue);
      },
    );
  });

  group('SeasonBadge', () {
    testWidgets('renders seasonal label and icon for all 4 seasons', (
      tester,
    ) async {
      const cases = <(SeasonYear, String, IconData)>[
        (
          SeasonYear(season: AnimeSeason.winter, year: 2026),
          'Winter 2026',
          LucideIcons.snowflake,
        ),
        (
          SeasonYear(season: AnimeSeason.spring, year: 2026),
          'Spring 2026',
          LucideIcons.flower2,
        ),
        (
          SeasonYear(season: AnimeSeason.summer, year: 2026),
          'Summer 2026',
          LucideIcons.sun,
        ),
        (
          SeasonYear(season: AnimeSeason.fall, year: 2026),
          'Fall 2026',
          LucideIcons.leaf,
        ),
      ];

      for (final (seasonYear, label, icon) in cases) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: SeasonBadge(seasonYear: seasonYear)),
          ),
        );
        expect(find.text(label), findsOneWidget);
        expect(find.byIcon(icon), findsOneWidget);
      }
    });
  });
}

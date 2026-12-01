import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/api/ffi_core.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/discovery/discovery.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/pages/home/widgets/season_badge.dart';
import 'package:goodanime/pages/home/widgets/stories_bar.dart';
import 'package:goodanime/pages/home/widgets/story_viewer_page.dart';
import 'package:goodanime/theme/theme.dart';
import 'package:goodanime/utils/app_navigation.dart';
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

        expect(find.text('Friends Activity'), findsOneWidget);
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

        expect(find.text('Friends Activity'), findsOneWidget);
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

  group('StoryViewerPage', () {
    testWidgets(
      'marks story seen on display, advances on timer and right-tap, pauses on long press, and toggles like optimistically',
      (tester) async {
        final seenCalls = <(int, int)>[];
        final likedIds = <int>[];

        await tester.pumpWidget(
          MaterialApp(
            home: StoryViewerPage(
              groups: [aliceGroup, bobGroup],
              onStorySeen: (userId, activityId) async {
                seenCalls.add((userId, activityId));
              },
              onToggleLike: (activityId) async {
                likedIds.add(activityId);
              },
            ),
          ),
        );
        await tester.pump();

        expect(find.text('alice'), findsOneWidget);
        expect(find.text('Frieren'), findsOneWidget);
        expect(find.text('Watched episode 1 of'), findsOneWidget);
        expect(seenCalls, [(1, 10)]);

        expect(find.text('4'), findsOneWidget);
        await tester.tap(find.text('4'));
        await tester.pump();
        expect(find.text('5'), findsOneWidget);
        expect(likedIds, [10]);

        final gesture = await tester.startGesture(const Offset(100, 300));
        await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
        await tester.pump(const Duration(seconds: 6));
        expect(find.text('Frieren'), findsOneWidget);

        await gesture.up();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pump(const Duration(seconds: 5));
        await tester.pump();

        expect(find.text('Dandadan'), findsOneWidget);
        expect(find.text('Watched episode 2 of'), findsOneWidget);
        expect(seenCalls, [(1, 10), (1, 11)]);

        await tester.tapAt(const Offset(50, 300));
        await tester.pump();
        expect(find.text('Frieren'), findsOneWidget);

        await tester.tapAt(const Offset(700, 300));
        await tester.pump();
        expect(find.text('Dandadan'), findsOneWidget);
      },
    );

    testWidgets(
      'blurs adult story behind NSFW spoiler confirmation, pauses timer until revealed, and supports skipping while unrevealed',
      (tester) async {
        final adultSeries = buildMedia(666, 'Adult Series', isAdult: true);
        final adultGroup = UserStoryGroup(
          user: alice,
          stories: [
            UserActivity(
              id: 501,
              type: 'ANIME_LIST',
              createdAt: 1700000000,
              status: 'watched episode',
              progress: '1',
              user: alice,
              media: adultSeries,
            ),
            UserActivity(
              id: 502,
              type: 'ANIME_LIST',
              createdAt: 1700000600,
              status: 'watched episode',
              progress: '2',
              user: alice,
              media: dandadan,
            ),
          ],
        );

        await tester.pumpWidget(
          MaterialApp(home: StoryViewerPage(groups: [adultGroup])),
        );
        await tester.pump();

        expect(find.text('Sensitive Content'), findsOneWidget);
        expect(find.text('Show Content'), findsOneWidget);
        expect(find.byType(ImageFiltered), findsOneWidget);

        await tester.pump(const Duration(seconds: 6));
        await tester.pump();
        expect(find.text('Sensitive Content'), findsOneWidget);
        expect(find.text('Adult Series'), findsOneWidget);

        await tester.tap(find.text('Show Content'));
        await tester.pump();

        expect(find.text('Sensitive Content'), findsNothing);
        expect(find.text('Show Content'), findsNothing);
        expect(find.byType(ImageFiltered), findsNothing);
        expect(find.text('Adult Series'), findsOneWidget);

        await tester.pump(const Duration(milliseconds: 50));
        await tester.pump(const Duration(seconds: 5));
        await tester.pump();

        expect(find.text('Dandadan'), findsOneWidget);

        await tester.pumpWidget(
          MaterialApp(
            home: StoryViewerPage(
              key: const ValueKey('skip_adult_viewer'),
              groups: [adultGroup],
            ),
          ),
        );
        await tester.pump();
        expect(find.text('Sensitive Content'), findsOneWidget);

        await tester.tapAt(const Offset(750, 300));
        await tester.pump();
        expect(find.text('Sensitive Content'), findsNothing);
        expect(find.text('Dandadan'), findsOneWidget);
      },
    );

    testWidgets(
      'hydrates per-user story history lazily while preserving the active story',
      (tester) async {
        final olderStory = UserActivity(
          id: 9,
          type: 'ANIME_LIST',
          createdAt: 1699999000,
          status: 'plans to watch',
          user: alice,
          media: buildMedia(100, 'Older Anime'),
        );
        final newerStory = UserActivity(
          id: 12,
          type: 'ANIME_LIST',
          createdAt: 1700001000,
          status: 'completed',
          user: alice,
          media: buildMedia(103, 'Newer Anime'),
        );
        final hydratedCalls = <int>[];

        await tester.pumpWidget(
          MaterialApp(
            home: StoryViewerPage(
              groups: [aliceGroup],
              seenMaxActivityIdByUser: const <int, int>{1: 10},
              fetchUserStoriesOverride: (userId) async {
                hydratedCalls.add(userId);
                return <UserActivity>[
                  olderStory,
                  aliceGroup.stories[0],
                  aliceGroup.stories[1],
                  newerStory,
                ];
              },
            ),
          ),
        );
        await tester.pump();

        expect(hydratedCalls, <int>[1]);
        expect(find.text('Dandadan'), findsOneWidget);

        await tester.pump();
        expect(find.text('Dandadan'), findsOneWidget);

        await tester.tapAt(const Offset(750, 300));
        await tester.pump();
        expect(find.text('Newer Anime'), findsOneWidget);
      },
    );

    testWidgets(
      'keeps discovered stories playing and shows rate-limit toast when hydration hits 429',
      (tester) async {
        AppNavigation.resetToastThrottles();
        addTearDown(AppNavigation.resetToastThrottles);

        await tester.pumpWidget(
          MaterialApp(
            scaffoldMessengerKey: AppNavigation.scaffoldMessengerKey,
            home: StoryViewerPage(
              groups: [aliceGroup],
              fetchUserStoriesOverride: (_) async {
                throw const RateLimitException(60);
              },
            ),
          ),
        );
        await tester.pump();
        await tester.pump();

        expect(find.text('Frieren'), findsOneWidget);
        expect(find.text('Too many requests to AniList'), findsOneWidget);
      },
    );

    testWidgets(
      'defers initial story seen callback out of build so parent setState does not throw',
      (tester) async {
        var seenCount = 0;

        await tester.pumpWidget(
          MaterialApp(
            home: StatefulBuilder(
              builder: (context, setParentState) => Scaffold(
                body: Column(
                  children: [
                    Text('Seen:$seenCount'),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push<void>(
                          MaterialPageRoute<void>(
                            builder: (_) => StoryViewerPage(
                              groups: [aliceGroup],
                              onStorySeen: (userId, activityId) async {
                                setParentState(() {
                                  seenCount++;
                                });
                              },
                            ),
                          ),
                        );
                      },
                      child: const Text('Open Stories'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Stories'));
        await tester.pump();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(tester.takeException(), isNull);
        expect(seenCount, 1);
      },
    );

    testWidgets(
      'keeps tapped story active when pending hydration completes and renders 2-line caption without pill',
      (tester) async {
        final completer = Completer<List<UserActivity>>();
        final olderStory = UserActivity(
          id: 9,
          type: 'ANIME_LIST',
          createdAt: 1699999000,
          status: 'plans to watch',
          user: alice,
          media: buildMedia(100, 'Older Anime'),
        );

        await tester.pumpWidget(
          MaterialApp(
            home: StoryViewerPage(
              groups: [aliceGroup],
              fetchUserStoriesOverride: (_) => completer.future,
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Frieren'), findsOneWidget);
        final statusText = tester.widget<Text>(
          find.text('Watched episode 1 of'),
        );
        final titleText = tester.widget<Text>(find.text('Frieren'));
        final context = tester.element(find.text('Frieren'));
        expect(statusText.style?.fontSize, fontMedium(context));
        expect(statusText.maxLines, 1);
        expect(titleText.style?.fontSize, getResponsiveFontSize(context, 21.0));
        expect(titleText.maxLines, 2);
        expect(
          find.ancestor(
            of: find.text('Watched episode 1 of'),
            matching: find.byWidgetPredicate(
              (w) =>
                  w is Container &&
                  w.decoration is BoxDecoration &&
                  (w.decoration! as BoxDecoration).color ==
                      surfaceBackgroundDark,
            ),
          ),
          findsNothing,
        );

        await tester.tapAt(const Offset(750, 300));
        await tester.pump();
        expect(find.text('Dandadan'), findsOneWidget);

        completer.complete(<UserActivity>[
          olderStory,
          aliceGroup.stories[0],
          aliceGroup.stories[1],
        ]);
        await tester.pump();
        await tester.pump();

        expect(find.text('Dandadan'), findsOneWidget);
        expect(find.text('Frieren'), findsNothing);
      },
    );

    testWidgets(
      'rapid right-taps across multiple user groups advance deterministically mid-transition',
      (tester) async {
        const carol = UserActivityAuthor(id: 3, name: 'carol');
        final group1 = UserStoryGroup(
          user: alice,
          stories: [aliceGroup.stories.first],
        );
        final group2 = bobGroup;
        final group3 = UserStoryGroup(
          user: carol,
          stories: [
            UserActivity(
              id: 30,
              type: 'ANIME_LIST',
              createdAt: 1700001800,
              status: 'watched episode',
              progress: '3',
              user: carol,
              media: dandadan,
            ),
          ],
        );

        await tester.pumpWidget(
          MaterialApp(home: StoryViewerPage(groups: [group1, group2, group3])),
        );
        await tester.pump();
        expect(find.text('alice'), findsOneWidget);

        await tester.tapAt(const Offset(750, 300));
        await tester.pump(const Duration(milliseconds: 20));
        await tester.tapAt(const Offset(750, 300));
        await tester.pump();
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('carol'), findsOneWidget);
        expect(find.text('Dandadan'), findsOneWidget);
      },
    );
  });
}

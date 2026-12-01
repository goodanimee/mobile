import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/api/ffi_core.dart';
import 'package:goodanime/components/error_view.dart';
import 'package:goodanime/components/floating_nav.dart';
import 'package:goodanime/components/skeleton.dart';
import 'package:goodanime/models/common.dart';
import 'package:goodanime/models/home_discovery.dart';
import 'package:goodanime/models/media_list.dart';
import 'package:goodanime/models/media_min.dart';
import 'package:goodanime/models/user_activity.dart';
import 'package:goodanime/pages/home/page.dart';
import 'package:goodanime/pages/home/tabs/discover_tab.dart';
import 'package:goodanime/pages/home/widgets/current_activity_section.dart';
import 'package:goodanime/pages/home/widgets/discovery_carousel_section.dart';
import 'package:goodanime/utils/app_navigation.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart' hide Title;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  MediaMin buildMedia(
    int id,
    String title, {
    String type = 'ANIME',
    bool isAdult = false,
  }) {
    return MediaMin(
      id: id,
      type: type,
      title: Title(
        english: title,
        native: title,
        romaji: title,
        userPreferred: title,
      ),
      averageScore: 86,
      coverImage: const CoverImage(
        medium: '',
        large: '',
        extraLarge: '',
        color: '#32668C',
      ),
      episodes: type == 'ANIME' ? 12 : 0,
      chapters: type == 'MANGA' ? 100 : 0,
      volumes: 0,
      format: type == 'ANIME' ? 'TV' : 'MANGA',
      isAdult: isAdult,
      isFavourite: false,
      siteUrl: 'https://anilist.co/${type.toLowerCase()}/$id',
      startYear: 2026,
    );
  }

  MediaListEntryWithMedia buildListEntry({
    required int id,
    required MediaMin media,
    required MediaListStatus status,
    int progress = 3,
    double score = 8.0,
  }) {
    return MediaListEntryWithMedia(
      id: id,
      status: status,
      progress: progress,
      score: score,
      repeat: status == MediaListStatus.repeating ? 1 : 0,
      progressVolumes: 0,
      media: media,
    );
  }

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    AppNavigation.currentTab.value = 0;
  });

  group('DiscoverTab layout & sections', () {
    testWidgets('renders all discovery sections in expected vertical order', (
      tester,
    ) async {
      final nowEpoch =
          DateTime.utc(2026, 2, 10, 12).millisecondsSinceEpoch ~/ 1000;
      final watchingAnime = buildMedia(10, 'Watching Anime');
      final generalAiringAnime = buildMedia(20, 'General Airing Anime');

      final discoveryData = HomeDiscoveryData(
        stories: [
          UserActivity(
            id: 901,
            type: 'ANIME_LIST',
            createdAt: nowEpoch - 300,
            status: 'watched episode',
            progress: '1',
            user: const UserActivityAuthor(id: 77, name: 'friend_user'),
            media: watchingAnime,
          ),
        ],
        airingSoon: [
          AiringScheduleItem(
            id: 1,
            airingAt: nowEpoch + 3600,
            timeUntilAiring: 3600,
            episode: 4,
            media: watchingAnime,
            onUserList: true,
          ),
          AiringScheduleItem(
            id: 2,
            airingAt: nowEpoch + 7200,
            timeUntilAiring: 7200,
            episode: 8,
            media: generalAiringAnime,
          ),
        ],
        trendingAnime: [buildMedia(30, 'Trending Anime Entry')],
        nextSeasonAnime: [buildMedia(40, 'Next Season Entry')],
        trendingManga: [buildMedia(50, 'Trending Manga Entry', type: 'MANGA')],
        newlyAddedAnime: [buildMedia(60, 'Newly Added Anime Entry')],
        newlyAddedManga: [
          buildMedia(70, 'Newly Added Manga Entry', type: 'MANGA'),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DiscoverTab(
              nowEpochOverride: nowEpoch,
              fetchDiscovery: () async => discoveryData,
              loadSeenStories: () async => <int, int>{},
              currentEntriesOverride: [
                buildListEntry(
                  id: 500,
                  media: watchingAnime,
                  status: MediaListStatus.current,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final titles = <String>[
        'Friends Activity',
        'Current Activity',
        'Airing Soon on Your List',
        'Trending Anime',
        'Next Season - Spring 2026',
        'Trending Manga',
        'Newly Added Anime',
        'Newly Added Manga',
      ];

      double previousY = -1;
      for (final title in titles) {
        final finder = find.text(title);
        expect(finder, findsOneWidget, reason: 'Missing section $title');
        final currentY = tester.getTopLeft(finder).dy;
        expect(
          currentY,
          greaterThan(previousY),
          reason: 'Section $title rendered out of order',
        );
        previousY = currentY;
      }

      expect(find.text('Airing Soon'), findsNothing);
    });

    testWidgets(
      'formats multi-day airing countdowns for eligible list statuses and hides dropped or empty airing list',
      (tester) async {
        final nowEpoch =
            DateTime.utc(2026, 5, 1, 12).millisecondsSinceEpoch ~/ 1000;
        final planningAnime = buildMedia(99, 'Planned Show');
        final droppedAnime = buildMedia(100, 'Dropped Show');
        const threeDaysTwoHours = 3 * 86400 + 2 * 3600;

        final discoveryData = HomeDiscoveryData(
          airingSoon: [
            AiringScheduleItem(
              id: 1,
              airingAt: nowEpoch + threeDaysTwoHours,
              timeUntilAiring: threeDaysTwoHours,
              episode: 4,
              media: planningAnime,
              onUserList: true,
              userListStatus: 'PLANNING',
            ),
            AiringScheduleItem(
              id: 2,
              airingAt: nowEpoch + 1800,
              timeUntilAiring: 1800,
              episode: 2,
              media: droppedAnime,
              onUserList: true,
              userListStatus: 'DROPPED',
            ),
          ],
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: DiscoverTab(
                nowEpochOverride: nowEpoch,
                fetchDiscovery: () async => discoveryData,
                loadSeenStories: () async => <int, int>{},
                currentEntriesOverride: [
                  buildListEntry(
                    id: 10,
                    media: planningAnime,
                    status: MediaListStatus.planning,
                    progress: 0,
                  ),
                  buildListEntry(
                    id: 11,
                    media: droppedAnime,
                    status: MediaListStatus.dropped,
                    progress: 1,
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Airing Soon on Your List'), findsOneWidget);
        expect(find.text('Airing Soon'), findsNothing);
        expect(find.text('Planned Show'), findsOneWidget);
        expect(find.text('Ep 4 - 3d 2h'), findsOneWidget);
        expect(find.text('Dropped Show'), findsNothing);
      },
    );

    testWidgets(
      'horizontally scrolling a discovery carousel loads next page and appends deduplicated items',
      (tester) async {
        final initialTrending = List<MediaMin>.generate(
          8,
          (i) => buildMedia(300 + i, 'Trending Page1 #$i'),
        );
        final pageCalls = <(DiscoveryCarouselSectionType, int)>[];

        final discoveryData = HomeDiscoveryData(
          trendingAnime: initialTrending,
          trendingAnimeHasNextPage: true,
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: DiscoverTab(
                fetchDiscovery: () async => discoveryData,
                loadSeenStories: () async => <int, int>{},
                currentEntriesOverride: const <MediaListEntryWithMedia>[],
                fetchSectionPage: (section, page) async {
                  pageCalls.add((section, page));
                  return DiscoverySectionPageResult(
                    currentPage: page,
                    hasNextPage: false,
                    items: [
                      initialTrending.last,
                      buildMedia(399, 'Trending Page2 New'),
                    ],
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Trending Page1 #0'), findsOneWidget);
        expect(find.text('Trending Page2 New'), findsNothing);

        final listFinder = find.byType(ListView).first;
        await tester.drag(listFinder, const Offset(-600, 0));
        await tester.pumpAndSettle();

        expect(pageCalls, [(DiscoveryCarouselSectionType.trendingAnime, 2)]);

        await tester.drag(listFinder, const Offset(-600, 0));
        await tester.pumpAndSettle();

        expect(find.text('Trending Page2 New'), findsOneWidget);
        expect(pageCalls, hasLength(1));
      },
    );

    testWidgets(
      'filters out adult anime and manga across all Discover sections and emits dynamic season quick-nav icons',
      (tester) async {
        final safeAnime = buildMedia(10, 'Safe Anime');
        final adultAnime = buildMedia(11, 'Adult Anime', isAdult: true);
        final adultManga = buildMedia(
          12,
          'Adult Manga',
          type: 'MANGA',
          isAdult: true,
        );

        final cases = <(DateTime, IconData)>[
          (DateTime.utc(2026, 2, 10, 12), LucideIcons.sprout),
          (DateTime.utc(2026, 5, 10, 12), LucideIcons.sun),
          (DateTime.utc(2026, 8, 10, 12), LucideIcons.leaf),
          (DateTime.utc(2026, 11, 10, 12), LucideIcons.snowflake),
        ];

        for (final (date, expectedSeasonIcon) in cases) {
          final nowEpoch = date.millisecondsSinceEpoch ~/ 1000;
          List<QuickNavSection> quickNav = <QuickNavSection>[];

          final discoveryData = HomeDiscoveryData(
            stories: [
              UserActivity(
                id: 1,
                type: 'ANIME_LIST',
                createdAt: nowEpoch - 120,
                status: 'watched episode',
                progress: '1',
                user: const UserActivityAuthor(id: 1, name: 'SafeFriend'),
                media: safeAnime,
              ),
              UserActivity(
                id: 2,
                type: 'ANIME_LIST',
                createdAt: nowEpoch - 60,
                status: 'watched episode',
                progress: '1',
                user: const UserActivityAuthor(id: 2, name: 'AdultFriend'),
                media: adultAnime,
              ),
            ],
            airingSoon: [
              AiringScheduleItem(
                id: 10,
                airingAt: nowEpoch + 3600,
                timeUntilAiring: 3600,
                episode: 2,
                media: adultAnime,
                onUserList: true,
                userListStatus: 'CURRENT',
              ),
            ],
            trendingAnime: [safeAnime, adultAnime],
            nextSeasonAnime: [safeAnime, adultAnime],
            trendingManga: [adultManga],
          );

          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: DiscoverTab(
                  key: ValueKey('discover_${date.month}'),
                  nowEpochOverride: nowEpoch,
                  fetchDiscovery: () async => discoveryData,
                  loadSeenStories: () async => <int, int>{},
                  onQuickNavChanged: (sections) => quickNav = sections,
                  currentEntriesOverride: [
                    buildListEntry(
                      id: 100,
                      media: safeAnime,
                      status: MediaListStatus.current,
                    ),
                    buildListEntry(
                      id: 101,
                      media: adultAnime,
                      status: MediaListStatus.current,
                    ),
                    buildListEntry(
                      id: 102,
                      media: adultManga,
                      status: MediaListStatus.current,
                    ),
                  ],
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('SafeFriend'), findsOneWidget);
          expect(find.text('AdultFriend'), findsOneWidget);
          expect(find.text('Adult Anime'), findsOneWidget);
          expect(find.text('Adult Manga'), findsOneWidget);
          expect(find.text('Airing Soon on Your List'), findsNothing);
          expect(find.text('Trending Manga'), findsNothing);

          final friendsNav = quickNav.firstWhere(
            (s) => s.label == 'Friends Activity',
          );
          expect(friendsNav.icon, LucideIcons.users);

          final nextSeasonNav = quickNav.firstWhere(
            (s) => s.label == 'Next Season',
          );
          expect(nextSeasonNav.icon, expectedSeasonIcon);
        }
      },
    );

    testWidgets(
      'DiscoveryCarouselSection invokes onLongPressMedia for both standard and airing cards',
      (tester) async {
        final standardMedia = buildMedia(501, 'Standard Carousel Show');
        final airingMedia = buildMedia(502, 'Airing Carousel Show');
        final longPressedIds = <int>[];

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  DiscoveryCarouselSection(
                    title: 'Trending Anime',
                    items: [standardMedia],
                    onLongPressMedia: (m) => longPressedIds.add(m.id),
                  ),
                  DiscoveryCarouselSection.airing(
                    title: 'Airing Soon on Your List',
                    items: [
                      AiringScheduleItem(
                        id: 1,
                        airingAt: 1700003600,
                        timeUntilAiring: 3600,
                        episode: 3,
                        media: airingMedia,
                        onUserList: true,
                      ),
                    ],
                    onLongPressMedia: (m) => longPressedIds.add(m.id),
                  ),
                ],
              ),
            ),
          ),
        );

        await tester.longPress(find.text('Standard Carousel Show'));
        await tester.pump();
        expect(longPressedIds, [501]);

        await tester.longPress(find.text('Airing Carousel Show'));
        await tester.pump();
        expect(longPressedIds, [501, 502]);
      },
    );
  });

  group('CurrentActivitySection', () {
    testWidgets(
      'merges anime and manga current/repeating entries and triggers +1 increment',
      (tester) async {
        final animeEntry = buildListEntry(
          id: 1,
          media: buildMedia(101, 'Blue Box'),
          status: MediaListStatus.current,
          progress: 6,
        );
        final mangaEntry = buildListEntry(
          id: 2,
          media: buildMedia(202, 'Vagabond', type: 'MANGA'),
          status: MediaListStatus.repeating,
          progress: 24,
        );
        final completedEntry = buildListEntry(
          id: 3,
          media: buildMedia(303, 'Finished Show'),
          status: MediaListStatus.completed,
          progress: 12,
        );

        MediaListEntryWithMedia? incremented;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: CurrentActivitySection(
                entriesOverride: [animeEntry, mangaEntry, completedEntry],
                onIncrementOverride: (entry) async {
                  incremented = entry;
                },
              ),
            ),
          ),
        );

        expect(find.text('Blue Box'), findsOneWidget);
        expect(find.text('Vagabond'), findsOneWidget);
        expect(find.text('Finished Show'), findsNothing);
        expect(find.text('Ep 6 / 12'), findsOneWidget);
        expect(find.text('Ch 24 / 100'), findsOneWidget);
        expect(find.text('ANIME'), findsOneWidget);
        expect(find.text('REREAD'), findsOneWidget);

        await tester.tap(find.text('+1').first);
        await tester.pump();
        expect(incremented?.media.id, 101);
      },
    );
  });

  group('HomePage last-tab persistence', () {
    testWidgets(
      'defaults to Discover (0), restores primary tabs (1 or 2), and ignores transient tabs',
      (tester) async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        await tester.pumpWidget(const MaterialApp(home: HomePage()));
        await tester.pumpAndSettle();
        expect(AppNavigation.currentTab.value, 0);

        SharedPreferences.setMockInitialValues(<String, Object>{
          HomePage.keyLastHomeTab: 2,
        });
        await tester.pumpWidget(
          const MaterialApp(home: HomePage(key: ValueKey('restored_2'))),
        );
        await tester.pumpAndSettle();
        expect(AppNavigation.currentTab.value, 2);

        AppNavigation.currentTab.value = 1;
        await tester.pumpAndSettle();
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getInt(HomePage.keyLastHomeTab), 1);

        AppNavigation.currentTab.value = 4;
        await tester.pumpAndSettle();
        expect(prefs.getInt(HomePage.keyLastHomeTab), 1);

        SharedPreferences.setMockInitialValues(<String, Object>{
          HomePage.keyLastHomeTab: 4,
        });
        await tester.pumpWidget(
          const MaterialApp(home: HomePage(key: ValueKey('invalid_4'))),
        );
        await tester.pumpAndSettle();
        expect(AppNavigation.currentTab.value, 0);
      },
    );
  });

  group('DiscoverTab rate-limit UX', () {
    testWidgets(
      'keeps skeleton visible and shows delayed-load toast on cold-miss RateLimitException',
      (tester) async {
        AppNavigation.resetToastThrottles();
        addTearDown(AppNavigation.resetToastThrottles);

        await tester.pumpWidget(
          MaterialApp(
            scaffoldMessengerKey: AppNavigation.scaffoldMessengerKey,
            home: Scaffold(
              body: DiscoverTab(
                fetchDiscovery: () async {
                  throw const RateLimitException(45);
                },
                loadSeenStories: () async => <int, int>{},
                currentEntriesOverride: const <MediaListEntryWithMedia>[],
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump();

        expect(find.byType(SkeletonShimmer), findsOneWidget);
        expect(find.byType(AppErrorView), findsNothing);
        expect(
          find.text('This might take longer than expected'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'keeps existing discovery content and shows rate-limit toast on manual refresh 429',
      (tester) async {
        AppNavigation.resetToastThrottles();
        addTearDown(AppNavigation.resetToastThrottles);

        var callCount = 0;
        final discoveryData = HomeDiscoveryData(
          trendingAnime: [buildMedia(30, 'Existing Anime')],
        );

        await tester.pumpWidget(
          MaterialApp(
            scaffoldMessengerKey: AppNavigation.scaffoldMessengerKey,
            home: Scaffold(
              body: DiscoverTab(
                fetchDiscovery: () async {
                  callCount++;
                  if (callCount == 1) return discoveryData;
                  throw const RateLimitException(60);
                },
                loadSeenStories: () async => <int, int>{},
                currentEntriesOverride: const <MediaListEntryWithMedia>[],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Existing Anime'), findsOneWidget);

        await tester.fling(
          find.byType(SingleChildScrollView).first,
          const Offset(0, 400),
          1000,
        );
        await tester.pumpAndSettle();

        expect(find.text('Existing Anime'), findsOneWidget);
        expect(find.text('Too many requests to AniList'), findsOneWidget);
      },
    );
  });
}

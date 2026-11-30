import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/models/common.dart';
import 'package:goodanime/models/home_discovery.dart';
import 'package:goodanime/models/media_list.dart';
import 'package:goodanime/models/media_min.dart';
import 'package:goodanime/models/user_activity.dart';
import 'package:goodanime/pages/home/page.dart';
import 'package:goodanime/pages/home/tabs/discover_tab.dart';
import 'package:goodanime/pages/home/widgets/current_activity_section.dart';
import 'package:goodanime/utils/app_navigation.dart';
import 'package:material_ui/material_ui.dart' hide Title;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  MediaMin buildMedia(int id, String title, {String type = 'ANIME'}) {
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
      isAdult: false,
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
        'Airing Soon',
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
    });

    testWidgets(
      'selectively hides user list airing section when only general airing items exist',
      (tester) async {
        final nowEpoch =
            DateTime.utc(2026, 5, 1, 12).millisecondsSinceEpoch ~/ 1000;
        final generalAnime = buildMedia(99, 'General Broadcast');

        final discoveryData = HomeDiscoveryData(
          airingSoon: [
            AiringScheduleItem(
              id: 1,
              airingAt: nowEpoch + 1800,
              timeUntilAiring: 1800,
              episode: 2,
              media: generalAnime,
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
                currentEntriesOverride: const <MediaListEntryWithMedia>[],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Airing Soon on Your List'), findsNothing);
        expect(find.text('Airing Soon'), findsOneWidget);
        expect(find.text('Ep 2 - 30m'), findsOneWidget);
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
}

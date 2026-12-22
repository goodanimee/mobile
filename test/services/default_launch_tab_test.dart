import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/discovery/discovery.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:goodanime/pages/home/page.dart';
import 'package:goodanime/pages/home/tabs/home_hub_tab.dart';
import 'package:goodanime/pages/profile/page.dart';
import 'package:goodanime/pages/profile/tabs/favourites_tab.dart';
import 'package:goodanime/pages/profile/tabs/statistics_tab.dart';
import 'package:goodanime/pages/settings/page.dart';
import 'package:goodanime/services/app_settings_service.dart';
import 'package:goodanime/services/auth_service.dart';
import 'package:goodanime/services/launch_tab_resolver.dart';
import 'package:goodanime/services/media_list_controller.dart';
import 'package:goodanime/services/update_service.dart';
import 'package:goodanime/utils/app_navigation.dart';
import 'package:material_ui/material_ui.dart' hide Title;
import 'package:shared_preferences/shared_preferences.dart';

MediaMin _makeMedia(int id) {
  return MediaMin(
    id: id,
    type: 'ANIME',
    title: Title(
      english: 'Media $id',
      native: 'Media $id',
      romaji: 'Media $id',
      userPreferred: 'Media $id',
    ),
    averageScore: 75,
    coverImage: const CoverImage(
      medium: '',
      large: '',
      extraLarge: '',
      color: '#000000',
    ),
    episodes: 12,
    chapters: 0,
    volumes: 0,
    format: 'TV',
    isAdult: false,
    isFavourite: false,
    siteUrl: 'https://anilist.co/anime/$id',
  );
}

MediaList _makeStatusList(MediaListStatus status, {int entryCount = 1}) {
  final entries = List.generate(
    entryCount,
    (index) => MediaListEntryWithMedia(
      id: index + 1,
      status: status,
      progress: 0,
      score: 0,
      repeat: 0,
      progressVolumes: 0,
      media: _makeMedia(index + 10),
    ),
  );
  return MediaList(
    name: status.displayName(),
    status: status,
    entries: entries,
  );
}

MediaList _makeCustomList(String name, {int entryCount = 1}) {
  final entries = List.generate(
    entryCount,
    (index) => MediaListEntryWithMedia(
      id: 100 + index,
      status: MediaListStatus.current,
      progress: 0,
      score: 0,
      repeat: 0,
      progressVolumes: 0,
      media: _makeMedia(200 + index),
    ),
  );
  return MediaList(name: name, isCustomList: true, entries: entries);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    AppSettingsService.resetForTesting();
    UpdateService.resetForTesting();
    MediaListController.resetAll();
    AppNavigation.currentTab.value = 0;
  });

  tearDown(() {
    AppSettingsService.resetForTesting();
    UpdateService.resetForTesting();
    MediaListController.resetAll();
    AppNavigation.currentTab.value = 0;
  });

  group('DefaultLaunchTab persistence', () {
    test('parses storage values and persists across load()', () async {
      for (final value in DefaultLaunchTab.values) {
        expect(DefaultLaunchTab.fromStorageValue(value.storageValue), value);
      }
      expect(
        DefaultLaunchTab.fromStorageValue('unknown'),
        DefaultLaunchTab.resume,
      );
      expect(DefaultLaunchTab.fromStorageValue(null), DefaultLaunchTab.resume);

      await AppSettingsService.setDefaultLaunchTab(DefaultLaunchTab.manga);
      expect(AppSettingsService.defaultLaunchTab.value, DefaultLaunchTab.manga);

      AppSettingsService.resetForTesting();
      expect(
        AppSettingsService.defaultLaunchTab.value,
        DefaultLaunchTab.resume,
      );

      await AppSettingsService.load();
      expect(AppSettingsService.defaultLaunchTab.value, DefaultLaunchTab.manga);
    });
  });

  group('resolveLaunchTarget', () {
    test('Resume Last restores saved tabs and sub-tabs with clamping', () {
      final homeTarget = resolveLaunchTarget(
        setting: DefaultLaunchTab.resume,
        lastTabIndex: 0,
        lastHomeSubTab: 5,
        lastAnimeSubTab: 'status:completed',
        lastMangaSubTab: 'custom:Favorites',
        lastProfileSubTab: 3,
      );
      expect(homeTarget.tabIndex, 0);
      expect(homeTarget.homeSubTab, 2);
      expect(homeTarget.animeSubTab, isNull);
      expect(homeTarget.mangaSubTab, isNull);
      expect(homeTarget.profileSubTab, 0);

      final animeTarget = resolveLaunchTarget(
        setting: DefaultLaunchTab.resume,
        lastTabIndex: 1,
        lastAnimeSubTab: 'status:completed',
      );
      expect(animeTarget.tabIndex, 1);
      expect(animeTarget.animeSubTab, 'status:completed');

      final mangaTarget = resolveLaunchTarget(
        setting: DefaultLaunchTab.resume,
        lastTabIndex: 2,
        lastMangaSubTab: 'custom:Favorites',
      );
      expect(mangaTarget.tabIndex, 2);
      expect(mangaTarget.mangaSubTab, 'custom:Favorites');

      final profileTarget = resolveLaunchTarget(
        setting: DefaultLaunchTab.resume,
        lastTabIndex: 4,
        lastProfileSubTab: -1,
      );
      expect(profileTarget.tabIndex, 4);
      expect(profileTarget.profileSubTab, 0);

      final invalidTarget = resolveLaunchTarget(
        setting: DefaultLaunchTab.resume,
        lastTabIndex: 9,
      );
      expect(invalidTarget.tabIndex, 0);
      expect(invalidTarget.homeSubTab, 0);
    });

    test('fixed targets ignore saved last-visited tabs and sub-tabs', () {
      final target = resolveLaunchTarget(
        setting: DefaultLaunchTab.search,
        lastTabIndex: 4,
        lastHomeSubTab: 2,
        lastAnimeSubTab: 'status:dropped',
        lastMangaSubTab: 'custom:Favorites',
        lastProfileSubTab: 4,
      );
      expect(target.tabIndex, 3);
      expect(target.homeSubTab, 0);
      expect(target.animeSubTab, isNull);
      expect(target.mangaSubTab, isNull);
      expect(target.profileSubTab, 0);
    });
  });

  group('MediaList sub-tab encoding', () {
    test('roundtrips status, custom list, and handles invalid strings', () {
      final statusEncoded = encodeMediaListSubTab(
        status: MediaListStatus.planning,
      );
      expect(statusEncoded, 'status:planning');
      expect(decodeMediaListSubTab(statusEncoded), (
        status: MediaListStatus.planning,
        customList: null,
      ));

      final customEncoded = encodeMediaListSubTab(
        status: MediaListStatus.completed,
        customList: 'Top Picks',
      );
      expect(customEncoded, 'custom:Top Picks');
      expect(decodeMediaListSubTab(customEncoded), (
        status: null,
        customList: 'Top Picks',
      ));

      expect(encodeMediaListSubTab(), isNull);
      expect(decodeMediaListSubTab(null), (status: null, customList: null));
      expect(decodeMediaListSubTab(''), (status: null, customList: null));
      expect(decodeMediaListSubTab('custom:'), (
        status: null,
        customList: null,
      ));
      expect(decodeMediaListSubTab('status:bogus'), (
        status: null,
        customList: null,
      ));
    });
  });

  group('MediaListController default priority and pending sub-tab', () {
    test('resolveDefaultStatus follows priority regardless of order', () {
      final lists = [
        _makeStatusList(MediaListStatus.repeating),
        _makeStatusList(MediaListStatus.dropped),
        _makeStatusList(MediaListStatus.paused),
        _makeStatusList(MediaListStatus.completed),
        _makeStatusList(MediaListStatus.planning),
        _makeStatusList(MediaListStatus.current),
      ];
      expect(
        MediaListController.resolveDefaultStatus(lists),
        MediaListStatus.current,
      );

      final withoutCurrent = lists
          .where((l) => l.status != MediaListStatus.current)
          .toList();
      expect(
        MediaListController.resolveDefaultStatus(withoutCurrent),
        MediaListStatus.planning,
      );

      final emptyCurrent = [
        _makeStatusList(MediaListStatus.current, entryCount: 0),
        _makeStatusList(MediaListStatus.completed),
      ];
      expect(
        MediaListController.resolveDefaultStatus(emptyCurrent),
        MediaListStatus.completed,
      );
      expect(MediaListController.resolveDefaultStatus(const []), isNull);
    });

    test(
      'restores pending status, custom list, and falls back when missing',
      () {
        final controller = MediaListController.anime;
        final lists = [
          _makeStatusList(MediaListStatus.completed),
          _makeStatusList(MediaListStatus.current),
          _makeCustomList('Favorites'),
        ];

        controller.setPendingInitialSubTab('status:completed');
        controller.setListsForTesting(lists);
        expect(controller.activeStatus, MediaListStatus.completed);
        expect(controller.activeCustomList, isNull);

        controller.reset();
        controller.setPendingInitialSubTab('custom:Favorites');
        controller.setListsForTesting(lists);
        expect(controller.activeCustomList, 'Favorites');
        expect(controller.activeStatus, isNull);

        controller.reset();
        controller.setPendingInitialSubTab('custom:Missing');
        controller.setListsForTesting(lists);
        expect(controller.activeCustomList, isNull);
        expect(controller.activeStatus, MediaListStatus.current);
      },
    );

    test(
      'setPendingInitialSubTab with preloaded lists and removeCustomList',
      () {
        final controller = MediaListController.anime;
        var notifyCount = 0;
        controller.addListener(() => notifyCount++);

        controller.setPendingInitialSubTab(null);
        expect(notifyCount, 0);

        final lists = [
          _makeStatusList(MediaListStatus.completed),
          _makeStatusList(MediaListStatus.current),
          _makeCustomList('Temp'),
        ];
        controller.setListsForTesting(lists);
        controller.setActiveCustomList('Temp');
        controller.removeCustomList('Temp');
        expect(controller.activeCustomList, isNull);
        expect(controller.activeStatus, MediaListStatus.current);

        controller.reset();
        controller.setListsForTesting([_makeCustomList('OnlyCustom')]);
        controller.setActiveCustomList('OnlyCustom');
        expect(
          () => controller.removeCustomList('OnlyCustom'),
          returnsNormally,
        );
        expect(controller.activeStatus, isNull);
        expect(controller.lists, isEmpty);
      },
    );
  });

  group('HomePage launch tab behavior', () {
    testWidgets(
      'Resume Last opens saved Search/Profile and persists switches',
      (tester) async {
        await AuthService.saveToken('test-token');
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt(HomePage.keyLastHomeTab, 3);
        await AppSettingsService.setDefaultLaunchTab(DefaultLaunchTab.resume);

        await tester.pumpWidget(
          MaterialApp(
            home: HomePage(
              tabBuilderOverride: (index) => Center(child: Text('Tab $index')),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(AppNavigation.currentTab.value, 3);
        expect(find.text('Tab 3'), findsOneWidget);

        AppNavigation.currentTab.value = 4;
        await tester.pumpAndSettle();
        expect(prefs.getInt(HomePage.keyLastHomeTab), 4);
        expect(find.text('Tab 4'), findsOneWidget);
      },
    );

    testWidgets('fixed DefaultLaunchTab.manga opens tab 2 ignoring saved 4', (
      tester,
    ) async {
      await AuthService.saveToken('test-token');
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(HomePage.keyLastHomeTab, 4);
      await AppSettingsService.setDefaultLaunchTab(DefaultLaunchTab.manga);

      await tester.pumpWidget(
        MaterialApp(
          home: HomePage(
            tabBuilderOverride: (index) => Center(child: Text('Tab $index')),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(AppNavigation.currentTab.value, 2);
      expect(find.text('Tab 2'), findsOneWidget);
      expect(prefs.getInt(HomePage.keyLastHomeTab), 4);
    });

    test('clearSessionForSignOut removes all 5 launch tab keys', () async {
      await AuthService.saveToken('test-token');
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(HomePage.keyLastHomeTab, 4);
      await prefs.setInt(keyLastHomeSubTab, 2);
      await prefs.setString(keyLastAnimeSubTab, 'status:completed');
      await prefs.setString(keyLastMangaSubTab, 'custom:Favorites');
      await prefs.setInt(keyLastProfileSubTab, 3);

      await AppSettingsService.clearSessionForSignOut();

      expect(prefs.containsKey(HomePage.keyLastHomeTab), isFalse);
      expect(prefs.containsKey(keyLastHomeSubTab), isFalse);
      expect(prefs.containsKey(keyLastAnimeSubTab), isFalse);
      expect(prefs.containsKey(keyLastMangaSubTab), isFalse);
      expect(prefs.containsKey(keyLastProfileSubTab), isFalse);
    });
  });

  group('HomeHubTab initialSubTab', () {
    testWidgets('initialSubTab 2 skips fetchDiscovery until navigating back', (
      tester,
    ) async {
      var discoveryCalls = 0;
      final changes = <int>[];
      final hubKey = GlobalKey<HomeHubTabState>();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HomeHubTab(
              key: hubKey,
              initialSubTab: 2,
              onSubTabChanged: changes.add,
              fetchDiscovery: () async {
                discoveryCalls++;
                return const HomeDiscoveryData();
              },
            ),
          ),
        ),
      );
      await tester.pump();

      expect(discoveryCalls, 0);
      expect(hubKey.currentState!.handleBack(), isTrue);
      await tester.pump();
      expect(changes, <int>[0]);
      expect(discoveryCalls, 1);
    });
  });

  group('ProfilePage initialTabIndex', () {
    testWidgets('honors initialTabIndex and updates on didUpdateWidget', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ProfilePage(
            userId: 1,
            initialTabIndex: 4,
            fetchViewerIdOverride: () async => 1,
            fetchProfileOverride:
                ({
                  int? userId,
                  String? username,
                  bool forceRefresh = false,
                }) async => const UserProfile(id: 1, name: 'Tester'),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.byType(ProfileStatisticsTab), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          home: ProfilePage(
            userId: 1,
            initialTabIndex: 2,
            fetchViewerIdOverride: () async => 1,
            fetchProfileOverride:
                ({
                  int? userId,
                  String? username,
                  bool forceRefresh = false,
                }) async => const UserProfile(id: 1, name: 'Tester'),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.byType(ProfileFavouritesTab), findsOneWidget);
    });
  });

  group('SettingsPage Default Launch Tab', () {
    testWidgets('selecting an option updates and persists defaultLaunchTab', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: AppNavigation.navigatorKey,
          builder: FloatingNotificationHost.builder,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () =>
                      AppNavigation.toSettings(context, onSignOut: () {}),
                  child: const Text('Open Settings'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open Settings'));
      await tester.pumpAndSettle();

      final scrollable = find.descendant(
        of: find.byType(SettingsPage),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.text('Default Launch Tab'),
        200,
        scrollable: scrollable.first,
      );
      await tester.pumpAndSettle();

      expect(find.text('Resume Last'), findsOneWidget);
      await tester.tap(find.text('Default Launch Tab'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Manga List'));
      await tester.pumpAndSettle();

      expect(AppSettingsService.defaultLaunchTab.value, DefaultLaunchTab.manga);
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getString(AppSettingsService.defaultLaunchTabPrefKey),
        'manga',
      );
      expect(find.text('Manga List'), findsOneWidget);
    });
  });
}

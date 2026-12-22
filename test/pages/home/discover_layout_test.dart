import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/components/settings/settings.dart';
import 'package:goodanime/models/discovery/discovery.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/pages/home/tabs/discover_tab.dart';
import 'package:goodanime/pages/home/widgets/current_activity_section.dart';
import 'package:goodanime/pages/home/widgets/stories_bar.dart';
import 'package:goodanime/pages/settings/page.dart';
import 'package:goodanime/pages/settings/widgets/discover_layout_sheet.dart';
import 'package:goodanime/proto/api.pb.dart' as pb;
import 'package:goodanime/services/app_settings_service.dart';
import 'package:goodanime/services/cache/cache.dart';
import 'package:goodanime/services/update_service.dart';
import 'package:goodanime/services/user_service.dart';
import 'package:goodanime/utils/app_navigation.dart';
import 'package:material_ui/material_ui.dart' hide Title;
import 'package:shared_preferences/shared_preferences.dart';

MediaMin _media(int id, {required String type, required String title}) {
  return MediaMin(
    id: id,
    type: type,
    title: Title(
      english: title,
      native: title,
      romaji: title,
      userPreferred: title,
    ),
    averageScore: 80,
    coverImage: const CoverImage(
      medium: '',
      large: '',
      extraLarge: '',
      color: '',
    ),
    episodes: type == 'ANIME' ? 12 : 0,
    chapters: type == 'MANGA' ? 24 : 0,
    volumes: type == 'MANGA' ? 3 : 0,
    format: type == 'ANIME' ? 'TV' : 'MANGA',
    isAdult: false,
    isFavourite: false,
    siteUrl: '',
  );
}

HomeDiscoveryData _buildFixtureDiscoveryData(int nowEpoch) {
  return HomeDiscoveryData(
    airingSoon: <AiringScheduleItem>[
      AiringScheduleItem(
        id: 1,
        airingAt: nowEpoch + 3600,
        timeUntilAiring: 3600,
        episode: 4,
        media: _media(101, type: 'ANIME', title: 'Airing Anime'),
        onUserList: true,
        userListStatus: 'CURRENT',
      ),
    ],
    currentSeasonAnime: <MediaMin>[
      _media(201, type: 'ANIME', title: 'Season Anime'),
    ],
    nextSeasonAnime: <MediaMin>[
      _media(202, type: 'ANIME', title: 'Next Season Anime'),
    ],
    newThisYearManga: <MediaMin>[
      _media(301, type: 'MANGA', title: 'Hot Manga Item'),
    ],
    recentlyFinishedManga: <MediaMin>[
      _media(302, type: 'MANGA', title: 'Finished Manga Item'),
    ],
    trendingAnime: <MediaMin>[
      _media(203, type: 'ANIME', title: 'Trending Anime Item'),
    ],
    trendingManga: <MediaMin>[
      _media(303, type: 'MANGA', title: 'Trending Manga Item'),
    ],
    recommendedAnime: <MediaMin>[
      _media(204, type: 'ANIME', title: 'Recommended Anime Item'),
    ],
    recommendedManga: <MediaMin>[
      _media(304, type: 'MANGA', title: 'Recommended Manga Item'),
    ],
    newlyAddedAnime: <MediaMin>[
      _media(205, type: 'ANIME', title: 'Fresh Anime Item'),
    ],
    newlyAddedManga: <MediaMin>[
      _media(305, type: 'MANGA', title: 'Fresh Manga Item'),
    ],
  );
}

void main() {
  const int fixedNowEpoch = 1766310000;

  setUp(() {
    CacheStore.instance.disableDiskForTesting = true;
    SharedPreferences.setMockInitialValues(<String, Object>{});
    AppSettingsService.resetForTesting();
    UpdateService.resetForTesting();
    UpdateService.currentVersionOverride = () async => '0.11.0';
    UserService.resetForTesting();
  });

  tearDown(() {
    AppSettingsService.resetForTesting();
    UpdateService.resetForTesting();
    UserService.resetForTesting();
    CacheStore.instance.disableDiskForTesting = false;
  });

  group('DiscoverLayoutState', () {
    test('presets and custom activePreset behave as expected', () {
      for (final preset in DiscoverLayoutPreset.values) {
        final state = DiscoverLayoutState.fromPreset(preset);
        expect(state.activePreset, equals(preset));
        expect(state.activePresetLabel, equals(preset.label));
        expect(
          state.summaryLabel,
          equals('${preset.label} (${preset.enabled.length} enabled)'),
        );
      }

      final custom = DiscoverLayoutState.mostlyAnime().setSectionEnabled(
        DiscoverSectionKey.upNext,
        false,
      );
      expect(custom.activePreset, isNull);
      expect(custom.activePresetLabel, equals('Custom'));
      expect(custom.summaryLabel, equals('Custom (10 enabled)'));
    });

    test('reorderEnabled moves items cleanly both downward and upward', () {
      final initial = DiscoverLayoutState.fromPreset(
        DiscoverLayoutPreset.onlyAnime,
      );
      final movedDown = initial.reorderEnabled(0, 2);
      expect(
        movedDown.enabled[0],
        equals(DiscoverSectionKey.currentSeasonAnime),
      );
      expect(movedDown.enabled[1], equals(DiscoverSectionKey.nextSeasonAnime));
      expect(movedDown.enabled[2], equals(DiscoverSectionKey.upNext));

      final movedUp = movedDown.reorderEnabled(2, 0);
      expect(movedUp, equals(initial));
    });

    test('setSectionEnabled toggles sections between enabled and disabled', () {
      final initial = DiscoverLayoutState.mostlyAnime();
      final disabled = initial.setSectionEnabled(
        DiscoverSectionKey.trendingManga,
        false,
      );
      expect(
        disabled.enabled,
        isNot(contains(DiscoverSectionKey.trendingManga)),
      );
      expect(disabled.disabled.first, equals(DiscoverSectionKey.trendingManga));

      final reenabled = disabled.setSectionEnabled(
        DiscoverSectionKey.trendingManga,
        true,
      );
      expect(reenabled.enabled.last, equals(DiscoverSectionKey.trendingManga));
      expect(
        reenabled.disabled,
        isNot(contains(DiscoverSectionKey.trendingManga)),
      );
    });

    test(
      'normalize deduplicates keys and appends omitted keys to disabled',
      () {
        final normalized = DiscoverLayoutState.normalize(
          enabled: const <DiscoverSectionKey>[
            DiscoverSectionKey.trendingManga,
            DiscoverSectionKey.trendingManga,
            DiscoverSectionKey.upNext,
          ],
          disabled: const <DiscoverSectionKey>[
            DiscoverSectionKey.upNext,
            DiscoverSectionKey.newlyAddedAnime,
            DiscoverSectionKey.newlyAddedAnime,
          ],
        );

        expect(
          normalized.enabled,
          equals(const <DiscoverSectionKey>[
            DiscoverSectionKey.trendingManga,
            DiscoverSectionKey.upNext,
          ]),
        );
        final combined = <DiscoverSectionKey>[
          ...normalized.enabled,
          ...normalized.disabled,
        ];
        expect(combined.length, equals(DiscoverSectionKey.values.length));
        expect(
          combined.toSet().length,
          equals(DiscoverSectionKey.values.length),
        );
        expect(
          normalized.disabled.first,
          equals(DiscoverSectionKey.newlyAddedAnime),
        );
      },
    );

    test(
      'JSON round-trip handles valid, empty, unknown, and corrupt values',
      () {
        final custom = DiscoverLayoutState.fromPreset(
          DiscoverLayoutPreset.mostlyManga,
        ).reorderEnabled(0, 2);
        final encoded = custom.toJsonString();
        expect(DiscoverLayoutState.fromJsonString(encoded), equals(custom));

        const emptyRaw = '{"enabled":[],"disabled":[]}';
        final emptyState = DiscoverLayoutState.fromJsonString(emptyRaw);
        expect(emptyState.enabled, isEmpty);
        expect(
          emptyState.disabled.length,
          equals(DiscoverSectionKey.values.length),
        );
        expect(emptyState.activePreset, isNull);

        const unknownRaw =
            '{"enabled":["upNext","bogusKey",42],"disabled":["unknownOld"]}';
        final unknownState = DiscoverLayoutState.fromJsonString(unknownRaw);
        expect(unknownState.enabled, equals(const [DiscoverSectionKey.upNext]));
        expect(
          unknownState.disabled.length,
          equals(DiscoverSectionKey.values.length - 1),
        );

        expect(
          DiscoverLayoutState.fromJsonString(null),
          equals(DiscoverLayoutState.mostlyAnime()),
        );
        expect(
          DiscoverLayoutState.fromJsonString(''),
          equals(DiscoverLayoutState.mostlyAnime()),
        );
        expect(
          DiscoverLayoutState.fromJsonString('{not valid json'),
          equals(DiscoverLayoutState.mostlyAnime()),
        );
        expect(
          DiscoverLayoutState.fromJsonString('["array"]'),
          equals(DiscoverLayoutState.mostlyAnime()),
        );
        expect(
          DiscoverLayoutState.fromJsonString('{"disabled":["upNext"]}'),
          equals(DiscoverLayoutState.mostlyAnime()),
        );
        expect(
          DiscoverLayoutState.fromJsonString('{"enabled":"upNext"}'),
          equals(DiscoverLayoutState.mostlyAnime()),
        );
        expect(
          DiscoverLayoutState.fromJsonString('{"enabled":["bogusKey"]}'),
          equals(DiscoverLayoutState.mostlyAnime()),
        );
      },
    );

    test(
      'equality and hashCode reflect ordered enabled and disabled lists',
      () {
        final a = DiscoverLayoutState.fromPreset(
          DiscoverLayoutPreset.onlyManga,
        );
        final b = DiscoverLayoutState.fromPreset(
          DiscoverLayoutPreset.onlyManga,
        );
        final c = DiscoverLayoutState.fromPreset(
          DiscoverLayoutPreset.onlyAnime,
        );

        expect(a, equals(b));
        expect(a.hashCode, equals(b.hashCode));
        expect(a, isNot(equals(c)));
      },
    );
  });

  group('AppSettingsService discoverLayout', () {
    test(
      'loads default, persists updates, reloads, and resets for testing',
      () async {
        await AppSettingsService.load();
        expect(
          AppSettingsService.discoverLayout.value,
          equals(DiscoverLayoutState.mostlyAnime()),
        );

        final custom = DiscoverLayoutState.fromPreset(
          DiscoverLayoutPreset.onlyManga,
        ).reorderEnabled(0, 1);
        await AppSettingsService.setDiscoverLayout(custom);
        expect(AppSettingsService.discoverLayout.value, equals(custom));

        final prefs = await SharedPreferences.getInstance();
        final stored = prefs.getString(
          AppSettingsService.discoverLayoutPrefKey,
        );
        expect(stored, isNotNull);

        AppSettingsService.resetForTesting();
        expect(
          AppSettingsService.discoverLayout.value,
          equals(DiscoverLayoutState.mostlyAnime()),
        );

        await AppSettingsService.load();
        expect(AppSettingsService.discoverLayout.value, equals(custom));
      },
    );

    test(
      'setDiscoverLayout normalizes duplicate and omitted keys before persisting',
      () async {
        final unnormalized = DiscoverLayoutState(
          enabled: const <DiscoverSectionKey>[
            DiscoverSectionKey.trendingManga,
            DiscoverSectionKey.trendingManga,
            DiscoverSectionKey.upNext,
          ],
          disabled: const <DiscoverSectionKey>[DiscoverSectionKey.upNext],
        );

        await AppSettingsService.setDiscoverLayout(unnormalized);

        final current = AppSettingsService.discoverLayout.value;
        expect(
          current.enabled,
          equals(const <DiscoverSectionKey>[
            DiscoverSectionKey.trendingManga,
            DiscoverSectionKey.upNext,
          ]),
        );
        expect(
          current.enabled.length + current.disabled.length,
          equals(DiscoverSectionKey.values.length),
        );
        expect(
          <DiscoverSectionKey>{...current.enabled, ...current.disabled}.length,
          equals(DiscoverSectionKey.values.length),
        );

        final prefs = await SharedPreferences.getInstance();
        final reloaded = DiscoverLayoutState.fromJsonString(
          prefs.getString(AppSettingsService.discoverLayoutPrefKey),
        );
        expect(reloaded, equals(current));
      },
    );
  });

  group('DiscoverTab layout rendering', () {
    Future<void> pumpDiscoverTab(WidgetTester tester) async {
      final data = _buildFixtureDiscoveryData(fixedNowEpoch);
      tester.view.physicalSize = const Size(430, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DiscoverTab(
              fetchDiscovery: () async => data,
              loadSeenStories: () async => <int, int>{},
              currentEntriesOverride: const <MediaListEntryWithMedia>[],
              nowEpochOverride: fixedNowEpoch,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    double topY(WidgetTester tester, String title) =>
        tester.getTopLeft(find.text(title)).dy;

    testWidgets('mostlyAnime renders anime sections before manga sections', (
      tester,
    ) async {
      await pumpDiscoverTab(tester);

      expect(find.byType(StoriesBar), findsOneWidget);
      expect(find.byType(CurrentActivitySection), findsOneWidget);
      expect(topY(tester, 'Up Next'), lessThan(topY(tester, 'This Season')));
      expect(topY(tester, 'This Season'), lessThan(topY(tester, 'Hot Manga')));
      expect(
        topY(tester, 'Trending Anime'),
        lessThan(topY(tester, 'Trending Manga')),
      );
    });

    testWidgets('onlyManga hides anime sections including Up Next', (
      tester,
    ) async {
      await AppSettingsService.setDiscoverLayout(
        DiscoverLayoutState.fromPreset(DiscoverLayoutPreset.onlyManga),
      );
      await pumpDiscoverTab(tester);

      expect(find.byType(StoriesBar), findsOneWidget);
      expect(find.byType(CurrentActivitySection), findsOneWidget);
      expect(find.text('Up Next'), findsNothing);
      expect(find.text('This Season'), findsNothing);
      expect(find.text('Coming Soon'), findsNothing);
      expect(find.text('Trending Anime'), findsNothing);
      expect(find.text('Recommended Anime'), findsNothing);
      expect(find.text('Fresh Anime'), findsNothing);

      expect(
        topY(tester, 'Hot Manga'),
        lessThan(topY(tester, 'Recently Finished Manga')),
      );
      expect(
        topY(tester, 'Recently Finished Manga'),
        lessThan(topY(tester, 'Trending Manga')),
      );
    });

    testWidgets('onlyAnime hides manga sections and preserves order', (
      tester,
    ) async {
      await AppSettingsService.setDiscoverLayout(
        DiscoverLayoutState.fromPreset(DiscoverLayoutPreset.onlyAnime),
      );
      await pumpDiscoverTab(tester);

      expect(find.text('Hot Manga'), findsNothing);
      expect(find.text('Recently Finished Manga'), findsNothing);
      expect(find.text('Trending Manga'), findsNothing);
      expect(find.text('Recommended Manga'), findsNothing);
      expect(find.text('Fresh Manga'), findsNothing);

      expect(topY(tester, 'Up Next'), lessThan(topY(tester, 'This Season')));
      expect(
        topY(tester, 'This Season'),
        lessThan(topY(tester, 'Trending Anime')),
      );
    });

    testWidgets('reacts live to layout reorder and disable changes', (
      tester,
    ) async {
      await pumpDiscoverTab(tester);
      expect(topY(tester, 'Up Next'), lessThan(topY(tester, 'Hot Manga')));

      await AppSettingsService.setDiscoverLayout(
        DiscoverLayoutState.normalize(
          enabled: const <DiscoverSectionKey>[
            DiscoverSectionKey.newThisYearManga,
            DiscoverSectionKey.upNext,
            DiscoverSectionKey.trendingAnime,
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(topY(tester, 'Hot Manga'), lessThan(topY(tester, 'Up Next')));
      expect(topY(tester, 'Up Next'), lessThan(topY(tester, 'Trending Anime')));
      expect(find.text('This Season'), findsNothing);
      expect(find.text('Fresh Manga'), findsNothing);
    });

    testWidgets('renders cleanly when all sections are disabled', (
      tester,
    ) async {
      await AppSettingsService.setDiscoverLayout(
        DiscoverLayoutState.normalize(enabled: const <DiscoverSectionKey>[]),
      );
      await pumpDiscoverTab(tester);

      expect(tester.takeException(), isNull);
      expect(find.byType(StoriesBar), findsOneWidget);
      expect(find.byType(CurrentActivitySection), findsOneWidget);
      expect(find.text('Up Next'), findsNothing);
      expect(find.text('This Season'), findsNothing);
      expect(find.text('Hot Manga'), findsNothing);
    });
  });

  group('SettingsPage discover layout persistence', () {
    testWidgets(
      'displays persisted summary, saves changes locally, and skips AniList sync',
      (tester) async {
        tester.view.physicalSize = const Size(430, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await AppSettingsService.setDiscoverLayout(
          DiscoverLayoutState.fromPreset(DiscoverLayoutPreset.onlyManga),
        );

        var updateOptionsCalls = 0;
        UserService.updateUserOptionsOverride =
            ({
              required String token,
              String? about,
              String? titleLanguage,
              String? staffNameLanguage,
              bool? displayAdultContent,
              bool? includeAdultContentInSearch,
              bool? displayAdultActivities,
              bool? airingNotifications,
              String? timezone,
              int? activityMergeTime,
              bool? restrictMessagesToFollowing,
              Map<String, bool>? notificationOptions,
            }) async {
              updateOptionsCalls++;
              return pb.UpdateUserOptionsResponse();
            };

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
          find.text('Customize Discover Layout'),
          200,
          scrollable: scrollable.first,
        );
        await tester.pumpAndSettle();

        expect(find.text('Only Manga (5 enabled)'), findsOneWidget);

        await tester.tap(find.text('Customize Discover Layout'));
        await tester.pumpAndSettle();

        final hotMangaCard = find
            .ancestor(
              of: find.text('Hot Manga'),
              matching: find.byType(SettingsCard),
            )
            .first;
        await tester.tap(
          find.descendant(of: hotMangaCard, matching: find.byType(Switch)),
        );
        await tester.pumpAndSettle();

        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        expect(find.byType(DiscoverLayoutSheet), findsNothing);
        expect(find.text('Custom (4 enabled)'), findsOneWidget);

        final prefs = await SharedPreferences.getInstance();
        final reloaded = DiscoverLayoutState.fromJsonString(
          prefs.getString(AppSettingsService.discoverLayoutPrefKey),
        );
        expect(reloaded.enabled.length, equals(4));
        expect(
          reloaded.enabled,
          isNot(contains(DiscoverSectionKey.newThisYearManga)),
        );

        Navigator.of(AppNavigation.navigatorKey.currentContext!).pop();
        await tester.pumpAndSettle();

        expect(updateOptionsCalls, equals(0));
      },
    );
  });
}

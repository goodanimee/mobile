import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/components/settings/settings.dart';
import 'package:goodanime/models/discovery/discovery.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/pages/home/tabs/discover_tab.dart';
import 'package:goodanime/pages/home/widgets/current_activity_section.dart';
import 'package:goodanime/pages/home/widgets/discovery_carousel_section.dart';
import 'package:goodanime/pages/home/widgets/stories_bar.dart';
import 'package:goodanime/pages/settings/page.dart';
import 'package:goodanime/pages/settings/widgets/discover_layout_sheet.dart';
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

  group('DiscoverTab empty sections and reordered pagination', () {
    testWidgets('skips empty Up Next and empty enabled standard carousels', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(430, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await AppSettingsService.setDiscoverLayout(
        DiscoverLayoutState(
          enabled: const <DiscoverSectionKey>[
            DiscoverSectionKey.upNext,
            DiscoverSectionKey.trendingManga,
            DiscoverSectionKey.trendingAnime,
          ],
        ),
      );

      final data = HomeDiscoveryData(
        trendingAnime: <MediaMin>[
          _media(203, type: 'ANIME', title: 'Visible Trending Anime'),
        ],
      );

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

      expect(find.byType(StoriesBar), findsOneWidget);
      expect(find.byType(CurrentActivitySection), findsOneWidget);
      expect(find.text('Up Next'), findsNothing);
      expect(find.text('Trending Manga'), findsNothing);
      expect(find.text('Trending Anime'), findsOneWidget);
    });

    testWidgets(
      'paginates the matching reordered section and appends returned items',
      (tester) async {
        tester.view.physicalSize = const Size(430, 1800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await AppSettingsService.setDiscoverLayout(
          DiscoverLayoutState(
            enabled: const <DiscoverSectionKey>[
              DiscoverSectionKey.trendingManga,
              DiscoverSectionKey.trendingAnime,
            ],
          ),
        );

        final requested = <(DiscoveryCarouselSectionType, int)>[];
        final data = HomeDiscoveryData(
          trendingManga: <MediaMin>[
            _media(301, type: 'MANGA', title: 'Manga One'),
          ],
          trendingMangaHasNextPage: true,
          trendingAnime: <MediaMin>[
            _media(201, type: 'ANIME', title: 'Anime One'),
          ],
          trendingAnimeHasNextPage: true,
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: DiscoverTab(
                fetchDiscovery: () async => data,
                fetchSectionPage: (section, page) async {
                  requested.add((section, page));
                  return DiscoverySectionPageResult(
                    items: <MediaMin>[
                      _media(302, type: 'MANGA', title: 'Manga Two'),
                    ],
                    hasNextPage: false,
                    currentPage: page,
                  );
                },
                loadSeenStories: () async => <int, int>{},
                currentEntriesOverride: const <MediaListEntryWithMedia>[],
                nowEpochOverride: fixedNowEpoch,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final mangaCarousel = tester.widget<DiscoveryCarouselSection>(
          find.byWidgetPredicate(
            (w) => w is DiscoveryCarouselSection && w.title == 'Trending Manga',
          ),
        );
        expect(mangaCarousel.hasMore, isTrue);
        expect(mangaCarousel.onLoadMore, isNotNull);

        mangaCarousel.onLoadMore!();
        await tester.pumpAndSettle();

        expect(
          requested,
          equals(const <(DiscoveryCarouselSectionType, int)>[
            (DiscoveryCarouselSectionType.trendingManga, 2),
          ]),
        );

        final updatedMangaCarousel = tester.widget<DiscoveryCarouselSection>(
          find.byWidgetPredicate(
            (w) => w is DiscoveryCarouselSection && w.title == 'Trending Manga',
          ),
        );
        expect(updatedMangaCarousel.items.length, equals(2));
        expect(updatedMangaCarousel.hasMore, isFalse);

        final animeCarousel = tester.widget<DiscoveryCarouselSection>(
          find.byWidgetPredicate(
            (w) => w is DiscoveryCarouselSection && w.title == 'Trending Anime',
          ),
        );
        expect(animeCarousel.items.length, equals(1));
        expect(animeCarousel.hasMore, isTrue);
      },
    );

    testWidgets(
      'clears stale loading spinner when refresh fails during in-flight pagination',
      (tester) async {
        tester.view.physicalSize = const Size(430, 1800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await AppSettingsService.setDiscoverLayout(
          DiscoverLayoutState(
            enabled: const <DiscoverSectionKey>[
              DiscoverSectionKey.trendingManga,
            ],
          ),
        );

        var fetchCount = 0;
        final initialData = HomeDiscoveryData(
          trendingManga: <MediaMin>[
            _media(301, type: 'MANGA', title: 'Manga One'),
          ],
          trendingMangaHasNextPage: true,
        );

        final firstPageCompleter = Completer<DiscoverySectionPageResult>();
        var pageCalls = 0;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: DiscoverTab(
                fetchDiscovery: () async {
                  fetchCount++;
                  if (fetchCount == 1) return initialData;
                  throw Exception('refresh failed');
                },
                fetchSectionPage: (section, page) {
                  pageCalls++;
                  if (pageCalls == 1) return firstPageCompleter.future;
                  return Future<DiscoverySectionPageResult>.value(
                    DiscoverySectionPageResult(
                      items: <MediaMin>[
                        _media(303, type: 'MANGA', title: 'Manga Fresh'),
                      ],
                      hasNextPage: false,
                      currentPage: page,
                    ),
                  );
                },
                loadSeenStories: () async => <int, int>{},
                currentEntriesOverride: const <MediaListEntryWithMedia>[],
                nowEpochOverride: fixedNowEpoch,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        DiscoveryCarouselSection readCarousel() =>
            tester.widget<DiscoveryCarouselSection>(
              find.byWidgetPredicate(
                (w) =>
                    w is DiscoveryCarouselSection &&
                    w.title == 'Trending Manga',
              ),
            );

        readCarousel().onLoadMore!();
        await tester.pump();
        expect(readCarousel().isLoadingMore, isTrue);

        await AppSettingsService.setIncludeAdultContentInDiscover(true);
        await AppSettingsService.setDisplayAdultContent(true);
        await tester.pumpAndSettle();
        expect(fetchCount, equals(2));
        expect(readCarousel().isLoadingMore, isFalse);

        firstPageCompleter.complete(
          DiscoverySectionPageResult(
            items: <MediaMin>[_media(302, type: 'MANGA', title: 'Stale Manga')],
            hasNextPage: false,
            currentPage: 2,
          ),
        );
        await tester.pumpAndSettle();
        expect(readCarousel().items.length, equals(1));
        expect(readCarousel().items.first.id, equals(301));
        expect(readCarousel().isLoadingMore, isFalse);

        readCarousel().onLoadMore!();
        await tester.pumpAndSettle();
        expect(pageCalls, equals(2));
        expect(readCarousel().items.length, equals(2));
        expect(readCarousel().items.last.id, equals(303));
        expect(readCarousel().hasMore, isFalse);
      },
    );
  });

  group('DiscoverLayoutSheet reorder and preset persistence', () {
    testWidgets(
      'reorders an enabled section and applies presets persisted by SettingsPage',
      (tester) async {
        tester.view.physicalSize = const Size(430, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await AppSettingsService.setDiscoverLayout(
          DiscoverLayoutState.fromPreset(DiscoverLayoutPreset.onlyManga),
        );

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

        await tester.tap(find.text('Customize Discover Layout'));
        await tester.pumpAndSettle();

        final reorderable = tester.widget<ReorderableListView>(
          find.byType(ReorderableListView),
        );
        reorderable.onReorderItem!(0, 2);
        await tester.pumpAndSettle();

        final prefs = await SharedPreferences.getInstance();
        final reordered = DiscoverLayoutState.fromJsonString(
          prefs.getString(AppSettingsService.discoverLayoutPrefKey),
        );
        expect(
          reordered.enabled.take(3).toList(),
          equals(const <DiscoverSectionKey>[
            DiscoverSectionKey.recentlyFinishedManga,
            DiscoverSectionKey.trendingManga,
            DiscoverSectionKey.newThisYearManga,
          ]),
        );

        final sheet = find.byType(DiscoverLayoutSheet);
        await tester.tap(
          find.descendant(
            of: find.descendant(
              of: sheet,
              matching: find.byType(
                SettingsSegmentedControl<DiscoverLayoutPreset>,
              ),
            ),
            matching: find.text('Only Anime'),
          ),
        );
        await tester.pumpAndSettle();

        final presetState = DiscoverLayoutState.fromJsonString(
          prefs.getString(AppSettingsService.discoverLayoutPrefKey),
        );
        expect(
          presetState,
          equals(
            DiscoverLayoutState.fromPreset(DiscoverLayoutPreset.onlyAnime),
          ),
        );

        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        expect(find.text('Only Anime (6 enabled)'), findsOneWidget);
      },
    );
  });
}

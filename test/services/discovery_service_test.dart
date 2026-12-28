import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/api/ffi_core.dart';
import 'package:goodanime/models/discovery/discovery.dart';
import 'package:goodanime/proto/api.pb.dart' as pb_api;
import 'package:goodanime/proto/media_min.pb.dart' as pb_media_min;
import 'package:goodanime/proto/user.pb.dart' as pb_user;
import 'package:goodanime/services/cache/cache.dart';
import 'package:goodanime/services/discovery_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

pb_media_min.MediaMin _media(int id) => pb_media_min.MediaMin(id: id);

pb_user.UserActivity _story(int id) => pb_user.UserActivity(id: id);

pb_api.AiringScheduleItem _airing(int id) =>
    pb_api.AiringScheduleItem(media: _media(id));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const baseEpoch = 1735000000;

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('DiscoveryService seen story persistence', () {
    test('returns empty map when SharedPreferences has no entry', () async {
      final seen = await DiscoveryService.getSeenStoryActivityIds();
      expect(seen, isEmpty);
    });

    test(
      'hydrates valid positive entries and filters out invalid keys or values',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{
          DiscoveryService.keySeenStoryActivityIds:
              jsonEncode(<String, Object?>{
                '10': 5001,
                '25': 7200,
                '0': 999,
                '-4': 888,
                'abc': 777,
                '30': 0,
                '31': -10,
                '32': 'not_an_int',
              }),
        });

        final seen = await DiscoveryService.getSeenStoryActivityIds();
        expect(seen, <int, int>{10: 5001, 25: 7200});
      },
    );

    test('recovers gracefully from corrupt or non-map JSON', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        DiscoveryService.keySeenStoryActivityIds: '{not-valid-json',
      });
      expect(await DiscoveryService.getSeenStoryActivityIds(), isEmpty);

      SharedPreferences.setMockInitialValues(<String, Object>{
        DiscoveryService.keySeenStoryActivityIds: '[1, 2, 3]',
      });
      expect(await DiscoveryService.getSeenStoryActivityIds(), isEmpty);
    });

    test(
      'markStorySeen maintains a monotonic high-water mark per user and ignores non-positive IDs',
      () async {
        final afterFirst = await DiscoveryService.markStorySeen(
          userId: 42,
          activityId: 1000,
        );
        expect(afterFirst, <int, int>{42: 1000});

        final afterOlder = await DiscoveryService.markStorySeen(
          userId: 42,
          activityId: 950,
        );
        expect(afterOlder, <int, int>{42: 1000});

        final afterNewer = await DiscoveryService.markStorySeen(
          userId: 42,
          activityId: 1200,
        );
        expect(afterNewer, <int, int>{42: 1200});

        await DiscoveryService.markStorySeen(userId: 99, activityId: 300);
        await DiscoveryService.markStorySeen(userId: 0, activityId: 500);
        await DiscoveryService.markStorySeen(userId: 99, activityId: -1);

        final persisted = await DiscoveryService.getSeenStoryActivityIds();
        expect(persisted, <int, int>{42: 1200, 99: 300});
      },
    );
  });

  group('DiscoveryService.resolveSectionsToFetch', () {
    test('cold fetch with full layout requests all 12 sections', () {
      final sections = DiscoveryService.resolveSectionsToFetch(
        layout: DiscoverLayoutState.mostlyAnime(),
        nowEpoch: baseEpoch,
        hasAiringIds: true,
        hasViewerId: true,
      );

      expect(sections.toSet(), {
        'stories',
        'airing_soon',
        'current_season_anime',
        'trending_anime',
        'trending_manga',
        'next_season_anime',
        'new_this_year_manga',
        'recently_finished_manga',
        'newly_added_anime',
        'newly_added_manga',
        'recommended_anime',
        'recommended_manga',
      });
      expect(sections.length, 12);
    });

    test('cold fetch with onlyManga preset skips all 6 anime sections', () {
      final sections = DiscoveryService.resolveSectionsToFetch(
        layout: DiscoverLayoutState.fromPreset(DiscoverLayoutPreset.onlyManga),
        nowEpoch: baseEpoch,
        hasAiringIds: true,
        hasViewerId: true,
      );

      expect(sections.toSet(), {
        'stories',
        'trending_manga',
        'new_this_year_manga',
        'recently_finished_manga',
        'newly_added_manga',
        'recommended_manga',
      });
    });

    test('refresh within 6 hours requests only live sections', () {
      final fullSections = DiscoveryService.resolveSectionsToFetch(
        layout: DiscoverLayoutState.mostlyAnime(),
        nowEpoch: baseEpoch,
        hasAiringIds: true,
        hasViewerId: true,
      );
      final cached = pb_api.GetHomeDiscoveryResponse(
        catalogUpdatedAt: baseEpoch,
        recommendationsUpdatedAt: baseEpoch,
        fetchedSections: fullSections,
      );

      final sections = DiscoveryService.resolveSectionsToFetch(
        layout: DiscoverLayoutState.mostlyAnime(),
        nowEpoch: baseEpoch + const Duration(hours: 5, minutes: 59).inSeconds,
        hasAiringIds: true,
        hasViewerId: true,
        cached: cached,
      );

      expect(sections, ['stories', 'airing_soon']);
    });

    test(
      'refresh between 6h and 12h re-fetches live and catalog while keeping recs cached',
      () {
        final fullSections = DiscoveryService.resolveSectionsToFetch(
          layout: DiscoverLayoutState.mostlyAnime(),
          nowEpoch: baseEpoch,
          hasAiringIds: true,
          hasViewerId: true,
        );
        final cached = pb_api.GetHomeDiscoveryResponse(
          catalogUpdatedAt: baseEpoch,
          recommendationsUpdatedAt: baseEpoch,
          fetchedSections: fullSections,
        );

        final sections = DiscoveryService.resolveSectionsToFetch(
          layout: DiscoverLayoutState.mostlyAnime(),
          nowEpoch: baseEpoch + const Duration(hours: 6).inSeconds,
          hasAiringIds: true,
          hasViewerId: true,
          cached: cached,
        );

        expect(sections.contains('stories'), isTrue);
        expect(sections.contains('airing_soon'), isTrue);
        expect(sections.contains('trending_anime'), isTrue);
        expect(sections.contains('trending_manga'), isTrue);
        expect(sections.contains('recommended_anime'), isFalse);
        expect(sections.contains('recommended_manga'), isFalse);
        expect(sections.length, 10);
      },
    );

    test(
      'refresh at or after 12h re-fetches live, catalog, and recommendations',
      () {
        final fullSections = DiscoveryService.resolveSectionsToFetch(
          layout: DiscoverLayoutState.mostlyAnime(),
          nowEpoch: baseEpoch,
          hasAiringIds: true,
          hasViewerId: true,
        );
        final cached = pb_api.GetHomeDiscoveryResponse(
          catalogUpdatedAt: baseEpoch,
          recommendationsUpdatedAt: baseEpoch,
          fetchedSections: fullSections,
        );

        final sections = DiscoveryService.resolveSectionsToFetch(
          layout: DiscoverLayoutState.mostlyAnime(),
          nowEpoch: baseEpoch + const Duration(hours: 12).inSeconds,
          hasAiringIds: true,
          hasViewerId: true,
          cached: cached,
        );

        expect(sections.length, 12);
      },
    );

    test(
      'enabling a previously hidden section with includeLive false returns only that section',
      () {
        final hidden = DiscoverLayoutState(
          enabled: DiscoverLayoutState.mostlyAnime().enabled
              .where((k) => k != DiscoverSectionKey.newlyAddedManga)
              .toList(),
          disabled: const [DiscoverSectionKey.newlyAddedManga],
        );
        final initialSections = DiscoveryService.resolveSectionsToFetch(
          layout: hidden,
          nowEpoch: baseEpoch,
          hasAiringIds: true,
          hasViewerId: true,
        );
        final cached = pb_api.GetHomeDiscoveryResponse(
          catalogUpdatedAt: baseEpoch,
          recommendationsUpdatedAt: baseEpoch,
          fetchedSections: initialSections,
        );

        final missing = DiscoveryService.resolveSectionsToFetch(
          layout: DiscoverLayoutState.mostlyAnime(),
          nowEpoch: baseEpoch + 60,
          hasAiringIds: true,
          hasViewerId: true,
          cached: cached,
          includeLive: false,
        );

        expect(missing, ['newly_added_manga']);
      },
    );
  });

  group('DiscoveryService.mergeHomeDiscoveryResponse', () {
    test(
      'partial live refresh overwrites live sections and preserves cached catalog and recs',
      () {
        final existing = pb_api.GetHomeDiscoveryResponse(
          stories: [_story(1)],
          airingSoon: [_airing(10)],
          trendingAnime: [_media(100)],
          trendingAnimeHasNextPage: true,
          recommendedAnime: [_media(200)],
          catalogUpdatedAt: baseEpoch,
          recommendationsUpdatedAt: baseEpoch,
          fetchedSections: const [
            'stories',
            'airing_soon',
            'trending_anime',
            'recommended_anime',
          ],
        );
        final incoming = pb_api.GetHomeDiscoveryResponse(
          stories: [_story(2), _story(3)],
          airingSoon: [_airing(20)],
        );

        final merged = DiscoveryService.mergeHomeDiscoveryResponse(
          existing: existing,
          incoming: incoming,
          requestedSections: const {'stories', 'airing_soon'},
          nowEpoch: baseEpoch + 300,
          catalogWasStale: false,
          recsWasStale: false,
        );

        expect(merged.stories.map((s) => s.id), [2, 3]);
        expect(merged.airingSoon.map((a) => a.media.id), [20]);
        expect(merged.trendingAnime.map((m) => m.id), [100]);
        expect(merged.trendingAnimeHasNextPage, isTrue);
        expect(merged.recommendedAnime.map((m) => m.id), [200]);
        expect(merged.catalogUpdatedAt, baseEpoch);
        expect(merged.recommendationsUpdatedAt, baseEpoch);
      },
    );

    test(
      'filling a missing hidden section merges fetchedSections without resetting catalogUpdatedAt',
      () {
        final existing = pb_api.GetHomeDiscoveryResponse(
          stories: [_story(1)],
          trendingAnime: [_media(100)],
          trendingAnimeHasNextPage: true,
          catalogUpdatedAt: baseEpoch,
          recommendationsUpdatedAt: baseEpoch,
          fetchedSections: const ['stories', 'trending_anime'],
        );
        final incoming = pb_api.GetHomeDiscoveryResponse(
          newlyAddedManga: [_media(300)],
          newlyAddedMangaHasNextPage: true,
        );

        final merged = DiscoveryService.mergeHomeDiscoveryResponse(
          existing: existing,
          incoming: incoming,
          requestedSections: const {'newly_added_manga'},
          nowEpoch: baseEpoch + 600,
          catalogWasStale: false,
          recsWasStale: false,
        );

        expect(merged.stories.map((s) => s.id), [1]);
        expect(merged.trendingAnime.map((m) => m.id), [100]);
        expect(merged.trendingAnimeHasNextPage, isTrue);
        expect(merged.newlyAddedManga.map((m) => m.id), [300]);
        expect(merged.newlyAddedMangaHasNextPage, isTrue);
        expect(merged.fetchedSections, [
          'newly_added_manga',
          'stories',
          'trending_anime',
        ]);
        expect(merged.catalogUpdatedAt, baseEpoch);
        expect(merged.recommendationsUpdatedAt, baseEpoch);
      },
    );
  });

  group('DiscoveryService.getHomeDiscovery singleflight coalescing', () {
    final fixedNow = DateTime.fromMillisecondsSinceEpoch(
      baseEpoch * 1000,
      isUtc: true,
    );

    setUp(() {
      CacheStore.instance.resetForTesting();
      CacheStore.instance.disableDiskForTesting = true;
      CacheStore.instance.clock = () => fixedNow;
      FfiCore.resetTelemetryOverridesForTesting();
    });

    tearDown(() {
      FfiCore.resetTelemetryOverridesForTesting();
      CacheStore.instance.resetForTesting();
    });

    test(
      'forceRefresh joining an in-flight includeLive false call triggers a live follow-up',
      () async {
        final fullLayout = DiscoverLayoutState.mostlyAnime();
        final hiddenLayout = DiscoverLayoutState(
          enabled: fullLayout.enabled
              .where((k) => k != DiscoverSectionKey.newlyAddedManga)
              .toList(),
          disabled: const [DiscoverSectionKey.newlyAddedManga],
        );

        FfiCore.executeProtoCallOverride = (functionName, requestBytes, token) {
          return Future<Uint8List>.value(
            pb_api.GetHomeDiscoveryResponse(
              stories: [_story(1)],
              trendingAnime: [_media(100)],
            ).writeToBuffer(),
          );
        };

        await DiscoveryService.getHomeDiscovery(
          viewerId: 42,
          now: fixedNow,
          allowAdult: false,
          layout: hiddenLayout,
          forceRefresh: true,
        );

        final requestedSectionsLog = <List<String>>[];
        final firstStarted = Completer<void>();
        final releaseFirst = Completer<void>();

        FfiCore.executeProtoCallOverride =
            (functionName, requestBytes, token) async {
              final req = pb_api.GetHomeDiscoveryRequest.fromBuffer(
                requestBytes,
              );
              final sections = List<String>.from(req.sections);
              requestedSectionsLog.add(sections);
              if (requestedSectionsLog.length == 1) {
                firstStarted.complete();
                await releaseFirst.future;
                return pb_api.GetHomeDiscoveryResponse(
                  newlyAddedManga: [_media(300)],
                  newlyAddedMangaHasNextPage: true,
                ).writeToBuffer();
              }
              return pb_api.GetHomeDiscoveryResponse(
                stories: [_story(2)],
              ).writeToBuffer();
            };

        final fillFuture = DiscoveryService.getHomeDiscovery(
          viewerId: 42,
          now: fixedNow,
          allowAdult: false,
          layout: fullLayout,
          includeLive: false,
        );
        await firstStarted.future;

        final refreshFuture = DiscoveryService.getHomeDiscovery(
          viewerId: 42,
          now: fixedNow,
          allowAdult: false,
          layout: fullLayout,
          forceRefresh: true,
        );
        releaseFirst.complete();

        final refreshResult = await refreshFuture;
        await fillFuture;

        expect(requestedSectionsLog.length, 2);
        expect(requestedSectionsLog[0], ['newly_added_manga']);
        expect(requestedSectionsLog[1], ['stories']);
        expect(refreshResult.stories.map((s) => s.id), [2]);
        expect(refreshResult.newlyAddedManga.map((m) => m.id), [300]);
      },
    );

    test(
      'includeLive false joining an in-flight load fetches missing newly enabled sections',
      () async {
        final fullLayout = DiscoverLayoutState.mostlyAnime();
        final onlyMangaLayout = DiscoverLayoutState.fromPreset(
          DiscoverLayoutPreset.onlyManga,
        );

        final requestedSectionsLog = <List<String>>[];
        final firstStarted = Completer<void>();
        final releaseFirst = Completer<void>();

        FfiCore.executeProtoCallOverride =
            (functionName, requestBytes, token) async {
              final req = pb_api.GetHomeDiscoveryRequest.fromBuffer(
                requestBytes,
              );
              final sections = List<String>.from(req.sections);
              requestedSectionsLog.add(sections);
              if (requestedSectionsLog.length == 1) {
                firstStarted.complete();
                await releaseFirst.future;
                return pb_api.GetHomeDiscoveryResponse(
                  stories: [_story(10)],
                  trendingManga: [_media(400)],
                ).writeToBuffer();
              }
              return pb_api.GetHomeDiscoveryResponse(
                trendingAnime: [_media(500)],
              ).writeToBuffer();
            };

        final mangaFuture = DiscoveryService.getHomeDiscovery(
          viewerId: 42,
          now: fixedNow,
          allowAdult: false,
          layout: onlyMangaLayout,
          forceRefresh: true,
        );
        await firstStarted.future;

        final fillFuture = DiscoveryService.getHomeDiscovery(
          viewerId: 42,
          now: fixedNow,
          allowAdult: false,
          layout: fullLayout,
          includeLive: false,
        );
        releaseFirst.complete();

        final fillResult = await fillFuture;
        await mangaFuture;

        expect(requestedSectionsLog.length, 2);
        expect(requestedSectionsLog[0].contains('trending_anime'), isFalse);
        expect(requestedSectionsLog[1].contains('trending_anime'), isTrue);
        expect(requestedSectionsLog[1].contains('stories'), isFalse);
        expect(fillResult.trendingManga.map((m) => m.id), [400]);
        expect(fillResult.trendingAnime.map((m) => m.id), [500]);
      },
    );
  });
}

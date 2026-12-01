import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/proto/api.pb.dart' as pb_api;
import 'package:goodanime/services/cache/cache.dart';
import 'package:goodanime/services/discovery_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

MediaMin _media(int id) {
  return MediaMin(
    id: id,
    type: 'ANIME',
    title: Title(
      english: 'Anime $id',
      native: 'Anime $id',
      romaji: 'Anime $id',
      userPreferred: 'Anime $id',
    ),
    averageScore: 80,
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
    isAdult: false,
    isFavourite: false,
    siteUrl: 'https://anilist.co/anime/$id',
  );
}

UserActivity _listStory({
  required int id,
  required int createdAt,
  String progress = '1',
  String type = 'ANIME_LIST',
}) {
  return UserActivity(
    id: id,
    type: type,
    createdAt: createdAt,
    status: 'watched episode',
    progress: progress,
    user: const UserActivityAuthor(id: 5, name: 'alice'),
    media: _media(id),
  );
}

/// Unit tests for [DiscoveryService.mergeUserStoriesForViewer] and [DiscoveryService.getUserStories].
void main() {
  late Directory tempDir;
  late CacheStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tempDir = await Directory.systemTemp.createTemp('discovery_stories_test_');
    store = CacheStore.instance;
    store.resetForTesting();
    store.setCacheDirectoryForTesting(tempDir);
    DiscoveryService.fetchUserActivitiesOverride = null;
  });

  tearDown(() async {
    DiscoveryService.fetchUserActivitiesOverride = null;
    store.resetForTesting();
    store.setCacheDirectoryForTesting(null);
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('DiscoveryService.mergeUserStoriesForViewer', () {
    test(
      'filters cutoff, excludes non-list activities, deduplicates, sorts, and caps at 50',
      () {
        const minCreatedAt = 1000;
        final discovered = <UserActivity>[
          _listStory(id: 1, createdAt: 999),
          _listStory(id: 2, createdAt: 1000, progress: 'old'),
          _listStory(id: 3, createdAt: 1200, type: 'TEXT'),
        ];

        final fetched = <UserActivity>[
          _listStory(id: 2, createdAt: 1000, progress: 'fresh'),
          for (var i = 10; i < 65; i++)
            _listStory(id: i, createdAt: 2000 + (65 - i)),
        ];

        final merged = DiscoveryService.mergeUserStoriesForViewer(
          discovered,
          fetched,
          minCreatedAt: minCreatedAt,
        );

        expect(merged.length, 50);
        expect(merged.any((s) => s.id == 1), isFalse);
        expect(merged.any((s) => s.id == 2), isFalse);
        expect(merged.any((s) => s.id == 3), isFalse);

        for (var i = 1; i < merged.length; i++) {
          expect(
            merged[i].createdAt,
            greaterThanOrEqualTo(merged[i - 1].createdAt),
          );
        }
        expect(merged.last.createdAt, 2055);
      },
    );
  });

  group('DiscoveryService.getUserStories', () {
    test(
      'caches user stories in CacheStore with 5-minute TTL and coalesces concurrent calls',
      () async {
        final baseTime = DateTime(2026, 6, 1, 12);
        const nowEpoch = 1780315200;
        store.clock = () => baseTime;

        var fetchCalls = 0;
        DiscoveryService.fetchUserActivitiesOverride = (userId, token) async {
          fetchCalls++;
          final oldStory = _listStory(
            id: 100,
            createdAt: nowEpoch - DiscoveryService.storiesWindowSeconds - 10,
          ).toProto();
          final recentStory = _listStory(
            id: 101,
            createdAt: nowEpoch - 120,
          ).toProto();
          return pb_api.GetUserActivitiesResponse(
            activities: [oldStory, recentStory],
          );
        };

        final concurrent = await Future.wait(<Future<List<UserActivity>>>[
          DiscoveryService.getUserStories(5, nowEpoch: nowEpoch),
          DiscoveryService.getUserStories(5, nowEpoch: nowEpoch),
        ]);

        expect(fetchCalls, 1);
        expect(concurrent[0].map((s) => s.id).toList(), <int>[101]);
        expect(concurrent[1].map((s) => s.id).toList(), <int>[101]);

        store.clock = () => baseTime.add(const Duration(minutes: 4));
        final cachedHit = await DiscoveryService.getUserStories(
          5,
          nowEpoch: nowEpoch,
        );
        expect(fetchCalls, 1);
        expect(cachedHit.map((s) => s.id).toList(), <int>[101]);

        store.clock = () => baseTime.add(const Duration(minutes: 5));
        await DiscoveryService.getUserStories(5, nowEpoch: nowEpoch);
        expect(fetchCalls, 2);
      },
    );
  });
}

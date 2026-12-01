import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/services/cache/cache.dart';
import 'package:goodanime/services/genre_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Unit tests for [GenreService] taxonomy caching, SWR, and clear hooks.
void main() {
  late Directory tempDir;
  late CacheStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tempDir = await Directory.systemTemp.createTemp('genre_service_test_');
    store = CacheStore.instance;
    store.resetForTesting();
    store.setCacheDirectoryForTesting(tempDir);
    RateLimitGuard.resetForTesting();
    GenreService.resetForTesting();
  });

  tearDown(() async {
    GenreService.resetForTesting();
    RateLimitGuard.resetForTesting();
    store.resetForTesting();
    store.setCacheDirectoryForTesting(null);
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'coalesces concurrent getGenres + getTags into one taxonomy call and persists 7 days',
    () async {
      final baseTime = DateTime(2026, 6, 1, 12);
      store.clock = () => baseTime;

      var fetchCalls = 0;
      GenreService.fetchTaxonomyOverride = () async {
        fetchCalls++;
        return (
          genres: <String>['Action', 'Drama'],
          tags: const <MediaTag>[
            MediaTag(
              id: 1,
              name: 'Time Travel',
              rank: 80,
              isGeneralSpoiler: false,
              isMediaSpoiler: false,
            ),
          ],
        );
      };

      final results = await Future.wait<Object>([
        GenreService.getGenres(),
        GenreService.getTags(),
      ]);

      expect(fetchCalls, 1);
      expect(results[0], <String>['Action', 'Drama']);
      expect((results[1] as List<MediaTag>).single.name, 'Time Travel');

      GenreService.resetForTesting();
      store.resetForTesting();
      store.clock = () => baseTime.add(const Duration(days: 6));

      GenreService.fetchTaxonomyOverride = () async {
        fetchCalls++;
        return (genres: <String>['Refreshed'], tags: const <MediaTag>[]);
      };

      final persistedGenres = await GenreService.getGenres();
      final persistedTags = await GenreService.getTags();
      expect(fetchCalls, 1);
      expect(persistedGenres, <String>['Action', 'Drama']);
      expect(persistedTags.single.name, 'Time Travel');
    },
  );

  test(
    'serves stale taxonomy after 7 days and refreshes only when quota permits',
    () async {
      final baseTime = DateTime(2026, 6, 1, 12);
      store.clock = () => baseTime;

      var fetchCalls = 0;
      GenreService.fetchTaxonomyOverride = () async {
        fetchCalls++;
        return (genres: <String>['V$fetchCalls'], tags: const <MediaTag>[]);
      };

      expect(await GenreService.getGenres(), <String>['V1']);
      expect(fetchCalls, 1);

      store.clock = () => baseTime.add(const Duration(days: 7));
      RateLimitGuard.remainingQuotaProvider = () => 20;

      expect(await GenreService.getGenres(), <String>['V1']);
      await Future<void>.delayed(Duration.zero);
      expect(fetchCalls, 1);

      RateLimitGuard.remainingQuotaProvider = () => 21;
      expect(await GenreService.getGenres(), <String>['V1']);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(fetchCalls, 2);
      expect(await GenreService.getGenres(), <String>['V2']);
    },
  );

  test('clears static RAM cache when CacheStore.clearAll is called', () async {
    var fetchCalls = 0;
    GenreService.fetchTaxonomyOverride = () async {
      fetchCalls++;
      return (genres: <String>['Run$fetchCalls'], tags: const <MediaTag>[]);
    };

    expect(await GenreService.getGenres(), <String>['Run1']);
    expect(fetchCalls, 1);

    await store.clearAll();

    expect(await GenreService.getGenres(), <String>['Run2']);
    expect(fetchCalls, 2);
  });
}

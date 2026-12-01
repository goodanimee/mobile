import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/services/cache/cache.dart';
import 'package:goodanime/utils/anilist_url_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';

MediaMin _mediaSummary(int id, String title) {
  return MediaMin(
    id: id,
    type: 'ANIME',
    title: Title(
      english: title,
      native: title,
      romaji: title,
      userPreferred: title,
    ),
    averageScore: 87,
    coverImage: const CoverImage(
      medium: '',
      large: '',
      extraLarge: '',
      color: '#32668C',
    ),
    episodes: 24,
    chapters: 0,
    volumes: 0,
    format: 'TV',
    isAdult: false,
    isFavourite: false,
    siteUrl: 'https://anilist.co/anime/$id',
  );
}

/// Unit tests for [PreviewCacheService].
void main() {
  late Directory tempDir;
  late CacheStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tempDir = await Directory.systemTemp.createTemp('preview_cache_test_');
    store = CacheStore.instance;
    store.resetForTesting();
    store.setCacheDirectoryForTesting(tempDir);
    PreviewCacheService.clearMemoryCache();
    PreviewCacheService.debugResolverOverride = null;
    PreviewCacheService.debugBatchResolverOverride = null;
    RateLimitGuard.resetForTesting();
  });

  tearDown(() async {
    PreviewCacheService.clearMemoryCache();
    PreviewCacheService.debugResolverOverride = null;
    PreviewCacheService.debugBatchResolverOverride = null;
    RateLimitGuard.resetForTesting();
    store.resetForTesting();
    store.setCacheDirectoryForTesting(null);
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'persists resolved previews in L2 for 24 hours across simulated restart',
    () async {
      final baseTime = DateTime(2026, 6, 1, 12);
      store.clock = () => baseTime;

      var batchCalls = 0;
      PreviewCacheService.debugBatchResolverOverride = (targets) async {
        batchCalls++;
        return <AnilistRouteTarget, AnilistLinkPreview>{
          for (final target in targets)
            if (target.id == 9253)
              target: AnilistMediaPreview(_mediaSummary(9253, 'Steins;Gate')),
        };
      };

      const target = AnilistRouteTarget(
        type: AnilistEntityType.anime,
        id: 9253,
      );
      final first = await PreviewCacheService.resolve(target);
      expect(batchCalls, 1);
      expect(first, isA<AnilistMediaPreview>());
      expect(
        (first! as AnilistMediaPreview).media.title.english,
        'Steins;Gate',
      );

      await Future<void>.delayed(const Duration(milliseconds: 20));
      PreviewCacheService.clearMemoryCache();
      store.resetForTesting();
      store.clock = () => baseTime.add(const Duration(hours: 23));

      final fromL2 = await PreviewCacheService.resolve(target);
      expect(batchCalls, 1);
      expect(fromL2, isA<AnilistMediaPreview>());
      expect(
        (fromL2! as AnilistMediaPreview).media.title.english,
        'Steins;Gate',
      );
    },
  );

  test(
    'coalesces concurrent batch lookups and caches negative lookups',
    () async {
      var batchCalls = 0;
      final recordedTargets = <List<AnilistRouteTarget>>[];

      PreviewCacheService.debugBatchResolverOverride = (targets) async {
        batchCalls++;
        recordedTargets.add(targets);
        return <AnilistRouteTarget, AnilistLinkPreview>{
          for (final target in targets)
            if (target.id == 21)
              target: AnilistMediaPreview(_mediaSummary(21, 'One Piece')),
        };
      };

      const foundTarget = AnilistRouteTarget(
        type: AnilistEntityType.anime,
        id: 21,
      );
      const missingTarget = AnilistRouteTarget(
        type: AnilistEntityType.anime,
        id: 999999,
      );

      final results =
          await Future.wait<AnilistLinkPreview?>(<Future<AnilistLinkPreview?>>[
            PreviewCacheService.resolve(foundTarget),
            PreviewCacheService.resolve(missingTarget),
            PreviewCacheService.resolve(foundTarget),
          ]);

      expect(batchCalls, 1);
      expect(recordedTargets.single.length, 2);
      expect(results[0], isA<AnilistMediaPreview>());
      expect(results[1], isNull);
      expect(results[2], isA<AnilistMediaPreview>());

      final retryMissing = await PreviewCacheService.resolve(missingTarget);
      expect(retryMissing, isNull);
      expect(batchCalls, 1);
    },
  );

  test(
    'CacheStore.clearAll clears L1, negative cache, and L2 preview files',
    () async {
      var batchCalls = 0;
      PreviewCacheService.debugBatchResolverOverride = (targets) async {
        batchCalls++;
        return <AnilistRouteTarget, AnilistLinkPreview>{
          for (final target in targets)
            target: AnilistMediaPreview(
              _mediaSummary(target.id ?? 1, 'Pass $batchCalls'),
            ),
        };
      };

      const target = AnilistRouteTarget(type: AnilistEntityType.anime, id: 5);
      final initial = await PreviewCacheService.resolve(target);
      expect((initial! as AnilistMediaPreview).media.title.english, 'Pass 1');
      await Future<void>.delayed(const Duration(milliseconds: 20));

      await store.clearAll();

      final reloaded = await PreviewCacheService.resolve(target);
      expect(batchCalls, 2);
      expect((reloaded! as AnilistMediaPreview).media.title.english, 'Pass 2');
    },
  );
}

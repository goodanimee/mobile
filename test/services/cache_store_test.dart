import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/proto/viewer.pb.dart' as pb;
import 'package:goodanime/services/cache/cache.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Unit tests for [CacheStore], [CacheNamespace], and [RateLimitGuard].
void main() {
  late Directory tempDir;
  late CacheStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tempDir = await Directory.systemTemp.createTemp('goodanime_cache_test_');
    store = CacheStore.instance;
    store.resetForTesting();
    store.setCacheDirectoryForTesting(tempDir);
    RateLimitGuard.resetForTesting();
  });

  tearDown(() async {
    store.resetForTesting();
    store.setCacheDirectoryForTesting(null);
    RateLimitGuard.resetForTesting();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'L1 hit and L2 disk binary roundtrip survive simulated restart',
    () async {
      final writeTime = DateTime(2026, 6, 1, 12);
      store.clock = () => writeTime;

      final viewer = pb.Viewer(id: 42, name: 'Kurisu');
      await store.writeProto(CacheNamespace.viewer, 'self', viewer);

      final l1Read = await store.readProto(
        CacheNamespace.viewer,
        'self',
        pb.Viewer.fromBuffer,
      );
      expect(l1Read, isNotNull);
      expect(l1Read!.value.id, 42);
      expect(l1Read.value.name, 'Kurisu');
      expect(l1Read.updatedAt, writeTime);
      expect(l1Read.isFresh, isTrue);

      store.resetForTesting();
      store.clock = () => writeTime.add(const Duration(minutes: 10));

      final l2Read = await store.readProto(
        CacheNamespace.viewer,
        'self',
        pb.Viewer.fromBuffer,
      );
      expect(l2Read, isNotNull);
      expect(l2Read!.value.id, 42);
      expect(l2Read.value.name, 'Kurisu');
      expect(l2Read.updatedAt, writeTime);
      expect(l2Read.isFresh, isTrue);
    },
  );

  test('ignores and deletes corrupted L2 files shorter than 8 bytes', () async {
    await store.writeRaw(
      CacheNamespace.mediaDetails,
      'corrupt_item',
      Uint8List.fromList(<int>[1, 2, 3]),
    );

    final nsDir = Directory(
      '${tempDir.path}${Platform.pathSeparator}goodanime_cache'
      '${Platform.pathSeparator}${CacheNamespace.mediaDetails.name}',
    );
    final files = await nsDir
        .list()
        .where((e) => e is File)
        .cast<File>()
        .toList();
    expect(files.length, 1);

    await files.single.writeAsBytes(<int>[1, 2, 3], flush: true);
    store.resetForTesting();

    final read = await store.readRaw(
      CacheNamespace.mediaDetails,
      'corrupt_item',
    );
    expect(read, isNull);
    expect(await files.single.exists(), isFalse);
  });

  test('evaluates TTL freshness vs staleness across namespaces', () async {
    final baseTime = DateTime(2026, 6, 1, 12);
    final cases = <({CacheNamespace ns, Duration freshAt, Duration staleAt})>[
      (
        ns: CacheNamespace.activities,
        freshAt: const Duration(minutes: 4, seconds: 59),
        staleAt: const Duration(minutes: 5),
      ),
      (
        ns: CacheNamespace.mediaDetails,
        freshAt: const Duration(minutes: 29, seconds: 59),
        staleAt: const Duration(minutes: 30),
      ),
      (
        ns: CacheNamespace.viewer,
        freshAt: const Duration(minutes: 59, seconds: 59),
        staleAt: const Duration(minutes: 60),
      ),
      (
        ns: CacheNamespace.linkPreview,
        freshAt: const Duration(hours: 23, minutes: 59),
        staleAt: const Duration(hours: 24),
      ),
      (
        ns: CacheNamespace.taxonomy,
        freshAt: const Duration(days: 6, hours: 23),
        staleAt: const Duration(days: 7),
      ),
    ];

    for (final testCase in cases) {
      store.clock = () => baseTime;
      await store.writeRaw(
        testCase.ns,
        'k_${testCase.ns.name}',
        Uint8List.fromList(<int>[7, 8, 9]),
      );

      store.clock = () => baseTime.add(testCase.freshAt);
      final freshRead = await store.readRaw(
        testCase.ns,
        'k_${testCase.ns.name}',
      );
      expect(
        freshRead?.isFresh,
        isTrue,
        reason: '${testCase.ns} should be fresh',
      );

      store.clock = () => baseTime.add(testCase.staleAt);
      final staleRead = await store.readRaw(
        testCase.ns,
        'k_${testCase.ns.name}',
      );
      expect(
        staleRead?.isFresh,
        isFalse,
        reason: '${testCase.ns} should be stale',
      );
    }
  });

  test(
    'evicts least-recently-used L1 entry when exceeding maxEntries',
    () async {
      final ns = CacheNamespace.taxonomy;
      expect(ns.maxEntries, 4);

      for (var i = 1; i <= 4; i++) {
        await store.writeRaw(ns, 'k$i', Uint8List.fromList(<int>[i]));
      }

      await store.readRaw(ns, 'k1');
      await store.writeRaw(ns, 'k5', Uint8List.fromList(<int>[5]));

      final nsDir = Directory(
        '${tempDir.path}${Platform.pathSeparator}goodanime_cache'
        '${Platform.pathSeparator}${ns.name}',
      );
      await nsDir.delete(recursive: true);

      expect(await store.readRaw(ns, 'k2'), isNull);
      expect((await store.readRaw(ns, 'k1'))?.bytes, <int>[1]);
      expect((await store.readRaw(ns, 'k3'))?.bytes, <int>[3]);
      expect((await store.readRaw(ns, 'k4'))?.bytes, <int>[4]);
      expect((await store.readRaw(ns, 'k5'))?.bytes, <int>[5]);
    },
  );

  test(
    'singleflight coalesces concurrent callers into a single execution',
    () async {
      var executions = 0;
      final completer = Completer<String>();

      final f1 = store.singleflight<String>('same_key', () {
        executions++;
        return completer.future;
      });
      final f2 = store.singleflight<String>('same_key', () {
        executions++;
        return Future<String>.value('unexpected');
      });

      expect(executions, 1);
      completer.complete('shared_value');
      expect(await Future.wait(<Future<String>>[f1, f2]), <String>[
        'shared_value',
        'shared_value',
      ]);

      final f3 = await store.singleflight<String>('same_key', () async {
        executions++;
        return 'next_value';
      });
      expect(executions, 2);
      expect(f3, 'next_value');
    },
  );

  test('RateLimitGuard enforces background reserve of 20', () {
    RateLimitGuard.remainingQuotaProvider = () => 20;
    expect(RateLimitGuard.canRunBackgroundRefresh(), isFalse);

    RateLimitGuard.remainingQuotaProvider = () => 0;
    expect(RateLimitGuard.canRunBackgroundRefresh(), isFalse);

    RateLimitGuard.remainingQuotaProvider = () => 21;
    expect(RateLimitGuard.canRunBackgroundRefresh(), isTrue);

    RateLimitGuard.remainingQuotaProvider = () => -1;
    expect(RateLimitGuard.canRunBackgroundRefresh(), isTrue);
  });

  test(
    'clearAll wipes L1, L2, hooks, legacy prefs, and blocks stale writes',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'media_cache_101': 'abc',
        'media_cache_keys': <String>['101'],
        'cached_viewer_profile': 'xyz',
        'cached_media_list_ANIME': 'list',
        'seen_story_activity_ids_v1': '{}',
        'cached_anime_custom_lists': <String>['Fav'],
        'cached_manga_custom_lists': <String>['Read'],
        'cached_is_grid_mode': false,
      });

      var hookCleared = false;
      store.registerClearHook(() => hookCleared = true);

      await store.writeRaw(
        CacheNamespace.mediaDetails,
        '101',
        Uint8List.fromList(<int>[1, 2, 3]),
      );

      final preClearEpoch = store.clearEpoch;
      final staleInFlightWrite = store.writeRaw(
        CacheNamespace.mediaDetails,
        '202',
        Uint8List.fromList(<int>[4, 5, 6]),
      );

      await store.clearAll();
      await staleInFlightWrite;

      await store.writeRaw(
        CacheNamespace.mediaDetails,
        '303',
        Uint8List.fromList(<int>[7, 8, 9]),
        expectedEpoch: preClearEpoch,
      );

      expect(hookCleared, isTrue);
      expect(await store.readRaw(CacheNamespace.mediaDetails, '101'), isNull);
      expect(await store.readRaw(CacheNamespace.mediaDetails, '202'), isNull);
      expect(await store.readRaw(CacheNamespace.mediaDetails, '303'), isNull);

      final rootDir = Directory(
        '${tempDir.path}${Platform.pathSeparator}goodanime_cache',
      );
      expect(await rootDir.exists(), isFalse);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey('media_cache_101'), isFalse);
      expect(prefs.containsKey('media_cache_keys'), isFalse);
      expect(prefs.containsKey('cached_viewer_profile'), isFalse);
      expect(prefs.containsKey('cached_media_list_ANIME'), isFalse);
      expect(prefs.containsKey('seen_story_activity_ids_v1'), isFalse);
      expect(prefs.containsKey('cached_anime_custom_lists'), isFalse);
      expect(prefs.containsKey('cached_manga_custom_lists'), isFalse);
      expect(prefs.getBool('cached_is_grid_mode'), isFalse);
    },
  );

  test(
    'clearAll with preserveNamespaces preserves viewer L1/L2 and viewer-state prefs while wiping other caches',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'cached_viewer': '{"id":42,"name":"Kurisu"}',
        'cached_viewer_at': 123456,
        'seen_story_activity_ids_v1': '{"42":10}',
        'cached_anime_custom_lists': <String>['Fav'],
        'cached_manga_custom_lists': <String>['Read'],
        'cached_viewer_profile': 'profile_blob',
        'media_cache_101': 'abc',
        'media_cache_keys': <String>['101'],
        'cached_media_list_ANIME': 'list',
      });

      var hookCleared = false;
      store.registerClearHook(() => hookCleared = true);

      final writeTime = DateTime(2026, 6, 1, 12);
      store.clock = () => writeTime;
      final viewer = pb.Viewer(id: 42, name: 'Kurisu');
      await store.writeProto(CacheNamespace.viewer, 'self', viewer);
      await store.writeRaw(
        CacheNamespace.mediaDetails,
        '101',
        Uint8List.fromList(<int>[1, 2, 3]),
      );

      await store.clearAll(
        preserveNamespaces: const <CacheNamespace>{CacheNamespace.viewer},
      );

      expect(hookCleared, isTrue);
      expect(await store.readRaw(CacheNamespace.mediaDetails, '101'), isNull);

      final l1Viewer = await store.readProto(
        CacheNamespace.viewer,
        'self',
        pb.Viewer.fromBuffer,
      );
      expect(l1Viewer?.value.id, 42);
      expect(l1Viewer?.value.name, 'Kurisu');

      store.resetForTesting();
      store.clock = () => writeTime.add(const Duration(minutes: 5));
      final l2Viewer = await store.readProto(
        CacheNamespace.viewer,
        'self',
        pb.Viewer.fromBuffer,
      );
      expect(l2Viewer?.value.id, 42);
      expect(l2Viewer?.value.name, 'Kurisu');
      expect(await store.readRaw(CacheNamespace.mediaDetails, '101'), isNull);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('cached_viewer'), '{"id":42,"name":"Kurisu"}');
      expect(prefs.getInt('cached_viewer_at'), 123456);
      expect(prefs.getString('seen_story_activity_ids_v1'), '{"42":10}');
      expect(prefs.getStringList('cached_anime_custom_lists'), <String>['Fav']);
      expect(prefs.getStringList('cached_manga_custom_lists'), <String>[
        'Read',
      ]);
      expect(prefs.containsKey('cached_viewer_profile'), isFalse);
      expect(prefs.containsKey('media_cache_101'), isFalse);
      expect(prefs.containsKey('media_cache_keys'), isFalse);
      expect(prefs.containsKey('cached_media_list_ANIME'), isFalse);

      await store.clearAll();
      expect(prefs.containsKey('cached_viewer'), isFalse);
      expect(prefs.containsKey('cached_viewer_at'), isFalse);
      expect(prefs.containsKey('seen_story_activity_ids_v1'), isFalse);
      expect(prefs.containsKey('cached_anime_custom_lists'), isFalse);
      expect(prefs.containsKey('cached_manga_custom_lists'), isFalse);
      expect(
        await store.readProto(
          CacheNamespace.viewer,
          'self',
          pb.Viewer.fromBuffer,
        ),
        isNull,
      );
    },
  );

  group('CacheStore.patchProto', () {
    test(
      'preserves timestamp when preserveTimestamp is true and resets when false',
      () async {
        final writeTime = DateTime(2026, 6, 1, 12);
        store.clock = () => writeTime;
        await store.writeProto(
          CacheNamespace.viewer,
          'self',
          pb.Viewer(id: 42, name: 'Kurisu'),
        );

        final preserveTime = writeTime.add(const Duration(minutes: 15));
        store.clock = () => preserveTime;
        final preserved = await store.patchProto(
          CacheNamespace.viewer,
          'self',
          pb.Viewer.fromBuffer,
          (current) => pb.Viewer(id: current.id, name: 'Christina'),
        );
        expect(preserved?.name, 'Christina');

        final afterPreserve = await store.readProto(
          CacheNamespace.viewer,
          'self',
          pb.Viewer.fromBuffer,
        );
        expect(afterPreserve?.value.name, 'Christina');
        expect(afterPreserve?.updatedAt, writeTime);

        final resetTime = writeTime.add(const Duration(minutes: 30));
        store.clock = () => resetTime;
        final updated = await store.patchProto(
          CacheNamespace.viewer,
          'self',
          pb.Viewer.fromBuffer,
          (current) => pb.Viewer(id: current.id, name: 'Makise'),
          preserveTimestamp: false,
        );
        expect(updated?.name, 'Makise');

        final afterReset = await store.readProto(
          CacheNamespace.viewer,
          'self',
          pb.Viewer.fromBuffer,
        );
        expect(afterReset?.value.name, 'Makise');
        expect(afterReset?.updatedAt, resetTime);
      },
    );

    test(
      'skips write and returns null for missing key, null result, or identical result',
      () async {
        final missing = await store.patchProto(
          CacheNamespace.viewer,
          'missing',
          pb.Viewer.fromBuffer,
          (current) => current,
        );
        expect(missing, isNull);

        final writeTime = DateTime(2026, 6, 1, 12);
        store.clock = () => writeTime;
        await store.writeProto(
          CacheNamespace.viewer,
          'self',
          pb.Viewer(id: 42, name: 'Kurisu'),
        );

        store.clock = () => writeTime.add(const Duration(minutes: 20));
        final nullPatched = await store.patchProto(
          CacheNamespace.viewer,
          'self',
          pb.Viewer.fromBuffer,
          (_) => null,
          preserveTimestamp: false,
        );
        expect(nullPatched, isNull);

        final identicalPatched = await store.patchProto(
          CacheNamespace.viewer,
          'self',
          pb.Viewer.fromBuffer,
          (current) => current,
          preserveTimestamp: false,
        );
        expect(identicalPatched, isNull);

        final read = await store.readProto(
          CacheNamespace.viewer,
          'self',
          pb.Viewer.fromBuffer,
        );
        expect(read?.value.name, 'Kurisu');
        expect(read?.updatedAt, writeTime);
      },
    );
  });
}

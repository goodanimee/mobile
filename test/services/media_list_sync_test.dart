import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/proto/media_list.pb.dart' as pb_list;
import 'package:goodanime/proto/media_list_entry.pb.dart' as pb_entry;
import 'package:goodanime/proto/viewer.pb.dart' as pb_viewer;
import 'package:goodanime/services/auth_service.dart';
import 'package:goodanime/services/cache/cache.dart';
import 'package:goodanime/services/media_list_controller.dart';
import 'package:goodanime/services/media_list_service.dart';
import 'package:goodanime/services/media_service.dart';
import 'package:goodanime/services/user_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

Media _createMedia({
  required int id,
  String type = 'ANIME',
  bool isFavourite = false,
  MediaListEntry? mediaListEntry,
}) {
  return Media(
    id: id,
    title: Title(
      english: 'Media $id',
      native: 'Media $id',
      romaji: 'Media $id',
      userPreferred: 'Media $id',
    ),
    averageScore: 80,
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
    isFavourite: isFavourite,
    siteUrl: 'https://anilist.co/anime/$id',
    type: type,
    bannerImage: '',
    status: 'RELEASING',
    season: 'SPRING',
    popularity: 1000,
    description: '',
    genres: const [],
    synonyms: const [],
    studios: const [],
    tags: const [],
    externalLinks: const [],
    mediaListEntry: mediaListEntry,
    streamingEpisodes: const [],
    rankings: const [],
  );
}

MediaListEntryWithMedia _createListEntry({
  required int entryId,
  required int mediaId,
  MediaListStatus status = MediaListStatus.current,
  int progress = 1,
  double score = 7,
  bool isFavourite = false,
  List<String> customLists = const [],
}) {
  return MediaListEntryWithMedia(
    id: entryId,
    status: status,
    progress: progress,
    score: score,
    repeat: 0,
    progressVolumes: 0,
    customLists: customLists,
    media: _createMedia(id: mediaId, isFavourite: isFavourite),
  );
}

void main() {
  late DateTime fakeNow;

  setUp(() {
    fakeNow = DateTime(2026, 1, 1, 12);
    SharedPreferences.setMockInitialValues({'cached_viewer_id': 42});
    CacheStore.instance.resetForTesting();
    CacheStore.instance.disableDiskForTesting = true;
    CacheStore.instance.clock = () => fakeNow;
    UserService.resetForTesting();
    MediaListController.resetAll();
  });

  tearDown(() {
    MediaListController.resetAll();
    UserService.resetForTesting();
    CacheStore.instance.resetForTesting();
  });

  test('CacheNamespace.mediaList TTL is 5 minutes', () {
    expect(CacheNamespace.mediaList.ttl, const Duration(minutes: 5));
  });

  test(
    'reconcileFromMedia updates entry when fresh Media differs and preserves list cache updatedAt',
    () async {
      final controller = MediaListController.anime;
      final initialTime = fakeNow;
      final seeded = [
        MediaList(
          name: 'Watching',
          status: MediaListStatus.current,
          entries: [_createListEntry(entryId: 10, mediaId: 100, progress: 2)],
        ),
        const MediaList(
          name: 'Completed',
          status: MediaListStatus.completed,
          entries: [],
        ),
      ];
      await MediaListService.saveListsToCache(seeded, 'ANIME');
      controller.setListsForTesting(seeded);

      fakeNow = initialTime.add(const Duration(minutes: 3));
      final updatedMedia = _createMedia(
        id: 100,
        isFavourite: true,
        mediaListEntry: const MediaListEntry(
          id: 10,
          status: MediaListStatus.completed,
          progress: 12,
          score: 9,
          repeat: 0,
          progressVolumes: 0,
        ),
      );

      await controller.reconcileFromMedia(updatedMedia);

      final reconciled = controller.findEntryByMediaId(100);
      expect(reconciled, isNotNull);
      expect(reconciled!.status, MediaListStatus.completed);
      expect(reconciled.progress, 12);
      expect(reconciled.score, 9);
      expect(reconciled.media.isFavourite, isTrue);

      final cachedAfter = await MediaListService.getCachedLists(42, 'ANIME');
      expect(cachedAfter, isNotNull);
      expect(cachedAfter!.updatedAt, equals(initialTime));
    },
  );

  test(
    'reconcileFromMedia removes entry when fresh Media has null mediaListEntry',
    () async {
      final controller = MediaListController.anime;
      final seeded = [
        MediaList(
          name: 'Watching',
          status: MediaListStatus.current,
          entries: [_createListEntry(entryId: 10, mediaId: 100, progress: 4)],
        ),
      ];
      await MediaListService.saveListsToCache(seeded, 'ANIME');
      controller.setListsForTesting(seeded);

      await controller.reconcileFromMedia(_createMedia(id: 100));

      expect(controller.findEntryByMediaId(100), isNull);
      final cachedAfter = await MediaListService.getCachedLists(42, 'ANIME');
      expect(cachedAfter!.value.single.entries, isEmpty);
    },
  );

  test('reconcileFromMedia is a no-op when entry already matches', () async {
    final controller = MediaListController.anime;
    final seeded = [
      MediaList(
        name: 'Watching',
        status: MediaListStatus.current,
        entries: [
          _createListEntry(entryId: 10, mediaId: 100, progress: 5, score: 8),
        ],
      ),
    ];
    await MediaListService.saveListsToCache(seeded, 'ANIME');
    controller.setListsForTesting(seeded);

    var notifications = 0;
    controller.addListener(() => notifications++);

    await controller.reconcileFromMedia(
      _createMedia(
        id: 100,
        mediaListEntry: const MediaListEntry(
          id: 10,
          status: MediaListStatus.current,
          progress: 5,
          score: 8,
          repeat: 0,
          progressVolumes: 0,
        ),
      ),
    );

    expect(notifications, 0);
  });

  test(
    'reconcileFromMedia invalidates disk cache and marks needsRefresh when unloaded and cached entry differs',
    () async {
      final controller = MediaListController.anime;
      expect(controller.hasLoaded, isFalse);

      await MediaListService.saveListsToCache([
        MediaList(
          name: 'Watching',
          status: MediaListStatus.current,
          entries: [_createListEntry(entryId: 10, mediaId: 100, progress: 2)],
        ),
      ], 'ANIME');

      await controller.reconcileFromMedia(
        _createMedia(
          id: 100,
          mediaListEntry: const MediaListEntry(
            id: 10,
            status: MediaListStatus.current,
            progress: 7,
            score: 7,
            repeat: 0,
            progressVolumes: 0,
          ),
        ),
      );

      expect(controller.needsRefresh, isTrue);
      expect(await MediaListService.getCachedLists(42, 'ANIME'), isNull);
    },
  );

  test(
    'MediaService.getMediaDetails cache hit overlays newer MediaListController entry',
    () async {
      await AuthService.saveToken('test-token', expiresInSeconds: 3600);
      await CacheStore.instance.writeProto(
        CacheNamespace.viewer,
        'v1:viewer',
        pb_viewer.Viewer(id: 42, name: 'Tester'),
      );
      final staleMedia = _createMedia(
        id: 55,
        mediaListEntry: const MediaListEntry(
          id: 5,
          status: MediaListStatus.current,
          progress: 2,
          score: 7,
          repeat: 0,
          progressVolumes: 0,
        ),
      );
      await MediaService.saveCachedMediaDetails(staleMedia);

      fakeNow = fakeNow.add(const Duration(minutes: 2));
      await MediaListService.saveListsToCache([
        MediaList(
          name: 'Watching',
          status: MediaListStatus.current,
          entries: [
            _createListEntry(
              entryId: 5,
              mediaId: 55,
              progress: 8,
              score: 9,
              isFavourite: true,
            ),
          ],
        ),
      ], 'ANIME');
      await MediaListController.anime.fetchLists();

      final loaded = await MediaService.getMediaDetails(55);
      expect(loaded, isNotNull);
      expect(loaded!.mediaListEntry, isNotNull);
      expect(loaded.mediaListEntry!.progress, 8);
      expect(loaded.mediaListEntry!.score, 9);
      expect(loaded.isFavourite, isTrue);
    },
  );

  test('concurrent reconcileFromMedia calls preserve both updates', () async {
    final controller = MediaListController.anime;
    final seeded = [
      MediaList(
        name: 'Watching',
        status: MediaListStatus.current,
        entries: [
          _createListEntry(entryId: 1, mediaId: 10),
          _createListEntry(entryId: 2, mediaId: 20, progress: 2),
        ],
      ),
    ];
    await MediaListService.saveListsToCache(seeded, 'ANIME');
    controller.setListsForTesting(seeded);

    await Future.wait([
      controller.reconcileFromMedia(
        _createMedia(
          id: 10,
          mediaListEntry: const MediaListEntry(
            id: 1,
            status: MediaListStatus.current,
            progress: 5,
            score: 7,
            repeat: 0,
            progressVolumes: 0,
          ),
        ),
      ),
      controller.reconcileFromMedia(
        _createMedia(
          id: 20,
          mediaListEntry: const MediaListEntry(
            id: 2,
            status: MediaListStatus.current,
            progress: 9,
            score: 8,
            repeat: 0,
            progressVolumes: 0,
          ),
        ),
      ),
    ]);

    expect(controller.findEntryByMediaId(10)?.progress, 5);
    expect(controller.findEntryByMediaId(20)?.progress, 9);
    final cachedAfter = await MediaListService.getCachedLists(42, 'ANIME');
    final entries = cachedAfter!.value.single.entries;
    expect(entries.firstWhere((e) => e.media.id == 10).progress, 5);
    expect(entries.firstWhere((e) => e.media.id == 20).progress, 9);
  });

  test(
    'reset during in-flight reconcileFromMedia does not resurrect signed-out lists',
    () async {
      final controller = MediaListController.anime;
      final seeded = [
        MediaList(
          name: 'Watching',
          status: MediaListStatus.current,
          entries: [_createListEntry(entryId: 10, mediaId: 100)],
        ),
      ];
      await MediaListService.saveListsToCache(seeded, 'ANIME');
      controller.setListsForTesting(seeded);

      final reconcileFuture = controller.reconcileFromMedia(
        _createMedia(
          id: 100,
          mediaListEntry: const MediaListEntry(
            id: 10,
            status: MediaListStatus.current,
            progress: 8,
            score: 7,
            repeat: 0,
            progressVolumes: 0,
          ),
        ),
      );
      controller.reset();
      await reconcileFuture;

      expect(controller.hasLoaded, isFalse);
      expect(controller.lists, isEmpty);
      expect(controller.lastSyncedAt, isNull);
    },
  );

  test(
    'reconcileFromMedia ignores unknown or mismatched media type without invalidating cache',
    () async {
      final controller = MediaListController.anime;
      final seeded = [
        MediaList(
          name: 'Watching',
          status: MediaListStatus.current,
          entries: [_createListEntry(entryId: 10, mediaId: 100, progress: 2)],
        ),
      ];
      await MediaListService.saveListsToCache(seeded, 'ANIME');

      await controller.reconcileFromMedia(
        _createMedia(
          id: 100,
          type: '',
          mediaListEntry: const MediaListEntry(
            id: 10,
            status: MediaListStatus.current,
            progress: 9,
            score: 7,
            repeat: 0,
            progressVolumes: 0,
          ),
        ),
      );
      await controller.reconcileFromMedia(
        _createMedia(
          id: 100,
          type: 'MANGA',
          mediaListEntry: const MediaListEntry(
            id: 10,
            status: MediaListStatus.current,
            progress: 9,
            score: 7,
            repeat: 0,
            progressVolumes: 0,
          ),
        ),
      );

      expect(controller.needsRefresh, isFalse);
      expect(await MediaListService.getCachedLists(42, 'ANIME'), isNotNull);
    },
  );

  test(
    'MediaListEntry and MediaListEntryWithMedia preserve updatedAt across protobuf round-trip',
    () {
      const baseEntry = MediaListEntry(
        id: 11,
        status: MediaListStatus.current,
        progress: 4,
        score: 8.5,
        repeat: 0,
        progressVolumes: 0,
        updatedAt: 1735000123,
      );
      final baseRoundTrip = MediaListEntry.fromProto(
        pb_entry.MediaListEntry.fromBuffer(
          baseEntry.toEntryProto().writeToBuffer(),
        ),
      );
      expect(baseRoundTrip.updatedAt, 1735000123);

      final withMedia = MediaListEntryWithMedia(
        id: 11,
        status: MediaListStatus.current,
        progress: 4,
        score: 8.5,
        repeat: 0,
        progressVolumes: 0,
        updatedAt: 1735000456,
        media: _createMedia(id: 77),
      );
      final withMediaRoundTrip = MediaListEntryWithMedia.fromProto(
        pb_list.MediaListEntryWithMedia.fromBuffer(
          withMedia.toProto().writeToBuffer(),
        ),
      );
      expect(withMediaRoundTrip.updatedAt, 1735000456);
    },
  );

  test(
    'reconcileFromMedia updates updatedAt when changed externally',
    () async {
      final controller = MediaListController.anime;
      final seeded = [
        MediaList(
          name: 'Watching',
          status: MediaListStatus.current,
          entries: [
            _createListEntry(
              entryId: 10,
              mediaId: 100,
              progress: 5,
            ).copyWith(updatedAt: 1000),
          ],
        ),
      ];
      await MediaListService.saveListsToCache(seeded, 'ANIME');
      controller.setListsForTesting(seeded);

      await controller.reconcileFromMedia(
        _createMedia(
          id: 100,
          mediaListEntry: const MediaListEntry(
            id: 10,
            status: MediaListStatus.current,
            progress: 5,
            score: 7,
            repeat: 0,
            progressVolumes: 0,
            updatedAt: 2500,
          ),
        ),
      );

      expect(controller.findEntryByMediaId(100)?.updatedAt, 2500);
      final cachedAfter = await MediaListService.getCachedLists(42, 'ANIME');
      expect(cachedAfter!.value.single.entries.single.updatedAt, 2500);
    },
  );
}

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/services/cache/cache.dart';
import 'package:goodanime/services/custom_list_service.dart';
import 'package:goodanime/services/media_list_controller.dart';
import 'package:goodanime/services/media_list_service.dart';
import 'package:goodanime/utils/app_options.dart';
import 'package:shared_preferences/shared_preferences.dart';

MediaMin _createMedia(int id, {String type = 'ANIME'}) {
  return MediaMin(
    id: id,
    type: type,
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

MediaListEntryWithMedia _createEntry({
  required int id,
  required int mediaId,
  required MediaListStatus status,
  int progress = 0,
  double score = 8.0,
  int repeat = 0,
  bool private = false,
  bool hiddenFromStatusLists = false,
  List<String> customLists = const [],
  String notes = '',
}) {
  return MediaListEntryWithMedia(
    id: id,
    status: status,
    progress: progress,
    score: score,
    repeat: repeat,
    progressVolumes: 0,
    private: private,
    hiddenFromStatusLists: hiddenFromStatusLists,
    customLists: customLists,
    notes: notes,
    media: _createMedia(mediaId),
  );
}

/// Unit tests for [MediaListService] and [MediaListController].
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    MediaListController.resetAll();
  });

  group('MediaListService.updateEntryInLists', () {
    test(
      'updates entry in-place when status section does not change',
      () async {
        final entry1 = _createEntry(
          id: 1,
          mediaId: 10,
          status: MediaListStatus.current,
          progress: 3,
        );
        final entry2 = _createEntry(
          id: 2,
          mediaId: 20,
          status: MediaListStatus.current,
          progress: 5,
        );
        final initialLists = [
          MediaList(
            name: 'WATCHING',
            status: MediaListStatus.current,
            entries: [entry1, entry2],
          ),
        ];

        final updatedEntry1 = entry1.copyWith(progress: 4);
        final result = await MediaListService.updateEntryInLists(
          initialLists,
          10,
          MediaOptionsResult(entry: updatedEntry1),
          'ANIME',
        );

        expect(result.length, 1);
        expect(result.first.entries.length, 2);
        expect(result.first.entries.first.progress, 4);
        expect(result.first.entries.last.media.id, 20);
      },
    );

    test('migrates entry between existing status sections', () async {
      final entry = _createEntry(
        id: 1,
        mediaId: 10,
        status: MediaListStatus.planning,
      );
      final initialLists = [
        const MediaList(
          name: 'WATCHING',
          status: MediaListStatus.current,
          entries: [],
        ),
        MediaList(
          name: 'PLANNING',
          status: MediaListStatus.planning,
          entries: [entry],
        ),
      ];

      final moved = entry.copyWith(
        status: MediaListStatus.current,
        progress: 1,
      );
      final result = await MediaListService.updateEntryInLists(
        initialLists,
        10,
        MediaOptionsResult(entry: moved),
        'ANIME',
      );

      final currentSection = result.firstWhere(
        (s) => s.status == MediaListStatus.current,
      );
      final planningSection = result.firstWhere(
        (s) => s.status == MediaListStatus.planning,
      );

      expect(currentSection.entries.map((e) => e.media.id), [10]);
      expect(planningSection.entries, isEmpty);
    });

    test('creates missing target section in canonical status order', () async {
      final planningEntry = _createEntry(
        id: 1,
        mediaId: 10,
        status: MediaListStatus.planning,
      );
      final droppedEntry = _createEntry(
        id: 2,
        mediaId: 20,
        status: MediaListStatus.dropped,
      );
      final initialLists = [
        MediaList(
          name: 'PLANNING',
          status: MediaListStatus.planning,
          entries: [planningEntry],
        ),
        MediaList(
          name: 'DROPPED',
          status: MediaListStatus.dropped,
          entries: [droppedEntry],
        ),
      ];

      final completedEntry = planningEntry.copyWith(
        status: MediaListStatus.completed,
        progress: 12,
      );
      final result = await MediaListService.updateEntryInLists(
        initialLists,
        10,
        MediaOptionsResult(entry: completedEntry),
        'ANIME',
      );

      expect(result.map((s) => s.status).toList(), [
        MediaListStatus.planning,
        MediaListStatus.completed,
        MediaListStatus.dropped,
      ]);
      expect(result[1].name, 'COMPLETED');
      expect(result[1].entries.single.media.id, 10);
    });

    test('maps repeating status into the current status section', () async {
      final completedEntry = _createEntry(
        id: 1,
        mediaId: 10,
        status: MediaListStatus.completed,
        progress: 12,
      );
      final initialLists = [
        const MediaList(
          name: 'WATCHING',
          status: MediaListStatus.current,
          entries: [],
        ),
        MediaList(
          name: 'COMPLETED',
          status: MediaListStatus.completed,
          entries: [completedEntry],
        ),
      ];

      final repeatingEntry = completedEntry.copyWith(
        status: MediaListStatus.repeating,
        progress: 1,
        repeat: 1,
      );
      final result = await MediaListService.updateEntryInLists(
        initialLists,
        10,
        MediaOptionsResult(entry: repeatingEntry),
        'ANIME',
      );

      final currentSection = result.firstWhere(
        (s) => s.status == MediaListStatus.current,
      );
      final completedSection = result.firstWhere(
        (s) => s.status == MediaListStatus.completed,
      );

      expect(currentSection.entries.length, 1);
      expect(currentSection.entries.single.status, MediaListStatus.repeating);
      expect(completedSection.entries, isEmpty);
    });

    test(
      'keeps repeating entry in current section when transitioning current -> repeating',
      () async {
        final currentEntry = _createEntry(
          id: 1,
          mediaId: 10,
          status: MediaListStatus.current,
          progress: 5,
        );
        final initialLists = [
          MediaList(
            name: 'WATCHING',
            status: MediaListStatus.current,
            entries: [currentEntry],
          ),
        ];

        final repeatingEntry = currentEntry.copyWith(
          status: MediaListStatus.repeating,
          progress: 1,
          repeat: 1,
        );
        final result = await MediaListService.updateEntryInLists(
          initialLists,
          10,
          MediaOptionsResult(entry: repeatingEntry),
          'ANIME',
        );

        expect(result.length, 1);
        expect(result.single.entries.length, 1);
        expect(result.single.entries.single.status, MediaListStatus.repeating);
      },
    );

    test('removes entry from its section when deleted is true', () async {
      final entry1 = _createEntry(
        id: 1,
        mediaId: 10,
        status: MediaListStatus.current,
      );
      final entry2 = _createEntry(
        id: 2,
        mediaId: 20,
        status: MediaListStatus.current,
      );
      final initialLists = [
        MediaList(
          name: 'WATCHING',
          status: MediaListStatus.current,
          entries: [entry1, entry2],
        ),
      ];

      final result = await MediaListService.updateEntryInLists(
        initialLists,
        10,
        const MediaOptionsResult(deleted: true),
        'ANIME',
      );

      expect(result.single.entries.map((e) => e.media.id), [20]);
    });

    test(
      'removes entry from status list when hiddenFromStatusLists is true',
      () async {
        final entry1 = _createEntry(
          id: 1,
          mediaId: 10,
          status: MediaListStatus.current,
        );
        final entry2 = _createEntry(
          id: 2,
          mediaId: 20,
          status: MediaListStatus.current,
        );
        final initialLists = [
          MediaList(
            name: 'WATCHING',
            status: MediaListStatus.current,
            entries: [entry1, entry2],
          ),
        ];

        final hiddenEntry = entry1.copyWith(hiddenFromStatusLists: true);
        final result = await MediaListService.updateEntryInLists(
          initialLists,
          10,
          MediaOptionsResult(entry: hiddenEntry),
          'ANIME',
        );

        expect(result.single.entries.map((e) => e.media.id), [20]);
      },
    );
  });

  group('MediaListService.buildSaveEntryRequest', () {
    test('serializes false and empty values when explicitly provided', () {
      final req = MediaListService.buildSaveEntryRequest(
        mediaId: 100,
        private: false,
        hiddenFromStatusLists: false,
        notes: '',
      );

      expect(req.mediaId, 100);
      expect(req.private, isFalse);
      expect(req.hiddenFromStatusLists, isFalse);
      expect(req.notes, '');
      expect(req.hasStatus(), isFalse);
      expect(req.hasScore(), isFalse);
      expect(req.hasStartedAt(), isFalse);
      expect(req.hasCompletedAt(), isFalse);
    });

    test('serializes customLists when provided', () {
      final req = MediaListService.buildSaveEntryRequest(
        mediaId: 42,
        customLists: ['Favorites', 'Special'],
      );

      expect(req.hasCustomLists(), isTrue);
      expect(req.customLists.customLists, ['Favorites', 'Special']);
    });

    test('serializes empty customLists when provided', () {
      final req = MediaListService.buildSaveEntryRequest(
        mediaId: 42,
        customLists: [],
      );

      expect(req.hasCustomLists(), isTrue);
      expect(req.customLists.customLists, isEmpty);
    });

    test('omits customLists when null', () {
      final req = MediaListService.buildSaveEntryRequest(mediaId: 42);

      expect(req.hasCustomLists(), isFalse);
    });
  });

  group('MediaListService.groupCollectionLists', () {
    test(
      'groups canonical statuses, merges repeating into current, and isolates custom lists',
      () async {
        await CustomListService.instance.setCustomLists('ANIME', [
          'ViewerOnlyCustom',
        ]);

        final currentEntry = _createEntry(
          id: 1,
          mediaId: 10,
          status: MediaListStatus.current,
          progress: 4,
        );
        final repeatingEntry = _createEntry(
          id: 2,
          mediaId: 20,
          status: MediaListStatus.repeating,
          progress: 2,
        );
        final hiddenCustomEntry = _createEntry(
          id: 3,
          mediaId: 30,
          status: MediaListStatus.completed,
          hiddenFromStatusLists: true,
          customLists: ['All Time Top'],
        );

        final collection = MediaListCollection(
          hasNextChunk: false,
          lists: [
            MediaList(
              name: 'Watching',
              status: MediaListStatus.current,
              entries: [currentEntry],
            ),
            MediaList(
              name: 'Rewatching',
              status: MediaListStatus.repeating,
              entries: [repeatingEntry],
            ),
            MediaList(
              name: 'All Time Top',
              isCustomList: true,
              entries: [hiddenCustomEntry],
            ),
          ],
        );

        final grouped = MediaListService.groupCollectionLists(
          collection,
          'ANIME',
        );

        expect(grouped.take(5).map((s) => s.status).toList(), [
          MediaListStatus.current,
          MediaListStatus.planning,
          MediaListStatus.completed,
          MediaListStatus.paused,
          MediaListStatus.dropped,
        ]);

        final currentSection = grouped.firstWhere(
          (s) => s.status == MediaListStatus.current,
        );
        final completedSection = grouped.firstWhere(
          (s) => s.status == MediaListStatus.completed,
        );
        final customSections = grouped.where((s) => s.isCustomList).toList();

        expect(currentSection.entries.map((e) => e.media.id).toList(), [
          10,
          20,
        ]);
        expect(completedSection.entries, isEmpty);
        expect(customSections.map((s) => s.name).toList(), ['All Time Top']);
        expect(customSections.single.entries.map((e) => e.media.id).toList(), [
          30,
        ]);
        expect(CustomListService.instance.getCustomLists('ANIME'), [
          'ViewerOnlyCustom',
        ]);
      },
    );
  });

  group('MediaListService.updateEntryInLists & MediaListController lookup', () {
    test(
      'inserts brand-new entry into existing status section and maps repeating to current',
      () async {
        final initialLists = <MediaList>[
          MediaList(
            name: 'Watching',
            status: MediaListStatus.current,
            entries: [
              _createEntry(
                id: 1,
                mediaId: 10,
                status: MediaListStatus.current,
                progress: 1,
              ),
            ],
          ),
        ];

        final afterNewWatching = await MediaListService.updateEntryInLists(
          initialLists,
          20,
          MediaOptionsResult(
            entry: _createEntry(
              id: 2,
              mediaId: 20,
              status: MediaListStatus.current,
              progress: 1,
            ),
          ),
          'ANIME',
        );

        expect(
          afterNewWatching.single.entries.map((e) => e.media.id).toList(),
          [10, 20],
        );

        final afterNewRewatching = await MediaListService.updateEntryInLists(
          afterNewWatching,
          30,
          MediaOptionsResult(
            entry: _createEntry(
              id: 3,
              mediaId: 30,
              status: MediaListStatus.repeating,
              progress: 1,
              repeat: 1,
            ),
          ),
          'ANIME',
        );

        expect(
          afterNewRewatching.single.entries.map((e) => e.media.id).toList(),
          [10, 20, 30],
        );
      },
    );

    test(
      'creates missing status section in canonical order and respects hiddenFromStatusLists + customLists',
      () async {
        final initialLists = <MediaList>[
          MediaList(
            name: 'Watching',
            status: MediaListStatus.current,
            entries: [
              _createEntry(
                id: 10,
                mediaId: 1,
                status: MediaListStatus.current,
                progress: 1,
              ),
            ],
          ),
          MediaList(
            name: 'Dropped',
            status: MediaListStatus.dropped,
            entries: [
              _createEntry(
                id: 20,
                mediaId: 2,
                status: MediaListStatus.dropped,
                progress: 1,
              ),
            ],
          ),
        ];

        final withPlanning = await MediaListService.updateEntryInLists(
          initialLists,
          3,
          MediaOptionsResult(
            entry: _createEntry(
              id: 30,
              mediaId: 3,
              status: MediaListStatus.planning,
              progress: 1,
            ),
          ),
          'ANIME',
        );

        expect(withPlanning.map((l) => l.status).toList(), [
          MediaListStatus.current,
          MediaListStatus.planning,
          MediaListStatus.dropped,
        ]);

        final withHiddenCustom = await MediaListService.updateEntryInLists(
          withPlanning,
          4,
          MediaOptionsResult(
            entry: _createEntry(
              id: 40,
              mediaId: 4,
              status: MediaListStatus.current,
              progress: 1,
              hiddenFromStatusLists: true,
              customLists: const ['Gems'],
            ),
          ),
          'ANIME',
        );

        final currentSection = withHiddenCustom.firstWhere(
          (l) => l.status == MediaListStatus.current,
        );
        expect(currentSection.entries.any((e) => e.media.id == 4), isFalse);

        final customSection = withHiddenCustom.firstWhere(
          (l) => l.isCustomList && l.name == 'Gems',
        );
        expect(customSection.entries.map((e) => e.media.id).toList(), [4]);

        final controller = MediaListController.anime;
        controller.setListsForTesting(withHiddenCustom);

        expect(controller.findEntryByMediaId(3)?.id, equals(30));
        expect(controller.findEntryByMediaId(4)?.id, equals(40));
        expect(controller.findEntryByMediaId(99999), isNull);
      },
    );

    test(
      'empty controller updateEntry and addCustomList invalidate cache instead of writing partial lists',
      () async {
        final controller = MediaListController.anime..reset();
        final seeded = <MediaList>[
          MediaList(
            name: 'Watching',
            status: MediaListStatus.current,
            entries: [
              _createEntry(
                id: 1,
                mediaId: 101,
                status: MediaListStatus.current,
                progress: 2,
              ),
            ],
          ),
        ];
        await MediaListService.saveListsToCache(seeded, 'ANIME');
        expect(await MediaListService.getCachedLists(1, 'ANIME'), isNotNull);

        controller.addCustomList('Favorites');
        await CacheStore.instance.flushForTesting();
        expect(controller.needsRefresh, isTrue);
        expect(controller.lists, isEmpty);
        expect(await MediaListService.getCachedLists(1, 'ANIME'), isNull);

        controller.reset();
        await MediaListService.saveListsToCache(seeded, 'ANIME');
        await controller.updateEntry(
          202,
          MediaOptionsResult(
            entry: _createEntry(
              id: 2,
              mediaId: 202,
              status: MediaListStatus.planning,
            ),
          ),
        );
        expect(controller.needsRefresh, isTrue);
        expect(controller.lists, isEmpty);
        expect(await MediaListService.getCachedLists(1, 'ANIME'), isNull);
      },
    );

    test('removeCustomList strips stale custom list name from entries', () {
      final controller = MediaListController.anime..reset();
      controller.setListsForTesting([
        MediaList(
          name: 'Watching',
          status: MediaListStatus.current,
          entries: [
            _createEntry(
              id: 10,
              mediaId: 100,
              status: MediaListStatus.current,
              progress: 1,
              customLists: const ['OldList', 'KeepList'],
            ),
          ],
        ),
        MediaList(
          name: 'OldList',
          isCustomList: true,
          entries: [
            _createEntry(
              id: 10,
              mediaId: 100,
              status: MediaListStatus.current,
              progress: 1,
              customLists: const ['OldList', 'KeepList'],
            ),
          ],
        ),
      ]);

      controller.removeCustomList('OldList');

      expect(
        controller.lists.any((l) => l.isCustomList && l.name == 'OldList'),
        isFalse,
      );
      final remainingEntry = controller.lists
          .firstWhere((l) => l.status == MediaListStatus.current)
          .entries
          .single;
      expect(remainingEntry.customLists, ['KeepList']);
    });
  });
}

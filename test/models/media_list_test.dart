import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/models/common.dart';
import 'package:goodanime/models/media_list.dart';
import 'package:goodanime/models/media_list_entry.dart';
import 'package:goodanime/models/media_min.dart';
import 'package:goodanime/proto/media_list.pb.dart' as pb_list;
import 'package:goodanime/proto/media_list_entry.pb.dart' as pb_entry;
import 'package:goodanime/services/media_list_controller.dart';
import 'package:goodanime/services/media_list_service.dart';
import 'package:goodanime/utils/app_options.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Unit tests for media list model conversions and list entry updates.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  MediaMin buildMedia(int id, String title, {String type = 'ANIME'}) {
    return MediaMin(
      id: id,
      type: type,
      title: Title(
        english: title,
        native: title,
        romaji: title,
        userPreferred: title,
      ),
      averageScore: 84,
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
      startYear: 2026,
    );
  }

  MediaListEntryWithMedia buildEntry({
    required int id,
    required MediaMin media,
    required MediaListStatus status,
    int progress = 1,
    bool hiddenFromStatusLists = false,
    List<String> customLists = const <String>[],
  }) {
    return MediaListEntryWithMedia(
      id: id,
      status: status,
      progress: progress,
      score: 8.0,
      repeat: status == MediaListStatus.repeating ? 1 : 0,
      progressVolumes: 0,
      hiddenFromStatusLists: hiddenFromStatusLists,
      customLists: customLists,
      media: media,
    );
  }

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    MediaListController.resetAll();
  });

  group('MediaListEntry', () {
    test('supports customLists in fromProto and toProto', () {
      final pbObj = pb_entry.MediaListEntry(
        id: 123,
        progress: 5,
        score: 8.5,
        repeat: 1,
        progressVolumes: 0,
        private: false,
        hiddenFromStatusLists: false,
        notes: 'Great',
        customLists: ['Favorites', 'Top 10'],
      );

      final entry = MediaListEntry.fromProto(pbObj);
      expect(entry.id, 123);
      expect(entry.customLists, ['Favorites', 'Top 10']);

      final serialized = entry.toProto() as pb_entry.MediaListEntry;
      expect(serialized.customLists, ['Favorites', 'Top 10']);
    });
  });

  group('MediaList', () {
    test('supports isCustomList in fromProto and toProto', () {
      final pbGroup = pb_list.MediaListGroup(
        name: 'My Special List',
        isCustomList: true,
      );

      final list = MediaList.fromProto(pbGroup);
      expect(list.name, 'My Special List');
      expect(list.isCustomList, isTrue);

      final serialized = list.toProto();
      expect(serialized.isCustomList, isTrue);
    });
  });

  group('MediaListService.updateEntryInLists & MediaListController lookup', () {
    test(
      'inserts brand-new entry into existing status section and maps repeating to current',
      () async {
        final existingAnime = buildMedia(10, 'Existing Anime');
        final newWatching = buildMedia(20, 'New Watching');
        final newRewatching = buildMedia(30, 'New Rewatching');

        final initialLists = <MediaList>[
          MediaList(
            name: 'Watching',
            status: MediaListStatus.current,
            entries: [
              buildEntry(
                id: 1,
                media: existingAnime,
                status: MediaListStatus.current,
              ),
            ],
          ),
        ];

        final afterNewWatching = await MediaListService.updateEntryInLists(
          initialLists,
          newWatching.id,
          MediaOptionsResult(
            entry: buildEntry(
              id: 2,
              media: newWatching,
              status: MediaListStatus.current,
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
          newRewatching.id,
          MediaOptionsResult(
            entry: buildEntry(
              id: 3,
              media: newRewatching,
              status: MediaListStatus.repeating,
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
        final watchingMedia = buildMedia(1, 'Watching');
        final droppedMedia = buildMedia(2, 'Dropped');
        final planningMedia = buildMedia(3, 'Planning');
        final hiddenCustomMedia = buildMedia(4, 'Hidden Custom');

        final initialLists = <MediaList>[
          MediaList(
            name: 'Watching',
            status: MediaListStatus.current,
            entries: [
              buildEntry(
                id: 10,
                media: watchingMedia,
                status: MediaListStatus.current,
              ),
            ],
          ),
          MediaList(
            name: 'Dropped',
            status: MediaListStatus.dropped,
            entries: [
              buildEntry(
                id: 20,
                media: droppedMedia,
                status: MediaListStatus.dropped,
              ),
            ],
          ),
        ];

        final withPlanning = await MediaListService.updateEntryInLists(
          initialLists,
          planningMedia.id,
          MediaOptionsResult(
            entry: buildEntry(
              id: 30,
              media: planningMedia,
              status: MediaListStatus.planning,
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
          hiddenCustomMedia.id,
          MediaOptionsResult(
            entry: buildEntry(
              id: 40,
              media: hiddenCustomMedia,
              status: MediaListStatus.current,
              hiddenFromStatusLists: true,
              customLists: const ['Gems'],
            ),
          ),
          'ANIME',
        );

        final currentSection = withHiddenCustom.firstWhere(
          (l) => l.status == MediaListStatus.current,
        );
        expect(
          currentSection.entries.any((e) => e.media.id == hiddenCustomMedia.id),
          isFalse,
        );

        final customSection = withHiddenCustom.firstWhere(
          (l) => l.isCustomList && l.name == 'Gems',
        );
        expect(customSection.entries.map((e) => e.media.id).toList(), [
          hiddenCustomMedia.id,
        ]);

        final controller = MediaListController.anime;
        for (final list in withHiddenCustom) {
          for (final entry in list.entries) {
            await controller.updateEntry(
              entry.media.id,
              MediaOptionsResult(entry: entry),
            );
          }
        }

        expect(controller.findEntryByMediaId(planningMedia.id)?.id, equals(30));
        expect(
          controller.findEntryByMediaId(hiddenCustomMedia.id)?.id,
          equals(40),
        );
        expect(controller.findEntryByMediaId(99999), isNull);
      },
    );
  });
}

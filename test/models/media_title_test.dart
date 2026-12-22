import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/pages/media/tabs/relations_tab.dart';
import 'package:goodanime/services/app_settings_service.dart';
import 'package:goodanime/utils/utils.dart';
import 'package:material_ui/material_ui.dart' hide Title;

MediaListEntryWithMedia _createSortEntry({
  required int id,
  required Title title,
}) {
  return MediaListEntryWithMedia(
    id: id,
    status: MediaListStatus.current,
    progress: 0,
    score: 0,
    repeat: 0,
    progressVolumes: 0,
    media: MediaMin(
      id: id,
      type: 'ANIME',
      title: title,
      averageScore: 80,
      coverImage: const CoverImage(
        medium: '',
        large: '',
        extraLarge: '',
        color: '#FFFFFF',
      ),
      episodes: 12,
      chapters: 0,
      volumes: 0,
      format: 'TV',
      isAdult: false,
      isFavourite: false,
      siteUrl: 'https://anilist.co/anime/$id',
      startYear: 2024,
    ),
  );
}

void main() {
  setUp(AppSettingsService.resetForTesting);
  tearDown(AppSettingsService.resetForTesting);

  group('Title.resolveDisplayTitle', () {
    test(
      'selects preferred language first across native, romaji, and english',
      () {
        const title = Title(
          english: 'Attack on Titan',
          native: '進撃の巨人',
          romaji: 'Shingeki no Kyojin',
          userPreferred: 'User Preferred',
        );

        expect(
          title.resolveDisplayTitle(TitleLanguage.native),
          equals('進撃の巨人'),
        );
        expect(
          title.resolveDisplayTitle(TitleLanguage.romaji),
          equals('Shingeki no Kyojin'),
        );
        expect(
          title.resolveDisplayTitle(TitleLanguage.english),
          equals('Attack on Titan'),
        );
      },
    );

    test(
      'follows fallback chain userPreferred -> romaji -> english -> native -> Unknown',
      () {
        const userPreferredFallback = Title(
          english: '',
          native: 'Native',
          romaji: 'Romaji',
          userPreferred: 'Preferred',
        );
        expect(
          userPreferredFallback.resolveDisplayTitle(TitleLanguage.english),
          equals('Preferred'),
        );

        const romajiFallback = Title(
          english: '   ',
          native: 'Native',
          romaji: 'Romaji',
          userPreferred: '  ',
        );
        expect(
          romajiFallback.resolveDisplayTitle(TitleLanguage.english),
          equals('Romaji'),
        );

        const englishFallback = Title(
          english: 'English',
          native: 'Native',
          romaji: ' ',
          userPreferred: '',
        );
        expect(
          englishFallback.resolveDisplayTitle(TitleLanguage.romaji),
          equals('English'),
        );

        const nativeFallback = Title(
          english: '',
          native: 'Native',
          romaji: '',
          userPreferred: '',
        );
        expect(
          nativeFallback.resolveDisplayTitle(TitleLanguage.english),
          equals('Native'),
        );
        expect(
          nativeFallback.resolveDisplayTitle(TitleLanguage.romaji),
          equals('Native'),
        );

        const unknownFallback = Title(
          english: ' ',
          native: '',
          romaji: '  ',
          userPreferred: '',
        );
        expect(
          unknownFallback.resolveDisplayTitle(TitleLanguage.native),
          equals('Unknown'),
        );
        expect(
          unknownFallback.resolveDisplayTitle(TitleLanguage.romaji),
          equals('Unknown'),
        );
        expect(
          unknownFallback.resolveDisplayTitle(TitleLanguage.english),
          equals('Unknown'),
        );
      },
    );
  });

  group('Title.resolveSecondaryTitle', () {
    test(
      'returns native when distinct for romaji/english and romaji when native is active',
      () {
        const title = Title(
          english: 'Attack on Titan',
          native: '進撃の巨人',
          romaji: 'Shingeki no Kyojin',
          userPreferred: 'Shingeki no Kyojin',
        );

        expect(
          title.resolveSecondaryTitle(TitleLanguage.romaji),
          equals('進撃の巨人'),
        );
        expect(
          title.resolveSecondaryTitle(TitleLanguage.english),
          equals('進撃の巨人'),
        );
        expect(
          title.resolveSecondaryTitle(TitleLanguage.native),
          equals('Shingeki no Kyojin'),
        );
      },
    );

    test(
      'returns null when candidate is empty or matches primary case-insensitively',
      () {
        const emptyCandidate = Title(
          english: 'English',
          native: '   ',
          romaji: 'Romaji',
          userPreferred: 'Romaji',
        );
        expect(
          emptyCandidate.resolveSecondaryTitle(TitleLanguage.romaji),
          isNull,
        );

        const emptyRomajiForNative = Title(
          english: 'English',
          native: 'Native',
          romaji: '',
          userPreferred: '',
        );
        expect(
          emptyRomajiForNative.resolveSecondaryTitle(TitleLanguage.native),
          isNull,
        );

        const duplicateCase = Title(
          english: 'ONE PIECE',
          native: 'one piece',
          romaji: 'One Piece',
          userPreferred: 'One Piece',
        );
        expect(
          duplicateCase.resolveSecondaryTitle(TitleLanguage.romaji),
          isNull,
        );
        expect(
          duplicateCase.resolveSecondaryTitle(TitleLanguage.english),
          isNull,
        );
        expect(
          duplicateCase.resolveSecondaryTitle(TitleLanguage.native),
          isNull,
        );
      },
    );
  });

  group('MediaListSortUtils title sorting across TitleLanguage', () {
    test(
      'sorts entries according to active AppSettingsService.titleLanguage',
      () {
        final entries = [
          _createSortEntry(
            id: 1,
            title: const Title(
              english: 'Zeta Show',
              native: 'あいう',
              romaji: 'Midori',
              userPreferred: 'Midori',
            ),
          ),
          _createSortEntry(
            id: 2,
            title: const Title(
              english: 'Alpha Show',
              native: 'わをん',
              romaji: 'Zenith',
              userPreferred: 'Zenith',
            ),
          ),
          _createSortEntry(
            id: 3,
            title: const Title(
              english: 'Beta Show',
              native: 'かきく',
              romaji: 'Akira',
              userPreferred: 'Akira',
            ),
          ),
        ];

        AppSettingsService.titleLanguage.value = TitleLanguage.romaji;
        MediaListSortUtils.sortEntries(
          entries,
          sortType: 'title',
          isAscending: true,
        );
        expect(entries.map((e) => e.id).toList(), equals([3, 1, 2]));

        AppSettingsService.titleLanguage.value = TitleLanguage.english;
        MediaListSortUtils.sortEntries(
          entries,
          sortType: 'title',
          isAscending: true,
        );
        expect(entries.map((e) => e.id).toList(), equals([2, 3, 1]));

        AppSettingsService.titleLanguage.value = TitleLanguage.native;
        MediaListSortUtils.sortEntries(
          entries,
          sortType: 'title',
          isAscending: true,
        );
        expect(entries.map((e) => e.id).toList(), equals([1, 3, 2]));
      },
    );
  });

  group('MediaRelationsTab title language', () {
    testWidgets(
      'renders native primary and romaji secondary title for relations and recommendations',
      (tester) async {
        tester.view.physicalSize = const Size(800, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        AppSettingsService.titleLanguage.value = TitleLanguage.native;

        const relationMedia = MediaMin(
          id: 101,
          type: 'ANIME',
          title: Title(
            english: 'Relation English',
            native: '関連アニメ',
            romaji: 'Kanren Anime',
            userPreferred: 'Relation English',
          ),
          averageScore: 80,
          coverImage: CoverImage(
            medium: '',
            large: '',
            extraLarge: '',
            color: '',
          ),
          episodes: 12,
          chapters: 0,
          volumes: 0,
          format: 'TV',
          isAdult: false,
          isFavourite: false,
          siteUrl: '',
        );

        const recommendationMedia = MediaMin(
          id: 202,
          type: 'ANIME',
          title: Title(
            english: 'Recommendation English',
            native: 'おすすめアニメ',
            romaji: 'Osusume Anime',
            userPreferred: 'Recommendation English',
          ),
          averageScore: 85,
          coverImage: CoverImage(
            medium: '',
            large: '',
            extraLarge: '',
            color: '',
          ),
          episodes: 24,
          chapters: 0,
          volumes: 0,
          format: 'TV',
          isAdult: false,
          isFavourite: false,
          siteUrl: '',
        );

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: MediaRelationsTab(
                  mediaId: 1,
                  relationsData: MediaConnection(
                    edges: [
                      MediaEdge(relationType: 'SEQUEL', node: relationMedia),
                    ],
                  ),
                  initialRecommendations: RecommendationConnection(
                    pageInfo: PageInfo(currentPage: 1, hasNextPage: false),
                    edges: [
                      RecommendationEdge(
                        node: Recommendation(
                          rating: 42,
                          mediaRecommendation: recommendationMedia,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('関連アニメ'), findsOneWidget);
        expect(find.text('Kanren Anime'), findsOneWidget);
        expect(find.text('おすすめアニメ'), findsOneWidget);
        expect(find.text('Osusume Anime'), findsOneWidget);
      },
    );
  });
}

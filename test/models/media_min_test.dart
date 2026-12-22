import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/proto/media_min.pb.dart' as pb_min;

void main() {
  group('Title.displayTitle', () {
    test(
      'prefers romaji by default, then userPreferred, then english, then native, then Unknown',
      () {
        expect(
          const Title(
            english: 'English Title',
            native: 'Native',
            romaji: 'Romaji Title',
            userPreferred: 'Preferred Title',
          ).displayTitle,
          'Romaji Title',
        );
        expect(
          const Title(
            english: 'English Title',
            native: 'Native',
            romaji: '   ',
            userPreferred: 'Preferred Title',
          ).displayTitle,
          'Preferred Title',
        );
        expect(
          const Title(
            english: 'English Title',
            native: 'Native',
            romaji: '',
            userPreferred: '',
          ).displayTitle,
          'English Title',
        );
        expect(
          const Title(
            english: '',
            native: 'Native',
            romaji: '',
            userPreferred: '',
          ).displayTitle,
          'Native',
        );
        expect(
          const Title(
            english: '',
            native: '',
            romaji: '',
            userPreferred: '',
          ).displayTitle,
          'Unknown',
        );
      },
    );
  });

  group('CoverImage.preferredUrl', () {
    test('prefers large, then medium, then extraLarge, else empty', () {
      expect(
        const CoverImage(
          medium: 'https://m.jpg',
          large: 'https://l.jpg',
          extraLarge: 'https://xl.jpg',
          color: '',
        ).preferredUrl,
        'https://l.jpg',
      );
      expect(
        const CoverImage(
          medium: 'https://m.jpg',
          large: '  ',
          extraLarge: 'https://xl.jpg',
          color: '',
        ).preferredUrl,
        'https://m.jpg',
      );
      expect(
        const CoverImage(
          medium: '',
          large: '',
          extraLarge: 'https://xl.jpg',
          color: '',
        ).preferredUrl,
        'https://xl.jpg',
      );
      expect(
        const CoverImage(
          medium: '',
          large: '',
          extraLarge: '',
          color: '',
        ).preferredUrl,
        '',
      );
    });
  });

  group('MediaMin.formatSubtitle', () {
    MediaMin buildMedia({
      required String type,
      required String format,
      int episodes = 0,
      int chapters = 0,
    }) {
      return MediaMin(
        id: 1,
        type: type,
        title: const Title(
          english: 'Title',
          native: '',
          romaji: 'Title',
          userPreferred: 'Title',
        ),
        averageScore: 80,
        coverImage: const CoverImage(
          medium: '',
          large: '',
          extraLarge: '',
          color: '',
        ),
        episodes: episodes,
        chapters: chapters,
        volumes: 0,
        format: format,
        isAdult: false,
        isFavourite: false,
        siteUrl: '',
      );
    }

    test('formats anime and manga counts and falls back to type', () {
      expect(
        buildMedia(
          type: 'ANIME',
          format: 'TV_SHORT',
          episodes: 1,
        ).formatSubtitle,
        'TV SHORT \u00B7 1 Episode',
      );
      expect(
        buildMedia(type: 'ANIME', format: 'TV', episodes: 24).formatSubtitle,
        'TV \u00B7 24 Episodes',
      );
      expect(
        buildMedia(
          type: 'MANGA',
          format: 'ONE_SHOT',
          chapters: 1,
        ).formatSubtitle,
        'ONE SHOT \u00B7 1 Chapter',
      );
      expect(
        buildMedia(type: 'MANGA', format: '', chapters: 12).formatSubtitle,
        'MANGA \u00B7 12 Chapters',
      );
      expect(
        buildMedia(type: 'ANIME', format: 'MOVIE').formatSubtitle,
        'MOVIE',
      );
    });
  });

  group('MediaMin.toMinProto', () {
    test('returns pb.MediaMin cleanly on a Media subclass instance', () {
      const fullMedia = Media(
        id: 42,
        title: Title(
          english: 'Cowboy Bebop',
          native: '',
          romaji: 'Cowboy Bebop',
          userPreferred: 'Cowboy Bebop',
        ),
        averageScore: 89,
        coverImage: CoverImage(
          medium: '',
          large: 'https://cover.jpg',
          extraLarge: '',
          color: '#112233',
        ),
        episodes: 26,
        chapters: 0,
        volumes: 0,
        format: 'TV',
        isAdult: false,
        isFavourite: true,
        siteUrl: 'https://anilist.co/anime/1',
        type: 'ANIME',
        startYear: 1998,
        bannerImage: '',
        status: 'FINISHED',
        season: 'SPRING',
        popularity: 500000,
        description: '',
        genres: [],
        synonyms: [],
        studios: [],
        tags: [],
        externalLinks: [],
        streamingEpisodes: [],
        rankings: [],
      );

      final pbMin = fullMedia.toMinProto();
      expect(pbMin, isA<pb_min.MediaMin>());
      expect(pbMin.id, 42);
      expect(pbMin.title.userPreferred, 'Cowboy Bebop');
      expect(pbMin.episodes, 26);
      expect(pbMin.startYear, 1998);
    });
  });
}

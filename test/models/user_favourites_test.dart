import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/models/user/user.dart';

void main() {
  MediaMin buildMedia({
    required int id,
    required String type,
    required String title,
  }) {
    return MediaMin(
      id: id,
      type: type,
      title: Title(
        english: title,
        native: title,
        romaji: title,
        userPreferred: title,
      ),
      averageScore: 86,
      coverImage: const CoverImage(
        medium: 'https://img.com/m.jpg',
        large: 'https://img.com/l.jpg',
        extraLarge: 'https://img.com/xl.jpg',
        color: '#4e8cff',
      ),
      episodes: type == 'ANIME' ? 24 : 0,
      chapters: type == 'MANGA' ? 120 : 0,
      volumes: type == 'MANGA' ? 12 : 0,
      format: type == 'ANIME' ? 'TV' : 'MANGA',
      isAdult: false,
      isFavourite: true,
      siteUrl: 'https://anilist.co/${type.toLowerCase()}/$id',
      startYear: 2022,
    );
  }

  Character buildCharacter({required int id, required String name}) {
    return Character(
      id: id,
      name: CharacterName(
        full: name,
        native: name,
        userPreferred: name,
        alternative: const [],
        alternativeSpoiler: const [],
      ),
      image: const CharacterImage(large: 'https://img.com/char.jpg'),
      favourites: 1500,
      isFavourite: true,
    );
  }

  group('UserFavourites', () {
    test(
      'mergeCategoryPage appends deduplicated items to target category without mutating siblings',
      () {
        final initial = UserFavourites(
          anime: PagedFavourites<MediaMin>(
            items: [
              buildMedia(id: 101, type: 'ANIME', title: 'Alpha'),
              buildMedia(id: 102, type: 'ANIME', title: 'Beta'),
            ],
            hasNextPage: true,
            total: 3,
          ),
          characters: PagedFavourites<Character>(
            items: [buildCharacter(id: 501, name: 'Keep Me')],
            total: 1,
          ),
        );

        final pageTwoAnime = UserFavourites(
          anime: PagedFavourites<MediaMin>(
            items: [
              buildMedia(id: 102, type: 'ANIME', title: 'Beta Duplicate'),
              buildMedia(id: 103, type: 'ANIME', title: 'Gamma'),
            ],
            currentPage: 2,
          ),
        );

        final merged = initial.mergeCategoryPage(
          FavouriteCategory.anime,
          pageTwoAnime,
        );

        expect(merged.anime.items.map((m) => m.id).toList(), [101, 102, 103]);
        expect(merged.anime.items[1].title.userPreferred, 'Beta');
        expect(merged.anime.currentPage, 2);
        expect(merged.anime.hasNextPage, isFalse);
        expect(merged.anime.displayTotal, 3);

        expect(merged.characters.items.single.id, 501);
        expect(merged.manga.isEmpty, isTrue);
      },
    );
  });
}

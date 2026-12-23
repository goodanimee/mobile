import 'package:goodanime/models/media/media.dart';

import '../api/character_api.dart';
import '../proto/api.pb.dart';
import '../proto/media_character.pb.dart' as pb_char;
import 'auth_service.dart';
import 'cache/cache.dart';
import 'user_service.dart';

/// Service for managing character details and favorites with 60-minute caching.
class CharacterService {
  static String _cacheKey(int characterId, int page) => 'v1:$characterId:$page';

  /// Fetches character details from cache or network with SWR.
  static Future<Character> getCharacterDetails(
    int characterId,
    int page, {
    bool forceRefresh = false,
    void Function(Character fresh)? onBackgroundUpdated,
    void Function(Object error)? onBackgroundError,
  }) {
    return SwrCache.getOrFetchModel<pb_char.Character, Character>(
      namespace: CacheNamespace.character,
      key: _cacheKey(characterId, page),
      singleflightKey: 'character:$characterId:$page',
      decoder: pb_char.Character.fromBuffer,
      fromProto: Character.fromProto,
      toProto: (character) => character.toProto(),
      fetcher: (token) => CharacterApi.fetchCharacterDetails(
        FetchCharacterDetailsRequest(characterId: characterId, page: page),
        token,
      ),
      forceRefresh: forceRefresh,
      onBackgroundUpdated: onBackgroundUpdated,
      onBackgroundError: onBackgroundError,
    );
  }

  /// Toggles the favorite status of a character and patches cached page 1.
  static Future<void> toggleFavouriteCharacter(int characterId) async {
    final token = await AuthService.getRawToken() ?? '';
    final req = ToggleFavouriteCharacterRequest(characterId: characterId);
    await CharacterApi.toggleFavouriteCharacter(req, token);

    var becameUnfavourited = false;
    await CacheStore.instance.patchProto(
      CacheNamespace.character,
      _cacheKey(characterId, 1),
      pb_char.Character.fromBuffer,
      (pbCurrent) {
        final current = Character.fromProto(pbCurrent);
        final wasFav = current.isFavourite ?? false;
        becameUnfavourited = wasFav;
        final count = current.favourites ?? 0;
        return current
            .copyWith(
              isFavourite: !wasFav,
              favourites: !wasFav ? count + 1 : (count > 0 ? count - 1 : 0),
            )
            .toProto();
      },
    );
    if (becameUnfavourited) {
      await UserService.removeFromCachedViewerFavourites(
        characterId: characterId,
      );
    }
  }
}

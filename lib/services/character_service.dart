import 'dart:async';

import 'package:goodanime/models/media/media.dart';

import '../api/character_api.dart';
import '../proto/api.pb.dart';
import '../proto/media_character.pb.dart' as pb_char;
import 'auth_service.dart';
import 'cache/cache.dart';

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
  }) async {
    final key = _cacheKey(characterId, page);
    if (!forceRefresh) {
      final cached = await CacheStore.instance.readProto(
        CacheNamespace.character,
        key,
        pb_char.Character.fromBuffer,
      );
      if (cached != null) {
        final character = Character.fromProto(cached.value);
        if (!cached.isFresh && RateLimitGuard.canRunBackgroundRefresh()) {
          unawaited(
            _fetchAndCache(characterId, page, key).then(
              (fresh) => onBackgroundUpdated?.call(fresh),
              onError: (Object error) => onBackgroundError?.call(error),
            ),
          );
        }
        return character;
      }
    }

    return _fetchAndCache(characterId, page, key);
  }

  static Future<Character> _fetchAndCache(
    int characterId,
    int page,
    String key,
  ) {
    return CacheStore.instance.singleflight(
      'character:$characterId:$page',
      () async {
        final epoch = CacheStore.instance.clearEpoch;
        final token = await AuthService.getRawToken() ?? '';
        final req = FetchCharacterDetailsRequest(
          characterId: characterId,
          page: page,
        );
        final character = await CharacterApi.fetchCharacterDetails(req, token);
        await CacheStore.instance.writeProto(
          CacheNamespace.character,
          key,
          character.toProto(),
          expectedEpoch: epoch,
        );
        return character;
      },
    );
  }

  /// Toggles the favorite status of a character and patches cached page 1.
  static Future<void> toggleFavouriteCharacter(int characterId) async {
    final token = await AuthService.getRawToken() ?? '';
    final req = ToggleFavouriteCharacterRequest(characterId: characterId);
    await CharacterApi.toggleFavouriteCharacter(req, token);

    final key = _cacheKey(characterId, 1);
    final cached = await CacheStore.instance.readProto(
      CacheNamespace.character,
      key,
      pb_char.Character.fromBuffer,
    );
    if (cached == null) return;
    final current = Character.fromProto(cached.value);
    final wasFav = current.isFavourite ?? false;
    final count = current.favourites ?? 0;
    final updated = current.copyWith(
      isFavourite: !wasFav,
      favourites: !wasFav ? count + 1 : (count > 0 ? count - 1 : 0),
    );
    await CacheStore.instance.writeProto(
      CacheNamespace.character,
      key,
      updated.toProto(),
    );
  }
}

import 'package:goodanime/models/media/media.dart';
import '../proto/api.pb.dart';
import 'ffi_core.dart';

/// API class for character-related operations
class CharacterApi {
  /// Fetches character details by using character ID
  static Future<Character> fetchCharacterDetails(
    FetchCharacterDetailsRequest request,
    String token,
  ) async {
    final response = await FfiCore.callProto(
      'FetchCharacterDetails',
      request,
      token,
      FetchCharacterDetailsResponse.fromBuffer,
      (r) => r.error,
    );
    return Character.fromProto(response.character);
  }

  /// Toggles the favourite status of a character
  static Future<ToggleFavouriteCharacterResponse> toggleFavouriteCharacter(
    ToggleFavouriteCharacterRequest request,
    String token,
  ) {
    return FfiCore.callProto(
      'ToggleFavouriteCharacter',
      request,
      token,
      ToggleFavouriteCharacterResponse.fromBuffer,
      (r) => r.error,
    );
  }
}

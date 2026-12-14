import '../proto/api.pb.dart';
import 'ffi_core.dart';

/// API class for media search operations using native FFI bindings.
class SearchApi {
  /// Searches for media on AniList using native FFI.
  static Future<FetchMediaSearchResponse> fetchMediaSearch(
    FetchMediaSearchRequest request,
    String token,
  ) {
    return FfiCore.callProto(
      'FetchMediaSearch',
      request,
      token,
      FetchMediaSearchResponse.fromBuffer,
      (r) => r.error,
    );
  }

  /// Searches for studios on AniList using native FFI.
  static Future<FetchStudioSearchResponse> fetchStudioSearch(
    FetchStudioSearchRequest request,
    String token,
  ) {
    return FfiCore.callProto(
      'FetchStudioSearch',
      request,
      token,
      FetchStudioSearchResponse.fromBuffer,
      (r) => r.error,
    );
  }

  /// Searches for characters on AniList using native FFI.
  static Future<FetchCharacterSearchResponse> fetchCharacterSearch(
    FetchCharacterSearchRequest request,
    String token,
  ) {
    return FfiCore.callProto(
      'FetchCharacterSearch',
      request,
      token,
      FetchCharacterSearchResponse.fromBuffer,
      (r) => r.error,
    );
  }

  /// Searches for staff on AniList using native FFI.
  static Future<FetchStaffSearchResponse> fetchStaffSearch(
    FetchStaffSearchRequest request,
    String token,
  ) {
    return FfiCore.callProto(
      'FetchStaffSearch',
      request,
      token,
      FetchStaffSearchResponse.fromBuffer,
      (r) => r.error,
    );
  }

  /// Searches for users on AniList using native FFI.
  static Future<FetchUserSearchResponse> fetchUserSearch(
    FetchUserSearchRequest request,
    String token,
  ) {
    return FfiCore.callProto(
      'FetchUserSearch',
      request,
      token,
      FetchUserSearchResponse.fromBuffer,
      (r) => r.error,
    );
  }
}

import 'package:goodanime/models/media/media.dart';
import '../proto/api.pb.dart';
import 'ffi_core.dart';

/// API class for media list operations
class MediaListApi {
  /// Fetches the media list for a given user ID and authentication token.
  static Future<MediaListCollection> fetchMediaList(
    int userId,
    String token,
    String mediaType,
  ) async {
    final response = await FfiCore.callProto(
      'FetchMediaList',
      FetchMediaListRequest(
        userId: userId,
        type: mediaType,
        sort: const ['SCORE_DESC'],
      ),
      token,
      FetchMediaListResponse.fromBuffer,
      (r) => r.error,
      errorContextPrefix: 'Error fetching media list',
    );
    return MediaListCollection.fromProto(response.collection);
  }

  /// Saves or updates a media list entry
  static Future<MediaListEntry> saveMediaListEntry(
    SaveMediaListEntryRequest request,
    String token,
  ) async {
    final response = await FfiCore.callProto(
      'SaveMediaListEntry',
      request,
      token,
      SaveMediaListEntryResponse.fromBuffer,
      (r) => r.error,
    );
    return MediaListEntry.fromProto(response.entry);
  }

  /// Deletes a media list entry
  static Future<DeleteMediaListEntryResponse> deleteMediaListEntry(
    DeleteMediaListEntryRequest request,
    String token,
  ) {
    return FfiCore.callProto(
      'DeleteMediaListEntry',
      request,
      token,
      DeleteMediaListEntryResponse.fromBuffer,
      (r) => r.error,
    );
  }

  /// Updates user custom lists on AniList
  static Future<UpdateCustomListsResponse> updateCustomLists(
    UpdateCustomListsRequest request,
    String token,
  ) {
    return FfiCore.callProto(
      'UpdateCustomLists',
      request,
      token,
      UpdateCustomListsResponse.fromBuffer,
      (r) => r.error,
    );
  }
}

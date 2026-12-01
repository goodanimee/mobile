import 'package:goodanime/models/media/media.dart';
import '../proto/api.pb.dart';
import 'ffi_core.dart';

/// API class for genre and tag-related operations
class GenreApi {
  /// Fetches the list of all genres
  static Future<List<String>> fetchGenres(String token) async {
    final bytes = await FfiCore.executeTokenCall('FetchGenres', token);
    final response = FetchGenresResponse.fromBuffer(bytes);
    FfiCore.throwIfError(
      response.error,
      contextPrefix: 'Error fetching genres',
    );
    return response.genres;
  }

  /// Fetches the list of all media tags
  static Future<List<MediaTag>> fetchTags(String token) async {
    final bytes = await FfiCore.executeTokenCall('FetchTags', token);
    final response = FetchTagsResponse.fromBuffer(bytes);
    FfiCore.throwIfError(response.error, contextPrefix: 'Error fetching tags');
    return response.tags.map(MediaTag.fromProto).toList();
  }

  /// Fetches all genres and media tags in a single taxonomy request.
  static Future<({List<String> genres, List<MediaTag> tags})> fetchTaxonomy(
    String token,
  ) async {
    final bytes = await FfiCore.executeTokenCall('FetchTaxonomy', token);
    final response = FetchTaxonomyResponse.fromBuffer(bytes);
    FfiCore.throwIfError(
      response.error,
      contextPrefix: 'Error fetching taxonomy',
    );
    return (
      genres: response.genres,
      tags: response.tags.map(MediaTag.fromProto).toList(),
    );
  }
}

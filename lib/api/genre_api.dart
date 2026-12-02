import 'package:goodanime/models/media/media.dart';
import '../proto/api.pb.dart';
import 'ffi_core.dart';

/// API class for genre and tag-related operations
class GenreApi {
  /// Fetches the list of all genres
  static Future<List<String>> fetchGenres(String token) async {
    final response = await FfiCore.callToken(
      'FetchGenres',
      token,
      FetchGenresResponse.fromBuffer,
      (r) => r.error,
      errorContextPrefix: 'Error fetching genres',
    );
    return response.genres;
  }

  /// Fetches the list of all media tags
  static Future<List<MediaTag>> fetchTags(String token) async {
    final response = await FfiCore.callToken(
      'FetchTags',
      token,
      FetchTagsResponse.fromBuffer,
      (r) => r.error,
      errorContextPrefix: 'Error fetching tags',
    );
    return response.tags.map(MediaTag.fromProto).toList();
  }

  /// Fetches all genres and media tags in a single taxonomy request.
  static Future<({List<String> genres, List<MediaTag> tags})> fetchTaxonomy(
    String token,
  ) async {
    final response = await FfiCore.callToken(
      'FetchTaxonomy',
      token,
      FetchTaxonomyResponse.fromBuffer,
      (r) => r.error,
      errorContextPrefix: 'Error fetching taxonomy',
    );
    return (
      genres: response.genres,
      tags: response.tags.map(MediaTag.fromProto).toList(),
    );
  }
}

import 'package:goodanime/models/media/media.dart';
import '../proto/api.pb.dart';
import 'ffi_core.dart';

/// API class for genre and tag-related operations
class GenreApi {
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

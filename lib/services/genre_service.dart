import 'package:flutter/foundation.dart';
import 'package:goodanime/models/media/media.dart';

import '../api/genre_api.dart';
import '../proto/api.pb.dart' as pb_api;
import 'cache/cache.dart';

/// Service for managing and caching AniList genres and community tags.
class GenreService {
  static const String _cacheKey = 'v1';

  /// Optional test override for fetching merged taxonomy data.
  @visibleForTesting
  static Future<({List<String> genres, List<MediaTag> tags})> Function()?
  fetchTaxonomyOverride;

  /// Clears test overrides.
  @visibleForTesting
  static void resetForTesting() {
    fetchTaxonomyOverride = null;
  }

  static Future<({List<String> genres, List<MediaTag> tags})> _loadTaxonomy({
    bool forceRefresh = false,
  }) {
    return SwrCache.getOrFetchModel<
      pb_api.FetchTaxonomyResponse,
      ({List<String> genres, List<MediaTag> tags})
    >(
      namespace: CacheNamespace.taxonomy,
      key: _cacheKey,
      singleflightKey: 'taxonomy:$_cacheKey',
      decoder: pb_api.FetchTaxonomyResponse.fromBuffer,
      fromProto: (response) => (
        genres: List<String>.unmodifiable(response.genres),
        tags: List<MediaTag>.unmodifiable(
          response.tags.map(MediaTag.fromProto),
        ),
      ),
      toProto: (data) => pb_api.FetchTaxonomyResponse(
        genres: data.genres,
        tags: data.tags.map((t) => t.toProto()),
      ),
      fetcher: (token) {
        if (fetchTaxonomyOverride != null) {
          return fetchTaxonomyOverride!();
        }
        return GenreApi.fetchTaxonomy(token);
      },
      forceRefresh: forceRefresh,
    );
  }

  /// Fetches all genres using L1/L2 taxonomy cache and singleflight.
  static Future<List<String>> getGenres({bool forceRefresh = false}) async {
    final taxonomy = await _loadTaxonomy(forceRefresh: forceRefresh);
    return taxonomy.genres;
  }

  /// Fetches all media tags using L1/L2 taxonomy cache and singleflight.
  static Future<List<MediaTag>> getTags({bool forceRefresh = false}) async {
    final taxonomy = await _loadTaxonomy(forceRefresh: forceRefresh);
    return taxonomy.tags;
  }
}

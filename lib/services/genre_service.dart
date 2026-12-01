import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:goodanime/models/media/media.dart';

import '../api/genre_api.dart';
import '../proto/api.pb.dart' as pb_api;
import 'auth_service.dart';
import 'cache/cache.dart';

/// Service for managing and caching AniList genres and community tags.
class GenreService {
  static const String _cacheKey = 'v1';
  static final VoidCallback _clearHook = _clearMemoryCache;

  static List<String>? _cachedGenres;
  static List<MediaTag>? _cachedTags;
  static DateTime? _memoryUpdatedAt;

  /// Optional test override for fetching merged taxonomy data.
  @visibleForTesting
  static Future<({List<String> genres, List<MediaTag> tags})> Function()?
  fetchTaxonomyOverride;

  static void _clearMemoryCache() {
    _cachedGenres = null;
    _cachedTags = null;
    _memoryUpdatedAt = null;
  }

  /// Clears in-memory cache and test overrides.
  @visibleForTesting
  static void resetForTesting() {
    _clearMemoryCache();
    fetchTaxonomyOverride = null;
  }

  static bool _isMemoryFresh() {
    if (_memoryUpdatedAt == null) return false;
    return CacheStore.instance.now().difference(_memoryUpdatedAt!) <
        CacheNamespace.taxonomy.ttl;
  }

  static Future<({List<String> genres, List<MediaTag> tags})> _loadTaxonomy({
    bool forceRefresh = false,
  }) async {
    CacheStore.instance.registerClearHook(_clearHook);

    if (!forceRefresh && _cachedGenres != null && _cachedTags != null) {
      if (!_isMemoryFresh() && RateLimitGuard.canRunBackgroundRefresh()) {
        unawaited(_refreshTaxonomyInBackground());
      }
      return (genres: _cachedGenres!, tags: _cachedTags!);
    }

    if (!forceRefresh) {
      final cached = await CacheStore.instance.readProto(
        CacheNamespace.taxonomy,
        _cacheKey,
        pb_api.FetchTaxonomyResponse.fromBuffer,
      );
      if (cached != null) {
        _setMemoryCache(
          cached.value.genres,
          cached.value.tags.map(MediaTag.fromProto).toList(),
          cached.updatedAt,
        );
        if (!cached.isFresh && RateLimitGuard.canRunBackgroundRefresh()) {
          unawaited(_refreshTaxonomyInBackground());
        }
        return (genres: _cachedGenres!, tags: _cachedTags!);
      }
    }

    return _fetchAndCacheTaxonomy();
  }

  static Future<void> _refreshTaxonomyInBackground() async {
    try {
      await _fetchAndCacheTaxonomy();
    } catch (_) {}
  }

  static Future<({List<String> genres, List<MediaTag> tags})>
  _fetchAndCacheTaxonomy() {
    return CacheStore.instance.singleflight('taxonomy:$_cacheKey', () async {
      final epoch = CacheStore.instance.clearEpoch;
      final ({List<String> genres, List<MediaTag> tags}) data;
      if (fetchTaxonomyOverride != null) {
        data = await fetchTaxonomyOverride!();
      } else {
        final token = await AuthService.getRawToken() ?? '';
        data = await GenreApi.fetchTaxonomy(token);
      }

      if (epoch != CacheStore.instance.clearEpoch) {
        return data;
      }

      final now = CacheStore.instance.now();
      final response = pb_api.FetchTaxonomyResponse(
        genres: data.genres,
        tags: data.tags.map((t) => t.toProto()),
      );
      await CacheStore.instance.writeProto(
        CacheNamespace.taxonomy,
        _cacheKey,
        response,
        now: now,
        expectedEpoch: epoch,
      );
      if (epoch == CacheStore.instance.clearEpoch) {
        _setMemoryCache(data.genres, data.tags, now);
      }
      return (
        genres: _cachedGenres ?? List<String>.unmodifiable(data.genres),
        tags: _cachedTags ?? List<MediaTag>.unmodifiable(data.tags),
      );
    });
  }

  static void _setMemoryCache(
    List<String> genres,
    List<MediaTag> tags,
    DateTime updatedAt,
  ) {
    _cachedGenres = List<String>.unmodifiable(genres);
    _cachedTags = List<MediaTag>.unmodifiable(tags);
    _memoryUpdatedAt = updatedAt;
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

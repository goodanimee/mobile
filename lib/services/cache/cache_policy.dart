import 'dart:typed_data';

/// Cache namespaces with per-domain TTL and L1 LRU entry caps.
enum CacheNamespace {
  /// AniList genres and media tags taxonomy.
  taxonomy(Duration(days: 7), 4),

  /// Resolved AniList entity link previews.
  linkPreview(Duration(hours: 24), 200),

  /// Authenticated viewer profile.
  viewer(Duration(minutes: 60), 4),

  /// Character details payload.
  character(Duration(minutes: 60), 50),

  /// Staff details payload.
  staff(Duration(minutes: 60), 50),

  /// Studio details payload.
  studio(Duration(minutes: 60), 50),

  /// Full media details payload.
  mediaDetails(Duration(minutes: 30), 100),

  /// User anime or manga list collection.
  mediaList(Duration(minutes: 30), 20),

  /// Home discovery aggregate feed.
  discovery(Duration(minutes: 30), 30),

  /// Paginated discovery carousel section.
  discoverySection(Duration(minutes: 30), 30),

  /// Search query results.
  search(Duration(minutes: 30), 60),

  /// User profile page data.
  userProfile(Duration(minutes: 30), 40),

  /// User favourites page data.
  userFavourites(Duration(minutes: 30), 40),

  /// User followers and following lists.
  userSocial(Duration(minutes: 30), 40),

  /// User statistics breakdown.
  userStatistics(Duration(minutes: 30), 40),

  /// User activity feed pages.
  activities(Duration(minutes: 5), 40),

  /// Global and following activity feed pages.
  activityFeed(Duration(minutes: 5), 40),

  /// Single activity post detail.
  activityDetail(Duration(minutes: 5), 40),

  /// Activity comment replies pages.
  activityReplies(Duration(minutes: 5), 40),

  /// User notification feed pages.
  notifications(Duration(minutes: 2), 20);

  /// Freshness duration before background revalidation is required.
  final Duration ttl;

  /// Maximum number of entries retained in the L1 memory LRU cache.
  final int maxEntries;

  const CacheNamespace(this.ttl, this.maxEntries);
}

/// Raw binary cache entry paired with timestamp and freshness status.
class CachedPayload {
  /// Raw cached payload bytes.
  final Uint8List bytes;

  /// Timestamp when the entry was last written.
  final DateTime updatedAt;

  /// Whether the entry is still within its namespace TTL.
  final bool isFresh;

  /// Creates a [CachedPayload].
  const CachedPayload({
    required this.bytes,
    required this.updatedAt,
    required this.isFresh,
  });
}

/// Decoded typed cache entry paired with timestamp and freshness status.
class CachedRead<T> {
  /// Decoded value.
  final T value;

  /// Timestamp when the entry was last written.
  final DateTime updatedAt;

  /// Whether the entry is still within its namespace TTL.
  final bool isFresh;

  /// Creates a [CachedRead].
  const CachedRead({
    required this.value,
    required this.updatedAt,
    required this.isFresh,
  });
}

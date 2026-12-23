import 'dart:typed_data';

import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:protobuf/protobuf.dart';

import '../api/search_api.dart';
import '../proto/api.pb.dart';
import 'cache/cache.dart';

/// Represents the paginated results of a media search.
class SearchResult {
  /// The list of media results.
  final List<MediaMin> media;

  /// The pagination information.
  final PageInfo pageInfo;

  /// Creates a search result.
  const SearchResult({required this.media, required this.pageInfo});
}

/// Represents the paginated results of a studio search.
class StudioSearchResult {
  /// The list of studio results.
  final List<Studio> studios;

  /// The pagination information.
  final PageInfo pageInfo;

  /// Creates a studio search result.
  const StudioSearchResult({required this.studios, required this.pageInfo});
}

/// Represents the paginated results of a character search.
class CharacterSearchResult {
  /// The list of character results.
  final List<Character> characters;

  /// The pagination information.
  final PageInfo pageInfo;

  /// Creates a character search result.
  const CharacterSearchResult({
    required this.characters,
    required this.pageInfo,
  });
}

/// Represents the paginated results of a staff search.
class StaffSearchResult {
  /// The list of staff results.
  final List<Staff> staff;

  /// The pagination information.
  final PageInfo pageInfo;

  /// Creates a staff search result.
  const StaffSearchResult({required this.staff, required this.pageInfo});
}

/// Represents the paginated results of a user search.
class UserSearchResult {
  /// The list of user results.
  final List<SocialUser> users;

  /// The pagination information.
  final PageInfo pageInfo;

  /// Creates a user search result.
  const UserSearchResult({required this.users, required this.pageInfo});
}

/// Service for executing AniList searches with 30-minute caching and SWR.
class SearchService {
  /// Computes the normalized cache key for a search [request].
  static String cacheKeyForRequest(String kind, GeneratedMessage request) {
    final normalized = _normalizeRequestForCacheKey(request);
    return 'v1:$kind:${CacheStore.hashBytes(normalized.writeToBuffer())}';
  }

  static GeneratedMessage _normalizeRequestForCacheKey(
    GeneratedMessage request,
  ) {
    if (request is FetchMediaSearchRequest) {
      final copy = request.deepCopy();
      if (copy.hasQuery()) {
        final trimmed = copy.query.trim().toLowerCase();
        if (trimmed.isEmpty) {
          copy.clearQuery();
        } else {
          copy.query = trimmed;
        }
      }
      _sortRepeatedField(copy.sort);
      _sortRepeatedField(copy.formatIn);
      _sortRepeatedField(copy.formatNotIn);
      _sortRepeatedField(copy.genreIn);
      _sortRepeatedField(copy.genreNotIn);
      _sortRepeatedField(copy.tagIn);
      _sortRepeatedField(copy.tagNotIn);
      return copy;
    }
    if (request is FetchStudioSearchRequest) {
      final copy = request.deepCopy();
      _normalizeQueryField(copy.hasQuery(), () => copy.query, (q) {
        if (q.isEmpty) {
          copy.clearQuery();
        } else {
          copy.query = q;
        }
      });
      _sortRepeatedField(copy.sort);
      return copy;
    }
    if (request is FetchCharacterSearchRequest) {
      final copy = request.deepCopy();
      _normalizeQueryField(copy.hasQuery(), () => copy.query, (q) {
        if (q.isEmpty) {
          copy.clearQuery();
        } else {
          copy.query = q;
        }
      });
      _sortRepeatedField(copy.sort);
      return copy;
    }
    if (request is FetchStaffSearchRequest) {
      final copy = request.deepCopy();
      _normalizeQueryField(copy.hasQuery(), () => copy.query, (q) {
        if (q.isEmpty) {
          copy.clearQuery();
        } else {
          copy.query = q;
        }
      });
      _sortRepeatedField(copy.sort);
      return copy;
    }
    if (request is FetchUserSearchRequest) {
      final copy = request.deepCopy();
      _normalizeQueryField(copy.hasQuery(), () => copy.query, (q) {
        if (q.isEmpty) {
          copy.clearQuery();
        } else {
          copy.query = q;
        }
      });
      _sortRepeatedField(copy.sort);
      return copy;
    }
    return request;
  }

  static void _normalizeQueryField(
    bool hasQuery,
    String Function() read,
    void Function(String normalized) write,
  ) {
    if (!hasQuery) return;
    write(read().trim().toLowerCase());
  }

  static void _sortRepeatedField(List<String> values) {
    if (values.length > 1) {
      values.sort();
    }
  }

  static Future<TResult>
  _executeCachedSearch<TProto extends GeneratedMessage, TResult>({
    required String kind,
    required GeneratedMessage request,
    required TProto Function(Uint8List bytes) decoder,
    required Future<TProto> Function(String token) fetcher,
    required TResult Function(TProto proto) mapper,
    bool forceRefresh = false,
    void Function(TResult fresh)? onBackgroundUpdated,
    void Function(Object error)? onBackgroundError,
  }) {
    final key = cacheKeyForRequest(kind, request);
    return SwrCache.getOrFetchProto<TProto, TResult>(
      namespace: CacheNamespace.search,
      key: key,
      singleflightKey: 'search:$key',
      decoder: decoder,
      fromProto: mapper,
      fetcher: fetcher,
      forceRefresh: forceRefresh,
      onBackgroundUpdated: onBackgroundUpdated,
      onBackgroundError: onBackgroundError,
    );
  }

  /// Searches for media with given filters.
  static Future<SearchResult> searchMedia(
    FetchMediaSearchRequest request, {
    bool forceRefresh = false,
    void Function(SearchResult fresh)? onBackgroundUpdated,
    void Function(Object error)? onBackgroundError,
  }) {
    final kind = request.type.isNotEmpty ? request.type.toLowerCase() : 'media';
    return _executeCachedSearch(
      kind: kind,
      request: request,
      decoder: FetchMediaSearchResponse.fromBuffer,
      fetcher: (token) => SearchApi.fetchMediaSearch(request, token),
      mapper: (response) => SearchResult(
        media: response.media.map(MediaMin.fromProto).toList(),
        pageInfo: PageInfo.fromProto(response.pageInfo),
      ),
      forceRefresh: forceRefresh,
      onBackgroundUpdated: onBackgroundUpdated,
      onBackgroundError: onBackgroundError,
    );
  }

  /// Searches for studios with given parameters.
  static Future<StudioSearchResult> searchStudios(
    FetchStudioSearchRequest request, {
    bool forceRefresh = false,
    void Function(StudioSearchResult fresh)? onBackgroundUpdated,
    void Function(Object error)? onBackgroundError,
  }) {
    return _executeCachedSearch(
      kind: 'studio',
      request: request,
      decoder: FetchStudioSearchResponse.fromBuffer,
      fetcher: (token) => SearchApi.fetchStudioSearch(request, token),
      mapper: (response) => StudioSearchResult(
        studios: response.studios.map(Studio.fromProto).toList(),
        pageInfo: PageInfo.fromProto(response.pageInfo),
      ),
      forceRefresh: forceRefresh,
      onBackgroundUpdated: onBackgroundUpdated,
      onBackgroundError: onBackgroundError,
    );
  }

  /// Searches for characters with given parameters.
  static Future<CharacterSearchResult> searchCharacters(
    FetchCharacterSearchRequest request, {
    bool forceRefresh = false,
    void Function(CharacterSearchResult fresh)? onBackgroundUpdated,
    void Function(Object error)? onBackgroundError,
  }) {
    return _executeCachedSearch(
      kind: 'character',
      request: request,
      decoder: FetchCharacterSearchResponse.fromBuffer,
      fetcher: (token) => SearchApi.fetchCharacterSearch(request, token),
      mapper: (response) => CharacterSearchResult(
        characters: response.characters.map(Character.fromProto).toList(),
        pageInfo: PageInfo.fromProto(response.pageInfo),
      ),
      forceRefresh: forceRefresh,
      onBackgroundUpdated: onBackgroundUpdated,
      onBackgroundError: onBackgroundError,
    );
  }

  /// Searches for staff with given parameters.
  static Future<StaffSearchResult> searchStaff(
    FetchStaffSearchRequest request, {
    bool forceRefresh = false,
    void Function(StaffSearchResult fresh)? onBackgroundUpdated,
    void Function(Object error)? onBackgroundError,
  }) {
    return _executeCachedSearch(
      kind: 'staff',
      request: request,
      decoder: FetchStaffSearchResponse.fromBuffer,
      fetcher: (token) => SearchApi.fetchStaffSearch(request, token),
      mapper: (response) => StaffSearchResult(
        staff: response.staff.map(Staff.fromProto).toList(),
        pageInfo: PageInfo.fromProto(response.pageInfo),
      ),
      forceRefresh: forceRefresh,
      onBackgroundUpdated: onBackgroundUpdated,
      onBackgroundError: onBackgroundError,
    );
  }

  /// Searches for users with given parameters.
  static Future<UserSearchResult> searchUsers(
    FetchUserSearchRequest request, {
    bool forceRefresh = false,
    void Function(UserSearchResult fresh)? onBackgroundUpdated,
    void Function(Object error)? onBackgroundError,
  }) {
    return _executeCachedSearch(
      kind: 'user',
      request: request,
      decoder: FetchUserSearchResponse.fromBuffer,
      fetcher: (token) => SearchApi.fetchUserSearch(request, token),
      mapper: (response) => UserSearchResult(
        users: response.users.map(SocialUser.fromProto).toList(),
        pageInfo: PageInfo.fromProto(response.pageInfo),
      ),
      forceRefresh: forceRefresh,
      onBackgroundUpdated: onBackgroundUpdated,
      onBackgroundError: onBackgroundError,
    );
  }
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:protobuf/protobuf.dart';

import '../api/search_api.dart';
import '../models/common.dart';
import '../models/media_character.dart';
import '../models/media_min.dart';
import '../models/media_staff.dart';
import '../models/media_studio.dart';
import '../models/social_user.dart';
import '../proto/api.pb.dart';
import 'auth_service.dart';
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
  }) async {
    final key = 'v1:$kind:${CacheStore.hashBytes(request.writeToBuffer())}';
    if (!forceRefresh) {
      final cached = await CacheStore.instance.readProto(
        CacheNamespace.search,
        key,
        decoder,
      );
      if (cached != null) {
        final result = mapper(cached.value);
        if (!cached.isFresh && RateLimitGuard.canRunBackgroundRefresh()) {
          unawaited(
            _fetchAndCacheSearch(
              key: key,
              fetcher: fetcher,
              mapper: mapper,
            ).then(
              (fresh) => onBackgroundUpdated?.call(fresh),
              onError: (Object error) => onBackgroundError?.call(error),
            ),
          );
        }
        return result;
      }
    }

    return _fetchAndCacheSearch(key: key, fetcher: fetcher, mapper: mapper);
  }

  static Future<TResult>
  _fetchAndCacheSearch<TProto extends GeneratedMessage, TResult>({
    required String key,
    required Future<TProto> Function(String token) fetcher,
    required TResult Function(TProto proto) mapper,
  }) {
    return CacheStore.instance.singleflight('search:$key', () async {
      final epoch = CacheStore.instance.clearEpoch;
      final token = await AuthService.getRawToken() ?? '';
      final response = await fetcher(token);
      await CacheStore.instance.writeProto(
        CacheNamespace.search,
        key,
        response,
        expectedEpoch: epoch,
      );
      return mapper(response);
    });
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

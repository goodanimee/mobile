import '../../../api/ffi_core.dart';
import '../../../models/media_character.dart';
import '../../../models/media_min.dart';
import '../../../models/media_misc.dart';
import '../../../models/media_staff.dart';
import '../../../models/media_studio.dart';
import '../../../models/social_user.dart';
import '../../../proto/api.pb.dart';
import '../../../services/search_service.dart';
import '../../../utils/app_navigation.dart';
import 'search_request_builder.dart';

/// Sort options displayed in the search sort overlay per search category.
const Map<String, List<({String type, String label})>> searchSortOptions = {
  'ANIME': [
    (type: 'search_match', label: 'Search Match'),
    (type: 'title_romaji', label: 'Title (Asc)'),
    (type: 'title_romaji_desc', label: 'Title (Desc)'),
    (type: 'score_desc', label: 'Highest Score'),
    (type: 'episodes_desc', label: 'Most Episodes'),
    (type: 'popularity_desc', label: 'Most Popular'),
    (type: 'trending_desc', label: 'Trending'),
  ],
  'MANGA': [
    (type: 'search_match', label: 'Search Match'),
    (type: 'title_romaji', label: 'Title (Asc)'),
    (type: 'title_romaji_desc', label: 'Title (Desc)'),
    (type: 'score_desc', label: 'Highest Score'),
    (type: 'chapters_desc', label: 'Most Chapters'),
    (type: 'popularity_desc', label: 'Most Popular'),
    (type: 'trending_desc', label: 'Trending'),
  ],
  'STUDIO': [
    (type: 'search_match', label: 'Search Match'),
    (type: 'name', label: 'Name (Asc)'),
    (type: 'name_desc', label: 'Name (Desc)'),
    (type: 'favourites', label: 'Favourites (Asc)'),
    (type: 'favourites_desc', label: 'Favourites (Desc)'),
  ],
  'CHARACTER': [
    (type: 'search_match', label: 'Search Match'),
    (type: 'favourites_desc', label: 'Favourites'),
  ],
  'STAFF': [
    (type: 'search_match', label: 'Search Match'),
    (type: 'favourites_desc', label: 'Favourites'),
  ],
  'USER': [
    (type: 'search_match', label: 'Search Match'),
    (type: 'username', label: 'Username (Asc)'),
    (type: 'username_desc', label: 'Username (Desc)'),
    (type: 'watched_time_desc', label: 'Most Watched Time'),
    (type: 'chapters_read_desc', label: 'Most Chapters Read'),
  ],
};

/// Typed search result payload returned by [executeTypedSearch].
class SearchPagePayload {
  /// Media items when searching anime or manga.
  final List<MediaMin>? media;

  /// Studio items when searching studios.
  final List<Studio>? studios;

  /// Character items when searching characters.
  final List<Character>? characters;

  /// Staff items when searching staff.
  final List<Staff>? staff;

  /// User items when searching users.
  final List<SocialUser>? users;

  /// Whether another page of results is available.
  final bool hasNextPage;

  /// Creates a [SearchPagePayload].
  const SearchPagePayload({
    this.media,
    this.studios,
    this.characters,
    this.staff,
    this.users,
    required this.hasNextPage,
  });
}

/// Executes a search request for [searchType] and maps it to [SearchPagePayload].
Future<SearchPagePayload> executeTypedSearch({
  required String searchType,
  required int page,
  required String query,
  required String sortBy,
  required Map<String, bool?> formats,
  required String? status,
  required bool? onList,
  required double? scoreMin,
  required double? scoreMax,
  required String? season,
  required int? startYearMin,
  required int? startYearMax,
  required int? countMin,
  required int? countMax,
  required int? durationMin,
  required int? durationMax,
  required bool? isAdult,
  required bool? isBirthday,
  required Map<String, bool?> genres,
  required Map<int, bool?> tags,
  required List<MediaTag> allTags,
  required int minTagPercentage,
  Future<SearchResult> Function(FetchMediaSearchRequest)? searchMediaOverride,
  void Function(SearchPagePayload fresh)? onBackgroundUpdated,
  void Function(Object error)? onBackgroundError,
}) async {
  void handleBgError(Object err) {
    if (onBackgroundError != null) {
      onBackgroundError(err);
    } else if (err is RateLimitException) {
      AppNavigation.showRateLimitToast();
    }
  }

  switch (searchType) {
    case 'STUDIO':
      final req = buildStudioSearchRequest(
        page: page,
        query: query,
        sortBy: sortBy,
      );
      final result = await SearchService.searchStudios(
        req,
        onBackgroundUpdated: onBackgroundUpdated == null
            ? null
            : (r) => onBackgroundUpdated(
                SearchPagePayload(
                  studios: r.studios,
                  hasNextPage: r.pageInfo.hasNextPage,
                ),
              ),
        onBackgroundError: handleBgError,
      );
      return SearchPagePayload(
        studios: result.studios,
        hasNextPage: result.pageInfo.hasNextPage,
      );
    case 'CHARACTER':
      final req = buildCharacterSearchRequest(
        page: page,
        query: query,
        sortBy: sortBy,
        isBirthday: isBirthday,
      );
      final result = await SearchService.searchCharacters(
        req,
        onBackgroundUpdated: onBackgroundUpdated == null
            ? null
            : (r) => onBackgroundUpdated(
                SearchPagePayload(
                  characters: r.characters,
                  hasNextPage: r.pageInfo.hasNextPage,
                ),
              ),
        onBackgroundError: handleBgError,
      );
      return SearchPagePayload(
        characters: result.characters,
        hasNextPage: result.pageInfo.hasNextPage,
      );
    case 'STAFF':
      final req = buildStaffSearchRequest(
        page: page,
        query: query,
        sortBy: sortBy,
        isBirthday: isBirthday,
      );
      final result = await SearchService.searchStaff(
        req,
        onBackgroundUpdated: onBackgroundUpdated == null
            ? null
            : (r) => onBackgroundUpdated(
                SearchPagePayload(
                  staff: r.staff,
                  hasNextPage: r.pageInfo.hasNextPage,
                ),
              ),
        onBackgroundError: handleBgError,
      );
      return SearchPagePayload(
        staff: result.staff,
        hasNextPage: result.pageInfo.hasNextPage,
      );
    case 'USER':
      final req = buildUserSearchRequest(
        page: page,
        query: query,
        sortBy: sortBy,
      );
      final result = await SearchService.searchUsers(
        req,
        onBackgroundUpdated: onBackgroundUpdated == null
            ? null
            : (r) => onBackgroundUpdated(
                SearchPagePayload(
                  users: r.users,
                  hasNextPage: r.pageInfo.hasNextPage,
                ),
              ),
        onBackgroundError: handleBgError,
      );
      return SearchPagePayload(
        users: result.users,
        hasNextPage: result.pageInfo.hasNextPage,
      );
    default:
      final req = buildSearchRequest(
        page: page,
        query: query,
        mediaType: searchType,
        sortBy: sortBy,
        formats: formats,
        status: status,
        onList: onList,
        scoreMin: scoreMin,
        scoreMax: scoreMax,
        season: season,
        startYearMin: startYearMin,
        startYearMax: startYearMax,
        countMin: countMin,
        countMax: countMax,
        durationMin: durationMin,
        durationMax: durationMax,
        isAdult: isAdult,
        genres: genres,
        tags: tags,
        allTags: allTags,
        minTagPercentage: minTagPercentage,
      );
      final result =
          await (searchMediaOverride?.call(req) ??
              SearchService.searchMedia(
                req,
                onBackgroundUpdated: onBackgroundUpdated == null
                    ? null
                    : (r) => onBackgroundUpdated(
                        SearchPagePayload(
                          media: r.media,
                          hasNextPage: r.pageInfo.hasNextPage,
                        ),
                      ),
                onBackgroundError: handleBgError,
              ));
      return SearchPagePayload(
        media: result.media,
        hasNextPage: result.pageInfo.hasNextPage,
      );
  }
}

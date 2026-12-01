import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:protobuf/protobuf.dart';

import '../api/media_details_api.dart';
import '../models/common.dart';
import '../models/media.dart';
import '../models/media_activity.dart';
import '../models/media_character.dart';
import '../models/media_recommendation.dart';
import '../models/media_review.dart';
import '../models/media_staff.dart';
import '../models/media_studio.dart';
import '../proto/api.pb.dart';
import '../proto/media.pb.dart' as pb_media;
import '../proto/media_character.pb.dart' as pb_char;
import '../proto/media_recommendation.pb.dart' as pb_rec;
import '../proto/media_review.pb.dart' as pb_review;
import '../proto/media_staff.pb.dart' as pb_staff;
import '../proto/media_studio.pb.dart' as pb_studio;
import '../utils/app_options.dart';
import 'activity_service.dart';
import 'auth_service.dart';
import 'cache/cache.dart';
import 'media_list_controller.dart';

/// Service for managing media details, paginated tabs, and favorites.
class MediaService {
  /// Optional test override for toggling activity like status.
  @visibleForTesting
  static Future<ToggleActivityLikeResponse> Function(
    int activityId,
    String token,
  )?
  toggleActivityLikeOverride;

  static String _mediaKey(int mediaId) => 'v1:$mediaId';
  static String _studioKey(int studioId, int page) => 'v1:$studioId:$page';
  static String _staffKey(int staffId, int charPage, int staffPage) =>
      'v1:$staffId:$charPage:$staffPage';

  static Future<TResult>
  _getOrFetchCached<TProto extends GeneratedMessage, TResult>({
    required CacheNamespace namespace,
    required String key,
    required String singleflightKey,
    required TProto Function(Uint8List bytes) decoder,
    required TResult Function(TProto proto) fromProto,
    required TProto Function(TResult value) toProto,
    required Future<TResult> Function(String token) fetcher,
    bool forceRefresh = false,
    void Function(TResult fresh)? onBackgroundUpdated,
    void Function(Object error)? onBackgroundError,
  }) async {
    if (!forceRefresh) {
      final cached = await CacheStore.instance.readProto(
        namespace,
        key,
        decoder,
      );
      if (cached != null) {
        final value = fromProto(cached.value);
        if (!cached.isFresh && RateLimitGuard.canRunBackgroundRefresh()) {
          unawaited(
            _fetchAndCache(
              namespace: namespace,
              key: key,
              singleflightKey: singleflightKey,
              toProto: toProto,
              fetcher: fetcher,
            ).then(
              (fresh) => onBackgroundUpdated?.call(fresh),
              onError: (Object error) => onBackgroundError?.call(error),
            ),
          );
        }
        return value;
      }
    }

    return _fetchAndCache(
      namespace: namespace,
      key: key,
      singleflightKey: singleflightKey,
      toProto: toProto,
      fetcher: fetcher,
    );
  }

  static Future<TResult>
  _fetchAndCache<TProto extends GeneratedMessage, TResult>({
    required CacheNamespace namespace,
    required String key,
    required String singleflightKey,
    required TProto Function(TResult value) toProto,
    required Future<TResult> Function(String token) fetcher,
  }) {
    return CacheStore.instance.singleflight(singleflightKey, () async {
      final epoch = CacheStore.instance.clearEpoch;
      final token = await AuthService.getRawToken() ?? '';
      final result = await fetcher(token);
      await CacheStore.instance.writeProto(
        namespace,
        key,
        toProto(result),
        expectedEpoch: epoch,
      );
      return result;
    });
  }

  /// Fetches media details from cache or network with SWR.
  static Future<Media?> getMediaDetails(
    int mediaId, {
    bool forceRefresh = false,
    void Function(Media fresh)? onBackgroundUpdated,
    void Function(Object error)? onBackgroundError,
  }) {
    return _getOrFetchCached<pb_media.Media, Media>(
      namespace: CacheNamespace.mediaDetails,
      key: _mediaKey(mediaId),
      singleflightKey: 'media:$mediaId',
      decoder: pb_media.Media.fromBuffer,
      fromProto: Media.fromProto,
      toProto: (m) => m.toProto(),
      fetcher: (token) => MediaApi.fetchMediaDetails(
        FetchMediaDetailsRequest(mediaId: mediaId),
        token,
      ),
      forceRefresh: forceRefresh,
      onBackgroundUpdated: onBackgroundUpdated,
      onBackgroundError: onBackgroundError,
    );
  }

  /// Saves [media] details to [CacheStore].
  static Future<void> saveCachedMediaDetails(Media media) {
    return CacheStore.instance.writeProto(
      CacheNamespace.mediaDetails,
      _mediaKey(media.id),
      media.toProto(),
    );
  }

  /// Patches the cached list entry for [mediaId] in [CacheStore] if present.
  static Future<void> patchCachedMediaEntry(
    int mediaId,
    MediaOptionsResult result,
  ) async {
    final cached = await CacheStore.instance.readProto(
      CacheNamespace.mediaDetails,
      _mediaKey(mediaId),
      pb_media.Media.fromBuffer,
    );
    if (cached == null) return;

    final media = Media.fromProto(cached.value);
    final Media updated;
    if (result.deleted) {
      updated = media.copyWith(clearMediaListEntry: true);
    } else if (result.entry != null) {
      updated = media.copyWith(
        mediaListEntry: result.entry!.toMediaListEntry(),
      );
    } else {
      return;
    }

    await saveCachedMediaDetails(updated);
  }

  static Future<void> _updateFavouriteCache(
    int mediaId,
    Media currentMedia,
    MediaListController controller,
  ) async {
    final updatedMedia = currentMedia.copyWith(
      isFavourite: !currentMedia.isFavourite,
    );
    await saveCachedMediaDetails(updatedMedia);
    controller.patchMediaFavourite(mediaId, updatedMedia.isFavourite);
  }

  /// Toggles the favorite status of an anime.
  static Future<void> toggleFavouriteAnime(
    int mediaId,
    Media currentMedia,
  ) async {
    final token = await AuthService.getRawToken() ?? '';
    final req = ToggleFavouriteAnimeRequest()..animeId = mediaId;

    await MediaApi.toggleFavouriteAnime(req, token);
    await _updateFavouriteCache(
      mediaId,
      currentMedia,
      MediaListController.anime,
    );
  }

  /// Toggles the favorite status of a manga.
  static Future<void> toggleFavouriteManga(
    int mediaId,
    Media currentMedia,
  ) async {
    final token = await AuthService.getRawToken() ?? '';
    final req = ToggleFavouriteMangaRequest()..mangaId = mediaId;

    await MediaApi.toggleFavouriteManga(req, token);
    await _updateFavouriteCache(
      mediaId,
      currentMedia,
      MediaListController.manga,
    );
  }

  /// Toggles the like status of an activity and patches cached detail if present.
  static Future<ToggleActivityLikeResponse> toggleActivityLike(
    int activityId,
  ) async {
    final token = await AuthService.getRawToken() ?? '';
    final ToggleActivityLikeResponse response;
    if (toggleActivityLikeOverride != null) {
      response = await toggleActivityLikeOverride!(activityId, token);
    } else {
      final req = ToggleActivityLikeRequest()..activityId = activityId;
      response = await MediaApi.toggleActivityLike(req, token);
    }
    await ActivityService.patchCachedActivityLike(
      activityId,
      response.likedUserIds,
    );
    return response;
  }

  /// Fetches character pagination results for a media.
  static Future<CharacterConnection> getCharacters(int mediaId, int page) {
    return _getOrFetchCached<pb_char.CharacterConnection, CharacterConnection>(
      namespace: CacheNamespace.mediaDetails,
      key: 'v1:chars:$mediaId:$page',
      singleflightKey: 'mediaChars:$mediaId:$page',
      decoder: pb_char.CharacterConnection.fromBuffer,
      fromProto: CharacterConnection.fromProto,
      toProto: (c) => c.toProto(),
      fetcher: (token) => MediaApi.fetchMediaCharacters(
        FetchMediaCharactersRequest(mediaId: mediaId, page: page, perPage: 25),
        token,
      ),
    );
  }

  /// Fetches staff pagination results for a media.
  static Future<StaffConnection> getStaff(int mediaId, int page) {
    return _getOrFetchCached<pb_staff.StaffConnection, StaffConnection>(
      namespace: CacheNamespace.mediaDetails,
      key: 'v1:staff:$mediaId:$page',
      singleflightKey: 'mediaStaff:$mediaId:$page',
      decoder: pb_staff.StaffConnection.fromBuffer,
      fromProto: StaffConnection.fromProto,
      toProto: (s) => s.toProto(),
      fetcher: (token) => MediaApi.fetchMediaStaff(
        FetchMediaStaffRequest(mediaId: mediaId, page: page, perPage: 25),
        token,
      ),
    );
  }

  /// Fetches recommendation pagination results for a media.
  static Future<RecommendationConnection> getRecommendations(
    int mediaId,
    int page,
  ) {
    return _getOrFetchCached<
      pb_rec.RecommendationConnection,
      RecommendationConnection
    >(
      namespace: CacheNamespace.mediaDetails,
      key: 'v1:recs:$mediaId:$page',
      singleflightKey: 'mediaRecs:$mediaId:$page',
      decoder: pb_rec.RecommendationConnection.fromBuffer,
      fromProto: RecommendationConnection.fromProto,
      toProto: (r) => r.toProto(),
      fetcher: (token) => MediaApi.fetchMediaRecommendations(
        FetchMediaRecommendationsRequest(
          mediaId: mediaId,
          page: page,
          perPage: 25,
        ),
        token,
      ),
    );
  }

  /// Fetches reviews pagination results for a media.
  static Future<ReviewConnection> getReviews(
    int mediaId,
    int page, {
    bool forceRefresh = false,
  }) {
    return _getOrFetchCached<pb_review.ReviewConnection, ReviewConnection>(
      namespace: CacheNamespace.mediaDetails,
      key: 'v1:reviews:$mediaId:$page',
      singleflightKey: 'mediaReviews:$mediaId:$page',
      decoder: pb_review.ReviewConnection.fromBuffer,
      fromProto: ReviewConnection.fromProto,
      toProto: (r) => r.toProto(),
      fetcher: (token) => MediaApi.fetchMediaReviews(
        FetchMediaReviewsRequest(mediaId: mediaId, page: page, perPage: 25),
        token,
      ),
      forceRefresh: forceRefresh,
    );
  }

  /// Rates a review on AniList.
  static Future<ReviewNode> rateReview(
    int reviewId,
    ReviewUserRating rating,
  ) async {
    final token = await AuthService.getRawToken() ?? '';
    pb_review.ReviewUserRating protoRating;
    switch (rating) {
      case ReviewUserRating.upVote:
        protoRating = pb_review.ReviewUserRating.REVIEW_USER_RATING_UP_VOTE;
        break;
      case ReviewUserRating.downVote:
        protoRating = pb_review.ReviewUserRating.REVIEW_USER_RATING_DOWN_VOTE;
        break;
      case ReviewUserRating.noVote:
        protoRating =
            pb_review.ReviewUserRating.REVIEW_USER_RATING_NO_VOTE_UNSPECIFIED;
        break;
    }
    final req = RateReviewRequest(reviewId: reviewId, rating: protoRating);
    return MediaApi.rateReview(req, token);
  }

  /// Fetches media activities pagination results with 5-minute caching.
  static Future<ListActivityConnection> getActivities(
    int mediaId,
    int page, {
    bool forceRefresh = false,
  }) {
    return _getOrFetchCached<
      FetchMediaActivitiesResponse,
      ListActivityConnection
    >(
      namespace: CacheNamespace.activities,
      key: 'v1:media_act:$mediaId:$page',
      singleflightKey: 'mediaAct:$mediaId:$page',
      decoder: FetchMediaActivitiesResponse.fromBuffer,
      fromProto: (resp) => ListActivityConnection(
        pageInfo: PageInfo.fromProto(resp.pageInfo),
        nodes: resp.activities.map(ListActivity.fromProto).toList(),
      ),
      toProto: (conn) => FetchMediaActivitiesResponse(
        pageInfo: conn.pageInfo.toProto(),
        activities: conn.nodes.map((n) => n.toProto()),
      ),
      fetcher: (token) => MediaApi.fetchMediaActivities(
        FetchMediaActivitiesRequest(mediaId: mediaId, page: page, perPage: 25),
        token,
      ),
      forceRefresh: forceRefresh,
    );
  }

  /// Fetches details of a studio by its ID with 60-minute caching and SWR.
  static Future<Studio> getStudio(
    int studioId,
    int page, {
    bool forceRefresh = false,
    void Function(Studio fresh)? onBackgroundUpdated,
    void Function(Object error)? onBackgroundError,
  }) {
    return _getOrFetchCached<pb_studio.Studio, Studio>(
      namespace: CacheNamespace.studio,
      key: _studioKey(studioId, page),
      singleflightKey: 'studio:$studioId:$page',
      decoder: pb_studio.Studio.fromBuffer,
      fromProto: Studio.fromProto,
      toProto: (s) => s.toProto(),
      fetcher: (token) => MediaApi.fetchStudioDetails(
        FetchStudioDetailsRequest(studioId: studioId, page: page),
        token,
      ),
      forceRefresh: forceRefresh,
      onBackgroundUpdated: onBackgroundUpdated,
      onBackgroundError: onBackgroundError,
    );
  }

  /// Toggles the favorite status of a studio and patches cached page 1.
  static Future<void> toggleFavouriteStudio(int studioId) async {
    final token = await AuthService.getRawToken() ?? '';
    final req = ToggleFavouriteStudioRequest()..studioId = studioId;
    await MediaApi.toggleFavouriteStudio(req, token);

    final key = _studioKey(studioId, 1);
    final cached = await CacheStore.instance.readProto(
      CacheNamespace.studio,
      key,
      pb_studio.Studio.fromBuffer,
    );
    if (cached == null) return;
    final current = Studio.fromProto(cached.value);
    final wasFav = current.isFavourite ?? false;
    final count = current.favourites ?? 0;
    final updated = current.copyWith(
      isFavourite: !wasFav,
      favourites: !wasFav ? count + 1 : (count > 0 ? count - 1 : 0),
    );
    await CacheStore.instance.writeProto(
      CacheNamespace.studio,
      key,
      updated.toProto(),
    );
  }

  /// Fetches details of a staff member by its ID with 60-minute caching and SWR.
  static Future<Staff> getStaffDetails(
    int staffId,
    int characterPage,
    int staffPage, {
    bool forceRefresh = false,
    void Function(Staff fresh)? onBackgroundUpdated,
    void Function(Object error)? onBackgroundError,
  }) {
    return _getOrFetchCached<pb_staff.Staff, Staff>(
      namespace: CacheNamespace.staff,
      key: _staffKey(staffId, characterPage, staffPage),
      singleflightKey: 'staff:$staffId:$characterPage:$staffPage',
      decoder: pb_staff.Staff.fromBuffer,
      fromProto: Staff.fromProto,
      toProto: (s) => s.toProto(),
      fetcher: (token) => MediaApi.fetchStaffDetails(
        FetchStaffDetailsRequest(
          staffId: staffId,
          characterMediaPage: characterPage,
          staffMediaPage: staffPage,
        ),
        token,
      ),
      forceRefresh: forceRefresh,
      onBackgroundUpdated: onBackgroundUpdated,
      onBackgroundError: onBackgroundError,
    );
  }

  /// Toggles the favorite status of a staff member and patches cached page 1.
  static Future<void> toggleFavouriteStaff(int staffId) async {
    final token = await AuthService.getRawToken() ?? '';
    final req = ToggleFavouriteStaffRequest()..staffId = staffId;
    await MediaApi.toggleFavouriteStaff(req, token);

    final key = _staffKey(staffId, 1, 1);
    final cached = await CacheStore.instance.readProto(
      CacheNamespace.staff,
      key,
      pb_staff.Staff.fromBuffer,
    );
    if (cached == null) return;
    final current = Staff.fromProto(cached.value);
    final wasFav = current.isFavourite ?? false;
    final count = current.favourites ?? 0;
    final updated = current.copyWith(
      isFavourite: !wasFav,
      favourites: !wasFav ? count + 1 : (count > 0 ? count - 1 : 0),
    );
    await CacheStore.instance.writeProto(
      CacheNamespace.staff,
      key,
      updated.toProto(),
    );
  }
}

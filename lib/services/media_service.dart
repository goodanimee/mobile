import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/media/media.dart';

import '../api/media_details_api.dart';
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
import 'user_service.dart';

/// Service for managing media details, paginated tabs, and favorites.
class MediaService {
  /// Optional test override for toggling activity like status.
  @visibleForTesting
  static Future<ToggleActivityLikeResponse> Function(
    int activityId,
    String token,
  )?
  toggleActivityLikeOverride;

  /// Optional test override for rating a review.
  @visibleForTesting
  static Future<ReviewNode> Function(
    int reviewId,
    ReviewUserRating rating,
    String token,
  )?
  rateReviewOverride;

  static final Map<int, Set<String>> _reviewCacheKeys = <int, Set<String>>{};
  static final VoidCallback _clearHook = _clearMemoryCaches;

  static void _clearMemoryCaches() {
    _reviewCacheKeys.clear();
  }

  /// Clears tracked media review keys and test overrides.
  @visibleForTesting
  static void resetForTesting() {
    _clearMemoryCaches();
    toggleActivityLikeOverride = null;
    rateReviewOverride = null;
  }

  static String _mediaKey(int mediaId) => 'v1:$mediaId';
  static String _studioKey(int studioId, int page) => 'v1:$studioId:$page';
  static String _staffKey(int staffId, int charPage, int staffPage) =>
      'v1:$staffId:$charPage:$staffPage';

  /// Fetches media details from cache or network with SWR.
  static Future<Media?> getMediaDetails(
    int mediaId, {
    bool forceRefresh = false,
    void Function(Media fresh)? onBackgroundUpdated,
    void Function(Object error)? onBackgroundError,
  }) {
    return SwrCache.getOrFetchModel<pb_media.Media, Media>(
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
      onNetworkFetched: (fresh) {
        final type = fresh.type.toUpperCase();
        if (type != 'ANIME' && type != 'MANGA') return;
        unawaited(MediaListController.forType(type).reconcileFromMedia(fresh));
      },
      transformCached: (cachedMedia, updatedAt) {
        final type = cachedMedia.type.toUpperCase();
        if (type != 'ANIME' && type != 'MANGA') return cachedMedia;
        final controller = MediaListController.forType(type);
        final lastSyncedAt = controller.lastSyncedAt;
        if (controller.hasLoaded &&
            lastSyncedAt != null &&
            lastSyncedAt.isAfter(updatedAt)) {
          final liveEntry = controller.findEntryByMediaId(cachedMedia.id);
          if (liveEntry != null) {
            return cachedMedia.copyWith(
              mediaListEntry: liveEntry.toMediaListEntry(),
              isFavourite: liveEntry.media.isFavourite,
            );
          }
          return cachedMedia.copyWith(clearMediaListEntry: true);
        }
        return cachedMedia;
      },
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
  ) {
    return CacheStore.instance.patchProto<pb_media.Media>(
      CacheNamespace.mediaDetails,
      _mediaKey(mediaId),
      pb_media.Media.fromBuffer,
      (pbCurrent) {
        final media = Media.fromProto(pbCurrent);
        if (result.deleted) {
          return media.copyWith(clearMediaListEntry: true).toProto();
        }
        if (result.entry != null) {
          return media
              .copyWith(mediaListEntry: result.entry!.toMediaListEntry())
              .toProto();
        }
        return null;
      },
    );
  }

  /// Removes [listName] from cached media entry custom lists for [mediaIds].
  static Future<void> removeCustomListFromCachedMedia(
    Iterable<int> mediaIds,
    String listName,
  ) async {
    for (final mediaId in mediaIds.toSet()) {
      if (mediaId <= 0) continue;
      await CacheStore.instance.patchProto<pb_media.Media>(
        CacheNamespace.mediaDetails,
        _mediaKey(mediaId),
        pb_media.Media.fromBuffer,
        (pbCurrent) {
          final media = Media.fromProto(pbCurrent);
          final entry = media.mediaListEntry;
          if (entry == null || !entry.customLists.contains(listName)) {
            return null;
          }
          final nextCustomLists = entry.customLists
              .where((name) => name != listName)
              .toList();
          return media
              .copyWith(
                mediaListEntry: entry.copyWith(customLists: nextCustomLists),
              )
              .toProto();
        },
      );
    }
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
    if (!updatedMedia.isFavourite) {
      await UserService.removeFromCachedViewerFavourites(
        animeId: currentMedia.type == 'MANGA' ? null : mediaId,
        mangaId: currentMedia.type == 'MANGA' ? mediaId : null,
      );
    }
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
    return SwrCache.getOrFetchModel<
      pb_char.CharacterConnection,
      CharacterConnection
    >(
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
    return SwrCache.getOrFetchModel<pb_staff.StaffConnection, StaffConnection>(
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
    return SwrCache.getOrFetchModel<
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
    final key = 'v1:reviews:$mediaId:$page';
    _reviewCacheKeys.putIfAbsent(mediaId, () => <String>{}).add(key);
    return SwrCache.getOrFetchModel<
      pb_review.ReviewConnection,
      ReviewConnection
    >(
      namespace: CacheNamespace.mediaDetails,
      key: key,
      singleflightKey: 'mediaReviews:$mediaId:$page',
      decoder: pb_review.ReviewConnection.fromBuffer,
      fromProto: ReviewConnection.fromProto,
      toProto: (r) => r.toProto(),
      fetcher: (token) => MediaApi.fetchMediaReviews(
        FetchMediaReviewsRequest(mediaId: mediaId, page: page, perPage: 25),
        token,
      ),
      forceRefresh: forceRefresh,
      clearHook: _clearHook,
    );
  }

  static bool _applyReviewRating(
    List<pb_review.ReviewNode> nodes,
    ReviewNode updated,
  ) {
    var changed = false;
    for (final node in nodes) {
      if (node.id == updated.id) {
        node
          ..rating = updated.rating
          ..ratingAmount = updated.ratingAmount
          ..userRating = updated.userRating.toProto();
        changed = true;
      }
    }
    return changed;
  }

  static Future<void> _patchCachedReview(
    ReviewNode updated, {
    int? mediaId,
  }) async {
    if (mediaId != null) {
      await CacheStore.instance.patchProto<pb_media.Media>(
        CacheNamespace.mediaDetails,
        _mediaKey(mediaId),
        pb_media.Media.fromBuffer,
        (current) {
          if (!current.hasReviews()) return null;
          final next = current.deepCopy();
          return _applyReviewRating(next.reviews.nodes, updated) ? next : null;
        },
      );
    }

    final reviewKeys = mediaId != null
        ? (_reviewCacheKeys[mediaId] ?? const <String>{})
        : _reviewCacheKeys.values.expand((keys) => keys);
    for (final key in reviewKeys) {
      await CacheStore.instance.patchProto<pb_review.ReviewConnection>(
        CacheNamespace.mediaDetails,
        key,
        pb_review.ReviewConnection.fromBuffer,
        (current) {
          final next = current.deepCopy();
          return _applyReviewRating(next.nodes, updated) ? next : null;
        },
      );
    }
  }

  /// Rates a review on AniList and patches cached review vote fields.
  static Future<ReviewNode> rateReview(
    int reviewId,
    ReviewUserRating rating, {
    int? mediaId,
  }) async {
    final token = await AuthService.getRawToken() ?? '';
    final ReviewNode updated;
    if (rateReviewOverride != null) {
      updated = await rateReviewOverride!(reviewId, rating, token);
    } else {
      final req = RateReviewRequest(
        reviewId: reviewId,
        rating: rating.toProto(),
      );
      updated = await MediaApi.rateReview(req, token);
    }
    await _patchCachedReview(updated, mediaId: mediaId);
    return updated;
  }

  /// Fetches media activities pagination results with 5-minute caching.
  static Future<ListActivityConnection> getActivities(
    int mediaId,
    int page, {
    bool forceRefresh = false,
  }) {
    final key = 'v1:media_act:$mediaId:$page';
    ActivityService.trackMediaActivityCacheKey(key);
    return SwrCache.getOrFetchModel<
      FetchMediaActivitiesResponse,
      ListActivityConnection
    >(
      namespace: CacheNamespace.activities,
      key: key,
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
    return SwrCache.getOrFetchModel<pb_studio.Studio, Studio>(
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

    var becameUnfavourited = false;
    await CacheStore.instance.patchProto(
      CacheNamespace.studio,
      _studioKey(studioId, 1),
      pb_studio.Studio.fromBuffer,
      (pbCurrent) {
        final current = Studio.fromProto(pbCurrent);
        final wasFav = current.isFavourite ?? false;
        becameUnfavourited = wasFav;
        final count = current.favourites ?? 0;
        return current
            .copyWith(
              isFavourite: !wasFav,
              favourites: !wasFav ? count + 1 : (count > 0 ? count - 1 : 0),
            )
            .toProto();
      },
    );
    if (becameUnfavourited) {
      await UserService.removeFromCachedViewerFavourites(studioId: studioId);
    }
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
    return SwrCache.getOrFetchModel<pb_staff.Staff, Staff>(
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

    var becameUnfavourited = false;
    await CacheStore.instance.patchProto(
      CacheNamespace.staff,
      _staffKey(staffId, 1, 1),
      pb_staff.Staff.fromBuffer,
      (pbCurrent) {
        final current = Staff.fromProto(pbCurrent);
        final wasFav = current.isFavourite ?? false;
        becameUnfavourited = wasFav;
        final count = current.favourites ?? 0;
        return current
            .copyWith(
              isFavourite: !wasFav,
              favourites: !wasFav ? count + 1 : (count > 0 ? count - 1 : 0),
            )
            .toProto();
      },
    );
    if (becameUnfavourited) {
      await UserService.removeFromCachedViewerFavourites(staffId: staffId);
    }
  }
}

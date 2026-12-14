import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/media/media.dart';

import '../proto/api.pb.dart';
import 'ffi_core.dart';

/// API class for media-related operations
class MediaApi {
  /// Fetches full media details by using a media ID
  static Future<Media> fetchMediaDetails(
    FetchMediaDetailsRequest request,
    String token,
  ) async {
    final response = await FfiCore.callProto(
      'FetchMediaDetails',
      request,
      token,
      FetchMediaDetailsResponse.fromBuffer,
      (r) => r.error,
    );
    return Media.fromProto(response.media);
  }

  /// Fetches media characters
  static Future<CharacterConnection> fetchMediaCharacters(
    FetchMediaCharactersRequest request,
    String token,
  ) async {
    final response = await FfiCore.callProto(
      'FetchMediaCharacters',
      request,
      token,
      FetchMediaCharactersResponse.fromBuffer,
      (r) => r.error,
    );
    return CharacterConnection.fromProto(response.media.characters);
  }

  /// Fetches media staff
  static Future<StaffConnection> fetchMediaStaff(
    FetchMediaStaffRequest request,
    String token,
  ) async {
    final response = await FfiCore.callProto(
      'FetchMediaStaff',
      request,
      token,
      FetchMediaStaffResponse.fromBuffer,
      (r) => r.error,
    );
    return StaffConnection.fromProto(response.media.staff);
  }

  /// Fetches media recommendations
  static Future<RecommendationConnection> fetchMediaRecommendations(
    FetchMediaRecommendationsRequest request,
    String token,
  ) async {
    final response = await FfiCore.callProto(
      'FetchMediaRecommendations',
      request,
      token,
      FetchMediaRecommendationsResponse.fromBuffer,
      (r) => r.error,
    );
    return RecommendationConnection.fromProto(response.media.recommendations);
  }

  /// Fetches media reviews
  static Future<ReviewConnection> fetchMediaReviews(
    FetchMediaReviewsRequest request,
    String token,
  ) async {
    final response = await FfiCore.callProto(
      'FetchMediaReviews',
      request,
      token,
      FetchMediaReviewsResponse.fromBuffer,
      (r) => r.error,
    );
    return ReviewConnection.fromProto(response.media.reviews);
  }

  /// Toggles the favourite status of an anime
  static Future<ToggleFavouriteAnimeResponse> toggleFavouriteAnime(
    ToggleFavouriteAnimeRequest request,
    String token,
  ) {
    return FfiCore.callProto(
      'ToggleFavouriteAnime',
      request,
      token,
      ToggleFavouriteAnimeResponse.fromBuffer,
      (r) => r.error,
    );
  }

  /// Toggles the favourite status of a manga.
  static Future<ToggleFavouriteMangaResponse> toggleFavouriteManga(
    ToggleFavouriteMangaRequest request,
    String token,
  ) {
    return FfiCore.callProto(
      'ToggleFavouriteManga',
      request,
      token,
      ToggleFavouriteMangaResponse.fromBuffer,
      (r) => r.error,
    );
  }

  /// Toggles the like status of an activity
  static Future<ToggleActivityLikeResponse> toggleActivityLike(
    ToggleActivityLikeRequest request,
    String token,
  ) {
    return FfiCore.callProto(
      'ToggleActivityLike',
      request,
      token,
      ToggleActivityLikeResponse.fromBuffer,
      (r) => r.error,
    );
  }

  /// Rates a media review.
  static Future<ReviewNode> rateReview(
    RateReviewRequest request,
    String token,
  ) async {
    final response = await FfiCore.callProto(
      'RateReview',
      request,
      token,
      RateReviewResponse.fromBuffer,
      (r) => r.error,
    );
    return ReviewNode.fromProto(response.review);
  }

  /// Fetches paginated recent activities for a media ID.
  static Future<ListActivityConnection> fetchMediaActivities(
    FetchMediaActivitiesRequest request,
    String token,
  ) async {
    final response = await FfiCore.callProto(
      'FetchMediaActivities',
      request,
      token,
      FetchMediaActivitiesResponse.fromBuffer,
      (r) => r.error,
    );
    return ListActivityConnection(
      pageInfo: PageInfo.fromProto(response.pageInfo),
      nodes: response.activities.map(ListActivity.fromProto).toList(),
    );
  }

  /// Fetches details of a studio by its ID.
  static Future<Studio> fetchStudioDetails(
    FetchStudioDetailsRequest request,
    String token,
  ) async {
    final response = await FfiCore.callProto(
      'FetchStudioDetails',
      request,
      token,
      FetchStudioDetailsResponse.fromBuffer,
      (r) => r.error,
    );
    return Studio.fromProto(response.studio);
  }

  /// Toggles the favourite status of a studio.
  static Future<ToggleFavouriteStudioResponse> toggleFavouriteStudio(
    ToggleFavouriteStudioRequest request,
    String token,
  ) {
    return FfiCore.callProto(
      'ToggleFavouriteStudio',
      request,
      token,
      ToggleFavouriteStudioResponse.fromBuffer,
      (r) => r.error,
    );
  }

  /// Fetches details of a staff member by its ID.
  static Future<Staff> fetchStaffDetails(
    FetchStaffDetailsRequest request,
    String token,
  ) async {
    final response = await FfiCore.callProto(
      'FetchStaffDetails',
      request,
      token,
      FetchStaffDetailsResponse.fromBuffer,
      (r) => r.error,
    );
    return Staff.fromProto(response.staff);
  }

  /// Toggles the favourite status of a staff member.
  static Future<ToggleFavouriteStaffResponse> toggleFavouriteStaff(
    ToggleFavouriteStaffRequest request,
    String token,
  ) {
    return FfiCore.callProto(
      'ToggleFavouriteStaff',
      request,
      token,
      ToggleFavouriteStaffResponse.fromBuffer,
      (r) => r.error,
    );
  }
}

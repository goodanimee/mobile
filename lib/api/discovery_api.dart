import 'package:goodanime/models/discovery/discovery.dart';
import '../proto/api.pb.dart';
import 'ffi_core.dart';

/// API client for the Home Discovery & Stories aggregate feed.
class DiscoveryApi {
  /// Fetches the raw Home Discovery protobuf response from the Go backend.
  static Future<GetHomeDiscoveryResponse> getHomeDiscoveryResponse({
    required int airingAtGreater,
    required int airingAtLesser,
    required String nextSeason,
    required int nextSeasonYear,
    String currentSeason = '',
    int currentSeasonYear = 0,
    int mangaStartDateGreater = 0,
    int mangaStartDateLesser = 0,
    int mangaEndDateGreater = 0,
    int viewerId = 0,
    bool isAdult = false,
    required int storiesMinCreatedAt,
    List<int> airingMediaIds = const <int>[],
    required String token,
  }) async {
    final request = GetHomeDiscoveryRequest(
      airingAtGreater: airingAtGreater,
      airingAtLesser: airingAtLesser,
      nextSeason: nextSeason,
      nextSeasonYear: nextSeasonYear,
      currentSeason: currentSeason,
      currentSeasonYear: currentSeasonYear,
      mangaStartDateGreater: mangaStartDateGreater,
      mangaStartDateLesser: mangaStartDateLesser,
      mangaEndDateGreater: mangaEndDateGreater,
      viewerId: viewerId,
      isAdult: isAdult,
      storiesMinCreatedAt: storiesMinCreatedAt,
      airingMediaIds: airingMediaIds,
    );
    final bytes = await FfiCore.executeProtoCall(
      'GetHomeDiscovery',
      request.writeToBuffer(),
      token,
    );
    final response = GetHomeDiscoveryResponse.fromBuffer(bytes);
    FfiCore.throwIfError(response.error);
    return response;
  }

  /// Fetches the Home Discovery payload from the Go backend.
  static Future<HomeDiscoveryData> getHomeDiscovery({
    required int airingAtGreater,
    required int airingAtLesser,
    required String nextSeason,
    required int nextSeasonYear,
    String currentSeason = '',
    int currentSeasonYear = 0,
    int mangaStartDateGreater = 0,
    int mangaStartDateLesser = 0,
    int mangaEndDateGreater = 0,
    int viewerId = 0,
    bool isAdult = false,
    required int storiesMinCreatedAt,
    List<int> airingMediaIds = const <int>[],
    required String token,
  }) async {
    final response = await getHomeDiscoveryResponse(
      airingAtGreater: airingAtGreater,
      airingAtLesser: airingAtLesser,
      nextSeason: nextSeason,
      nextSeasonYear: nextSeasonYear,
      currentSeason: currentSeason,
      currentSeasonYear: currentSeasonYear,
      mangaStartDateGreater: mangaStartDateGreater,
      mangaStartDateLesser: mangaStartDateLesser,
      mangaEndDateGreater: mangaEndDateGreater,
      viewerId: viewerId,
      isAdult: isAdult,
      storiesMinCreatedAt: storiesMinCreatedAt,
      airingMediaIds: airingMediaIds,
      token: token,
    );
    return HomeDiscoveryData.fromProto(response);
  }

  /// Fetches the raw protobuf response for a discovery carousel section page.
  static Future<GetDiscoverySectionPageResponse>
  getDiscoverySectionPageResponse({
    required String section,
    required int page,
    int perPage = 15,
    String nextSeason = '',
    int nextSeasonYear = 0,
    String currentSeason = '',
    int currentSeasonYear = 0,
    int startDateGreater = 0,
    int startDateLesser = 0,
    int endDateGreater = 0,
    bool isAdult = false,
    required String token,
  }) async {
    final request = GetDiscoverySectionPageRequest(
      section: section,
      page: page,
      perPage: perPage,
      nextSeason: nextSeason,
      nextSeasonYear: nextSeasonYear,
      currentSeason: currentSeason,
      currentSeasonYear: currentSeasonYear,
      startDateGreater: startDateGreater,
      startDateLesser: startDateLesser,
      endDateGreater: endDateGreater,
      isAdult: isAdult,
    );
    final bytes = await FfiCore.executeProtoCall(
      'GetDiscoverySectionPage',
      request.writeToBuffer(),
      token,
    );
    final response = GetDiscoverySectionPageResponse.fromBuffer(bytes);
    FfiCore.throwIfError(response.error);
    return response;
  }

  /// Fetches a subsequent page for a single discovery carousel section.
  static Future<DiscoverySectionPageResult> getDiscoverySectionPage({
    required String section,
    required int page,
    int perPage = 15,
    String nextSeason = '',
    int nextSeasonYear = 0,
    String currentSeason = '',
    int currentSeasonYear = 0,
    int startDateGreater = 0,
    int startDateLesser = 0,
    int endDateGreater = 0,
    bool isAdult = false,
    required String token,
  }) async {
    final response = await getDiscoverySectionPageResponse(
      section: section,
      page: page,
      perPage: perPage,
      nextSeason: nextSeason,
      nextSeasonYear: nextSeasonYear,
      currentSeason: currentSeason,
      currentSeasonYear: currentSeasonYear,
      startDateGreater: startDateGreater,
      startDateLesser: startDateLesser,
      endDateGreater: endDateGreater,
      isAdult: isAdult,
      token: token,
    );
    return DiscoverySectionPageResult.fromProto(response);
  }
}

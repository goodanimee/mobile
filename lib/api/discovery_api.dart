import '../models/home_discovery.dart';
import '../proto/api.pb.dart';
import 'ffi_core.dart';

/// API client for the Home Discovery & Stories aggregate feed.
class DiscoveryApi {
  /// Fetches the Home Discovery payload from the Go backend.
  static Future<HomeDiscoveryData> getHomeDiscovery({
    required int airingAtGreater,
    required int airingAtLesser,
    required String nextSeason,
    required int nextSeasonYear,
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
    if (response.error.isNotEmpty) throw Exception(response.error);
    return HomeDiscoveryData.fromProto(response);
  }

  /// Fetches a subsequent page for a single discovery carousel section.
  static Future<DiscoverySectionPageResult> getDiscoverySectionPage({
    required String section,
    required int page,
    int perPage = 15,
    String nextSeason = '',
    int nextSeasonYear = 0,
    bool isAdult = false,
    required String token,
  }) async {
    final request = GetDiscoverySectionPageRequest(
      section: section,
      page: page,
      perPage: perPage,
      nextSeason: nextSeason,
      nextSeasonYear: nextSeasonYear,
      isAdult: isAdult,
    );
    final bytes = await FfiCore.executeProtoCall(
      'GetDiscoverySectionPage',
      request.writeToBuffer(),
      token,
    );
    final response = GetDiscoverySectionPageResponse.fromBuffer(bytes);
    if (response.error.isNotEmpty) throw Exception(response.error);
    return DiscoverySectionPageResult.fromProto(response);
  }
}

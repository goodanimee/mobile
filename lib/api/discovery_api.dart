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
    required String token,
  }) async {
    final request = GetHomeDiscoveryRequest(
      airingAtGreater: airingAtGreater,
      airingAtLesser: airingAtLesser,
      nextSeason: nextSeason,
      nextSeasonYear: nextSeasonYear,
      isAdult: isAdult,
      storiesMinCreatedAt: storiesMinCreatedAt,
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
}

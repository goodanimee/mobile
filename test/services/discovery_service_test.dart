import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/services/discovery_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('DiscoveryService seen story persistence', () {
    test('returns empty map when SharedPreferences has no entry', () async {
      final seen = await DiscoveryService.getSeenStoryActivityIds();
      expect(seen, isEmpty);
    });

    test(
      'hydrates valid positive entries and filters out invalid keys or values',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{
          DiscoveryService.keySeenStoryActivityIds:
              jsonEncode(<String, Object?>{
                '10': 5001,
                '25': 7200,
                '0': 999,
                '-4': 888,
                'abc': 777,
                '30': 0,
                '31': -10,
                '32': 'not_an_int',
              }),
        });

        final seen = await DiscoveryService.getSeenStoryActivityIds();
        expect(seen, <int, int>{10: 5001, 25: 7200});
      },
    );

    test('recovers gracefully from corrupt or non-map JSON', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        DiscoveryService.keySeenStoryActivityIds: '{not-valid-json',
      });
      expect(await DiscoveryService.getSeenStoryActivityIds(), isEmpty);

      SharedPreferences.setMockInitialValues(<String, Object>{
        DiscoveryService.keySeenStoryActivityIds: '[1, 2, 3]',
      });
      expect(await DiscoveryService.getSeenStoryActivityIds(), isEmpty);
    });

    test(
      'markStorySeen maintains a monotonic high-water mark per user and ignores non-positive IDs',
      () async {
        final afterFirst = await DiscoveryService.markStorySeen(
          userId: 42,
          activityId: 1000,
        );
        expect(afterFirst, <int, int>{42: 1000});

        final afterOlder = await DiscoveryService.markStorySeen(
          userId: 42,
          activityId: 950,
        );
        expect(afterOlder, <int, int>{42: 1000});

        final afterNewer = await DiscoveryService.markStorySeen(
          userId: 42,
          activityId: 1200,
        );
        expect(afterNewer, <int, int>{42: 1200});

        await DiscoveryService.markStorySeen(userId: 99, activityId: 300);
        await DiscoveryService.markStorySeen(userId: 0, activityId: 500);
        await DiscoveryService.markStorySeen(userId: 99, activityId: -1);

        final persisted = await DiscoveryService.getSeenStoryActivityIds();
        expect(persisted, <int, int>{42: 1200, 99: 300});
      },
    );

    test('clearSeenStoryActivityIds removes persisted seen state', () async {
      await DiscoveryService.markStorySeen(userId: 7, activityId: 888);
      expect(await DiscoveryService.getSeenStoryActivityIds(), isNotEmpty);

      await DiscoveryService.clearSeenStoryActivityIds();
      expect(await DiscoveryService.getSeenStoryActivityIds(), isEmpty);
    });
  });
}

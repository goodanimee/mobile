import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/services/update_service.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    UpdateService.resetForTesting();
  });

  tearDown(UpdateService.resetForTesting);

  group('UpdateService', () {
    test('getCurrentVersion caches non-empty version', () async {
      var calls = 0;
      UpdateService.currentVersionOverride = () async {
        calls++;
        return '0.11.0';
      };

      expect(await UpdateService.getCurrentVersion(), equals('0.11.0'));
      expect(await UpdateService.getCurrentVersion(), equals('0.11.0'));
      expect(calls, equals(1));
    });

    test(
      'checkForUpdate sets availableUpdate even when skipped tag matches',
      () async {
        UpdateService.currentVersionOverride = () async => '0.11.0';
        await UpdateService.skipRelease('v0.12.0');
        UpdateService.httpGetOverride = (uri, {headers}) async {
          return http.Response(
            jsonEncode({
              'tag_name': 'v0.12.0',
              'html_url': 'https://example.com/release',
            }),
            200,
          );
        };

        final result = await UpdateService.checkForUpdate();

        expect(result, isNull);
        expect(UpdateService.availableUpdate.value?.tagName, equals('v0.12.0'));
      },
    );

    test('checkForUpdate clears availableUpdate when up to date', () async {
      UpdateService.currentVersionOverride = () async => '0.12.0';
      UpdateService.availableUpdate.value = const ReleaseInfo(
        tagName: 'v0.12.0',
        htmlUrl: 'https://example.com/release',
      );
      UpdateService.httpGetOverride = (uri, {headers}) async {
        return http.Response(
          jsonEncode({
            'tag_name': 'v0.12.0',
            'html_url': 'https://example.com/release',
          }),
          200,
        );
      };

      final result = await UpdateService.checkForUpdate();

      expect(result, isNull);
      expect(UpdateService.availableUpdate.value, isNull);
    });
  });
}

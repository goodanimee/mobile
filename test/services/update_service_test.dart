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

    test(
      'checkForUpdateManually bypasses throttle and skipped tag when update available',
      () async {
        SharedPreferences.setMockInitialValues({
          'update_last_check_at': DateTime.now().millisecondsSinceEpoch,
          'update_skipped_tag': 'v0.12.0',
        });
        UpdateService.currentVersionOverride = () async => '0.11.0';
        UpdateService.httpGetOverride = (uri, {headers}) async {
          return http.Response(
            jsonEncode({
              'tag_name': 'v0.12.0',
              'html_url': 'https://example.com/release',
            }),
            200,
          );
        };

        final result = await UpdateService.checkForUpdateManually();

        expect(result.status, equals(UpdateCheckStatus.updateAvailable));
        expect(result.release?.tagName, equals('v0.12.0'));
        expect(UpdateService.availableUpdate.value?.tagName, equals('v0.12.0'));
        expect(UpdateService.latestCheckedVersion.value, equals('0.12.0'));
      },
    );

    test(
      'checkForUpdateManually clears availableUpdate and sets latestCheckedVersion when up to date',
      () async {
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

        final result = await UpdateService.checkForUpdateManually();

        expect(result.status, equals(UpdateCheckStatus.upToDate));
        expect(result.release, isNull);
        expect(UpdateService.availableUpdate.value, isNull);
        expect(UpdateService.latestCheckedVersion.value, equals('0.12.0'));
      },
    );

    test(
      'checkForUpdateManually returns failed on HTTP error or exception without clearing cached state',
      () async {
        const cachedRelease = ReleaseInfo(
          tagName: 'v0.12.0',
          htmlUrl: 'https://example.com/release',
        );
        UpdateService.availableUpdate.value = cachedRelease;
        UpdateService.latestCheckedVersion.value = '0.12.0';
        UpdateService.currentVersionOverride = () async => '0.11.0';
        UpdateService.httpGetOverride = (uri, {headers}) async {
          return http.Response('Server error', 500);
        };

        final httpErrorResult = await UpdateService.checkForUpdateManually();

        expect(httpErrorResult.status, equals(UpdateCheckStatus.failed));
        expect(UpdateService.availableUpdate.value, equals(cachedRelease));
        expect(UpdateService.latestCheckedVersion.value, equals('0.12.0'));

        UpdateService.httpGetOverride = (uri, {headers}) async {
          throw Exception('Network unreachable');
        };

        final exceptionResult = await UpdateService.checkForUpdateManually();

        expect(exceptionResult.status, equals(UpdateCheckStatus.failed));
        expect(UpdateService.availableUpdate.value, equals(cachedRelease));
        expect(UpdateService.latestCheckedVersion.value, equals('0.12.0'));
      },
    );

    test(
      'failed checkForUpdateManually does not write update_last_check_at so subsequent checkForUpdate still runs',
      () async {
        UpdateService.currentVersionOverride = () async => '0.11.0';
        UpdateService.httpGetOverride = (uri, {headers}) async {
          return http.Response('Server error', 500);
        };

        final failedResult = await UpdateService.checkForUpdateManually();
        expect(failedResult.status, equals(UpdateCheckStatus.failed));

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getInt('update_last_check_at'), isNull);

        var checkForUpdateCalls = 0;
        UpdateService.httpGetOverride = (uri, {headers}) async {
          checkForUpdateCalls++;
          return http.Response(
            jsonEncode({
              'tag_name': 'v0.12.0',
              'html_url': 'https://example.com/release',
            }),
            200,
          );
        };

        final automaticResult = await UpdateService.checkForUpdate();
        expect(checkForUpdateCalls, equals(1));
        expect(automaticResult?.tagName, equals('v0.12.0'));
        expect(prefs.getInt('update_last_check_at'), isNotNull);
      },
    );
  });
}

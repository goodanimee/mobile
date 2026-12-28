import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/api/ffi_core.dart';
import 'package:goodanime/components/feedback/error_view.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/notification/app_notification.dart';
import 'package:goodanime/services/app_settings_service.dart';
import 'package:goodanime/services/auth_service.dart';
import 'package:goodanime/services/cache/rate_limit.dart';
import 'package:goodanime/services/diagnostics/diagnostics.dart';
import 'package:goodanime/services/floating_notification_service.dart';
import 'package:goodanime/services/notification_platform.dart';
import 'package:goodanime/services/notification_poll_service.dart';
import 'package:goodanime/services/update_service.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:protobuf/protobuf.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SecretProtoRequest extends GeneratedMessage {
  @override
  BuilderInfo get info_ => BuilderInfo('SecretRequest');

  @override
  GeneratedMessage createEmptyInstance() => _SecretProtoRequest();

  @override
  GeneratedMessage clone() => _SecretProtoRequest();

  @override
  Uint8List writeToBuffer() => Uint8List(0);

  @override
  Object? toProto3Json({
    TypeRegistry typeRegistry = const TypeRegistry.empty(),
  }) => {
    'userId': 7,
    'access_token': 'super-secret-token',
    'password': 'super-secret-password',
    'about': 'private bio',
    'notes': 'private note',
    'message': 'private dm',
    'text': 'private draft',
    'note': 'Authorization Bearer raw-jwt-value',
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    DiagnosticsContext.resetForTesting();
    LogService.resetForTesting();
    FfiCore.resetTelemetryOverridesForTesting();
    UpdateService.resetForTesting();
    AppSettingsService.resetForTesting();
    NotificationPlatform.resetForTesting();
    NotificationPollService.resetForTesting();
    RateLimitGuard.resetForTesting();

    tempDir = await Directory.systemTemp.createTemp('goodanime_api_diag_');
    LogService.directoryProviderOverride = () async => tempDir;
    LogService.clock = () => DateTime.utc(2026, 12, 23, 12);
    NotificationPollService.clock = () => DateTime.utc(2026, 12, 23, 12);
    await LogService.init();
  });

  tearDown(() async {
    await LogService.flush();
    FfiCore.resetTelemetryOverridesForTesting();
    UpdateService.resetForTesting();
    AppSettingsService.resetForTesting();
    NotificationPlatform.resetForTesting();
    NotificationPollService.resetForTesting();
    RateLimitGuard.resetForTesting();
    DiagnosticsContext.resetForTesting();
    LogService.resetForTesting();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  Future<List<LogEntry>> readEntries() async {
    await LogService.flush();
    final dir = Directory(
      '${tempDir.path}${Platform.pathSeparator}diagnostics_logs',
    );
    if (!await dir.exists()) return const [];
    final files = await dir
        .list()
        .where((e) => e is File && e.path.endsWith('.jsonl'))
        .cast<File>()
        .toList();
    files.sort((a, b) => a.path.compareTo(b.path));
    final entries = <LogEntry>[];
    for (final file in files) {
      entries.addAll(
        (await file.readAsLines()).map(LogEntry.tryParse).whereType<LogEntry>(),
      );
    }
    return entries;
  }

  group('FfiCore telemetry logging', () {
    test(
      'callProto logs request, responseBytes, quota, and separate HTTP entries',
      () async {
        final rawBytes = Uint8List.fromList([1, 2, 3, 4, 5]);
        FfiCore.executeProtoCallOverride = (fn, reqBytes, token) async =>
            rawBytes;
        FfiCore.rateLimitRemainingOverride = () => 84;
        FfiCore.drainHttpTelemetryOverride = () => [
          {
            'tsMs': 1700000000000,
            'operation': 'MediaListCollection',
            'httpStatus': 200,
            'durationMs': 112,
            'responseBytes': 512,
            'rateLimitLimit': '90',
            'rateLimitRemaining': '84',
            'rateLimitReset': '1700000060',
          },
        ];

        final result = await FfiCore.callProto<String>(
          'FetchMediaList',
          _SecretProtoRequest(),
          'bearer-token-should-not-appear',
          (bytes) => 'decoded:${bytes.length}',
          (_) => '',
        );

        expect(result, 'decoded:5');

        final entries = await readEntries();
        expect(entries.length, 2);

        final httpEntry = entries[0];
        expect(httpEntry.level, LogLevel.info);
        expect(httpEntry.category, LogCategory.api);
        expect(httpEntry.event, 'http:MediaListCollection');
        expect(httpEntry.durationMs, 112);
        expect(httpEntry.breadcrumbs, isNull);
        expect(httpEntry.data?['httpStatus'], 200);
        expect(httpEntry.data?.containsKey('tsMs'), isFalse);
        expect(httpEntry.data?.containsKey('responseBytes'), isFalse);
        expect(httpEntry.data?['rateLimitLimit'], '90');
        expect(httpEntry.data?['rateLimitRemaining'], '84');
        expect(httpEntry.data?['rateLimitReset'], '1700000060');

        final entry = entries[1];
        expect(entry.level, LogLevel.info);
        expect(entry.category, LogCategory.api);
        expect(entry.event, 'FetchMediaList');
        expect(entry.durationMs, isNotNull);
        expect(entry.breadcrumbs, isNull);
        expect(entry.data?['responseBytes'], 5);
        expect(entry.data?.containsKey('rateLimitRemaining'), isFalse);
        expect(entry.data?.containsKey('httpEvents'), isFalse);
        final req = entry.data?['request'] as Map<String, dynamic>;
        expect(req['userId'], 7);
        expect(req['access_token'], '[REDACTED]');
        expect(req['password'], '[REDACTED]');
        expect(req['about'], '[REDACTED_TEXT]');
        expect(req['notes'], '[REDACTED_TEXT]');
        expect(req['message'], '[REDACTED_TEXT]');
        expect(req['text'], '[REDACTED_TEXT]');
        expect(req['note'], 'Authorization Bearer [REDACTED]');
      },
    );

    test(
      'callToken logs RateLimitException as warn and preserves exception',
      () async {
        FfiCore.executeTokenCallOverride = (fn, token) async => Uint8List(0);
        FfiCore.drainHttpTelemetryOverride = () => [
          {
            'tsMs': 1700000000001,
            'operation': 'Viewer',
            'httpStatus': 429,
            'durationMs': 45,
            'retryAfter': '42',
            'cooldownBlocked': true,
          },
        ];

        await expectLater(
          FfiCore.callToken<String>(
            'FetchViewer',
            'tok',
            (_) => 'ok',
            (_) => 'RATE_LIMITED:42',
          ),
          throwsA(
            isA<RateLimitException>().having(
              (e) => e.retryAfterSeconds,
              'retryAfterSeconds',
              42,
            ),
          ),
        );

        final entries = await readEntries();
        expect(entries.length, 2);

        final httpEntry = entries[0];
        expect(httpEntry.level, LogLevel.warn);
        expect(httpEntry.event, 'http:Viewer');
        expect(httpEntry.data?['httpStatus'], 429);
        expect(httpEntry.data?['retryAfter'], '42');
        expect(httpEntry.data?['cooldownBlocked'], isTrue);

        final entry = entries[1];
        expect(entry.level, LogLevel.warn);
        expect(entry.category, LogCategory.api);
        expect(entry.event, 'FetchViewer');
        expect(entry.data?['retryAfterSeconds'], 42);
        expect(entry.data?.containsKey('httpEvents'), isFalse);
      },
    );

    test('callToken logs unexpected errors as error and rethrows', () async {
      FfiCore.executeTokenCallOverride = (fn, token) async =>
          throw StateError('boom');

      await expectLater(
        FfiCore.callToken<String>('FetchViewer', 'tok', (_) => 'ok', (_) => ''),
        throwsA(isA<StateError>()),
      );

      final entry = (await readEntries()).single;
      expect(entry.level, LogLevel.error);
      expect(entry.category, LogCategory.api);
      expect(entry.event, 'FetchViewer');
      expect(entry.data?['errorStage'], 'ffi');
      expect(entry.data?['stack'], isNotNull);
      expect(entry.error, contains('boom'));
    });

    test('logs errorStage for decode/backend and special Go events', () async {
      FfiCore.executeTokenCallOverride = (fn, token) async => Uint8List(0);
      FfiCore.drainHttpTelemetryOverride = () => [
        {'tsMs': 1, 'operation': 'telemetry_overflow', 'droppedCount': 7},
        {
          'tsMs': 2,
          'operation': 'ffi_panic',
          'cooldownSeconds': 30,
          'networkError': 'panic: boom',
        },
      ];

      await expectLater(
        FfiCore.callToken<String>(
          'DecodeFail',
          'tok',
          (_) => throw const FormatException('bad proto'),
          (_) => '',
        ),
        throwsA(isA<FormatException>()),
      );

      FfiCore.drainHttpTelemetryOverride = null;
      await expectLater(
        FfiCore.callToken<String>(
          'BackendFail',
          'tok',
          (_) => 'ok',
          (_) => 'server exploded',
        ),
        throwsA(isA<Exception>()),
      );

      final entries = await readEntries();
      final overflow = entries.firstWhere(
        (e) => e.event == 'http:telemetry_overflow',
      );
      expect(overflow.level, LogLevel.warn);
      expect(overflow.data?['droppedCount'], 7);

      final panic = entries.firstWhere((e) => e.event == 'http:ffi_panic');
      expect(panic.level, LogLevel.error);
      expect(panic.data?['cooldownSeconds'], 30);

      final decodeFail = entries.firstWhere((e) => e.event == 'DecodeFail');
      expect(decodeFail.data?['errorStage'], 'decode');

      final backendFail = entries.firstWhere((e) => e.event == 'BackendFail');
      expect(backendFail.data?['errorStage'], 'backend');
    });
  });

  group('UI and rate-limit failure logging', () {
    test('ui_toast logs error and warning tones only', () async {
      FloatingNotificationService.resetForTesting();
      FloatingNotificationService.showToast('just info');
      FloatingNotificationService.showToast(
        'warn msg',
        tone: FloatingToastTone.warning,
      );
      FloatingNotificationService.showToast(
        'err msg',
        tone: FloatingToastTone.error,
      );

      final entries = await readEntries();
      expect(entries.length, 2);
      expect(entries[0].level, LogLevel.warn);
      expect(entries[0].event, 'ui_toast');
      expect(entries[0].error, 'warn msg');
      expect(entries[1].level, LogLevel.error);
      expect(entries[1].error, 'err msg');
    });

    testWidgets('AppErrorView logs once per distinct message', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: AppErrorView(message: 'first err')),
      );
      await tester.pumpWidget(
        const MaterialApp(home: AppErrorView(message: 'first err')),
      );
      await tester.pumpWidget(
        const MaterialApp(home: AppErrorView(message: 'second err')),
      );

      final entries = await tester.runAsync(readEntries);
      final errorViews = entries!
          .where((e) => e.event == 'ui_error_view')
          .map((e) => e.error)
          .toList();
      expect(errorViews, ['first err', 'second err']);
    });

    test('RateLimitGuard throttles skip logs to once per 60s', () async {
      RateLimitGuard.remainingQuotaProvider = () => 5;
      expect(RateLimitGuard.canRunBackgroundRefresh(), isFalse);
      expect(RateLimitGuard.canRunBackgroundRefresh(), isFalse);

      LogService.clock = () => DateTime.utc(2026, 12, 23, 12, 1, 5);
      RateLimitGuard.remainingQuotaProvider = () => 0;
      expect(RateLimitGuard.canRunNotificationCheck(), isFalse);

      final entries = await readEntries();
      expect(entries.length, 2);
      expect(entries[0].event, 'rate_limit_reserve_skip');
      expect(entries[0].data?['kind'], 'background');
      expect(entries[1].data?['kind'], 'notification');
    });
  });

  group('UpdateService logging', () {
    test('logs HTTP 200 and non-200 checks without altering results', () async {
      UpdateService.currentVersionOverride = () async => '0.12.0';
      UpdateService.httpGetOverride = (uri, {headers}) async => http.Response(
        jsonEncode({
          'tag_name': 'v0.13.0',
          'body': 'notes',
          'html_url': 'https://example.com',
        }),
        200,
      );

      final ok = await UpdateService.checkForUpdateManually();
      expect(ok.status, UpdateCheckStatus.updateAvailable);

      UpdateService.httpGetOverride = (uri, {headers}) async =>
          http.Response('rate limited', 403);
      final forbidden = await UpdateService.checkForUpdateManually();
      expect(forbidden.status, UpdateCheckStatus.failed);

      UpdateService.httpGetOverride = (uri, {headers}) async =>
          throw const SocketException('offline');
      final offline = await UpdateService.checkForUpdateManually();
      expect(offline.status, UpdateCheckStatus.failed);

      final entries = await readEntries();
      expect(entries.length, 3);
      expect(entries[0].level, LogLevel.info);
      expect(entries[0].event, 'GitHubReleaseCheck');
      expect(entries[0].data?['httpStatus'], 200);
      expect(entries[0].data?['latestTag'], 'v0.13.0');
      expect(entries[0].data?['status'], 'updateAvailable');

      expect(entries[1].level, LogLevel.warn);
      expect(entries[1].data?['httpStatus'], 403);
      expect(entries[1].error, 'HTTP 403');

      expect(entries[2].level, LogLevel.error);
      expect(entries[2].data?['httpStatus'], isNull);
      expect(entries[2].error, contains('offline'));
    });
  });

  group('NotificationPollService background logging', () {
    test(
      'logs single summary entry for background poll and error with stack',
      () async {
        await LogService.init(source: LogSource.background);
        SharedPreferences.setMockInitialValues({
          AppSettingsService.pushNotificationsEnabledPrefKey: true,
          NotificationPollService.lastSeenNotificationIdPrefKey: 1,
        });
        await AuthService.saveToken('test-token', expiresInSeconds: 86400);
        NotificationPlatform.showBackgroundNotificationsOverride = (_) async {};
        NotificationPlatform.completeBackgroundCheckOverride = () async {};
        RateLimitGuard.remainingQuotaProvider = () => 90;

        NotificationPollService.fetchLatestOverride =
            ({
              required page,
              required perPage,
              required typeIn,
              required resetNotificationCount,
              required token,
            }) async => const NotificationPage(
              pageInfo: PageInfo(currentPage: 1, hasNextPage: false),
              items: [
                AppNotification(
                  id: 2,
                  type: 'AIRING',
                  createdAt: 1700000000,
                  episode: 2,
                  contexts: ['Ep ', ' of '],
                  context: 'Ep 2',
                ),
              ],
            );

        await NotificationPollService.runBackgroundPoll();

        NotificationPollService.clock = () =>
            DateTime.utc(2026, 12, 23, 12, 30);
        NotificationPollService.fetchLatestOverride =
            ({
              required page,
              required perPage,
              required typeIn,
              required resetNotificationCount,
              required token,
            }) async => throw Exception('poll boom');
        await NotificationPollService.runBackgroundPoll();

        final entries = await readEntries();
        expect(entries.length, 2);
        expect(entries[0].source, LogSource.background);
        expect(entries[0].category, LogCategory.lifecycle);
        expect(entries[0].event, 'background_poll');
        expect(entries[0].data?['outcome'], 'ok');
        expect(entries[0].data?['newCount'], 1);
        expect(entries[0].durationMs, isNotNull);

        expect(entries[1].level, LogLevel.error);
        expect(entries[1].event, 'background_poll_error');
        expect(entries[1].data?['stack'], isNotNull);
        expect(entries[1].error, contains('poll boom'));
      },
    );

    test('flushes logs before signalling completeBackgroundCheck', () async {
      await LogService.init(source: LogSource.background);
      SharedPreferences.setMockInitialValues({
        AppSettingsService.pushNotificationsEnabledPrefKey: false,
      });

      var entriesVisibleAtComplete = 0;
      NotificationPlatform.completeBackgroundCheckOverride = () async {
        final file = File(
          '${tempDir.path}${Platform.pathSeparator}diagnostics_logs${Platform.pathSeparator}bg_20261223_12.jsonl',
        );
        if (await file.exists()) {
          entriesVisibleAtComplete = (await file.readAsLines())
              .map(LogEntry.tryParse)
              .whereType<LogEntry>()
              .length;
        }
      };

      await NotificationPollService.runBackgroundPoll();
      expect(entriesVisibleAtComplete, greaterThanOrEqualTo(1));
    });
  });
}

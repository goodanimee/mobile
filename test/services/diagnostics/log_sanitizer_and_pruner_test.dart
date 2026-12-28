import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/services/app_settings_service.dart';
import 'package:goodanime/services/cache/cache.dart';
import 'package:goodanime/services/diagnostics/diagnostics.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _CustomSecretObject {
  final String detail;

  const _CustomSecretObject(this.detail);

  @override
  String toString() => 'CustomObject(auth=Bearer $detail)';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    LogService.resetForTesting();
    CacheStore.instance.resetForTesting();
    AppSettingsService.resetForTesting();
    tempDir = await Directory.systemTemp.createTemp('goodanime_diag_prune_');
    LogService.directoryProviderOverride = () async => tempDir;
    CacheStore.instance.setCacheDirectoryForTesting(tempDir);
    AppSettingsService.clearDiskImageCacheOverride = () async {};
  });

  tearDown(() async {
    await LogService.flush();
    LogService.resetForTesting();
    CacheStore.instance.resetForTesting();
    AppSettingsService.resetForTesting();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  Directory logsDir() =>
      Directory('${tempDir.path}${Platform.pathSeparator}diagnostics_logs');

  group('LogSanitizer', () {
    test('redacts sensitive keys recursively in maps and lists', () {
      final sanitized = LogSanitizer.sanitizeMap({
        'Authorization': 'Bearer super-secret',
        'token': 'abc',
        'access_token': 'def',
        'accessToken': 'ghi',
        'PASSWORD': 'pw',
        'secret': 'shh',
        'Set-Cookie': 'sid=123',
        'clientSecret': 'cs',
        'x-api-key': 'k1',
        'apiKey': 'k2',
        'myAPIKey': 'k3',
        'authAPIToken': 'k4',
        'requestToken': 'keep-me',
        'nested': {
          'api_key': 'k3',
          'items': [
            {'authToken': 'tok', 'note': 'ok'},
            'header Bearer xyz987',
          ],
        },
        'count': 3,
        'ok': true,
      });

      expect(sanitized, {
        'Authorization': '[REDACTED]',
        'token': '[REDACTED]',
        'access_token': '[REDACTED]',
        'accessToken': '[REDACTED]',
        'PASSWORD': '[REDACTED]',
        'secret': '[REDACTED]',
        'Set-Cookie': '[REDACTED]',
        'clientSecret': '[REDACTED]',
        'x-api-key': '[REDACTED]',
        'apiKey': '[REDACTED]',
        'myAPIKey': '[REDACTED]',
        'authAPIToken': '[REDACTED]',
        'requestToken': 'keep-me',
        'nested': {
          'api_key': '[REDACTED]',
          'items': [
            {'authToken': '[REDACTED]', 'note': 'ok'},
            'header Bearer [REDACTED]',
          ],
        },
        'count': 3,
        'ok': true,
      });
    });

    test(
      'enforces stack, error, list, map, depth caps and user text redaction',
      () {
        final longStack = 's' * (LogSanitizer.maxStackLength + 20);
        final longError = 'e' * (LogSanitizer.maxErrorLength + 20);
        final longList = List<int>.generate(
          LogSanitizer.maxListItems + 5,
          (i) => i,
        );
        final wideMap = <String, dynamic>{
          for (var i = 0; i < LogSanitizer.maxMapKeys + 3; i++) 'k$i': i,
        };
        Map<String, dynamic> deep = {'leaf': 'ok'};
        for (var i = 0; i < LogSanitizer.maxDepth + 2; i++) {
          deep = {'nested': deep};
        }

        final sanitized = LogSanitizer.sanitizeMap({
          'stack': longStack,
          'error': longError,
          'items': longList,
          'wide': wideMap,
          'deep': deep,
          'about': 'private bio',
          'notes': 'private note',
          'message': 'private dm',
          'text': 'private draft',
          'public': 'keep',
        }, redactUserContent: true);

        expect(
          sanitized?['stack'],
          '${'s' * LogSanitizer.maxStackLength}...(truncated)',
        );
        expect(
          sanitized?['error'],
          '${'e' * LogSanitizer.maxErrorLength}...(truncated)',
        );
        final items = sanitized?['items'] as List<dynamic>;
        expect(items.length, LogSanitizer.maxListItems + 1);
        expect(items.last, '...(+5 more)');
        final wide = sanitized?['wide'] as Map<String, dynamic>;
        expect(wide['_truncatedKeys'], 3);
        expect(wide.length, LogSanitizer.maxMapKeys + 1);

        dynamic cursor = sanitized?['deep'];
        var hitCap = false;
        for (var i = 0; i < LogSanitizer.maxDepth + 3; i++) {
          if (cursor == '[max depth]') {
            hitCap = true;
            break;
          }
          if (cursor is Map<String, dynamic>) {
            cursor = cursor['nested'];
          }
        }
        expect(hitCap, isTrue);
        expect(sanitized?['about'], '[REDACTED_TEXT]');
        expect(sanitized?['notes'], '[REDACTED_TEXT]');
        expect(sanitized?['message'], '[REDACTED_TEXT]');
        expect(sanitized?['text'], '[REDACTED_TEXT]');
        expect(sanitized?['public'], 'keep');
      },
    );

    test('redacts bearer tokens and truncates long strings', () {
      expect(
        LogSanitizer.sanitizeString('failed with bearer my.jwt.token here'),
        'failed with Bearer [REDACTED] here',
      );
      expect(
        LogSanitizer.sanitizeString(
          'https://example.com/cb?access_token=abc&code=xyz&client_secret=sec#id_token=idt&refresh_token=rft',
        ),
        'https://example.com/cb?access_token=[REDACTED]&code=[REDACTED]&client_secret=[REDACTED]#id_token=[REDACTED]&refresh_token=[REDACTED]',
      );

      final longInput = 'a' * (LogSanitizer.maxStringLength + 50);
      final truncated = LogSanitizer.sanitizeString(longInput);
      expect(truncated, '${'a' * LogSanitizer.maxStringLength}...(truncated)');
    });

    test('converts non-JSON-encodable objects via toString and sanitizes', () {
      final sanitized = LogSanitizer.sanitizeMap({
        'payload': const _CustomSecretObject('hidden-token-123'),
        'nan': double.nan,
        'inf': double.infinity,
        'negInf': double.negativeInfinity,
      });

      expect(sanitized?['payload'], 'CustomObject(auth=Bearer [REDACTED])');
      expect(sanitized?['nan'], 'NaN');
      expect(sanitized?['inf'], 'Infinity');
      expect(sanitized?['negInf'], '-Infinity');
    });

    test('LogService sanitizes event, error, data, and breadcrumbs', () async {
      LogService.clock = () => DateTime.utc(2026, 12, 23, 12);
      LogService.log(
        level: LogLevel.error,
        category: LogCategory.api,
        event: 'auth failed bearer ev-secret',
        screen: 'login bearer sc-secret',
        breadcrumbs: const ['step bearer bc-secret'],
        data: const {
          'access_token': 'raw-token',
          'nested': {'obj': _CustomSecretObject('nested-secret')},
        },
        error: '401 Bearer err-secret',
      );
      await LogService.flush();

      final file = File(
        '${logsDir().path}${Platform.pathSeparator}fg_20261223_12.jsonl',
      );
      final line = (await file.readAsLines()).single;
      expect(line, isNot(contains('ev-secret')));
      expect(line, isNot(contains('sc-secret')));
      expect(line, isNot(contains('bc-secret')));
      expect(line, isNot(contains('raw-token')));
      expect(line, isNot(contains('nested-secret')));
      expect(line, isNot(contains('err-secret')));

      final parsed = LogEntry.tryParse(line);
      expect(parsed, isNotNull);
      expect(parsed!.event, 'auth failed Bearer [REDACTED]');
      expect(parsed.screen, 'login Bearer [REDACTED]');
      expect(parsed.breadcrumbs, ['step Bearer [REDACTED]']);
      expect(parsed.data?['access_token'], '[REDACTED]');
      expect(
        (parsed.data?['nested'] as Map<String, dynamic>)['obj'],
        'CustomObject(auth=Bearer [REDACTED])',
      );
      expect(parsed.error, '401 Bearer [REDACTED]');
    });
  });

  group('LogService retention pruning', () {
    test('deletes expired segments and trims boundary hour entries', () async {
      LogService.clock = () => DateTime.utc(2026, 12, 22, 10, 30);
      LogService.log(
        level: LogLevel.info,
        category: LogCategory.lifecycle,
        event: 'too_old_file',
      );

      LogService.clock = () => DateTime.utc(2026, 12, 22, 12, 15);
      LogService.log(
        level: LogLevel.info,
        category: LogCategory.action,
        event: 'boundary_expired',
      );

      LogService.clock = () => DateTime.utc(2026, 12, 22, 12, 30);
      LogService.log(
        level: LogLevel.info,
        category: LogCategory.action,
        event: 'boundary_exact',
      );

      LogService.clock = () => DateTime.utc(2026, 12, 22, 12, 45);
      LogService.log(
        level: LogLevel.info,
        category: LogCategory.action,
        event: 'boundary_kept',
      );

      LogService.clock = () => DateTime.utc(2026, 12, 23, 12);
      LogService.log(
        level: LogLevel.info,
        category: LogCategory.lifecycle,
        event: 'recent',
      );
      await LogService.flush();

      final boundaryFile = File(
        '${logsDir().path}${Platform.pathSeparator}fg_20261222_12.jsonl',
      );
      await boundaryFile.writeAsString('{corrupt\n', mode: FileMode.append);

      LogService.clock = () => DateTime.utc(2026, 12, 23, 12, 30);
      await LogService.pruneExpired(force: true);

      final oldFile = File(
        '${logsDir().path}${Platform.pathSeparator}fg_20261222_10.jsonl',
      );
      expect(await oldFile.exists(), isFalse);
      expect(await boundaryFile.exists(), isTrue);

      final keptEvents = (await boundaryFile.readAsLines())
          .map(LogEntry.tryParse)
          .whereType<LogEntry>()
          .map((e) => e.event)
          .toList();
      expect(keptEvents, ['boundary_exact', 'boundary_kept']);

      final bounds = await LogService.getLogBounds();
      expect(bounds.entryCount, 3);
    });

    test('deletes boundary hour file when all lines are expired', () async {
      LogService.clock = () => DateTime.utc(2026, 12, 22, 12, 10);
      LogService.log(
        level: LogLevel.info,
        category: LogCategory.action,
        event: 'old_boundary_only',
      );
      await LogService.flush();

      LogService.clock = () => DateTime.utc(2026, 12, 23, 12, 30);
      await LogService.pruneExpired(force: true);

      final boundaryFile = File(
        '${logsDir().path}${Platform.pathSeparator}fg_20261222_12.jsonl',
      );
      expect(await boundaryFile.exists(), isFalse);
    });

    test('throttles unforced prune calls until interval elapses', () async {
      LogService.clock = () => DateTime.utc(2026, 12, 22, 10);
      LogService.log(
        level: LogLevel.info,
        category: LogCategory.action,
        event: 'initial_old',
      );
      await LogService.flush();

      LogService.clock = () => DateTime.utc(2026, 12, 23, 12);
      await LogService.pruneExpired(force: true);

      LogService.clock = () => DateTime.utc(2026, 12, 22, 10, 5);
      LogService.log(
        level: LogLevel.info,
        category: LogCategory.action,
        event: 'injected_old',
      );
      await LogService.flush();

      final oldFile = File(
        '${logsDir().path}${Platform.pathSeparator}fg_20261222_10.jsonl',
      );
      expect(await oldFile.exists(), isTrue);

      LogService.clock = () => DateTime.utc(2026, 12, 23, 12, 2);
      await LogService.pruneExpired();
      expect(await oldFile.exists(), isTrue);

      LogService.clock = () => DateTime.utc(2026, 12, 23, 12, 6);
      await LogService.pruneExpired();
      expect(await oldFile.exists(), isFalse);
    });

    test('clearAppCache leaves diagnostics logs intact', () async {
      LogService.clock = () => DateTime.utc(2026, 12, 23, 12);
      LogService.log(
        level: LogLevel.info,
        category: LogCategory.lifecycle,
        event: 'survives_cache_clear',
      );
      await LogService.flush();

      await CacheStore.instance.writeRaw(
        CacheNamespace.mediaDetails,
        'sample',
        Uint8List.fromList([1, 2, 3]),
      );
      await CacheStore.instance.flushForTesting();

      await AppSettingsService.clearAppCache();

      final bounds = await LogService.getLogBounds();
      expect(bounds.entryCount, 1);
      final cached = await CacheStore.instance.readRaw(
        CacheNamespace.mediaDetails,
        'sample',
      );
      expect(cached, isNull);
    });
  });
}

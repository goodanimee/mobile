import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/services/diagnostics/diagnostics.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    DiagnosticsContext.resetForTesting();
    LogService.resetForTesting();
    tempDir = await Directory.systemTemp.createTemp('goodanime_log_test_');
    LogService.directoryProviderOverride = () async => tempDir;
  });

  tearDown(() async {
    await LogService.flush();
    DiagnosticsContext.resetForTesting();
    LogService.resetForTesting();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  Directory logsDir() =>
      Directory('${tempDir.path}${Platform.pathSeparator}diagnostics_logs');

  group('LogEntry', () {
    test('round-trips full entry through JSONL', () {
      final entry = LogEntry(
        timestamp: DateTime.utc(2026, 12, 23, 10, 15, 30, 123),
        level: LogLevel.error,
        category: LogCategory.api,
        source: LogSource.background,
        event: 'request_failed',
        screen: 'home',
        breadcrumbs: const ['launch', 'open_home'],
        durationMs: 420,
        data: const {'status': 500, 'retry': true},
        error: 'timeout',
      );

      final line = entry.toJsonLine();
      expect(line.contains('\n'), isFalse);

      final parsed = LogEntry.tryParse(line);
      expect(parsed, isNotNull);
      expect(parsed!.timestamp, entry.timestamp);
      expect(parsed.timestamp.isUtc, isTrue);
      expect(parsed.level, LogLevel.error);
      expect(parsed.category, LogCategory.api);
      expect(parsed.source, LogSource.background);
      expect(parsed.event, 'request_failed');
      expect(parsed.screen, 'home');
      expect(parsed.breadcrumbs, ['launch', 'open_home']);
      expect(parsed.durationMs, 420);
      expect(parsed.data, {'status': 500, 'retry': true});
      expect(parsed.error, 'timeout');
    });

    test('omits null and empty optional fields', () {
      final entry = LogEntry(
        timestamp: DateTime(2026, 12, 23, 10),
        level: LogLevel.info,
        category: LogCategory.lifecycle,
        source: LogSource.foreground,
        event: 'app_started',
        screen: '',
        breadcrumbs: const [],
        data: const {},
        error: '',
      );

      final decoded = jsonDecode(entry.toJsonLine()) as Map<String, dynamic>;
      expect(decoded.keys, {'ts', 'level', 'category', 'source', 'event'});
      expect(decoded['ts'], endsWith('Z'));

      final parsed = LogEntry.tryParse(entry.toJsonLine());
      expect(parsed, isNotNull);
      expect(parsed!.screen, isNull);
      expect(parsed.breadcrumbs, isNull);
      expect(parsed.durationMs, isNull);
      expect(parsed.data, isNull);
      expect(parsed.error, isNull);
    });

    test('returns null for blank, corrupt, or invalid enum lines', () {
      expect(LogEntry.tryParse(''), isNull);
      expect(LogEntry.tryParse('   \t  '), isNull);
      expect(LogEntry.tryParse('{"ts":"2026-'), isNull);
      expect(LogEntry.tryParse('[1, 2, 3]'), isNull);
      expect(
        LogEntry.tryParse(
          jsonEncode({
            'ts': 'not-a-date',
            'level': 'info',
            'category': 'api',
            'source': 'foreground',
            'event': 'ping',
          }),
        ),
        isNull,
      );
      expect(
        LogEntry.tryParse(
          jsonEncode({
            'ts': '2026-12-23T10:00:00.000Z',
            'level': 'fatal',
            'category': 'api',
            'source': 'foreground',
            'event': 'ping',
          }),
        ),
        isNull,
      );
      expect(
        LogEntry.tryParse(
          jsonEncode({
            'ts': '2026-12-23T10:00:00.000Z',
            'level': 'info',
            'category': 'unknown',
            'source': 'foreground',
            'event': 'ping',
          }),
        ),
        isNull,
      );
      expect(
        LogEntry.tryParse(
          jsonEncode({
            'ts': '2026-12-23T10:00:00.000Z',
            'level': 'info',
            'category': 'api',
            'source': 'worker',
            'event': 'ping',
          }),
        ),
        isNull,
      );
    });
  });

  group('LogService', () {
    test('rotates segment files across UTC hour boundaries', () async {
      await LogService.init(source: LogSource.background);
      expect(LogService.defaultSource, LogSource.background);

      LogService.clock = () => DateTime.utc(2026, 12, 23, 9, 59, 59);
      LogService.log(
        level: LogLevel.info,
        category: LogCategory.lifecycle,
        event: 'before_hour',
      );

      LogService.clock = () => DateTime.utc(2026, 12, 23, 10);
      LogService.log(
        level: LogLevel.info,
        category: LogCategory.lifecycle,
        event: 'after_hour',
      );

      await LogService.flush();

      final file9 = File(
        '${logsDir().path}${Platform.pathSeparator}bg_20261223_09.jsonl',
      );
      final file10 = File(
        '${logsDir().path}${Platform.pathSeparator}bg_20261223_10.jsonl',
      );

      expect(await file9.exists(), isTrue);
      expect(await file10.exists(), isTrue);

      final entry9 = LogEntry.tryParse((await file9.readAsLines()).single);
      final entry10 = LogEntry.tryParse((await file10.readAsLines()).single);
      expect(entry9?.event, 'before_hour');
      expect(entry9?.source, LogSource.background);
      expect(entry10?.event, 'after_hour');
    });

    test('serializes concurrent writes into intact ordered lines', () async {
      var tick = 0;
      LogService.clock = () => DateTime.utc(2026, 12, 23, 10, 0, tick++);

      const count = 40;
      for (var i = 0; i < count; i++) {
        LogService.log(
          level: LogLevel.debug,
          category: LogCategory.action,
          event: 'event_$i',
          data: {'index': i},
        );
      }

      await LogService.flush();

      final file = File(
        '${logsDir().path}${Platform.pathSeparator}fg_20261223_10.jsonl',
      );
      final lines = await file.readAsLines();
      expect(lines.length, count);

      for (var i = 0; i < count; i++) {
        final entry = LogEntry.tryParse(lines[i]);
        expect(entry, isNotNull);
        expect(entry!.event, 'event_$i');
        expect(entry.data?['index'], i);
      }
    });

    test(
      'getLogBounds returns accurate bounds and ignores corrupt lines',
      () async {
        final emptyBounds = await LogService.getLogBounds();
        expect(emptyBounds.isEmpty, isTrue);
        expect(emptyBounds.oldest, isNull);
        expect(emptyBounds.newest, isNull);
        expect(emptyBounds.totalBytes, 0);

        final t1 = DateTime.utc(2026, 12, 23, 8, 10);
        final t2 = DateTime.utc(2026, 12, 23, 10, 30);

        LogService.clock = () => t1;
        LogService.log(
          level: LogLevel.info,
          category: LogCategory.route,
          event: 'first',
        );

        LogService.clock = () => t2;
        LogService.log(
          level: LogLevel.warn,
          category: LogCategory.error,
          event: 'second',
        );
        await LogService.flush();

        final file8 = File(
          '${logsDir().path}${Platform.pathSeparator}fg_20261223_08.jsonl',
        );
        final file10 = File(
          '${logsDir().path}${Platform.pathSeparator}fg_20261223_10.jsonl',
        );
        await file8.writeAsString('{corrupt-json\n\n', mode: FileMode.append);

        final expectedBytes = await file8.length() + await file10.length();
        final bounds = await LogService.getLogBounds();
        expect(bounds.isEmpty, isFalse);
        expect(bounds.entryCount, 2);
        expect(bounds.oldest, t1);
        expect(bounds.newest, t2);
        expect(bounds.totalBytes, expectedBytes);
      },
    );

    test(
      'exportRange streams entries at or after since chronologically',
      () async {
        final timestamps = [
          DateTime.utc(2026, 12, 23, 8, 30),
          DateTime.utc(2026, 12, 23, 9, 15),
          DateTime.utc(2026, 12, 23, 9, 45),
          DateTime.utc(2026, 12, 23, 10, 5),
        ];

        for (var i = 0; i < timestamps.length; i++) {
          LogService.clock = () => timestamps[i];
          LogService.log(
            level: LogLevel.info,
            category: LogCategory.action,
            event: 'step_$i',
          );
        }
        await LogService.flush();

        final outFile = File(
          '${tempDir.path}${Platform.pathSeparator}export.jsonl',
        );
        final sink = outFile.openWrite();
        final count = await LogService.exportRange(
          since: timestamps[1],
          target: sink,
        );
        await sink.flush();
        await sink.close();

        expect(count, 3);
        final exported = (await outFile.readAsLines())
            .map(LogEntry.tryParse)
            .whereType<LogEntry>()
            .map((e) => e.event)
            .toList();
        expect(exported, ['step_1', 'step_2', 'step_3']);
      },
    );

    test('enforces per-segment byte cap', () async {
      LogService.maxSegmentBytesOverride = 220;
      LogService.clock = () => DateTime.utc(2026, 12, 23, 10);

      for (var i = 0; i < 10; i++) {
        LogService.log(
          level: LogLevel.info,
          category: LogCategory.action,
          event: 'capped_event_$i',
        );
      }
      await LogService.flush();

      final file = File(
        '${logsDir().path}${Platform.pathSeparator}fg_20261223_10.jsonl',
      );
      expect(await file.exists(), isTrue);
      final lines = await file.readAsLines();
      expect(lines.length, greaterThan(0));
      expect(lines.length, lessThan(10));
      final entries = lines
          .map(LogEntry.tryParse)
          .whereType<LogEntry>()
          .toList();
      expect(entries.where((e) => e.event == 'segment_cap_reached').length, 1);
    });

    test('enforces total byte cap by deleting oldest segments', () async {
      final probeLine = LogEntry(
        timestamp: DateTime.utc(2026, 12, 23, 1),
        level: LogLevel.info,
        category: LogCategory.action,
        source: LogSource.foreground,
        event: 'segment_payload',
        screen: DiagnosticsContext.currentScreen,
      ).toJsonLine();
      final singleSize = utf8.encode('$probeLine\n').length;
      LogService.maxTotalBytesOverride = singleSize * 2;

      for (var hour = 1; hour <= 4; hour++) {
        LogService.clock = () => DateTime.utc(2026, 12, 23, hour);
        LogService.log(
          level: LogLevel.info,
          category: LogCategory.action,
          event: 'segment_payload',
        );
      }
      await LogService.flush();

      final remaining = await logsDir()
          .list()
          .where((e) => e is File && e.path.endsWith('.jsonl'))
          .cast<File>()
          .toList();
      final names = remaining.map((f) => f.uri.pathSegments.last).toList()
        ..sort();
      expect(names, ['fg_20261223_03.jsonl', 'fg_20261223_04.jsonl']);
    });

    test('fails silently when directory provider throws', () async {
      LogService.directoryProviderOverride = () async =>
          throw const FileSystemException('denied');

      await expectLater(LogService.init(), completes);
      LogService.log(
        level: LogLevel.error,
        category: LogCategory.error,
        event: 'should_not_throw',
      );
      await expectLater(LogService.flush(), completes);

      final bounds = await LogService.getLogBounds();
      expect(bounds.isEmpty, isTrue);
      expect(bounds.totalBytes, 0);

      final outFile = File(
        '${tempDir.path}${Platform.pathSeparator}noop_export.jsonl',
      );
      final sink = outFile.openWrite();
      final exported = await LogService.exportRange(
        since: DateTime.utc(2026),
        target: sink,
      );
      await sink.flush();
      await sink.close();
      expect(exported, 0);
    });

    test('isolates fg, bg, and native segment files', () async {
      await LogService.init();
      LogService.clock = () => DateTime.utc(2026, 12, 23, 11);
      LogService.log(
        level: LogLevel.info,
        category: LogCategory.lifecycle,
        event: 'fg_ev',
      );
      LogService.log(
        level: LogLevel.info,
        category: LogCategory.lifecycle,
        source: LogSource.background,
        event: 'bg_ev',
      );
      LogService.log(
        level: LogLevel.error,
        category: LogCategory.error,
        source: LogSource.native,
        event: 'native_ev',
      );
      await LogService.flush();

      expect(
        await File(
          '${logsDir().path}${Platform.pathSeparator}fg_20261223_11.jsonl',
        ).exists(),
        isTrue,
      );
      expect(
        await File(
          '${logsDir().path}${Platform.pathSeparator}bg_20261223_11.jsonl',
        ).exists(),
        isTrue,
      );
      expect(
        await File(
          '${logsDir().path}${Platform.pathSeparator}native_20261223_11.jsonl',
        ).exists(),
        isTrue,
      );
    });

    test('survives torn UTF-8 bytes during bounds scan and export', () async {
      await LogService.init();
      LogService.clock = () => DateTime.utc(2026, 12, 23, 11);
      LogService.log(
        level: LogLevel.info,
        category: LogCategory.action,
        event: 'valid_entry',
      );
      await LogService.flush();

      final file = File(
        '${logsDir().path}${Platform.pathSeparator}fg_20261223_11.jsonl',
      );
      await file.writeAsBytes(
        [0xFF, 0xFE, 0x0A],
        mode: FileMode.append,
        flush: true,
      );

      final bounds = await LogService.getLogBounds();
      expect(bounds.entryCount, 1);

      final outFile = File(
        '${tempDir.path}${Platform.pathSeparator}torn_export.jsonl',
      );
      final sink = outFile.openWrite();
      final count = await LogService.exportRange(
        since: DateTime.utc(2026, 12, 23),
        target: sink,
      );
      await sink.flush();
      await sink.close();
      expect(count, 1);
    });

    test('logSync writes entry immediately without awaiting flush', () async {
      await LogService.init();
      LogService.clock = () => DateTime.utc(2026, 12, 23, 11, 5);
      LogService.logSync(
        level: LogLevel.error,
        category: LogCategory.error,
        event: 'fatal_sync',
        error: 'crash',
      );

      final file = File(
        '${logsDir().path}${Platform.pathSeparator}fg_20261223_11.jsonl',
      );
      expect(file.existsSync(), isTrue);
      final entry = LogEntry.tryParse(file.readAsLinesSync().single);
      expect(entry?.event, 'fatal_sync');
      expect(entry?.error, 'crash');
    });

    test('prepends export_context only when non-empty match exists', () async {
      await LogService.init();
      LogService.contextProvider = () async => {'appVersion': '1.2.3'};

      final emptyOut = File(
        '${tempDir.path}${Platform.pathSeparator}empty_ctx.jsonl',
      );
      final emptySink = emptyOut.openWrite();
      final emptyCount = await LogService.exportRange(
        since: DateTime.utc(2026, 12, 23),
        target: emptySink,
      );
      await emptySink.flush();
      await emptySink.close();
      expect(emptyCount, 0);
      expect(await emptyOut.readAsString(), isEmpty);

      LogService.clock = () => DateTime.utc(2026, 12, 23, 11);
      LogService.log(
        level: LogLevel.info,
        category: LogCategory.action,
        event: 'real_entry',
      );
      await LogService.flush();

      final out = File(
        '${tempDir.path}${Platform.pathSeparator}with_ctx.jsonl',
      );
      final sink = out.openWrite();
      final count = await LogService.exportRange(
        since: DateTime.utc(2026, 12, 23),
        target: sink,
      );
      await sink.flush();
      await sink.close();
      expect(count, 1);

      final entries = (await out.readAsLines())
          .map(LogEntry.tryParse)
          .whereType<LogEntry>()
          .toList();
      expect(entries.length, 2);
      expect(entries[0].event, 'export_context');
      expect(entries[0].data?['appVersion'], '1.2.3');
      expect(entries[1].event, 'real_entry');
    });

    test('protects active segment under backward clock skew pruning', () async {
      final probeLine = LogEntry(
        timestamp: DateTime.utc(2026, 12, 23, 1),
        level: LogLevel.info,
        category: LogCategory.action,
        source: LogSource.foreground,
        event: 'skew_payload',
        screen: DiagnosticsContext.currentScreen,
      ).toJsonLine();
      LogService.maxTotalBytesOverride = utf8.encode('$probeLine\n').length;

      LogService.clock = () => DateTime.utc(2026, 12, 23, 10);
      LogService.log(
        level: LogLevel.info,
        category: LogCategory.action,
        event: 'skew_payload',
      );
      await LogService.flush();

      LogService.clock = () => DateTime.utc(2026, 12, 23, 8);
      LogService.log(
        level: LogLevel.info,
        category: LogCategory.action,
        event: 'skew_payload',
      );
      await LogService.flush();

      expect(
        await File(
          '${logsDir().path}${Platform.pathSeparator}fg_20261223_08.jsonl',
        ).exists(),
        isTrue,
      );
      expect(
        await File(
          '${logsDir().path}${Platform.pathSeparator}fg_20261223_10.jsonl',
        ).exists(),
        isFalse,
      );
    });
  });
}

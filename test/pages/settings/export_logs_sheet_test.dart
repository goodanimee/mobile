import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/pages/settings/widgets/export_logs_sheet.dart';
import 'package:goodanime/services/diagnostics/diagnostics.dart';
import 'package:goodanime/services/floating_notification_service.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late Directory tempDir;
  late Directory stagingDir;
  late DateTime fakeNow;

  setUp(() {
    fakeNow = DateTime.utc(2026, 12, 23, 12);
    DiagnosticsContext.resetForTesting();
    LogService.resetForTesting();
    DiagnosticsExportPlatform.resetForTesting();
    ExportLogsSheet.resetForTesting();
    FloatingNotificationService.resetForTesting();

    tempDir = Directory.systemTemp.createTempSync('goodanime_export_logs_');
    stagingDir = Directory.systemTemp.createTempSync('goodanime_export_tmp_');
    LogService.directoryProviderOverride = () async => tempDir;
    LogService.clock = () => fakeNow;
    ExportLogsSheet.tempDirectoryProviderOverride = () async => stagingDir;
  });

  tearDown(() {
    DiagnosticsExportPlatform.resetForTesting();
    ExportLogsSheet.resetForTesting();
    FloatingNotificationService.resetForTesting();
    DiagnosticsContext.resetForTesting();
    LogService.resetForTesting();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
    if (stagingDir.existsSync()) {
      stagingDir.deleteSync(recursive: true);
    }
  });

  Future<void> waitForStagingCleanup(WidgetTester tester) async {
    for (var i = 0; i < 40; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump();
      if (stagingDir.listSync().isEmpty) {
        return;
      }
    }
  }

  Future<void> pumpUntilFound(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 40; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump();
      if (finder.evaluate().isNotEmpty) {
        return;
      }
    }
    await tester.pump();
  }

  Future<void> openSheet(WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => FloatingNotificationHost.builder(
          context,
          child ?? const SizedBox.shrink(),
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => ExportLogsSheet.show(context),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pump();
    await pumpUntilFound(tester, find.text('Time range'));
    await tester.pump(const Duration(milliseconds: 350));
  }

  Future<void> seedSampleLogs(WidgetTester tester) async {
    await tester.runAsync(() async {
      await LogService.init();
      LogService.clock = () => fakeNow.subtract(const Duration(hours: 10));
      LogService.log(
        level: LogLevel.info,
        category: LogCategory.lifecycle,
        event: 'event_10h_ago',
      );
      LogService.clock = () => fakeNow.subtract(const Duration(hours: 3));
      LogService.log(
        level: LogLevel.info,
        category: LogCategory.action,
        event: 'event_3h_ago',
      );
      LogService.clock = () => fakeNow.subtract(const Duration(minutes: 20));
      LogService.log(
        level: LogLevel.warn,
        category: LogCategory.api,
        event: 'event_20m_ago',
      );
      LogService.clock = () => fakeNow;
      await LogService.flush();
    });
  }

  testWidgets('shows empty state and disables export when no logs exist', (
    tester,
  ) async {
    var exportCalls = 0;
    DiagnosticsExportPlatform.saveToDownloadsOverride =
        ({required sourcePath, required fileName}) async {
          exportCalls++;
          return DiagnosticsExportResult(
            displayName: fileName,
            location: 'Downloads/$fileName',
          );
        };

    await openSheet(tester);

    expect(find.text('No diagnostics logs recorded yet.'), findsOneWidget);
    expect(find.text('Export to Downloads'), findsOneWidget);

    await tester.tap(find.text('Export to Downloads'));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    expect(exportCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('exports matching range for selected preset and deletes temp', (
    tester,
  ) async {
    await seedSampleLogs(tester);

    String? stagedPath;
    String? savedFileName;
    List<String> exportedEvents = const [];
    DiagnosticsExportPlatform.saveToDownloadsOverride =
        ({required sourcePath, required fileName}) async {
          stagedPath = sourcePath;
          savedFileName = fileName;
          final lines = await File(sourcePath).readAsLines();
          exportedEvents = lines
              .map(LogEntry.tryParse)
              .whereType<LogEntry>()
              .map((e) => e.event)
              .toList();
          return DiagnosticsExportResult(
            displayName: fileName,
            location: 'Downloads/$fileName',
          );
        };

    await openSheet(tester);

    expect(find.text('3 entries'), findsOneWidget);
    expect(find.text('Last 1 hour'), findsOneWidget);
    final sliderFinder = find.byType(Slider);
    expect(sliderFinder, findsOneWidget);
    final slider = tester.widget<Slider>(sliderFinder);
    expect(slider.min, 1);
    expect(slider.max, 24);
    expect(slider.divisions, 23);
    expect(slider.value, 1);

    expect(find.text('1 hour'), findsNWidgets(2));
    expect(find.text('3 hours'), findsOneWidget);
    expect(find.text('6 hours'), findsOneWidget);
    expect(find.text('12 hours'), findsOneWidget);
    expect(find.text('24 hours'), findsNWidgets(2));

    await tester.tap(find.text('6 hours'));
    await tester.pump();
    expect(find.text('Last 6 hours'), findsOneWidget);
    expect(tester.widget<Slider>(sliderFinder).value, 6);

    await tester.tap(find.text('Export to Downloads'));
    await pumpUntilFound(
      tester,
      find.text(
        'Saved logs to Downloads/goodanime_logs_20261223_120000Z.jsonl',
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(const Duration(milliseconds: 350));

    expect(exportedEvents, containsAll(['event_3h_ago', 'event_20m_ago']));
    expect(exportedEvents, isNot(contains('event_10h_ago')));
    expect(savedFileName, 'goodanime_logs_20261223_120000Z.jsonl');
    expect(stagedPath, isNotNull);
    expect(File(stagedPath!).existsSync(), isFalse);
    expect(find.byType(ExportLogsSheet), findsNothing);
    expect(
      find.text(
        'Saved logs to Downloads/goodanime_logs_20261223_120000Z.jsonl',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows info toast when narrower preset has zero entries', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await LogService.init();
      LogService.clock = () => fakeNow.subtract(const Duration(hours: 10));
      LogService.log(
        level: LogLevel.info,
        category: LogCategory.lifecycle,
        event: 'only_old',
      );
      LogService.clock = () => fakeNow;
      await LogService.flush();
    });

    var exportCalls = 0;
    DiagnosticsExportPlatform.saveToDownloadsOverride =
        ({required sourcePath, required fileName}) async {
          exportCalls++;
          return DiagnosticsExportResult(
            displayName: fileName,
            location: 'Downloads/$fileName',
          );
        };

    await openSheet(tester);
    await tester.tap(find.text('Export to Downloads'));
    await pumpUntilFound(
      tester,
      find.text('No logs found in the selected time range'),
    );
    await waitForStagingCleanup(tester);

    expect(exportCalls, 0);
    expect(
      find.text('No logs found in the selected time range'),
      findsOneWidget,
    );
    expect(find.byType(ExportLogsSheet), findsOneWidget);
    expect(stagingDir.listSync(), isEmpty);
  });

  testWidgets('shows error toast when saveToDownloads fails', (tester) async {
    await seedSampleLogs(tester);

    DiagnosticsExportPlatform.saveToDownloadsOverride =
        ({required sourcePath, required fileName}) async {
          throw Exception('storage full');
        };

    await openSheet(tester);
    expect(find.textContaining('Dec 23,'), findsOneWidget);
    await tester.tap(find.text('Export to Downloads'));
    await pumpUntilFound(tester, find.text('Failed to export logs'));
    await waitForStagingCleanup(tester);

    expect(find.text('Failed to export logs'), findsOneWidget);
    expect(find.byType(ExportLogsSheet), findsOneWidget);
    expect(stagingDir.listSync(), isEmpty);
    await tester.runAsync(() async {
      await LogService.flush();
      final file = File(
        '${tempDir.path}${Platform.pathSeparator}diagnostics_logs${Platform.pathSeparator}fg_20261223_12.jsonl',
      );
      final entries = (await file.readAsLines())
          .map(LogEntry.tryParse)
          .whereType<LogEntry>()
          .toList();
      final failed = entries.firstWhere((e) => e.event == 'export_logs_failed');
      expect(failed.level, LogLevel.error);
      expect(failed.error, contains('storage full'));
      expect(failed.data?['hours'], 1);
    });
    expect(tester.takeException(), isNull);
  });

  testWidgets('supports granular slider selection and 24 hours quick pill', (
    tester,
  ) async {
    await seedSampleLogs(tester);

    var exportCount = 0;
    List<String> exportedEvents = const [];
    DiagnosticsExportPlatform.saveToDownloadsOverride =
        ({required sourcePath, required fileName}) async {
          exportCount++;
          final lines = await File(sourcePath).readAsLines();
          exportedEvents = lines
              .map(LogEntry.tryParse)
              .whereType<LogEntry>()
              .map((e) => e.event)
              .toList();
          return DiagnosticsExportResult(
            displayName: fileName,
            location: 'Downloads/$fileName',
          );
        };

    await openSheet(tester);

    final slider = tester.widget<Slider>(find.byType(Slider));
    slider.onChanged!(4);
    await tester.pump();
    expect(find.text('Last 4 hours'), findsOneWidget);

    await tester.tap(find.text('Export to Downloads'));
    await pumpUntilFound(
      tester,
      find.text(
        'Saved logs to Downloads/goodanime_logs_20261223_120000Z.jsonl',
      ),
    );
    await waitForStagingCleanup(tester);
    await tester.pump(const Duration(milliseconds: 350));

    expect(exportCount, 1);
    expect(exportedEvents, containsAll(['event_3h_ago', 'event_20m_ago']));
    expect(exportedEvents, isNot(contains('event_10h_ago')));

    FloatingNotificationService.clearToasts();
    await tester.pump();

    await tester.tap(find.text('Open'));
    await tester.pump();
    await pumpUntilFound(tester, find.text('Time range'));
    await tester.pump(const Duration(milliseconds: 350));

    await tester.tap(find.text('24 hours').last);
    await tester.pump();
    expect(find.text('Last 24 hours'), findsOneWidget);
    expect(tester.widget<Slider>(find.byType(Slider)).value, 24);

    await tester.tap(find.text('Export to Downloads'));
    for (var i = 0; i < 40; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump();
      if (exportCount == 2) break;
    }
    await waitForStagingCleanup(tester);

    expect(exportCount, 2);
    expect(
      exportedEvents,
      containsAll(['event_10h_ago', 'event_3h_ago', 'event_20m_ago']),
    );
    expect(tester.takeException(), isNull);
  });
}

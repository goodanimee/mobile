import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/services/diagnostics/diagnostics.dart';
import 'package:goodanime/utils/app_navigation.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    AppNavigation.currentTab.value = 0;
    DiagnosticsContext.resetForTesting();
    LogService.resetForTesting();
    tempDir = await Directory.systemTemp.createTemp('goodanime_nav_diag_');
    LogService.directoryProviderOverride = () async => tempDir;
    LogService.clock = () => DateTime.utc(2026, 12, 23, 12);
  });

  tearDown(() async {
    await LogService.flush();
    DiagnosticsContext.resetForTesting();
    LogService.resetForTesting();
    AppNavigation.currentTab.value = 0;
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  Future<List<LogEntry>> readAllEntries() async {
    await LogService.flush();
    final dir = Directory(
      '${tempDir.path}${Platform.pathSeparator}diagnostics_logs',
    );
    if (!await dir.exists()) return const [];
    final file = File(
      '${dir.path}${Platform.pathSeparator}fg_20261223_12.jsonl',
    );
    if (!await file.exists()) return const [];
    return (await file.readAsLines())
        .map(LogEntry.tryParse)
        .whereType<LogEntry>()
        .toList();
  }

  PageRoute<void> namedPage(String name) => MaterialPageRoute<void>(
    settings: RouteSettings(name: name),
    builder: (_) => const SizedBox.shrink(),
  );

  group('DiagnosticsContext', () {
    test('resolves home tab routes for indices 0..4 and fallback', () {
      const expected = {
        0: '/home/hub',
        1: '/home/anime',
        2: '/home/manga',
        3: '/home/search',
        4: '/home/profile',
        7: '/home/7',
      };

      for (final entry in expected.entries) {
        DiagnosticsContext.homeTabResolver = () => entry.key;
        expect(DiagnosticsContext.currentScreen, entry.value);
      }
    });

    test('evicts oldest breadcrumbs beyond maxBreadcrumbs', () {
      for (var i = 0; i < 30; i++) {
        DiagnosticsContext.recordBreadcrumb('crumb_$i');
      }

      final crumbs = DiagnosticsContext.recentBreadcrumbs;
      expect(crumbs.length, DiagnosticsContext.maxBreadcrumbs);
      expect(crumbs, [for (var i = 5; i < 30; i++) 'crumb_$i']);
      expect(() => crumbs.add('illegal'), throwsUnsupportedError);
    });

    test('records route breadcrumbs on transitions', () {
      final observer = DiagnosticsNavigatorObserver();
      final root = namedPage('/');
      final settings = namedPage('/settings');
      final media = MaterialPageRoute<void>(
        settings: const RouteSettings(
          name: '/media',
          arguments: {'mediaId': 123},
        ),
        builder: (_) => const SizedBox.shrink(),
      );

      observer.didPush(root, null);
      observer.didPush(settings, root);
      observer.didPush(media, settings);

      expect(
        DiagnosticsContext.recentBreadcrumbs,
        containsAll([
          'route:/home/hub',
          'route:/settings',
          'route:/media(mediaId=123)',
        ]),
      );
    });

    test(
      'attaches screen always and breadcrumbs only on warn/error by default',
      () async {
        DiagnosticsContext.homeTabResolver = () => 1;
        DiagnosticsContext.recordBreadcrumb('tab:anime');
        DiagnosticsContext.recordAction('open_media', data: {'mediaId': 42});

        LogService.log(
          level: LogLevel.info,
          category: LogCategory.api,
          event: 'media_loaded',
        );
        LogService.log(
          level: LogLevel.warn,
          category: LogCategory.api,
          event: 'media_slow',
        );
        LogService.log(
          level: LogLevel.error,
          category: LogCategory.api,
          event: 'media_failed',
        );
        LogService.log(
          level: LogLevel.info,
          category: LogCategory.api,
          event: 'custom_override',
          screen: '/custom',
          breadcrumbs: const ['only_this'],
        );

        final entries = await readAllEntries();
        expect(entries.length, 5);

        expect(entries[0].category, LogCategory.action);
        expect(entries[0].event, 'open_media');
        expect(entries[0].screen, '/home/anime');
        expect(entries[0].breadcrumbs, isNull);

        expect(entries[1].event, 'media_loaded');
        expect(entries[1].screen, '/home/anime');
        expect(entries[1].breadcrumbs, isNull);

        expect(entries[2].event, 'media_slow');
        expect(entries[2].breadcrumbs, ['tab:anime', 'action:open_media']);

        expect(entries[3].event, 'media_failed');
        expect(entries[3].breadcrumbs, ['tab:anime', 'action:open_media']);

        expect(entries[4].event, 'custom_override');
        expect(entries[4].screen, '/custom');
        expect(entries[4].breadcrumbs, ['only_this']);
      },
    );
  });

  group('DiagnosticsNavigatorObserver', () {
    test(
      'tracks push, replace, pop, remove and ignores unnamed overlays',
      () async {
        final observer = DiagnosticsNavigatorObserver();
        final root = namedPage('/');
        final settings = namedPage('/settings');
        final media = MaterialPageRoute<void>(
          settings: const RouteSettings(
            name: '/media',
            arguments: {'mediaId': 99},
          ),
          builder: (_) => const SizedBox.shrink(),
        );
        final staff = namedPage('/staff');
        final unnamedDialog = RawDialogRoute<void>(
          pageBuilder: (_, _, _) => const SizedBox.shrink(),
        );

        observer.didPush(root, null);
        expect(DiagnosticsContext.currentScreen, '/home/hub');

        observer.didPush(settings, root);
        expect(DiagnosticsContext.currentScreen, '/settings');

        observer.didPush(unnamedDialog, settings);
        expect(DiagnosticsContext.currentScreen, '/settings');
        observer.didPop(unnamedDialog, settings);
        expect(DiagnosticsContext.currentScreen, '/settings');

        observer.didReplace(newRoute: media, oldRoute: settings);
        expect(DiagnosticsContext.currentScreen, '/media');

        observer.didPush(staff, media);
        expect(DiagnosticsContext.currentScreen, '/staff');

        observer.didRemove(staff, media);
        expect(DiagnosticsContext.currentScreen, '/media');

        observer.didPop(media, root);
        expect(DiagnosticsContext.currentScreen, '/home/hub');

        final entries = await readAllEntries();
        final transitions = entries
            .where((e) => e.category == LogCategory.route)
            .map((e) => (e.data?['transition'], e.data?['from'], e.data?['to']))
            .toList();

        expect(transitions, [
          ('push', null, '/home/hub'),
          ('push', '/home/hub', '/settings'),
          ('replace', '/settings', '/media'),
          ('push', '/media', '/staff'),
          ('remove', '/staff', '/media'),
          ('pop', '/media', '/home/hub'),
        ]);
        final mediaTransition = entries.firstWhere(
          (e) =>
              e.category == LogCategory.route &&
              e.data?['transition'] == 'replace',
        );
        expect(mediaTransition.data?['params'], {'mediaId': 99});
      },
    );

    test('logs tab switches and records tab breadcrumbs', () async {
      final observer = DiagnosticsNavigatorObserver();
      observer.attachTabListener();
      observer.attachTabListener();

      AppNavigation.currentTab.value = 1;
      AppNavigation.currentTab.value = 3;
      AppNavigation.currentTab.value = 3;

      observer.detachTabListener();
      AppNavigation.currentTab.value = 4;

      expect(DiagnosticsContext.recentBreadcrumbs, ['tab:anime', 'tab:search']);

      final entries = await readAllEntries();
      expect(entries.length, 2);
      expect(entries[0].event, 'tab_switch');
      expect(entries[0].screen, '/home/anime');
      expect(entries[0].data, {'from': '/home/hub', 'to': '/home/anime'});
      expect(entries[1].event, 'tab_switch');
      expect(entries[1].screen, '/home/search');
      expect(entries[1].data, {'from': '/home/anime', 'to': '/home/search'});
    });

    test('currentScreen tracks tab switches dynamically on root route', () {
      final observer = DiagnosticsNavigatorObserver();
      final root = namedPage('/');
      final settings = namedPage('/settings');

      observer.didPush(root, null);
      expect(DiagnosticsContext.currentScreen, '/home/hub');

      AppNavigation.currentTab.value = 2;
      expect(DiagnosticsContext.currentScreen, '/home/manga');

      observer.didPush(settings, root);
      expect(DiagnosticsContext.currentScreen, '/settings');

      observer.didPop(settings, root);
      expect(DiagnosticsContext.currentScreen, '/home/manga');

      AppNavigation.currentTab.value = 4;
      expect(DiagnosticsContext.currentScreen, '/home/profile');
    });

    testWidgets('records transitions inside MaterialApp', (tester) async {
      final observer = DiagnosticsNavigatorObserver();
      final navKey = GlobalKey<NavigatorState>();

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navKey,
          navigatorObservers: [observer],
          home: const SizedBox.shrink(),
        ),
      );
      expect(DiagnosticsContext.currentScreen, '/home/hub');

      navKey.currentState!.push<void>(
        MaterialPageRoute<void>(
          settings: const RouteSettings(name: '/media'),
          builder: (_) => const SizedBox.shrink(),
        ),
      );
      await tester.pumpAndSettle();
      expect(DiagnosticsContext.currentScreen, '/media');

      navKey.currentState!.pop();
      await tester.pumpAndSettle();
      expect(DiagnosticsContext.currentScreen, '/home/hub');

      final entries = await tester.runAsync(readAllEntries);
      final routeEvents = entries!
          .where((e) => e.category == LogCategory.route)
          .map((e) => '${e.data?['transition']}:${e.data?['to']}')
          .toList();
      expect(routeEvents, ['push:/home/hub', 'push:/media', 'pop:/home/hub']);
    });
  });
}

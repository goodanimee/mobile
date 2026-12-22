import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/services/floating_notification_service.dart';
import 'package:goodanime/utils/app_navigation.dart';
import 'package:material_ui/material_ui.dart';

/// Tests for rate-limit toast throttling and navigation fallback in [AppNavigation].
void main() {
  setUp(() {
    AppNavigation.resetToastThrottles();
    FloatingNotificationService.resetForTesting();
  });
  tearDown(() {
    AppNavigation.resetToastThrottles();
    FloatingNotificationService.resetForTesting();
  });

  testWidgets(
    'throttles identical rate-limit toasts with a 4-second cooldown',
    (tester) async {
      var now = DateTime(2026, 1, 1, 12);
      AppNavigation.clock = () => now;

      await tester.pumpWidget(
        const MaterialApp(
          builder: FloatingNotificationHost.builder,
          home: Scaffold(body: SizedBox.shrink()),
        ),
      );

      AppNavigation.showRateLimitToast();
      await tester.pump();
      expect(find.text('Too many requests to AniList'), findsOneWidget);

      FloatingNotificationService.clearAll();
      await tester.pumpAndSettle();
      expect(find.text('Too many requests to AniList'), findsNothing);

      now = now.add(const Duration(seconds: 3));
      AppNavigation.showRateLimitToast();
      await tester.pump();
      expect(find.text('Too many requests to AniList'), findsNothing);

      now = now.add(const Duration(seconds: 1));
      AppNavigation.showRateLimitToast();
      await tester.pump();
      expect(find.text('Too many requests to AniList'), findsOneWidget);
    },
  );

  testWidgets('suppresses second showDelayedLoadToast within 4 seconds', (
    tester,
  ) async {
    var now = DateTime(2026, 1, 1, 12);
    AppNavigation.clock = () => now;

    await tester.pumpWidget(
      const MaterialApp(
        builder: FloatingNotificationHost.builder,
        home: Scaffold(body: SizedBox.shrink()),
      ),
    );

    AppNavigation.showDelayedLoadToast();
    await tester.pump();
    expect(find.text('This might take longer than expected'), findsOneWidget);

    FloatingNotificationService.clearAll();
    await tester.pumpAndSettle();
    expect(find.text('This might take longer than expected'), findsNothing);

    now = now.add(const Duration(seconds: 2));
    AppNavigation.showDelayedLoadToast();
    await tester.pump();
    expect(find.text('This might take longer than expected'), findsNothing);

    now = now.add(const Duration(seconds: 2));
    AppNavigation.showDelayedLoadToast();
    await tester.pump();
    expect(find.text('This might take longer than expected'), findsOneWidget);
  });

  testWidgets('handleColdRateLimit pops when canPop is true', (tester) async {
    late BuildContext pushedContext;

    await tester.pumpWidget(
      MaterialApp(
        builder: FloatingNotificationHost.builder,
        home: Builder(
          builder: (rootContext) => Scaffold(
            body: TextButton(
              onPressed: () {
                Navigator.of(rootContext).push<void>(
                  MaterialPageRoute<void>(
                    builder: (context) {
                      pushedContext = context;
                      return const Scaffold(body: Text('Pushed Page'));
                    },
                  ),
                );
              },
              child: const Text('Push'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Push'));
    await tester.pumpAndSettle();
    expect(find.text('Pushed Page'), findsOneWidget);

    AppNavigation.handleColdRateLimit(pushedContext);
    await tester.pumpAndSettle();

    expect(find.text('Pushed Page'), findsNothing);
    expect(find.text('This might take longer than expected'), findsOneWidget);
  });

  testWidgets('handleColdRateLimit does not crash when canPop is false', (
    tester,
  ) async {
    late BuildContext rootContext;

    await tester.pumpWidget(
      MaterialApp(
        builder: FloatingNotificationHost.builder,
        home: Builder(
          builder: (context) {
            rootContext = context;
            return const Scaffold(body: Text('Root Page'));
          },
        ),
      ),
    );

    expect(Navigator.of(rootContext).canPop(), isFalse);

    AppNavigation.handleColdRateLimit(rootContext);
    await tester.pump();

    expect(find.text('Root Page'), findsOneWidget);
    expect(find.text('This might take longer than expected'), findsOneWidget);
  });
}

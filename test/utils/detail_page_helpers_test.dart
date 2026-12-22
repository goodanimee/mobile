import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/api/ffi_core.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/services/floating_notification_service.dart';
import 'package:goodanime/utils/app_navigation.dart';
import 'package:goodanime/utils/detail_page_helpers.dart';
import 'package:material_ui/material_ui.dart';

/// Tests for detail page fetch/SWR/rate-limit and optimistic favourite helpers.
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
    'DetailFetchController ignores stale requests and stale SWR callbacks',
    (tester) async {
      final controller = DetailFetchController();
      final firstCompleter = Completer<String>();
      final secondCompleter = Completer<String>();
      void Function(String)? firstBackground;
      final received = <String>[];
      late BuildContext capturedContext;

      await tester.pumpWidget(
        MaterialApp(
          builder: FloatingNotificationHost.builder,
          home: Builder(
            builder: (context) {
              capturedContext = context;
              return const Scaffold(body: SizedBox.shrink());
            },
          ),
        ),
      );

      final firstLoad = controller.load<String>(
        context: () => capturedContext,
        isMounted: () => capturedContext.mounted,
        fetch: (onBackgroundUpdated, _) {
          firstBackground = onBackgroundUpdated;
          return firstCompleter.future;
        },
        hasData: () => received.isNotEmpty,
        onData: (data, {required isBackgroundUpdate}) => received.add(data),
        onRateLimitedWithData: () {},
        onColdRateLimit: () {},
        onErrorWithData: () {},
        onError: (_) {},
      );

      final secondLoad = controller.load<String>(
        context: () => capturedContext,
        isMounted: () => capturedContext.mounted,
        fetch: (_, _) => secondCompleter.future,
        hasData: () => received.isNotEmpty,
        onData: (data, {required isBackgroundUpdate}) => received.add(data),
        onRateLimitedWithData: () {},
        onColdRateLimit: () {},
        onErrorWithData: () {},
        onError: (_) {},
      );

      firstBackground?.call('stale-swr');
      firstCompleter.complete('stale-primary');
      secondCompleter.complete('fresh-primary');

      await Future.wait([firstLoad, secondLoad]);
      expect(received, ['fresh-primary']);

      controller.dispose();
    },
  );

  testWidgets(
    'DetailFetchController schedules retry on cold rate limit when not poppable and cancels on dispose',
    (tester) async {
      final controller = DetailFetchController();
      var attempts = 0;
      final received = <String>[];
      late BuildContext capturedContext;

      await tester.pumpWidget(
        MaterialApp(
          builder: FloatingNotificationHost.builder,
          home: Builder(
            builder: (context) {
              capturedContext = context;
              return const Scaffold(body: SizedBox.shrink());
            },
          ),
        ),
      );

      await controller.load<String>(
        context: () => capturedContext,
        isMounted: () => capturedContext.mounted,
        fetch: (_, _) async {
          attempts++;
          if (attempts == 1) {
            throw const RateLimitException(2);
          }
          return 'recovered';
        },
        hasData: () => received.isNotEmpty,
        onData: (data, {required isBackgroundUpdate}) => received.add(data),
        onRateLimitedWithData: () {},
        onColdRateLimit: () {},
        onErrorWithData: () {},
        onError: (_) {},
      );

      await tester.pump();
      expect(attempts, 1);
      expect(find.text('This might take longer than expected'), findsOneWidget);

      await tester.pump(const Duration(seconds: 2));
      expect(attempts, 2);
      expect(received, ['recovered']);

      controller.dispose();
    },
  );

  testWidgets(
    'DetailPageHelpers.toggleFavourite applies optimistic update and rolls back on failure',
    (tester) async {
      late BuildContext capturedContext;
      var value = (isFav: false, count: 10);
      var loading = false;
      var successCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          builder: FloatingNotificationHost.builder,
          home: Builder(
            builder: (context) {
              capturedContext = context;
              return const Scaffold(body: SizedBox.shrink());
            },
          ),
        ),
      );

      final completer = Completer<void>();
      final toggleFuture =
          DetailPageHelpers.toggleFavourite<({bool isFav, int count})>(
            isMounted: () => capturedContext.mounted,
            current: value,
            isLoading: loading,
            setLoading: (next) => loading = next,
            optimisticValue: (prev) => (
              isFav: !prev.isFav,
              count: DetailPageHelpers.nextFavouriteCount(
                prev.count,
                prev.isFav,
              ),
            ),
            applyState: (next) => value = next,
            performToggle: (prev) {
              expect(prev.isFav, isFalse);
              return completer.future;
            },
            onSuccess: () => successCalled = true,
          );

      expect(value.isFav, isTrue);
      expect(value.count, 11);
      expect(loading, isTrue);

      completer.completeError(Exception('boom'));
      await toggleFuture;
      await tester.pump();

      expect(value.isFav, isFalse);
      expect(value.count, 10);
      expect(loading, isFalse);
      expect(successCalled, isFalse);
      expect(find.textContaining('Failed to update favourite'), findsOneWidget);
    },
  );
}

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/api/ffi_core.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/services/floating_notification_service.dart';
import 'package:goodanime/utils/app_navigation.dart';
import 'package:goodanime/utils/paged_list_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Tests for [RateLimitRetryRunner] and [PagedListController].
void main() {
  setUp(() {
    AppNavigation.resetToastThrottles();
    FloatingNotificationService.resetForTesting();
  });
  tearDown(() {
    AppNavigation.resetToastThrottles();
    FloatingNotificationService.resetForTesting();
  });

  group('RateLimitRetryRunner', () {
    testWidgets(
      'defaults non-positive retry delays to 60 seconds and cancels',
      (tester) async {
        final runner = RateLimitRetryRunner();
        var calls = 0;

        runner.schedule(0, () => calls++);
        expect(runner.isActive, isTrue);

        await tester.pump(const Duration(seconds: 59));
        expect(calls, 0);
        expect(runner.isActive, isTrue);

        await tester.pump(const Duration(seconds: 1));
        expect(calls, 1);
        expect(runner.isActive, isFalse);

        runner.schedule(10, () => calls++);
        expect(runner.isActive, isTrue);
        runner.cancel();
        expect(runner.isActive, isFalse);

        await tester.pump(const Duration(seconds: 15));
        expect(calls, 1);

        runner.dispose();
      },
    );
  });

  group('PagedListController', () {
    test('loads page 1 and appends deduplicated subsequent pages', () async {
      final controller = PagedListController<({int id, String label})>(
        itemKey: (item) => item.id,
      );

      await controller.loadFirstPage(
        fetch: (_) async => const PagedResult(
          items: [(id: 1, label: 'A'), (id: 2, label: 'B')],
          currentPage: 1,
          hasNextPage: true,
        ),
      );

      expect(controller.isLoading, isFalse);
      expect(controller.error, isNull);
      expect(controller.currentPage, 1);
      expect(controller.hasNextPage, isTrue);
      expect(controller.items.map((e) => e.id).toList(), [1, 2]);

      await controller.loadMore(
        fetch: (nextPage, _) async {
          expect(nextPage, 2);
          return const PagedResult(
            items: [(id: 2, label: 'B-dup'), (id: 3, label: 'C')],
            currentPage: 2,
            hasNextPage: false,
          );
        },
      );

      expect(controller.isLoadingMore, isFalse);
      expect(controller.currentPage, 2);
      expect(controller.hasNextPage, isFalse);
      expect(controller.items.map((e) => e.id).toList(), [1, 2, 3]);

      controller.dispose();
    });

    test(
      'rejects stale request tokens and stale background SWR updates',
      () async {
        final controller = PagedListController<String>();
        final firstCompleter = Completer<PagedResult<String>>();
        final secondCompleter = Completer<PagedResult<String>>();
        late int firstToken;
        late int secondToken;

        final firstFuture = controller.loadFirstPage(
          fetch: (token) {
            firstToken = token;
            return firstCompleter.future;
          },
        );

        final secondFuture = controller.loadFirstPage(
          fetch: (token) {
            secondToken = token;
            return secondCompleter.future;
          },
        );

        expect(secondToken, greaterThan(firstToken));

        final staleApplied = controller.applyBackgroundUpdate(
          const PagedResult(
            items: ['stale-swr'],
            currentPage: 1,
            hasNextPage: false,
          ),
          requestToken: firstToken,
        );
        expect(staleApplied, isFalse);

        firstCompleter.complete(
          const PagedResult(
            items: ['stale-primary'],
            currentPage: 1,
            hasNextPage: false,
          ),
        );
        secondCompleter.complete(
          const PagedResult(
            items: ['fresh-primary'],
            currentPage: 1,
            hasNextPage: true,
          ),
        );

        await Future.wait([firstFuture, secondFuture]);
        expect(controller.items, ['fresh-primary']);
        expect(controller.hasNextPage, isTrue);

        final freshApplied = controller.applyBackgroundUpdate(
          const PagedResult(
            items: ['fresh-swr'],
            currentPage: 1,
            hasNextPage: false,
          ),
          requestToken: secondToken,
        );
        expect(freshApplied, isTrue);
        expect(controller.items, ['fresh-swr']);
        expect(controller.hasNextPage, isFalse);

        controller.dispose();
      },
    );

    testWidgets(
      'schedules retry on cold rate limit and cancels pending timer on reset',
      (tester) async {
        final controller = PagedListController<String>();
        var attempts = 0;

        await tester.pumpWidget(
          const MaterialApp(
            builder: FloatingNotificationHost.builder,
            home: Scaffold(body: SizedBox.shrink()),
          ),
        );

        await controller.loadFirstPage(
          fetch: (_) async {
            attempts++;
            if (attempts == 1) {
              throw const RateLimitException(3);
            }
            return const PagedResult(
              items: ['recovered'],
              currentPage: 1,
              hasNextPage: false,
            );
          },
        );

        await tester.pump();
        expect(attempts, 1);
        expect(controller.isLoading, isTrue);
        expect(controller.hasPendingRateLimitRetry, isTrue);

        await tester.pump(const Duration(seconds: 3));
        expect(attempts, 2);
        expect(controller.isLoading, isFalse);
        expect(controller.items, ['recovered']);
        expect(controller.hasPendingRateLimitRetry, isFalse);

        controller.reset(isLoading: false);
        await controller.loadFirstPage(
          fetch: (_) async {
            attempts++;
            throw const RateLimitException(5);
          },
        );
        expect(controller.hasPendingRateLimitRetry, isTrue);

        controller.reset();
        expect(controller.hasPendingRateLimitRetry, isFalse);
        await tester.pump(const Duration(seconds: 6));
        expect(attempts, 3);

        controller.dispose();
      },
    );
  });
}

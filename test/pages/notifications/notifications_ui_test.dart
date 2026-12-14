import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/components/navigation/floating_nav.dart';
import 'package:goodanime/models/activity/user_activity.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/notification/app_notification.dart';
import 'package:goodanime/pages/notifications/page.dart';
import 'package:goodanime/pages/notifications/widgets/notification_card.dart';
import 'package:goodanime/proto/api.pb.dart' as pb_api;
import 'package:goodanime/services/cache/cache.dart';
import 'package:goodanime/services/notification_service.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'anilist_access_token': 'test-token',
    });
    tempDir = await Directory.systemTemp.createTemp('goodanime_notif_ui_');
    CacheStore.instance.resetForTesting();
    CacheStore.instance.setCacheDirectoryForTesting(tempDir);
    RateLimitGuard.resetForTesting();
    NotificationService.resetForTesting();
  });

  tearDown(() async {
    NotificationService.resetForTesting();
    CacheStore.instance.resetForTesting();
    CacheStore.instance.setCacheDirectoryForTesting(null);
    RateLimitGuard.resetForTesting();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  Future<void> pumpUntilSettled(
    WidgetTester tester, {
    Finder? waitForFound,
  }) async {
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      if (waitForFound != null && waitForFound.evaluate().isNotEmpty) {
        break;
      }
    }
    await tester.pumpAndSettle();
  }

  group('FloatingNav notifications FAB', () {
    testWidgets(
      'shows bell FAB with unread badge only when expanded and invokes callback',
      (tester) async {
        NotificationService.seedUnreadCount(120, fromFreshNetwork: true);
        var opened = false;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [
                  Positioned(
                    bottom: 24,
                    right: 20,
                    child: FloatingNav(
                      selectedIndex: 0,
                      onTap: (_) {},
                      onOpenNotifications: () => opened = true,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        expect(find.byIcon(LucideIcons.bell), findsNothing);
        expect(find.text('99+'), findsNothing);

        await tester.tap(find.byIcon(LucideIcons.menu));
        await tester.pumpAndSettle();

        expect(find.byIcon(LucideIcons.bell), findsOneWidget);
        expect(find.text('99+'), findsOneWidget);

        NotificationService.seedUnreadCount(5, fromFreshNetwork: true);
        await tester.pump();
        expect(find.text('5'), findsOneWidget);

        await tester.tap(find.byIcon(LucideIcons.bell));
        await tester.pumpAndSettle();

        expect(opened, isTrue);
        expect(find.byIcon(LucideIcons.bell), findsNothing);
      },
    );

    testWidgets('hides bell FAB when showNotificationsFab is false', (
      tester,
    ) async {
      NotificationService.seedUnreadCount(4, fromFreshNetwork: true);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                Positioned(
                  bottom: 24,
                  right: 20,
                  child: FloatingNav(
                    selectedIndex: -1,
                    onTap: (_) {},
                    showNotificationsFab: false,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(LucideIcons.menu));
      await tester.pumpAndSettle();

      expect(find.byIcon(LucideIcons.bell), findsNothing);
      expect(find.text('4'), findsNothing);
    });
  });

  group('NotificationsPage', () {
    testWidgets(
      'captures session unread count, resets badge on All load, and approves follow request',
      (tester) async {
        NotificationService.seedUnreadCount(1, fromFreshNetwork: true);

        final capturedCalls = <({List<String> typeIn, bool resetCount})>[];
        final followResponded = <({int userId, bool approve})>[];

        final followReq = AppNotification(
          id: 101,
          type: 'FOLLOW_REQUEST',
          createdAt: 1700000000,
          context: 'requested to follow you',
          pending: true,
          userId: 42,
          user: const UserActivityAuthor(id: 42, name: 'Alice'),
        );
        final airing = AppNotification(
          id: 102,
          type: 'AIRING',
          createdAt: 1699999000,
          episode: 5,
          contexts: const <String>['Episode ', ' of ', ' aired.'],
        );

        NotificationService.fetchNotificationsOverride =
            ({
              required int page,
              required int perPage,
              required List<String> typeIn,
              required bool resetNotificationCount,
              required String token,
            }) async {
              capturedCalls.add((
                typeIn: typeIn,
                resetCount: resetNotificationCount,
              ));
              if (typeIn.contains('AIRING')) {
                return NotificationPage(
                  pageInfo: const PageInfo(currentPage: 1, hasNextPage: false),
                  items: <AppNotification>[airing],
                );
              }
              return NotificationPage(
                pageInfo: const PageInfo(currentPage: 1, hasNextPage: false),
                items: <AppNotification>[followReq, airing],
              );
            };

        NotificationService.respondFollowRequestOverride =
            ({
              required int userId,
              required bool approve,
              required String token,
            }) async {
              followResponded.add((userId: userId, approve: approve));
              return pb_api.RespondFollowRequestResponse(
                userId: userId,
                isFollower: approve,
              );
            };

        await tester.pumpWidget(const MaterialApp(home: NotificationsPage()));
        await pumpUntilSettled(
          tester,
          waitForFound: find.byType(NotificationCard),
        );

        expect(capturedCalls.length, 1);
        expect(capturedCalls.first.resetCount, isTrue);
        expect(NotificationService.unreadCount.value, 0);

        final cards = tester
            .widgetList<NotificationCard>(find.byType(NotificationCard))
            .toList();
        expect(cards.length, 2);
        expect(cards[0].isUnread, isTrue);
        expect(cards[1].isUnread, isFalse);

        final approveFinder = find.byIcon(LucideIcons.check);
        expect(approveFinder, findsOneWidget);
        await tester.tap(approveFinder);
        await pumpUntilSettled(tester);

        expect(followResponded, <({int userId, bool approve})>[
          (userId: 42, approve: true),
        ]);
        expect(find.byIcon(LucideIcons.check), findsNothing);
        expect(find.byTooltip('Decline'), findsNothing);

        await tester.tap(find.text('Airing'));
        await pumpUntilSettled(tester);

        expect(capturedCalls.length, 2);
        expect(capturedCalls.last.typeIn, <String>['AIRING']);
        expect(capturedCalls.last.resetCount, isFalse);

        final airingCards = tester
            .widgetList<NotificationCard>(find.byType(NotificationCard))
            .toList();
        expect(airingCards.length, 1);
        expect(airingCards.first.isUnread, isFalse);
      },
    );
  });
}

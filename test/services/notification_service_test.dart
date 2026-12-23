import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/api/ffi_core.dart';
import 'package:goodanime/models/activity/user_activity.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/notification/app_notification.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:goodanime/proto/api.pb.dart' as pb_api;
import 'package:goodanime/proto/viewer.pb.dart' as pb_viewer;
import 'package:goodanime/services/cache/cache.dart';
import 'package:goodanime/services/notification_service.dart';
import 'package:goodanime/services/user_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  AppNotification buildFollowRequest({
    int id = 1,
    int userId = 42,
    bool pending = true,
  }) {
    return AppNotification(
      id: id,
      type: 'FOLLOW_REQUEST',
      createdAt: 1700000000,
      context: 'requested to follow you',
      pending: pending,
      userId: userId,
      user: UserActivityAuthor(id: userId, name: 'Requester$userId'),
    );
  }

  NotificationPage buildPage({
    int currentPage = 1,
    bool hasNextPage = false,
    List<AppNotification> items = const <AppNotification>[],
  }) {
    return NotificationPage(
      pageInfo: PageInfo(hasNextPage: hasNextPage, currentPage: currentPage),
      items: items,
    );
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'anilist_access_token': 'test-token',
    });
    tempDir = await Directory.systemTemp.createTemp('goodanime_notif_test_');
    CacheStore.instance.resetForTesting();
    CacheStore.instance.setCacheDirectoryForTesting(tempDir);
    RateLimitGuard.resetForTesting();
    NotificationService.resetForTesting();
    UserService.resetForTesting();
  });

  tearDown(() async {
    NotificationService.resetForTesting();
    UserService.resetForTesting();
    CacheStore.instance.resetForTesting();
    CacheStore.instance.setCacheDirectoryForTesting(null);
    RateLimitGuard.resetForTesting();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('NotificationService unread count seeding & refresh', () {
    test('seedUnreadCount seeds from cache only when unsynced', () {
      NotificationService.seedUnreadCount(-5);
      expect(NotificationService.unreadCount.value, 0);

      NotificationService.seedUnreadCount(4);
      expect(NotificationService.unreadCount.value, 4);

      NotificationService.seedUnreadCount(2, fromFreshNetwork: true);
      expect(NotificationService.unreadCount.value, 2);

      NotificationService.seedUnreadCount(9);
      expect(NotificationService.unreadCount.value, 2);
    });

    test(
      'cached Viewer never resurrects badge cleared during session',
      () async {
        await CacheStore.instance.writeProto(
          CacheNamespace.viewer,
          'v1:viewer',
          const Viewer(
            id: 10,
            name: 'viewer',
            avatarMedium: '',
            createdAt: 1700000000,
            unreadNotificationCount: 5,
          ).toProto(),
        );
        NotificationService.seedUnreadCount(5);
        expect(NotificationService.unreadCount.value, 5);

        NotificationService.fetchNotificationsOverride =
            ({
              required page,
              required perPage,
              required typeIn,
              required resetNotificationCount,
              required token,
            }) async {
              return buildPage(items: <AppNotification>[buildFollowRequest()]);
            };

        await NotificationService.getNotifications(
          category: NotificationCategory.all,
          resetUnread: true,
        );
        expect(NotificationService.unreadCount.value, 0);

        NotificationService.seedUnreadCount(5);
        expect(NotificationService.unreadCount.value, 0);
      },
    );

    test(
      'refreshUnreadCount honors cooldown unless forced and swallows errors when not forced',
      () async {
        var now = DateTime(2026, 1, 1, 12);
        NotificationService.clock = () => now;
        var fetchCalls = 0;
        var nextCount = 3;

        NotificationService.fetchUnreadCountOverride =
            ({required token}) async {
              fetchCalls++;
              return nextCount;
            };

        expect(await NotificationService.refreshUnreadCount(), 3);
        expect(fetchCalls, 1);

        nextCount = 8;
        now = now.add(const Duration(minutes: 4));
        expect(await NotificationService.refreshUnreadCount(), 3);
        expect(fetchCalls, 1);

        expect(await NotificationService.refreshUnreadCount(force: true), 8);
        expect(fetchCalls, 2);

        now = now.add(const Duration(minutes: 6));
        NotificationService.fetchUnreadCountOverride =
            ({required token}) async {
              fetchCalls++;
              throw const RateLimitException(60);
            };
        expect(await NotificationService.refreshUnreadCount(), 8);
        expect(fetchCalls, 3);

        await expectLater(
          NotificationService.refreshUnreadCount(force: true),
          throwsA(isA<RateLimitException>()),
        );
      },
    );

    test(
      'UserService.getViewer seeds unreadCount from cache and network',
      () async {
        await CacheStore.instance.writeProto(
          CacheNamespace.viewer,
          'v1:viewer',
          const Viewer(
            id: 10,
            name: 'viewer',
            avatarMedium: '',
            createdAt: 1700000000,
            unreadNotificationCount: 6,
          ).toProto(),
        );

        final cached = await UserService.getViewer();
        expect(cached?.unreadNotificationCount, 6);
        expect(NotificationService.unreadCount.value, 6);

        UserService.fetchViewerOverride = (_) async => const Viewer(
          id: 10,
          name: 'viewer',
          avatarMedium: '',
          createdAt: 1700000000,
          unreadNotificationCount: 11,
        );
        final fresh = await UserService.getViewer(forceRefresh: true);
        expect(fresh?.unreadNotificationCount, 11);
        expect(NotificationService.unreadCount.value, 11);
      },
    );
  });

  group('NotificationService getNotifications & follow request patching', () {
    test(
      'resetUnread clears unreadCount and patches cached Viewer only on network success',
      () async {
        await CacheStore.instance.writeProto(
          CacheNamespace.viewer,
          'v1:viewer',
          const Viewer(
            id: 10,
            name: 'viewer',
            avatarMedium: '',
            createdAt: 1700000000,
            unreadNotificationCount: 4,
          ).toProto(),
        );
        NotificationService.seedUnreadCount(4);

        NotificationService.fetchNotificationsOverride =
            ({
              required page,
              required perPage,
              required typeIn,
              required resetNotificationCount,
              required token,
            }) async {
              throw const RateLimitException(30);
            };

        await expectLater(
          NotificationService.getNotifications(
            category: NotificationCategory.all,
            resetUnread: true,
          ),
          throwsA(isA<RateLimitException>()),
        );
        expect(NotificationService.unreadCount.value, 4);
        final untouchedViewer = await CacheStore.instance.readProto(
          CacheNamespace.viewer,
          'v1:viewer',
          pb_viewer.Viewer.fromBuffer,
        );
        expect(untouchedViewer?.value.unreadNotificationCount, 4);

        var capturedReset = false;
        NotificationService.fetchNotificationsOverride =
            ({
              required page,
              required perPage,
              required typeIn,
              required resetNotificationCount,
              required token,
            }) async {
              capturedReset = resetNotificationCount;
              return buildPage(items: <AppNotification>[buildFollowRequest()]);
            };

        final result = await NotificationService.getNotifications(
          category: NotificationCategory.all,
          resetUnread: true,
        );
        expect(capturedReset, isTrue);
        expect(result.items, hasLength(1));
        expect(NotificationService.unreadCount.value, 0);

        final patchedViewer = await CacheStore.instance.readProto(
          CacheNamespace.viewer,
          'v1:viewer',
          pb_viewer.Viewer.fromBuffer,
        );
        expect(patchedViewer?.value.unreadNotificationCount, 0);
      },
    );

    test(
      'page 1 and page > 1 use SWR cache when reset is not needed and forceRefresh bypasses cache',
      () async {
        var calls = 0;
        NotificationService.fetchNotificationsOverride =
            ({
              required page,
              required perPage,
              required typeIn,
              required resetNotificationCount,
              required token,
            }) async {
              calls++;
              return buildPage(
                currentPage: page,
                hasNextPage: page == 1,
                items: <AppNotification>[buildFollowRequest(id: page)],
              );
            };

        final first = await NotificationService.getNotifications(
          category: NotificationCategory.follows,
        );
        final cached = await NotificationService.getNotifications(
          category: NotificationCategory.follows,
        );
        expect(first.items.first.id, 1);
        expect(cached.items.first.id, 1);
        expect(calls, 1);

        final page2 = await NotificationService.getNotifications(
          category: NotificationCategory.follows,
          page: 2,
          resetUnread: true,
        );
        final page2Again = await NotificationService.getNotifications(
          category: NotificationCategory.follows,
          page: 2,
        );
        expect(page2.items.first.id, 2);
        expect(page2Again.items.first.id, 2);
        expect(calls, 2);

        final page2Forced = await NotificationService.getNotifications(
          category: NotificationCategory.follows,
          page: 2,
          forceRefresh: true,
        );
        expect(page2Forced.items.first.id, 2);
        expect(calls, 3);
      },
    );

    test(
      'respondFollowRequest patches cached FOLLOW_REQUEST pending state',
      () async {
        final followItem = buildFollowRequest(id: 99, userId: 505);
        await CacheStore.instance.writeProto(
          CacheNamespace.notifications,
          'v1:all:p1',
          buildPage(items: <AppNotification>[followItem]).toProto(),
        );
        await CacheStore.instance.writeProto(
          CacheNamespace.notifications,
          'v1:follows:p1',
          buildPage(items: <AppNotification>[followItem]).toProto(),
        );

        var calledApprove = false;
        var calledUserId = 0;
        NotificationService.respondFollowRequestOverride =
            ({required userId, required approve, required token}) async {
              calledUserId = userId;
              calledApprove = approve;
              return pb_api.RespondFollowRequestResponse(
                userId: userId,
                isFollower: approve,
              );
            };

        final response = await NotificationService.respondFollowRequest(
          userId: 505,
          notificationId: 99,
          approve: true,
        );
        expect(calledUserId, 505);
        expect(calledApprove, isTrue);
        expect(response.isFollower, isTrue);

        final allAfter = await NotificationService.getNotifications(
          category: NotificationCategory.all,
        );
        final followsAfter = await NotificationService.getNotifications(
          category: NotificationCategory.follows,
        );
        expect(allAfter.items.single.pending, isFalse);
        expect(followsAfter.items.single.pending, isFalse);
      },
    );

    test('clear resets unreadCount and cooldown', () async {
      var calls = 0;
      NotificationService.fetchUnreadCountOverride = ({required token}) async {
        calls++;
        return 7;
      };

      expect(await NotificationService.refreshUnreadCount(), 7);
      expect(NotificationService.unreadCount.value, 7);
      expect(calls, 1);

      NotificationService.clear();
      expect(NotificationService.unreadCount.value, 0);

      expect(await NotificationService.refreshUnreadCount(), 7);
      expect(calls, 2);
    });
  });
}

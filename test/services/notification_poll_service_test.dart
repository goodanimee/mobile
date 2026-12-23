import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/api/ffi_core.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/models/notification/app_notification.dart';
import 'package:goodanime/pages/notifications/page.dart';
import 'package:goodanime/services/app_settings_service.dart';
import 'package:goodanime/services/auth_service.dart';
import 'package:goodanime/services/cache/rate_limit.dart';
import 'package:goodanime/services/floating_notification_service.dart';
import 'package:goodanime/services/notification_platform.dart';
import 'package:goodanime/services/notification_poll_service.dart';
import 'package:goodanime/services/notification_service.dart';
import 'package:goodanime/theme/animations.dart';
import 'package:goodanime/utils/app_navigation.dart';
import 'package:material_ui/material_ui.dart' hide Title;
import 'package:shared_preferences/shared_preferences.dart';

AppNotification _makeNotification(int id, {String type = 'AIRING'}) {
  return AppNotification(
    id: id,
    type: type,
    createdAt: 1700000000,
    episode: id,
    contexts: const <String>['Episode ', ' of ', ' aired'],
    context: 'Notification $id',
  );
}

NotificationPage _makePage(List<AppNotification> items) {
  return NotificationPage(
    pageInfo: const PageInfo(currentPage: 1, hasNextPage: false),
    items: items,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late DateTime fakeNow;

  setUp(() async {
    fakeNow = DateTime.utc(2026, 12, 22, 12);
    SharedPreferences.setMockInitialValues(<String, Object>{});
    AppSettingsService.resetForTesting();
    NotificationService.resetForTesting();
    NotificationPlatform.resetForTesting();
    NotificationPollService.resetForTesting();
    FloatingNotificationService.resetForTesting();
    RateLimitGuard.resetForTesting();
    AppNavigation.resetToastThrottles();
    AppNavigation.isNotificationsPageOpen = false;
    NotificationPollService.clock = () => fakeNow;
    NotificationPlatform.consumePendingOpenNotificationsOverride = () async =>
        false;
    await AuthService.saveToken('test-token', expiresInSeconds: 3600);
  });

  tearDown(() {
    AppSettingsService.resetForTesting();
    NotificationService.resetForTesting();
    NotificationPlatform.resetForTesting();
    NotificationPollService.resetForTesting();
    FloatingNotificationService.resetForTesting();
    RateLimitGuard.resetForTesting();
    AppNavigation.resetToastThrottles();
    AppNavigation.isNotificationsPageOpen = false;
  });

  test(
    'RateLimitGuard allows notification checks inside reserve and unknown, denies at zero',
    () {
      RateLimitGuard.remainingQuotaProvider = () => 10;
      expect(RateLimitGuard.canRunNotificationCheck(), isTrue);
      expect(RateLimitGuard.canRunBackgroundRefresh(), isFalse);

      RateLimitGuard.remainingQuotaProvider = () => -1;
      expect(RateLimitGuard.canRunNotificationCheck(), isTrue);

      RateLimitGuard.remainingQuotaProvider = () => 0;
      expect(RateLimitGuard.canRunNotificationCheck(), isFalse);
    },
  );

  test(
    'first poll seeds watermark silently; subsequent poll alerts up to 5 newest with 1 API call',
    () async {
      var fetchCalls = 0;
      var latestItems = <AppNotification>[
        _makeNotification(10),
        _makeNotification(9),
      ];
      NotificationPollService.fetchLatestOverride =
          ({
            required page,
            required perPage,
            required typeIn,
            required resetNotificationCount,
            required token,
          }) async {
            fetchCalls++;
            expect(page, 1);
            expect(perPage, 10);
            expect(typeIn, isEmpty);
            expect(resetNotificationCount, isFalse);
            return _makePage(latestItems);
          };

      final firstResult = await NotificationPollService.checkNowForeground();
      expect(firstResult, isEmpty);
      expect(fetchCalls, 1);
      expect(FloatingNotificationService.banners.value, isEmpty);

      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getInt(NotificationPollService.lastSeenNotificationIdPrefKey),
        10,
      );

      final skipped = await NotificationPollService.checkNowForeground();
      expect(skipped, isEmpty);
      expect(fetchCalls, 1);

      fakeNow = fakeNow.add(kAnimNotificationPollInterval);
      latestItems = <AppNotification>[
        _makeNotification(17),
        _makeNotification(16),
        _makeNotification(15),
        _makeNotification(14),
        _makeNotification(13),
        _makeNotification(12),
        _makeNotification(11),
        _makeNotification(10),
      ];

      final opened = <int>[];
      NotificationPollService.openNotificationsOverride = () => opened.add(1);

      final secondResult = await NotificationPollService.checkNowForeground();
      expect(fetchCalls, 2);
      expect(secondResult.map((n) => n.id).toList(), [17, 16, 15, 14, 13]);
      expect(FloatingNotificationService.banners.value.length, 5);
      expect(
        FloatingNotificationService.banners.value.first.title,
        'New Episode Aired',
      );
      expect(
        FloatingNotificationService.banners.value.first.body,
        'Episode 17 aired',
      );
      expect(
        prefs.getInt(NotificationPollService.lastSeenNotificationIdPrefKey),
        17,
      );

      FloatingNotificationService.banners.value.first.onTap?.call();
      expect(opened.length, 1);
    },
  );

  testWidgets(
    'AppNavigation.toNotifications does not push a duplicate NotificationsPage when open',
    (tester) async {
      NotificationService.fetchNotificationsOverride =
          ({
            required page,
            required perPage,
            required typeIn,
            required resetNotificationCount,
            required token,
          }) async => _makePage(const <AppNotification>[]);

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: AppNavigation.navigatorKey,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () {
                    unawaited(AppNavigation.toNotifications(context));
                    unawaited(AppNavigation.toNotifications(context));
                  },
                  child: const Text('Open Notifications'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Notifications'));
      await tester.pump();
      await tester.pump(kAnimStandard);

      expect(find.byType(NotificationsPage), findsOneWidget);
      expect(AppNavigation.isNotificationsPageOpen, isTrue);

      AppNavigation.navigatorKey.currentState?.pop();
      await tester.pump();
      await tester.pump(kAnimStandard + const Duration(milliseconds: 50));

      expect(find.byType(NotificationsPage), findsNothing);
      expect(AppNavigation.isNotificationsPageOpen, isFalse);
    },
  );

  test(
    'first-launch permission prompts once; grant enables and schedules, deny never reprompts',
    () async {
      var requestCalls = 0;
      var scheduleCalls = 0;
      var cancelCalls = 0;

      NotificationPlatform.requestPermissionOverride = () async {
        requestCalls++;
        return const NotificationPermissionResult(granted: true);
      };
      NotificationPlatform.checkPermissionOverride = () async =>
          const NotificationPermissionResult(granted: true);
      NotificationPlatform.schedulePeriodicCheckOverride = (_) async {
        scheduleCalls++;
      };
      NotificationPlatform.cancelPeriodicCheckOverride = () async {
        cancelCalls++;
      };

      await NotificationPollService.handleFirstLaunchPermissionIfNeeded(
        isAuthenticated: true,
      );
      expect(requestCalls, 1);
      expect(scheduleCalls, 1);
      expect(AppSettingsService.pushNotificationsEnabled.value, isTrue);

      await NotificationPollService.handleFirstLaunchPermissionIfNeeded(
        isAuthenticated: true,
      );
      expect(requestCalls, 1);
      expect(scheduleCalls, 2);

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(
        AppSettingsService.notificationPermissionRequestedPrefKey,
      );
      await AppSettingsService.setPushNotificationsEnabled(false);

      NotificationPlatform.requestPermissionOverride = () async {
        requestCalls++;
        return const NotificationPermissionResult(granted: false);
      };
      NotificationPlatform.checkPermissionOverride = () async =>
          const NotificationPermissionResult(granted: false);

      await NotificationPollService.handleFirstLaunchPermissionIfNeeded(
        isAuthenticated: true,
      );
      expect(requestCalls, 2);
      expect(cancelCalls, 1);
      expect(AppSettingsService.pushNotificationsEnabled.value, isFalse);

      await NotificationPollService.handleFirstLaunchPermissionIfNeeded(
        isAuthenticated: true,
      );
      expect(requestCalls, 2);
    },
  );

  test(
    'externally revoked permission turns off push setting and cancels WorkManager on launch',
    () async {
      var cancelCalls = 0;
      var requestCalls = 0;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(
        AppSettingsService.notificationPermissionRequestedPrefKey,
        true,
      );
      await AppSettingsService.setPushNotificationsEnabled(true);

      NotificationPlatform.requestPermissionOverride = () async {
        requestCalls++;
        return const NotificationPermissionResult(granted: false);
      };
      NotificationPlatform.checkPermissionOverride = () async =>
          const NotificationPermissionResult(granted: false);
      NotificationPlatform.cancelPeriodicCheckOverride = () async {
        cancelCalls++;
      };

      await NotificationPollService.handleFirstLaunchPermissionIfNeeded(
        isAuthenticated: true,
      );
      expect(requestCalls, 0);
      expect(cancelCalls, 1);
      expect(AppSettingsService.pushNotificationsEnabled.value, isFalse);
    },
  );

  test(
    'settings toggle handles off, non-permanent reprompt, permanently denied toast + resume recovery',
    () async {
      var cancelCalls = 0;
      var scheduleCalls = 0;
      var openSettingsCalls = 0;
      var requestCalls = 0;
      var permission = const NotificationPermissionResult(granted: true);

      NotificationPlatform.cancelPeriodicCheckOverride = () async {
        cancelCalls++;
      };
      NotificationPlatform.schedulePeriodicCheckOverride = (_) async {
        scheduleCalls++;
      };
      NotificationPlatform.openNotificationSettingsOverride = () async {
        openSettingsCalls++;
      };
      NotificationPlatform.checkPermissionOverride = () async => permission;
      NotificationPlatform.requestPermissionOverride = () async {
        requestCalls++;
        return permission;
      };

      await AppSettingsService.setPushNotificationsEnabled(true);
      await NotificationPollService.setPushNotificationsEnabled(
        false,
        isAuthenticated: true,
      );
      expect(AppSettingsService.pushNotificationsEnabled.value, isFalse);
      expect(cancelCalls, 1);

      var fetchCalls = 0;
      NotificationPollService.fetchLatestOverride =
          ({
            required page,
            required perPage,
            required typeIn,
            required resetNotificationCount,
            required token,
          }) async {
            fetchCalls++;
            return _makePage(<AppNotification>[_makeNotification(1)]);
          };
      await NotificationPollService.checkNowForeground(force: true);
      expect(fetchCalls, 1);

      permission = const NotificationPermissionResult(granted: false);
      await NotificationPollService.setPushNotificationsEnabled(
        true,
        isAuthenticated: true,
      );
      expect(requestCalls, 1);
      expect(AppSettingsService.pushNotificationsEnabled.value, isFalse);
      expect(openSettingsCalls, 0);

      permission = const NotificationPermissionResult(
        granted: false,
        permanentlyDenied: true,
      );
      await NotificationPollService.setPushNotificationsEnabled(
        true,
        isAuthenticated: true,
      );
      expect(AppSettingsService.pushNotificationsEnabled.value, isFalse);
      expect(openSettingsCalls, 1);
      expect(
        FloatingNotificationService.toastState.value.current?.message,
        'Notification permission is denied. Enable it in system settings.',
      );

      permission = const NotificationPermissionResult(granted: true);
      await NotificationPollService.onAppResumed(isAuthenticated: true);
      expect(AppSettingsService.pushNotificationsEnabled.value, isTrue);
      expect(scheduleCalls, 1);
    },
  );

  test(
    'transient fetch error does not persist lastPollMs and background poll always completes',
    () async {
      var completeCalls = 0;
      NotificationPlatform.completeBackgroundCheckOverride = () async {
        completeCalls++;
      };
      NotificationPollService.fetchLatestOverride =
          ({
            required page,
            required perPage,
            required typeIn,
            required resetNotificationCount,
            required token,
          }) async {
            throw const RateLimitException(60);
          };

      final fgResult = await NotificationPollService.checkNowForeground();
      expect(fgResult, isEmpty);

      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getInt(NotificationPollService.lastNotificationPollMsPrefKey),
        isNull,
      );

      await prefs.setBool(
        AppSettingsService.pushNotificationsEnabledPrefKey,
        true,
      );
      await NotificationPollService.runBackgroundPoll();
      expect(completeCalls, 1);
      expect(
        prefs.getInt(NotificationPollService.lastNotificationPollMsPrefKey),
        isNull,
      );
    },
  );

  test(
    'missing token, expired token, and exhausted quota skip the API call',
    () async {
      var fetchCalls = 0;
      NotificationPollService.fetchLatestOverride =
          ({
            required page,
            required perPage,
            required typeIn,
            required resetNotificationCount,
            required token,
          }) async {
            fetchCalls++;
            return _makePage(<AppNotification>[_makeNotification(1)]);
          };

      await AuthService.clearToken();
      await NotificationPollService.checkNowForeground(force: true);
      expect(fetchCalls, 0);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('anilist_access_token', 'expired-token');
      await prefs.setInt(
        'anilist_token_expiry',
        fakeNow.millisecondsSinceEpoch - 1,
      );
      await NotificationPollService.checkNowForeground(force: true);
      expect(fetchCalls, 0);

      await AuthService.saveToken('fresh-token', expiresInSeconds: 3600);
      RateLimitGuard.remainingQuotaProvider = () => 0;
      await NotificationPollService.checkNowForeground(force: true);
      expect(fetchCalls, 0);
    },
  );

  test(
    'cross-isolate prefs updates are picked up via reload before polling',
    () async {
      var fetchCalls = 0;
      NotificationPollService.fetchLatestOverride =
          ({
            required page,
            required perPage,
            required typeIn,
            required resetNotificationCount,
            required token,
          }) async {
            fetchCalls++;
            return _makePage(<AppNotification>[_makeNotification(10)]);
          };

      await SharedPreferences.getInstance();
      SharedPreferences.setMockInitialValues(<String, Object>{
        'anilist_access_token': 'test-token',
        NotificationPollService.lastSeenNotificationIdPrefKey: 10,
        NotificationPollService.lastNotificationPollMsPrefKey:
            fakeNow.millisecondsSinceEpoch,
      });

      final skipped = await NotificationPollService.checkNowForeground();
      expect(skipped, isEmpty);
      expect(fetchCalls, 0);

      fakeNow = fakeNow.add(kAnimNotificationPollInterval);
      final afterReload = await NotificationPollService.checkNowForeground();
      expect(fetchCalls, 1);
      expect(afterReload, isEmpty);
    },
  );

  test(
    'in-flight check completing after sign out writes no stale prefs, unread count, or banners',
    () async {
      final completer = Completer<NotificationPage>();
      NotificationPollService.fetchLatestOverride =
          ({
            required page,
            required perPage,
            required typeIn,
            required resetNotificationCount,
            required token,
          }) => completer.future;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(
        NotificationPollService.lastSeenNotificationIdPrefKey,
        1,
      );

      final checkFuture = NotificationPollService.checkNowForeground();
      await NotificationPollService.onSignedOut();
      completer.complete(_makePage(<AppNotification>[_makeNotification(5)]));

      final items = await checkFuture;
      expect(items, isEmpty);
      expect(FloatingNotificationService.banners.value, isEmpty);
      expect(NotificationService.unreadCount.value, 0);
      expect(
        prefs.getInt(NotificationPollService.lastSeenNotificationIdPrefKey),
        isNull,
      );
      expect(
        prefs.getInt(NotificationPollService.lastNotificationPollMsPrefKey),
        isNull,
      );
    },
  );

  test(
    'onAppResumed does not consume pending open intent while unauthenticated',
    () async {
      var consumeCalls = 0;
      NotificationPlatform.consumePendingOpenNotificationsOverride = () async {
        consumeCalls++;
        return true;
      };

      await NotificationPollService.onAppResumed(isAuthenticated: false);
      expect(consumeCalls, 0);
    },
  );

  test(
    'runBackgroundPoll respects toggle off, posts up to 5 items when on, and always completes',
    () async {
      var completeCalls = 0;
      List<Map<String, Object?>>? postedItems;
      NotificationPlatform.completeBackgroundCheckOverride = () async {
        completeCalls++;
      };
      NotificationPlatform.showBackgroundNotificationsOverride = (items) async {
        postedItems = items;
      };
      NotificationPollService.fetchLatestOverride =
          ({
            required page,
            required perPage,
            required typeIn,
            required resetNotificationCount,
            required token,
          }) async {
            return _makePage(<AppNotification>[
              _makeNotification(30),
              _makeNotification(29),
              _makeNotification(28),
              _makeNotification(27),
              _makeNotification(26),
              _makeNotification(25),
            ]);
          };

      await NotificationPollService.runBackgroundPoll();
      expect(postedItems, isNull);
      expect(completeCalls, 1);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(
        AppSettingsService.pushNotificationsEnabledPrefKey,
        true,
      );
      await prefs.setInt(
        NotificationPollService.lastSeenNotificationIdPrefKey,
        20,
      );

      await NotificationPollService.runBackgroundPoll();
      expect(postedItems, isNotNull);
      expect(postedItems!.length, 5);
      expect(postedItems!.map((e) => e['id']).toList(), [30, 29, 28, 27, 26]);
      expect(completeCalls, 2);
    },
  );

  test(
    'sign out clears watermark and poll timestamp; markSeenThrough prevents duplicate alerts',
    () async {
      var cancelCalls = 0;
      NotificationPlatform.cancelPeriodicCheckOverride = () async {
        cancelCalls++;
      };
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(
        NotificationPollService.lastSeenNotificationIdPrefKey,
        50,
      );
      await prefs.setInt(
        NotificationPollService.lastNotificationPollMsPrefKey,
        fakeNow.millisecondsSinceEpoch,
      );

      await NotificationPollService.markSeenThrough(60);
      expect(
        prefs.getInt(NotificationPollService.lastSeenNotificationIdPrefKey),
        60,
      );

      await NotificationPollService.markSeenThrough(40);
      expect(
        prefs.getInt(NotificationPollService.lastSeenNotificationIdPrefKey),
        60,
      );

      NotificationPollService.fetchLatestOverride =
          ({
            required page,
            required perPage,
            required typeIn,
            required resetNotificationCount,
            required token,
          }) async {
            return _makePage(<AppNotification>[_makeNotification(60)]);
          };
      final items = await NotificationPollService.checkNowForeground(
        force: true,
      );
      expect(items, isEmpty);

      await NotificationPollService.onSignedOut();
      expect(cancelCalls, 1);
      expect(
        prefs.getInt(NotificationPollService.lastSeenNotificationIdPrefKey),
        isNull,
      );
      expect(
        prefs.getInt(NotificationPollService.lastNotificationPollMsPrefKey),
        isNull,
      );
    },
  );

  test(
    'formats all 4 Media notification subtypes with expected title, body, and cover art',
    () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(
        NotificationPollService.lastSeenNotificationIdPrefKey,
        100,
      );

      final sampleMedia = MediaMin(
        id: 182255,
        type: 'ANIME',
        title: const Title(
          english: "Frieren: Beyond Journey's End Season 2",
          native: '',
          romaji: 'Sousou no Frieren 2nd Season',
          userPreferred: 'Sousou no Frieren 2nd Season',
        ),
        averageScore: 90,
        coverImage: const CoverImage(
          medium: 'https://example.com/frieren-med.jpg',
          large: 'https://example.com/frieren-large.jpg',
          extraLarge: '',
          color: '',
        ),
        episodes: 12,
        chapters: 0,
        volumes: 0,
        format: 'TV',
        isAdult: false,
        isFavourite: false,
        siteUrl: '',
      );

      NotificationPollService.fetchLatestOverride =
          ({
            required page,
            required perPage,
            required typeIn,
            required resetNotificationCount,
            required token,
          }) async => _makePage(<AppNotification>[
            AppNotification(
              id: 105,
              type: 'MEDIA_DELETION',
              deletedMediaTitle: 'Removed Show',
              reason: 'Duplicate entry',
            ),
            AppNotification(
              id: 104,
              type: 'MEDIA_MERGE',
              media: sampleMedia,
              deletedMediaTitles: const <String>['Old Entry A', 'Old Entry B'],
              reason: 'Consolidated',
            ),
            AppNotification(
              id: 103,
              type: 'MEDIA_DATA_CHANGE',
              media: sampleMedia,
              reason: 'Updated synopsis',
            ),
            AppNotification(
              id: 102,
              type: 'MEDIA_DATA_CHANGE',
              media: sampleMedia,
            ),
            AppNotification(
              id: 101,
              type: 'RELATED_MEDIA_ADDITION',
              media: sampleMedia,
            ),
          ]);

      await NotificationPollService.checkNowForeground(force: true);
      final banners = FloatingNotificationService.banners.value;
      expect(banners.length, 5);

      final deletion = banners[0];
      expect(deletion.title, 'Removed Show');
      expect(deletion.body, 'Deleted from AniList: Duplicate entry');
      expect(deletion.imageUrl, isNull);
      expect(deletion.isCircularImage, isFalse);

      final merge = banners[1];
      expect(merge.title, 'Sousou no Frieren 2nd Season');
      expect(
        merge.body,
        'Old Entry A, Old Entry B merged into this entry: Consolidated',
      );
      expect(merge.imageUrl, 'https://example.com/frieren-large.jpg');
      expect(merge.isCircularImage, isFalse);

      final changeWithReason = banners[2];
      expect(changeWithReason.title, 'Sousou no Frieren 2nd Season');
      expect(changeWithReason.body, 'Updated synopsis');
      expect(
        changeWithReason.imageUrl,
        'https://example.com/frieren-large.jpg',
      );
      expect(changeWithReason.isCircularImage, isFalse);

      final changeNoReason = banners[3];
      expect(changeNoReason.title, 'Sousou no Frieren 2nd Season');
      expect(changeNoReason.body, 'Received site data changes');
      expect(changeNoReason.imageUrl, 'https://example.com/frieren-large.jpg');
      expect(changeNoReason.isCircularImage, isFalse);

      final related = banners[4];
      expect(related.title, 'Sousou no Frieren 2nd Season');
      expect(related.body, 'Recently got added to AniList');
      expect(related.imageUrl, 'https://example.com/frieren-large.jpg');
      expect(related.isCircularImage, isFalse);
    },
  );

  test(
    'formats Activity notifications with username title, circular avatar, and fallback',
    () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(
        NotificationPollService.lastSeenNotificationIdPrefKey,
        200,
      );

      final withUser = AppNotification(
        id: 202,
        type: 'ACTIVITY_REPLY',
        context: ' replied to your activity',
        user: const UserActivityAuthor(
          id: 2,
          name: 'SampleUser',
          avatarLarge: 'https://example.com/sampleuser.png',
        ),
      );
      final withoutUser = AppNotification(
        id: 201,
        type: 'ACTIVITY_LIKE',
        context: ' liked your activity',
      );

      NotificationPollService.fetchLatestOverride =
          ({
            required page,
            required perPage,
            required typeIn,
            required resetNotificationCount,
            required token,
          }) async => _makePage(<AppNotification>[withUser, withoutUser]);

      await NotificationPollService.checkNowForeground(force: true);
      final banners = FloatingNotificationService.banners.value;
      expect(banners.length, 2);

      expect(banners[0].title, 'SampleUser');
      expect(banners[0].body, 'Replied to your activity');
      expect(banners[0].imageUrl, 'https://example.com/sampleuser.png');
      expect(banners[0].isCircularImage, isTrue);

      expect(banners[1].title, 'Activity');
      expect(banners[1].body, 'Liked your activity');
      expect(banners[1].imageUrl, isNull);
      expect(banners[1].isCircularImage, isTrue);
    },
  );

  test(
    'formats Follows, Forum, and Submissions notifications correctly',
    () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(
        NotificationPollService.lastSeenNotificationIdPrefKey,
        300,
      );

      const sampleAuthor = UserActivityAuthor(
        id: 2,
        name: 'SampleUser',
        avatarLarge: 'https://example.com/sampleuser.png',
      );
      final sampleMedia = MediaMin(
        id: 1,
        type: 'ANIME',
        title: const Title(
          english: 'Cowboy Bebop',
          native: '',
          romaji: 'Cowboy Bebop',
          userPreferred: 'Cowboy Bebop',
        ),
        averageScore: 88,
        coverImage: const CoverImage(
          medium: '',
          large: 'https://example.com/bebop.jpg',
          extraLarge: '',
          color: '',
        ),
        episodes: 26,
        chapters: 0,
        volumes: 0,
        format: 'TV',
        isAdult: false,
        isFavourite: false,
        siteUrl: '',
      );

      NotificationPollService.fetchLatestOverride =
          ({
            required page,
            required perPage,
            required typeIn,
            required resetNotificationCount,
            required token,
          }) async => _makePage(<AppNotification>[
            AppNotification(
              id: 305,
              type: 'CHARACTER_SUBMISSION_UPDATE',
              status: 'PARTIALLY_ACCEPTED',
              notes: 'Minor edit',
              character: const CharacterMin(
                id: 10,
                name: CharacterName(
                  full: 'Spike Spiegel',
                  alternative: <String>[],
                  alternativeSpoiler: <String>[],
                ),
                image: CharacterImage(large: 'https://example.com/spike.jpg'),
              ),
            ),
            AppNotification(
              id: 304,
              type: 'MEDIA_SUBMISSION_UPDATE',
              status: 'ACCEPTED',
              media: sampleMedia,
            ),
            AppNotification(
              id: 303,
              type: 'THREAD_COMMENT_REPLY',
              context: 'replied to your comment',
              user: sampleAuthor,
            ),
            AppNotification(
              id: 302,
              type: 'THREAD_COMMENT_REPLY',
              context: 'replied to your comment',
              user: sampleAuthor,
              thread: const NotificationThread(id: 55, title: 'Best Opening?'),
            ),
            AppNotification(
              id: 301,
              type: 'FOLLOWING',
              context: 'started following you',
              user: sampleAuthor,
            ),
          ]);

      await NotificationPollService.checkNowForeground(force: true);
      final banners = FloatingNotificationService.banners.value;
      expect(banners.length, 5);

      expect(banners[0].title, 'Spike Spiegel');
      expect(banners[0].body, 'Submission partially accepted: Minor edit');
      expect(banners[0].imageUrl, 'https://example.com/spike.jpg');
      expect(banners[0].isCircularImage, isTrue);

      expect(banners[1].title, 'Cowboy Bebop');
      expect(banners[1].body, 'Submission accepted');
      expect(banners[1].imageUrl, 'https://example.com/bebop.jpg');
      expect(banners[1].isCircularImage, isFalse);

      expect(banners[2].title, 'SampleUser');
      expect(banners[2].body, 'Replied to your comment');
      expect(banners[2].imageUrl, 'https://example.com/sampleuser.png');
      expect(banners[2].isCircularImage, isTrue);

      expect(banners[3].title, 'Best Opening?');
      expect(banners[3].body, 'SampleUser replied to your comment');
      expect(banners[3].imageUrl, 'https://example.com/sampleuser.png');
      expect(banners[3].isCircularImage, isTrue);

      expect(banners[4].title, 'SampleUser');
      expect(banners[4].body, 'Started following you');
      expect(banners[4].imageUrl, 'https://example.com/sampleuser.png');
      expect(banners[4].isCircularImage, isTrue);
    },
  );

  test(
    'treats Unknown media displayTitle as missing for airing and submission fallbacks',
    () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(
        NotificationPollService.lastSeenNotificationIdPrefKey,
        400,
      );

      const unknownMedia = MediaMin(
        id: 99,
        type: 'ANIME',
        title: Title(english: '', native: '', romaji: '', userPreferred: ''),
        averageScore: 0,
        coverImage: CoverImage(
          medium: '',
          large: '',
          extraLarge: '',
          color: '',
        ),
        episodes: 0,
        chapters: 0,
        volumes: 0,
        format: 'TV',
        isAdult: false,
        isFavourite: false,
        siteUrl: '',
      );

      NotificationPollService.fetchLatestOverride =
          ({
            required page,
            required perPage,
            required typeIn,
            required resetNotificationCount,
            required token,
          }) async => _makePage(<AppNotification>[
            AppNotification(
              id: 402,
              type: 'MEDIA_SUBMISSION_UPDATE',
              status: 'ACCEPTED',
              submittedTitle: 'Fallback Submitted Title',
              media: unknownMedia,
            ),
            AppNotification(
              id: 401,
              type: 'AIRING',
              episode: 3,
              media: unknownMedia,
            ),
          ]);

      await NotificationPollService.checkNowForeground(force: true);
      final banners = FloatingNotificationService.banners.value;
      expect(banners.length, 2);

      expect(banners[0].title, 'Fallback Submitted Title');
      expect(banners[0].body, 'Submission accepted');
      expect(banners[1].title, 'New Episode Aired');
      expect(banners[1].body, 'Episode 3 aired');
    },
  );
}

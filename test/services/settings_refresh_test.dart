import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/api/ffi_core.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/components/settings/settings.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:goodanime/services/app_settings_service.dart';
import 'package:goodanime/services/auth_service.dart';
import 'package:goodanime/services/cache/cache.dart';
import 'package:goodanime/services/floating_notification_service.dart';
import 'package:goodanime/services/user_service.dart';
import 'package:goodanime/utils/app_navigation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Viewer _sampleViewer({
  int id = 7,
  String titleLanguage = 'ENGLISH',
  String staffNameLanguage = 'ROMAJI_WESTERN',
  bool displayAdultContent = true,
  bool includeAdultContentInSearch = true,
  bool displayAdultActivities = true,
  bool restrictMessagesToFollowing = true,
  String timezone = '-05:00',
  int activityMergeTime = 120,
  bool airingNotifications = false,
  Map<String, bool>? notificationOptions,
  String privacy = 'PRIVATE',
}) {
  return Viewer(
    id: id,
    name: 'TestUser',
    avatarMedium: '',
    createdAt: 0,
    titleLanguage: titleLanguage,
    staffNameLanguage: staffNameLanguage,
    displayAdultContent: displayAdultContent,
    includeAdultContentInSearch: includeAdultContentInSearch,
    displayAdultActivities: displayAdultActivities,
    restrictMessagesToFollowing: restrictMessagesToFollowing,
    timezone: timezone,
    activityMergeTime: activityMergeTime,
    airingNotifications: airingNotifications,
    notificationOptions:
        notificationOptions ??
        const {
          'ACTIVITY_MESSAGE': false,
          'ACTIVITY_REPLY': true,
          'FOLLOWING': true,
        },
    privacy: privacy,
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    CacheStore.instance.resetForTesting();
    CacheStore.instance.disableDiskForTesting = true;
    AppSettingsService.resetForTesting();
    UserService.resetForTesting();
  });

  tearDown(() {
    CacheStore.instance.resetForTesting();
    AppSettingsService.resetForTesting();
    UserService.resetForTesting();
  });

  group('UserService.refreshViewerSettings', () {
    test(
      'awaits seeding all 10 AppSettingsService notifiers before completing',
      () async {
        UserService.fetchViewerOverride = (_) async => _sampleViewer(
          titleLanguage: 'NATIVE',
          staffNameLanguage: 'NATIVE',
          timezone: '+09:00',
          activityMergeTime: 720,
          notificationOptions: const {'ACTIVITY_MESSAGE': false},
        );

        final refreshed = await UserService.refreshViewerSettings();
        expect(refreshed, isNotNull);

        expect(AppSettingsService.titleLanguage.value, TitleLanguage.native);
        expect(
          AppSettingsService.staffNameLanguage.value,
          StaffNameLanguage.native,
        );
        expect(AppSettingsService.displayAdultContent.value, isTrue);
        expect(AppSettingsService.includeAdultContentInSearch.value, isTrue);
        expect(AppSettingsService.displayAdultActivities.value, isTrue);
        expect(AppSettingsService.restrictMessagesToFollowing.value, isTrue);
        expect(AppSettingsService.timezone.value, '+09:00');
        expect(AppSettingsService.activityMergeTime.value, '720');
        expect(
          AppSettingsService.notificationPreferences.value.airingNotifications,
          isFalse,
        );
        expect(
          AppSettingsService
              .notificationPreferences
              .value
              .options['ACTIVITY_MESSAGE'],
          isFalse,
        );
        expect(AppSettingsService.accountPrivacy.value, AccountPrivacy.private);
      },
    );

    test(
      'rethrows RateLimitException, AuthExpiredException, and errors',
      () async {
        await CacheStore.instance.writeProto(
          CacheNamespace.viewer,
          'v1:viewer',
          _sampleViewer().toProto(),
        );

        UserService.fetchViewerOverride = (_) async {
          throw RateLimitException(30);
        };
        await expectLater(
          UserService.refreshViewerSettings(),
          throwsA(isA<RateLimitException>()),
        );

        UserService.fetchViewerOverride = (_) async {
          throw AuthExpiredException();
        };
        await expectLater(
          UserService.refreshViewerSettings(),
          throwsA(isA<AuthExpiredException>()),
        );

        UserService.fetchViewerOverride = (_) async {
          throw Exception('network down');
        };
        await expectLater(
          UserService.refreshViewerSettings(),
          throwsA(isA<Exception>()),
        );
      },
    );

    test(
      'getViewer rethrows AuthExpiredException instead of falling back',
      () async {
        await CacheStore.instance.writeProto(
          CacheNamespace.viewer,
          'v1:viewer',
          _sampleViewer().toProto(),
        );
        UserService.fetchViewerOverride = (_) async {
          throw AuthExpiredException();
        };

        await expectLater(
          UserService.getViewer(forceRefresh: true),
          throwsA(isA<AuthExpiredException>()),
        );
      },
    );

    testWidgets(
      'aborts cleanly when clearEpoch increments mid-fetch with no stale writes or toast',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            navigatorKey: AppNavigation.navigatorKey,
            builder: FloatingNotificationHost.builder,
            home: const Scaffold(body: SizedBox.shrink()),
          ),
        );

        final completer = Completer<Viewer>();
        UserService.fetchViewerOverride = (_) => completer.future;

        final refreshFuture = refreshAnilistSettingsWithFeedback();
        await CacheStore.instance.clearAll();
        completer.complete(_sampleViewer(titleLanguage: 'NATIVE'));

        final result = await refreshFuture;
        await tester.pump();

        expect(result, isFalse);
        expect(AppSettingsService.titleLanguage.value, TitleLanguage.romaji);
        final prefs = await SharedPreferences.getInstance();
        expect(
          prefs.containsKey(AppSettingsService.titleLanguagePrefKey),
          isFalse,
        );
        expect(find.text('Settings refreshed from AniList'), findsNothing);
      },
    );

    test(
      'shouldApply returning false does not poison concurrent getViewer sharing singleflight',
      () async {
        final completer = Completer<Viewer>();
        var fetches = 0;
        UserService.fetchViewerOverride = (_) {
          fetches++;
          return completer.future;
        };

        final cancelledRefresh = UserService.refreshViewerSettings(
          shouldApply: () => false,
        );
        final activeGetViewer = UserService.getViewer(forceRefresh: true);

        completer.complete(_sampleViewer(titleLanguage: 'NATIVE'));

        final cancelledResult = await cancelledRefresh;
        final activeResult = await activeGetViewer;

        expect(fetches, 1);
        expect(cancelledResult, isNull);
        expect(activeResult, isNotNull);
        expect(activeResult!.titleLanguage, 'NATIVE');
        expect(AppSettingsService.titleLanguage.value, TitleLanguage.native);
      },
    );

    testWidgets(
      'skips applying stale settings and shows no success toast when shouldApply returns false',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            navigatorKey: AppNavigation.navigatorKey,
            builder: FloatingNotificationHost.builder,
            home: const Scaffold(body: SizedBox.shrink()),
          ),
        );

        final completer = Completer<Viewer>();
        var active = true;
        UserService.fetchViewerOverride = (_) => completer.future;

        final refreshFuture = refreshAnilistSettingsWithFeedback(
          shouldApply: () => active,
        );
        active = false;
        completer.complete(_sampleViewer(titleLanguage: 'NATIVE'));

        final result = await refreshFuture;
        await tester.pump();

        expect(result, isFalse);
        expect(AppSettingsService.titleLanguage.value, TitleLanguage.romaji);
        expect(find.text('Settings refreshed from AniList'), findsNothing);
      },
    );

    testWidgets(
      'shows exact feedback for AuthExpiredException and RateLimitException',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            navigatorKey: AppNavigation.navigatorKey,
            builder: FloatingNotificationHost.builder,
            home: const Scaffold(body: SizedBox.shrink()),
          ),
        );

        UserService.fetchViewerOverride = (_) async {
          throw AuthExpiredException();
        };
        expect(await refreshAnilistSettingsWithFeedback(), isFalse);
        await tester.pump();
        expect(
          find.text('Session expired. Please sign in again.'),
          findsOneWidget,
        );

        FloatingNotificationService.clearAll();
        await tester.pumpAndSettle();
        UserService.fetchViewerOverride = (_) async {
          throw RateLimitException(20);
        };
        expect(await refreshAnilistSettingsWithFeedback(), isFalse);
        await tester.pump();
        expect(find.text('Too many requests to AniList'), findsOneWidget);
      },
    );
  });
}

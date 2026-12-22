import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/api/ffi_core.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/components/settings/settings.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:goodanime/pages/profile/page.dart';
import 'package:goodanime/proto/api.pb.dart';
import 'package:goodanime/services/app_settings_service.dart';
import 'package:goodanime/services/cache/cache.dart';
import 'package:goodanime/services/floating_notification_service.dart';
import 'package:goodanime/services/update_service.dart';
import 'package:goodanime/services/user_service.dart';
import 'package:goodanime/utils/app_navigation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Viewer _sampleViewer({
  int id = 7,
  String titleLanguage = 'ENGLISH',
  String staffNameLanguage = 'ROMAJI_WESTERN',
  String timezone = '-05:00',
  int activityMergeTime = 120,
  bool airingNotifications = false,
  Map<String, bool>? notificationOptions,
}) {
  return Viewer(
    id: id,
    name: 'TestUser',
    avatarMedium: '',
    createdAt: 0,
    titleLanguage: titleLanguage,
    staffNameLanguage: staffNameLanguage,
    displayAdultContent: true,
    includeAdultContentInSearch: true,
    displayAdultActivities: true,
    restrictMessagesToFollowing: true,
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
    privacy: 'PRIVATE',
  );
}

List<Map<String, Object?>> _captureUpdateCalls({VoidCallback? onCalled}) {
  final calls = <Map<String, Object?>>[];
  UserService.updateUserOptionsOverride =
      ({
        String? titleLanguage,
        String? staffNameLanguage,
        bool? displayAdultContent,
        bool? includeAdultContentInSearch,
        bool? displayAdultActivities,
        bool? restrictMessagesToFollowing,
        String? timezone,
        int? activityMergeTime,
        bool? airingNotifications,
        Map<String, bool>? notificationOptions,
        String? about,
        required String token,
      }) async {
        onCalled?.call();
        calls.add({
          'titleLanguage': titleLanguage,
          'staffNameLanguage': staffNameLanguage,
          'timezone': timezone,
          'activityMergeTime': activityMergeTime,
        });
        return UpdateUserOptionsResponse();
      };
  return calls;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    CacheStore.instance.resetForTesting();
    CacheStore.instance.disableDiskForTesting = true;
    AppSettingsService.resetForTesting();
    UpdateService.resetForTesting();
    UpdateService.currentVersionOverride = () async => '0.11.0';
    UserService.resetForTesting();
    FloatingNotificationService.resetForTesting();
  });

  tearDown(() {
    CacheStore.instance.resetForTesting();
    AppSettingsService.resetForTesting();
    UpdateService.resetForTesting();
    UserService.resetForTesting();
    FloatingNotificationService.resetForTesting();
  });

  group('SettingsBottomSheet refresh button', () {
    Widget buildSheetHost() {
      return MaterialApp(
        navigatorKey: AppNavigation.navigatorKey,
        builder: FloatingNotificationHost.builder,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () =>
                    SettingsBottomSheet.show(context, onSignOut: () {}),
                child: const Text('Open Sheet'),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets(
      'renders without overflow at 360x780 with UPDATE badge and refreshes without pushing back',
      (tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        UpdateService.availableUpdate.value = const ReleaseInfo(
          tagName: 'v0.12.0',
          htmlUrl: 'https://example.com',
        );
        final updateCalls = _captureUpdateCalls();
        UserService.fetchViewerOverride = (_) async =>
            _sampleViewer(titleLanguage: 'NATIVE');

        await tester.pumpWidget(buildSheetHost());
        await tester.tap(find.text('Open Sheet'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('UPDATE'), findsOneWidget);
        final refreshButton = find.byTooltip('Refresh settings from AniList');
        expect(refreshButton, findsOneWidget);

        await tester.tap(refreshButton);
        await tester.pumpAndSettle();

        expect(AppSettingsService.titleLanguage.value, TitleLanguage.native);
        expect(find.text('Settings refreshed from AniList'), findsOneWidget);

        Navigator.of(AppNavigation.navigatorKey.currentContext!).pop();
        await tester.pumpAndSettle();
        expect(updateCalls, isEmpty);
      },
    );

    testWidgets(
      'flushes pending local edits before refresh and absorbs taps while refreshing',
      (tester) async {
        tester.view.physicalSize = const Size(430, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final order = <String>[];
        final fetchCompleter = Completer<Viewer>();
        final updateCalls = _captureUpdateCalls(
          onCalled: () => order.add('sync'),
        );
        UserService.fetchViewerOverride = (_) {
          order.add('fetch');
          return fetchCompleter.future;
        };

        await tester.pumpWidget(buildSheetHost());
        await tester.tap(find.text('Open Sheet'));
        await tester.pumpAndSettle();

        final titleControl = find.byType(
          SettingsSegmentedControl<TitleLanguage>,
        );
        await tester.tap(
          find.descendant(of: titleControl, matching: find.text('Native')),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Refresh settings from AniList'));
        await tester.pump();

        expect(order, equals(['sync', 'fetch']));
        expect(updateCalls, hasLength(1));
        expect(updateCalls.single['titleLanguage'], 'NATIVE');

        await tester.tap(
          find.descendant(of: titleControl, matching: find.text('English')),
          warnIfMissed: false,
        );
        await tester.pump();
        expect(AppSettingsService.titleLanguage.value, TitleLanguage.native);

        fetchCompleter.complete(_sampleViewer(titleLanguage: 'NATIVE'));
        await tester.pumpAndSettle();
        expect(find.text('Settings refreshed from AniList'), findsOneWidget);
      },
    );

    testWidgets(
      'coalesces dismiss sync with in-flight pre-refresh syncIfChanged',
      (tester) async {
        tester.view.physicalSize = const Size(430, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final syncCompleter = Completer<UpdateUserOptionsResponse>();
        var syncCalls = 0;
        UserService.updateUserOptionsOverride =
            ({
              String? titleLanguage,
              String? staffNameLanguage,
              bool? displayAdultContent,
              bool? includeAdultContentInSearch,
              bool? displayAdultActivities,
              bool? restrictMessagesToFollowing,
              String? timezone,
              int? activityMergeTime,
              bool? airingNotifications,
              Map<String, bool>? notificationOptions,
              String? about,
              required String token,
            }) {
              syncCalls++;
              return syncCompleter.future;
            };
        UserService.fetchViewerOverride = (_) async =>
            _sampleViewer(titleLanguage: 'NATIVE');

        await tester.pumpWidget(buildSheetHost());
        await tester.tap(find.text('Open Sheet'));
        await tester.pumpAndSettle();

        final titleControl = find.byType(
          SettingsSegmentedControl<TitleLanguage>,
        );
        await tester.tap(
          find.descendant(of: titleControl, matching: find.text('Native')),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Refresh settings from AniList'));
        await tester.pump();
        expect(syncCalls, 1);

        Navigator.of(AppNavigation.navigatorKey.currentContext!).pop();
        await tester.pump();
        expect(syncCalls, 1);

        syncCompleter.complete(UpdateUserOptionsResponse());
        await tester.pumpAndSettle();
        expect(syncCalls, 1);
      },
    );

    testWidgets(
      'shows error feedback on RateLimitException and generic failure and re-enables button',
      (tester) async {
        tester.view.physicalSize = const Size(430, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        var throwRateLimit = true;
        UserService.fetchViewerOverride = (_) async {
          if (throwRateLimit) throw RateLimitException(15);
          throw Exception('offline');
        };

        await tester.pumpWidget(buildSheetHost());
        await tester.tap(find.text('Open Sheet'));
        await tester.pumpAndSettle();

        final refreshButton = find.byTooltip('Refresh settings from AniList');
        final refreshIconButton = find.ancestor(
          of: refreshButton,
          matching: find.byType(IconButton),
        );
        await tester.tap(refreshButton);
        await tester.pumpAndSettle();
        expect(find.text('Too many requests to AniList'), findsOneWidget);
        expect(
          tester.widget<IconButton>(refreshIconButton).onPressed,
          isNotNull,
        );

        FloatingNotificationService.clearAll();
        await tester.pumpAndSettle();
        throwRateLimit = false;
        await tester.tap(refreshButton);
        await tester.pumpAndSettle();
        expect(
          find.text('Could not refresh settings from AniList.'),
          findsOneWidget,
        );
        expect(
          tester.widget<IconButton>(refreshIconButton).onPressed,
          isNotNull,
        );
      },
    );
  });

  group('SettingsPage pull-to-refresh', () {
    Widget buildSettingsHost() {
      return MaterialApp(
        navigatorKey: AppNavigation.navigatorKey,
        builder: FloatingNotificationHost.builder,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () =>
                    AppNavigation.toSettings(context, onSignOut: () {}),
                child: const Text('Open Settings'),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets(
      'syncs pending edit first, refreshes without pushing back on exit, and syncs post-refresh edits',
      (tester) async {
        tester.view.physicalSize = const Size(430, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final updateCalls = _captureUpdateCalls();
        UserService.fetchViewerOverride = (_) async => _sampleViewer(
          titleLanguage: 'NATIVE',
          timezone: '+09:00',
          notificationOptions: const {'ACTIVITY_MESSAGE': false},
        );

        await tester.pumpWidget(buildSettingsHost());
        await tester.tap(find.text('Open Settings'));
        await tester.pumpAndSettle();

        final titleControl = find.byType(
          SettingsSegmentedControl<TitleLanguage>,
        );
        await tester.tap(
          find.descendant(of: titleControl, matching: find.text('English')),
        );
        await tester.pumpAndSettle();

        await tester.drag(find.byType(ListView), const Offset(0, 320));
        await tester.pump();
        await tester.pumpAndSettle();

        expect(updateCalls, hasLength(1));
        expect(updateCalls.single['titleLanguage'], 'ENGLISH');
        expect(AppSettingsService.titleLanguage.value, TitleLanguage.native);
        expect(AppSettingsService.timezone.value, '+09:00');
        expect(find.text('Settings refreshed from AniList'), findsOneWidget);

        Navigator.of(AppNavigation.navigatorKey.currentContext!).pop();
        await tester.pumpAndSettle();
        expect(updateCalls, hasLength(1));

        await tester.tap(find.text('Open Settings'));
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(of: titleControl, matching: find.text('English')),
        );
        await tester.pumpAndSettle();

        Navigator.of(AppNavigation.navigatorKey.currentContext!).pop();
        await tester.pumpAndSettle();
        expect(updateCalls, hasLength(2));
        expect(updateCalls.last['titleLanguage'], 'ENGLISH');
        expect(updateCalls.last['timezone'], isNull);
      },
    );
  });

  group('ProfilePage pull-to-refresh', () {
    void setupProfileStubs({
      required Future<Viewer> Function(String token) onFetchViewer,
    }) {
      UserService.fetchViewerOverride = onFetchViewer;
      UserService.fetchUserProfileOverride =
          ({int? userId, String? username, required String token}) async =>
              UserProfile(id: userId ?? 7, name: 'User${userId ?? 7}');
      UserService.fetchUserActivitiesOverride =
          ({
            required int userId,
            required int page,
            required int perPage,
            required List<String> typeIn,
            required String token,
          }) async => const UserActivityPage(
            pageInfo: PageInfo(hasNextPage: false, currentPage: 1),
            activities: [],
          );
    }

    testWidgets(
      'force-refreshes viewer on self-profile and navigated self-profile pulls, skips on other user',
      (tester) async {
        tester.view.physicalSize = const Size(430, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        var viewerFetches = 0;
        var shouldFailViewer = false;
        await CacheStore.instance.writeProto(
          CacheNamespace.viewer,
          'v1:viewer',
          _sampleViewer(titleLanguage: 'ROMAJI').toProto(),
        );
        setupProfileStubs(
          onFetchViewer: (_) async {
            viewerFetches++;
            if (shouldFailViewer) throw Exception('viewer offline');
            return _sampleViewer(titleLanguage: 'NATIVE');
          },
        );

        await tester.pumpWidget(
          MaterialApp(home: ProfilePage(onSignOut: () {})),
        );
        await tester.pumpAndSettle();
        expect(viewerFetches, 0);

        await tester.drag(find.byType(Scrollable).first, const Offset(0, 320));
        await tester.pump();
        await tester.pumpAndSettle();
        expect(viewerFetches, 1);
        expect(AppSettingsService.titleLanguage.value, TitleLanguage.native);

        shouldFailViewer = true;
        await tester.drag(find.byType(Scrollable).first, const Offset(0, 320));
        await tester.pump();
        await tester.pumpAndSettle();
        expect(viewerFetches, 2);
        expect(find.text('User7'), findsWidgets);

        shouldFailViewer = false;
        await tester.pumpWidget(
          MaterialApp(home: ProfilePage(userId: 7, onSignOut: () {})),
        );
        await tester.pumpAndSettle();
        await tester.drag(find.byType(Scrollable).first, const Offset(0, 320));
        await tester.pump();
        await tester.pumpAndSettle();
        expect(viewerFetches, 3);

        await tester.pumpWidget(
          MaterialApp(home: ProfilePage(userId: 99, onSignOut: () {})),
        );
        await tester.pumpAndSettle();
        await tester.drag(find.byType(Scrollable).first, const Offset(0, 320));
        await tester.pump();
        await tester.pumpAndSettle();
        expect(viewerFetches, 3);
      },
    );

    testWidgets(
      'shows retry error state instead of signing out on cold-cache transient viewer error',
      (tester) async {
        var signedOut = false;
        setupProfileStubs(
          onFetchViewer: (_) async => throw Exception('offline'),
        );

        await tester.pumpWidget(
          MaterialApp(home: ProfilePage(onSignOut: () => signedOut = true)),
        );
        await tester.pumpAndSettle();

        expect(signedOut, isFalse);
        expect(find.text('Failed to load profile.'), findsOneWidget);
      },
    );
  });
}

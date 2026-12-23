import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/components/navigation/navigation.dart';
import 'package:goodanime/components/settings/settings.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/pages/settings/page.dart';
import 'package:goodanime/pages/settings/widgets/settings_ui_widgets.dart';
import 'package:goodanime/proto/api.pb.dart';
import 'package:goodanime/services/app_settings_service.dart';
import 'package:goodanime/services/auth_service.dart';
import 'package:goodanime/services/cache/cache.dart';
import 'package:goodanime/services/diagnostics/diagnostics.dart';
import 'package:goodanime/services/floating_notification_service.dart';
import 'package:goodanime/services/system_settings_platform.dart';
import 'package:goodanime/services/update_service.dart';
import 'package:goodanime/services/user_service.dart';
import 'package:goodanime/theme/theme.dart';
import 'package:goodanime/utils/app_navigation.dart';
import 'package:http/http.dart' as http;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Widget buildTestApp({required VoidCallback onSignOut}) {
    return MaterialApp(
      navigatorKey: AppNavigation.navigatorKey,
      builder: FloatingNotificationHost.builder,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () =>
                  AppNavigation.toSettings(context, onSignOut: onSignOut),
              child: const Text('Open Settings'),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> openSettingsPage(
    WidgetTester tester, {
    VoidCallback? onSignOut,
  }) async {
    await tester.pumpWidget(buildTestApp(onSignOut: onSignOut ?? () {}));
    await tester.tap(find.text('Open Settings'));
    await tester.pumpAndSettle();
  }

  Future<void> scrollSettingsTo(WidgetTester tester, Finder target) async {
    final scrollable = find.descendant(
      of: find.byType(SettingsPage),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(target, 200, scrollable: scrollable.first);
    await tester.pumpAndSettle();
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppSettingsService.resetForTesting();
    UpdateService.resetForTesting();
    UpdateService.currentVersionOverride = () async => '0.11.0';
    UserService.resetForTesting();
    FloatingNotificationService.resetForTesting();
    SystemSettingsPlatform.resetForTesting();
  });

  tearDown(() {
    AppSettingsService.resetForTesting();
    UpdateService.resetForTesting();
    UserService.resetForTesting();
    FloatingNotificationService.resetForTesting();
    SystemSettingsPlatform.resetForTesting();
  });

  group('SettingsPage', () {
    testWidgets(
      'renders all 4 section headers, key cards, FloatingNav, and App version states',
      (tester) async {
        tester.view.physicalSize = const Size(430, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await openSettingsPage(tester);

        expect(find.text('Settings'), findsOneWidget);
        expect(find.byType(FloatingNav), findsOneWidget);
        expect(find.text('Appearance'), findsOneWidget);
        expect(find.text('Display Size'), findsOneWidget);
        final displaySizeControl = tester
            .widget<SettingsSegmentedControl<DisplaySize>>(
              find.byType(SettingsSegmentedControl<DisplaySize>),
            );
        expect(displaySizeControl.selectedValue, equals(DisplaySize.normal));
        expect(
          displaySizeControl.options.map((o) => o.label).toList(),
          equals(['Small', 'Normal', 'Large', 'Huge']),
        );
        expect(
          displaySizeControl.options.map((o) => o.value).toList(),
          equals([
            DisplaySize.small,
            DisplaySize.normal,
            DisplaySize.large,
            DisplaySize.huge,
          ]),
        );
        expect(find.text('Button position'), findsOneWidget);
        expect(find.text('Behavior'), findsOneWidget);
        expect(find.text('Media Title Language'), findsOneWidget);
        expect(find.text('Staff & Character Names'), findsOneWidget);

        await scrollSettingsTo(tester, find.text('Show 18+ Content'));
        expect(find.text('Show 18+ Content'), findsOneWidget);

        await scrollSettingsTo(tester, find.text('Timezone'));
        expect(find.text('Timezone'), findsOneWidget);
        expect(find.text('Activity Merge Time'), findsOneWidget);
        expect(find.text('Default Launch Tab'), findsOneWidget);
        expect(find.text('Resume Last'), findsOneWidget);

        await scrollSettingsTo(tester, find.text('Customize Discover Layout'));
        expect(find.text('Customize Discover Layout'), findsOneWidget);

        await scrollSettingsTo(tester, find.text('Notification Preferences'));
        expect(find.text('Airing Notifications'), findsNothing);
        expect(find.text('Push Notifications'), findsNothing);
        expect(find.text('Notification Preferences'), findsOneWidget);
        expect(find.text('22 / 22 enabled'), findsOneWidget);

        await scrollSettingsTo(tester, find.text('Privacy'));
        expect(find.text('Privacy'), findsOneWidget);
        expect(find.text('Account Privacy'), findsOneWidget);
        expect(find.text('Manage on AniList'), findsOneWidget);
        expect(find.text('Restrict Messages to Following'), findsOneWidget);

        await scrollSettingsTo(tester, find.text('Sign Out'));
        expect(find.text('System'), findsOneWidget);
        expect(find.text('App Version & System'), findsNothing);
        expect(find.text('App version'), findsOneWidget);
        expect(find.text('Check for updates'), findsOneWidget);
        expect(find.text('Current app version'), findsOneWidget);
        expect(find.text('Latest app version'), findsOneWidget);
        expect(find.text('v0.11.0'), findsNWidgets(2));
        expect(find.text('Not checked'), findsNothing);
        expect(find.text('Clear App Cache'), findsOneWidget);
        expect(find.text('Sign Out'), findsOneWidget);

        UpdateService.availableUpdate.value = const ReleaseInfo(
          tagName: 'v0.12.0',
          htmlUrl: 'https://example.com/release',
        );
        await tester.pumpAndSettle();

        expect(find.text('Update now'), findsOneWidget);
        expect(find.text('Check for updates'), findsNothing);
        expect(find.text('v0.12.0'), findsOneWidget);

        await tester.tap(find.text('Update now'));
        await tester.pumpAndSettle();
        expect(find.byType(UpdateDialog), findsOneWidget);
      },
    );

    testWidgets(
      'SettingsOptionPickerSheet opens for Activity Merge Time and updates summary',
      (tester) async {
        tester.view.physicalSize = const Size(420, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await openSettingsPage(tester);

        await scrollSettingsTo(tester, find.text('Activity Merge Time'));
        expect(find.text('Never'), findsOneWidget);

        await tester.tap(find.text('Activity Merge Time'));
        await tester.pumpAndSettle();

        expect(find.byType(SettingsOptionPickerSheet), findsOneWidget);
        await tester.tap(find.text('1 hour'));
        await tester.pumpAndSettle();

        expect(find.byType(SettingsOptionPickerSheet), findsNothing);
        expect(find.text('1 hour'), findsOneWidget);
      },
    );

    testWidgets(
      'SettingsOptionPickerSheet shows Resume Last selected for Default Launch Tab and zone names for Timezone',
      (tester) async {
        tester.view.physicalSize = const Size(420, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await openSettingsPage(tester);

        await scrollSettingsTo(tester, find.text('Timezone'));
        await tester.tap(find.text('Timezone'));
        await tester.pumpAndSettle();

        expect(find.text('Use Device Timezone'), findsNWidgets(2));
        final timezoneScrollable = find
            .descendant(
              of: find.byType(SettingsOptionPickerSheet),
              matching: find.byType(Scrollable),
            )
            .first;

        await tester.scrollUntilVisible(
          find.text('UTC+05:30 (IST)'),
          300,
          scrollable: timezoneScrollable,
        );
        await tester.pumpAndSettle();
        expect(find.text('UTC+05:30 (IST)'), findsOneWidget);
        expect(
          find.text('India Standard Time - Mumbai, New Delhi'),
          findsOneWidget,
        );

        await tester.scrollUntilVisible(
          find.text('UTC+09:00 (JST/KST)'),
          300,
          scrollable: timezoneScrollable,
        );
        await tester.pumpAndSettle();
        expect(find.text('UTC+09:00 (JST/KST)'), findsOneWidget);

        await tester.tap(find.text('UTC+09:00 (JST/KST)'));
        await tester.pumpAndSettle();
        expect(find.text('UTC+09:00 (JST/KST)'), findsOneWidget);

        await scrollSettingsTo(tester, find.text('Default Launch Tab'));
        expect(find.text('Resume Last'), findsOneWidget);

        await tester.tap(find.text('Default Launch Tab'));
        await tester.pumpAndSettle();

        final launchPicker = tester.widget<SettingsOptionPickerSheet>(
          find.byType(SettingsOptionPickerSheet),
        );
        expect(launchPicker.selectedValue, equals('resume'));
        expect(launchPicker.options.first.label, equals('Resume Last'));
        expect(
          find.descendant(
            of: find.byType(SettingsOptionPickerSheet),
            matching: find.byIcon(LucideIcons.check),
          ),
          findsOneWidget,
        );

        await tester.tap(find.text('Search'));
        await tester.pumpAndSettle();
        expect(find.text('Search'), findsOneWidget);
      },
    );

    testWidgets(
      'leaving SettingsPage dispatches batched UserService.updateUserOptions for changed AniList options',
      (tester) async {
        tester.view.physicalSize = const Size(420, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final syncedCalls =
            <
              ({
                String? titleLanguage,
                String? staffNameLanguage,
                bool? displayAdultContent,
                bool? includeAdultContentInSearch,
                bool? displayAdultActivities,
              })
            >[];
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
              syncedCalls.add((
                titleLanguage: titleLanguage,
                staffNameLanguage: staffNameLanguage,
                displayAdultContent: displayAdultContent,
                includeAdultContentInSearch: includeAdultContentInSearch,
                displayAdultActivities: displayAdultActivities,
              ));
              return UpdateUserOptionsResponse(
                titleLanguage: titleLanguage ?? '',
                staffNameLanguage: staffNameLanguage ?? '',
                displayAdultContent: displayAdultContent ?? false,
                includeAdultContentInSearch:
                    includeAdultContentInSearch ?? false,
                displayAdultActivities: displayAdultActivities ?? false,
              );
            };

        await openSettingsPage(tester);

        final titleControl = find.byType(
          SettingsSegmentedControl<TitleLanguage>,
        );
        await tester.tap(
          find.descendant(of: titleControl, matching: find.text('English')),
        );
        await tester.pumpAndSettle();

        await scrollSettingsTo(tester, find.byType(AdultContentSettingsCard));
        final adultSwitches = find.descendant(
          of: find.byType(AdultContentSettingsCard),
          matching: find.byType(Switch),
        );
        await tester.tap(adultSwitches.first);
        await tester.pumpAndSettle();

        await tester.tap(adultSwitches.at(1));
        await tester.pumpAndSettle();

        expect(syncedCalls, isEmpty);

        await tester.tap(find.byIcon(LucideIcons.arrowLeft));
        await tester.pumpAndSettle();

        expect(find.byType(SettingsPage), findsNothing);
        expect(
          syncedCalls,
          equals([
            (
              titleLanguage: 'ENGLISH',
              staffNameLanguage: null,
              displayAdultContent: true,
              includeAdultContentInSearch: true,
              displayAdultActivities: null,
            ),
          ]),
        );
      },
    );

    testWidgets(
      'manual update check when up to date keeps Latest app version at v0.11.0 and shows toast',
      (tester) async {
        tester.view.physicalSize = const Size(430, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        UpdateService.httpGetOverride = (uri, {headers}) async {
          return http.Response(
            jsonEncode({
              'tag_name': 'v0.11.0',
              'html_url': 'https://example.com/release',
            }),
            200,
          );
        };

        await openSettingsPage(tester);
        await scrollSettingsTo(tester, find.text('Check for updates'));

        expect(find.text('v0.11.0'), findsNWidgets(2));

        await tester.tap(find.text('Check for updates'));
        await tester.pumpAndSettle();

        expect(find.text('Not checked'), findsNothing);
        expect(find.text('v0.11.0'), findsNWidgets(2));
        expect(find.text('You are on the latest version'), findsOneWidget);
      },
    );

    testWidgets(
      'manual update check when update available opens UpdateDialog, updates Latest app version, and switches button to Update now',
      (tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        UpdateService.httpGetOverride = (uri, {headers}) async {
          return http.Response(
            jsonEncode({
              'tag_name': 'v0.12.0',
              'html_url': 'https://example.com/release',
            }),
            200,
          );
        };

        await openSettingsPage(tester);
        await scrollSettingsTo(tester, find.text('Check for updates'));

        await tester.tap(find.text('Check for updates'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(UpdateDialog), findsOneWidget);
        expect(find.text('Update now'), findsOneWidget);
        expect(find.text('Check for updates'), findsNothing);
        expect(find.text('v0.12.0'), findsOneWidget);
      },
    );

    testWidgets(
      'manual update check when failed keeps current version fallback and re-enables Check for updates',
      (tester) async {
        tester.view.physicalSize = const Size(430, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        UpdateService.httpGetOverride = (uri, {headers}) async {
          return http.Response('Error', 500);
        };

        await openSettingsPage(tester);
        await scrollSettingsTo(tester, find.text('Check for updates'));

        await tester.tap(find.text('Check for updates'));
        await tester.pumpAndSettle();

        expect(find.text('v0.11.0'), findsNWidgets(2));
        expect(find.text('Not checked'), findsNothing);
        final button = tester.widget<SettingsOutlineButton>(
          find.widgetWithText(SettingsOutlineButton, 'Check for updates'),
        );
        expect(button.onTap, isNotNull);
        expect(
          find.text('Could not check for updates. Please try again.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'manual update check shows disabled Checking... state, deduplicates taps, and disposes cleanly while pending',
      (tester) async {
        tester.view.physicalSize = const Size(430, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final completer = Completer<http.Response>();
        var requestCount = 0;
        UpdateService.httpGetOverride = (uri, {headers}) {
          requestCount++;
          return completer.future;
        };

        await openSettingsPage(tester);
        await scrollSettingsTo(tester, find.text('Check for updates'));

        await tester.tap(find.text('Check for updates'));
        await tester.pump();

        expect(requestCount, equals(1));
        expect(find.text('Checking...'), findsOneWidget);

        final checkingButton = tester.widget<SettingsOutlineButton>(
          find.widgetWithText(SettingsOutlineButton, 'Checking...'),
        );
        expect(checkingButton.onTap, isNull);
        final checkingText = tester.widget<Text>(find.text('Checking...'));
        expect(checkingText.style?.color, equals(textMuted));

        await tester.tap(find.text('Checking...'));
        await tester.pump();
        expect(requestCount, equals(1));

        await tester.tap(find.byIcon(LucideIcons.arrowLeft));
        await tester.pumpAndSettle();
        expect(find.byType(SettingsPage), findsNothing);

        completer.complete(
          http.Response(
            jsonEncode({
              'tag_name': 'v0.12.0',
              'html_url': 'https://example.com/release',
            }),
            200,
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Clear App Cache confirms dialog, clears non-viewer cache while preserving viewer and token, and shows disabled progress state',
      (tester) async {
        tester.view.physicalSize = const Size(430, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        late Directory tempDir;
        final store = CacheStore.instance;
        await tester.runAsync(() async {
          tempDir = await Directory.systemTemp.createTemp(
            'goodanime_settings_page_cache_test_',
          );
          store.resetForTesting();
          store.setCacheDirectoryForTesting(tempDir);
          await AuthService.saveToken('keep-me', expiresInSeconds: 3600);
          await store.writeRaw(
            CacheNamespace.viewer,
            'self',
            Uint8List.fromList(<int>[7]),
          );
          await store.writeRaw(
            CacheNamespace.mediaDetails,
            '101',
            Uint8List.fromList(<int>[9]),
          );
        });
        addTearDown(() {
          store.resetForTesting();
          store.setCacheDirectoryForTesting(null);
          if (tempDir.existsSync()) {
            tempDir.deleteSync(recursive: true);
          }
        });

        final started = Completer<void>();
        final completer = Completer<void>();
        var imageCacheCalls = 0;
        AppSettingsService.clearDiskImageCacheOverride = () {
          imageCacheCalls++;
          if (!started.isCompleted) {
            started.complete();
          }
          return completer.future;
        };

        await openSettingsPage(tester);
        await scrollSettingsTo(tester, find.text('Sign Out'));

        await tester.tap(find.text('Clear App Cache'));
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Remove cached API responses and images from this device? You will stay signed in.',
          ),
          findsOneWidget,
        );

        await tester.tap(find.widgetWithText(TextButton, 'Clear Cache'));
        await tester.pumpAndSettle();
        for (var i = 0; i < 100 && !started.isCompleted; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 5)),
          );
          await tester.pump();
        }
        expect(started.isCompleted, isTrue);

        expect(imageCacheCalls, equals(1));
        expect(find.text('Clearing cache...'), findsOneWidget);
        final clearingCard = tester.widget<SettingsActionCard>(
          find.ancestor(
            of: find.text('Clear App Cache'),
            matching: find.byType(SettingsActionCard),
          ),
        );
        expect(clearingCard.onTap, isNull);

        completer.complete();
        await tester.pumpAndSettle();

        expect(find.text('App cache cleared'), findsOneWidget);
        expect(
          find.text('Remove cached API responses and images'),
          findsOneWidget,
        );
        expect(await AuthService.getRawToken(), equals('keep-me'));
        final clearedMedia = await tester.runAsync(
          () => store.readRaw(CacheNamespace.mediaDetails, '101'),
        );
        final preservedViewer = await tester.runAsync(
          () => store.readRaw(CacheNamespace.viewer, 'self'),
        );
        expect(clearedMedia, isNull);
        expect(preservedViewer?.bytes, equals(<int>[7]));
      },
    );

    testWidgets(
      'Clear App Cache disposes safely while clearing is still pending',
      (tester) async {
        tester.view.physicalSize = const Size(430, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final completer = Completer<void>();
        AppSettingsService.clearDiskImageCacheOverride = () => completer.future;

        await openSettingsPage(tester);
        await scrollSettingsTo(tester, find.text('Sign Out'));

        await tester.tap(find.text('Clear App Cache'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(TextButton, 'Clear Cache'));
        await tester.pumpAndSettle();

        expect(find.text('Clearing cache...'), findsOneWidget);

        await tester.tap(find.byIcon(LucideIcons.arrowLeft));
        await tester.pumpAndSettle();
        expect(find.byType(SettingsPage), findsNothing);

        completer.complete();
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'cancelling or dismissing Clear App Cache dialog leaves cache intact without showing toast',
      (tester) async {
        tester.view.physicalSize = const Size(430, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        late Directory tempDir;
        final store = CacheStore.instance;
        await tester.runAsync(() async {
          tempDir = await Directory.systemTemp.createTemp(
            'goodanime_settings_page_cancel_cache_test_',
          );
          store.resetForTesting();
          store.setCacheDirectoryForTesting(tempDir);
          await store.writeRaw(
            CacheNamespace.mediaDetails,
            '101',
            Uint8List.fromList(<int>[9]),
          );
        });
        addTearDown(() {
          store.resetForTesting();
          store.setCacheDirectoryForTesting(null);
          if (tempDir.existsSync()) {
            tempDir.deleteSync(recursive: true);
          }
        });

        var imageCacheCalls = 0;
        AppSettingsService.clearDiskImageCacheOverride = () async {
          imageCacheCalls++;
        };

        await openSettingsPage(tester);
        await scrollSettingsTo(tester, find.text('Sign Out'));

        await tester.tap(find.text('Clear App Cache'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();

        expect(imageCacheCalls, equals(0));
        expect(find.text('App cache cleared'), findsNothing);

        await tester.tap(find.text('Clear App Cache'));
        await tester.pumpAndSettle();
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        expect(imageCacheCalls, equals(0));
        expect(find.text('App cache cleared'), findsNothing);
        final cachedMedia = await tester.runAsync(
          () => store.readRaw(CacheNamespace.mediaDetails, '101'),
        );
        expect(cachedMedia?.bytes, equals(<int>[9]));
      },
    );

    testWidgets(
      'Open AniList Links renders in System, shows live status, opens settings, and refreshes on resume',
      (tester) async {
        tester.view.physicalSize = const Size(430, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        bool? linksEnabled;
        var openCalls = 0;
        SystemSettingsPlatform.areAnilistLinksEnabledOverride = () async =>
            linksEnabled;
        SystemSettingsPlatform.openDefaultLinksSettingsOverride = () async {
          openCalls++;
        };

        await openSettingsPage(tester);
        await scrollSettingsTo(tester, find.text('Open AniList Links'));

        final versionTop = tester.getTopLeft(find.text('App version')).dy;
        final linksTop = tester.getTopLeft(find.text('Open AniList Links')).dy;
        final clearCacheTop = tester
            .getTopLeft(find.text('Clear App Cache'))
            .dy;
        expect(linksTop, greaterThan(versionTop));
        expect(linksTop, lessThan(clearCacheTop));
        expect(find.text('Open anilist.co links in GoodAnime'), findsOneWidget);

        linksEnabled = false;
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Not enabled - tap to allow anilist.co links'),
          findsOneWidget,
        );

        await tester.tap(find.text('Open AniList Links'));
        await tester.pumpAndSettle();
        expect(openCalls, equals(1));

        linksEnabled = true;
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpAndSettle();
        expect(find.text('Enabled for anilist.co links'), findsOneWidget);
      },
    );

    testWidgets(
      'Export Logs renders between Open AniList Links and Clear App Cache and opens sheet',
      (tester) async {
        tester.view.physicalSize = const Size(430, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        DiagnosticsContext.resetForTesting();
        LogService.resetForTesting();
        LogService.directoryProviderOverride = () async =>
            throw const FileSystemException('unavailable');
        addTearDown(() {
          DiagnosticsContext.resetForTesting();
          LogService.resetForTesting();
        });

        await openSettingsPage(tester);
        await scrollSettingsTo(tester, find.text('Export Logs'));

        final linksTop = tester.getTopLeft(find.text('Open AniList Links')).dy;
        final exportTop = tester.getTopLeft(find.text('Export Logs')).dy;
        final clearCacheTop = tester
            .getTopLeft(find.text('Clear App Cache'))
            .dy;
        expect(exportTop, greaterThan(linksTop));
        expect(exportTop, lessThan(clearCacheTop));

        await tester.tap(find.text('Export Logs'));
        await tester.pump();
        for (var i = 0; i < 20; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await tester.pump();
          if (find.text('Time range').evaluate().isNotEmpty) break;
        }
        expect(find.text('Save recent diagnostics to Downloads'), findsWidgets);
        expect(find.text('Time range'), findsOneWidget);
      },
    );
  });
}

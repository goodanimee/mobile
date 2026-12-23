import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/components/settings/settings.dart';
import 'package:goodanime/models/discovery/discovery.dart';
import 'package:goodanime/pages/settings/page.dart';
import 'package:goodanime/pages/settings/widgets/discover_layout_sheet.dart';
import 'package:goodanime/pages/settings/widgets/notification_preferences_sheet.dart';
import 'package:goodanime/services/app_settings_service.dart';
import 'package:goodanime/services/auth_service.dart';
import 'package:goodanime/services/notification_platform.dart';
import 'package:goodanime/services/notification_poll_service.dart';
import 'package:goodanime/services/update_service.dart';
import 'package:goodanime/services/user_service.dart';
import 'package:goodanime/theme/theme.dart';
import 'package:goodanime/utils/app_navigation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> openSettingsPage(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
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
      ),
    );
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
    NotificationPlatform.resetForTesting();
    NotificationPollService.resetForTesting();
  });

  tearDown(() {
    AppSettingsService.resetForTesting();
    UpdateService.resetForTesting();
    UserService.resetForTesting();
    NotificationPlatform.resetForTesting();
    NotificationPollService.resetForTesting();
  });

  group('Settings modal sheets', () {
    testWidgets(
      'DiscoverLayoutSheet renders Presets/Enabled/Disabled sections, segmented presets, custom null selection, and zero overflow at 360x780',
      (tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await openSettingsPage(tester);

        await scrollSettingsTo(tester, find.text('Customize Discover Layout'));
        expect(find.text('Mostly Anime (11 enabled)'), findsOneWidget);

        await tester.tap(find.text('Customize Discover Layout'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(DiscoverLayoutSheet), findsOneWidget);
        expect(find.text('Presets'), findsOneWidget);
        expect(find.text('Enabled'), findsOneWidget);
        expect(find.text('Custom'), findsNothing);

        final presetControlFinder = find.byType(
          SettingsSegmentedControl<DiscoverLayoutPreset>,
        );
        expect(presetControlFinder, findsOneWidget);
        final presetControl = tester
            .widget<SettingsSegmentedControl<DiscoverLayoutPreset>>(
              presetControlFinder,
            );
        expect(
          presetControl.options.map((o) => o.label).toList(),
          equals(['Only Manga', 'Mostly Manga', 'Mostly Anime', 'Only Anime']),
        );
        expect(
          presetControl.selectedValue,
          equals(DiscoverLayoutPreset.mostlyAnime),
        );
        expect(
          find.descendant(
            of: presetControlFinder,
            matching: find.byType(AnimatedAlign),
          ),
          findsOneWidget,
        );

        final sheetScrollable = find
            .descendant(
              of: find.byType(DiscoverLayoutSheet),
              matching: find.byType(Scrollable),
            )
            .first;
        await tester.scrollUntilVisible(
          find.text('Disabled'),
          200,
          scrollable: sheetScrollable,
        );
        await tester.pumpAndSettle();
        expect(find.text('Disabled'), findsOneWidget);
        expect(find.text('No disabled sections'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Only Manga'),
          -200,
          scrollable: sheetScrollable,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Only Manga'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        await tester.scrollUntilVisible(
          find.text('Disabled'),
          200,
          scrollable: sheetScrollable,
        );
        await tester.pumpAndSettle();

        expect(find.text('No disabled sections'), findsNothing);
        final disabledTop = tester.getTopLeft(find.text('Disabled')).dy;
        final hotMangaTop = tester.getTopLeft(find.text('Hot Manga')).dy;
        final upNextTop = tester.getTopLeft(find.text('Up Next')).dy;
        expect(hotMangaTop, lessThan(disabledTop));
        expect(upNextTop, greaterThan(disabledTop));

        await tester.scrollUntilVisible(
          find.text('Mostly Manga'),
          -200,
          scrollable: sheetScrollable,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Mostly Manga'));
        await tester.pumpAndSettle();

        final mostlyMangaHotTop = tester.getTopLeft(find.text('Hot Manga')).dy;
        final mostlyMangaSeasonTop = tester
            .getTopLeft(find.text('This Season'))
            .dy;
        expect(mostlyMangaHotTop, lessThan(mostlyMangaSeasonTop));

        final upNextCard = find
            .ancestor(
              of: find.text('Up Next'),
              matching: find.byType(SettingsCard),
            )
            .first;
        final upNextSwitch = find.descendant(
          of: upNextCard,
          matching: find.byType(Switch),
        );
        await tester.tap(upNextSwitch);
        await tester.pumpAndSettle();

        expect(find.text('Custom'), findsNothing);
        final customizedPresetControl = tester
            .widget<SettingsSegmentedControl<DiscoverLayoutPreset>>(
              presetControlFinder,
            );
        expect(customizedPresetControl.selectedValue, isNull);
        expect(
          find.descendant(
            of: presetControlFinder,
            matching: find.byType(AnimatedAlign),
          ),
          findsNothing,
        );
        for (final label in [
          'Only Manga',
          'Mostly Manga',
          'Mostly Anime',
          'Only Anime',
        ]) {
          final textWidget = tester.widget<Text>(
            find.descendant(
              of: presetControlFinder,
              matching: find.text(label),
            ),
          );
          expect(textWidget.style?.color, equals(textSecondary));
        }

        await tester.scrollUntilVisible(
          find.text('Disabled'),
          200,
          scrollable: sheetScrollable,
        );
        await tester.pumpAndSettle();
        final disabledHeaderTop = tester.getTopLeft(find.text('Disabled')).dy;
        expect(
          tester.getTopLeft(find.text('Up Next')).dy,
          greaterThan(disabledHeaderTop),
        );

        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        expect(find.byType(DiscoverLayoutSheet), findsNothing);
        expect(find.text('Custom (10 enabled)'), findsOneWidget);
      },
    );

    testWidgets(
      'NotificationPreferencesSheet renders Airing Episodes, tree groups, master/sub-toggle rules, and zero overflow at 360x780',
      (tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await openSettingsPage(tester);

        await AuthService.saveToken('sheet-token', expiresInSeconds: 3600);
        var scheduledCalls = 0;
        var cancelledCalls = 0;
        NotificationPlatform.checkPermissionOverride = () async =>
            const NotificationPermissionResult(granted: true);
        NotificationPlatform.schedulePeriodicCheckOverride = (_) async {
          scheduledCalls++;
        };
        NotificationPlatform.cancelPeriodicCheckOverride = () async {
          cancelledCalls++;
        };

        await scrollSettingsTo(tester, find.text('Notification Preferences'));
        expect(find.text('22 / 22 enabled'), findsOneWidget);

        await tester.tap(find.text('Notification Preferences'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(NotificationPreferencesSheet), findsOneWidget);
        expect(find.text('Push Notifications'), findsOneWidget);
        expect(find.text('Airing Episodes'), findsOneWidget);
        expect(
          tester.getTopLeft(find.text('Push Notifications')).dy,
          lessThan(tester.getTopLeft(find.text('Airing Episodes')).dy),
        );

        final pushCard = find
            .ancestor(
              of: find.text('Push Notifications'),
              matching: find.byType(SettingsCard),
            )
            .first;
        expect(
          find.descendant(of: pushCard, matching: find.byType(AnilistSyncIcon)),
          findsNothing,
        );

        final pushSwitch = find.descendant(
          of: pushCard,
          matching: find.byType(Switch),
        );
        await tester.tap(pushSwitch);
        await tester.pumpAndSettle();
        expect(AppSettingsService.pushNotificationsEnabled.value, isTrue);
        expect(scheduledCalls, equals(1));

        await tester.tap(pushSwitch);
        await tester.pumpAndSettle();
        expect(AppSettingsService.pushNotificationsEnabled.value, isFalse);
        expect(cancelledCalls, equals(1));

        final airingHeaderCard = find
            .ancestor(
              of: find.text('Airing Episodes'),
              matching: find.byType(SettingsCard),
            )
            .first;
        expect(
          find.descendant(
            of: airingHeaderCard,
            matching: find.byType(AnilistSyncIcon),
          ),
          findsOneWidget,
        );

        final sheetScrollable = find
            .descendant(
              of: find.byType(NotificationPreferencesSheet),
              matching: find.byType(Scrollable),
            )
            .first;

        for (final groupTitle in [
          'Activity',
          'Social',
          'Media',
          'Forum',
          'Submissions',
        ]) {
          await tester.scrollUntilVisible(
            find.text(groupTitle),
            200,
            scrollable: sheetScrollable,
          );
          await tester.pumpAndSettle();
          expect(find.text(groupTitle), findsOneWidget);
        }

        expect(
          find.descendant(
            of: find.byType(NotificationPreferencesSheet),
            matching: find.byType(SettingsTreeSubSwitchRow),
          ),
          findsWidgets,
        );

        await tester.scrollUntilVisible(
          find.text('Airing Episodes'),
          -300,
          scrollable: sheetScrollable,
        );
        await tester.pumpAndSettle();
        final airingCard = find
            .ancestor(
              of: find.text('Airing Episodes'),
              matching: find.byType(SettingsCard),
            )
            .first;
        final airingSwitch = find.descendant(
          of: airingCard,
          matching: find.byType(Switch),
        );
        expect(tester.widget<Switch>(airingSwitch).value, isTrue);
        await tester.tap(airingSwitch);
        await tester.pumpAndSettle();
        expect(tester.widget<Switch>(airingSwitch).value, isFalse);

        await tester.scrollUntilVisible(
          find.text('Follow Request Accepted'),
          200,
          scrollable: sheetScrollable,
        );
        await tester.pumpAndSettle();

        final socialCard = find
            .ancestor(
              of: find.text('Social'),
              matching: find.byType(SettingsCard),
            )
            .first;
        await tester.ensureVisible(socialCard);
        await tester.pumpAndSettle();
        final socialSwitches = find.descendant(
          of: socialCard,
          matching: find.byType(Switch),
        );
        expect(socialSwitches, findsNWidgets(4));

        await tester.tap(socialSwitches.at(0));
        await tester.pumpAndSettle();

        expect(tester.widget<Switch>(socialSwitches.at(0)).value, isFalse);
        expect(find.text('New Followers'), findsOneWidget);
        expect(find.text('Follow Requests'), findsOneWidget);
        expect(find.text('Follow Request Accepted'), findsOneWidget);
        expect(tester.widget<Switch>(socialSwitches.at(1)).value, isFalse);
        expect(tester.widget<Switch>(socialSwitches.at(2)).value, isFalse);
        expect(tester.widget<Switch>(socialSwitches.at(3)).value, isFalse);

        await tester.tap(socialSwitches.at(2));
        await tester.pumpAndSettle();

        expect(tester.widget<Switch>(socialSwitches.at(0)).value, isTrue);
        expect(tester.widget<Switch>(socialSwitches.at(1)).value, isFalse);
        expect(tester.widget<Switch>(socialSwitches.at(2)).value, isTrue);
        expect(tester.widget<Switch>(socialSwitches.at(3)).value, isFalse);

        await tester.tap(socialSwitches.at(2));
        await tester.pumpAndSettle();

        expect(tester.widget<Switch>(socialSwitches.at(0)).value, isFalse);
        expect(tester.widget<Switch>(socialSwitches.at(1)).value, isFalse);
        expect(tester.widget<Switch>(socialSwitches.at(2)).value, isFalse);
        expect(tester.widget<Switch>(socialSwitches.at(3)).value, isFalse);

        await tester.tap(socialSwitches.at(0));
        await tester.pumpAndSettle();

        expect(tester.widget<Switch>(socialSwitches.at(0)).value, isTrue);
        expect(tester.widget<Switch>(socialSwitches.at(1)).value, isTrue);
        expect(tester.widget<Switch>(socialSwitches.at(2)).value, isTrue);
        expect(tester.widget<Switch>(socialSwitches.at(3)).value, isTrue);

        expect(tester.takeException(), isNull);
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        expect(find.byType(NotificationPreferencesSheet), findsNothing);
        expect(find.text('21 / 22 enabled'), findsOneWidget);
      },
    );
  });
}

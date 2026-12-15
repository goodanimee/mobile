import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/components/navigation/navigation.dart';
import 'package:goodanime/components/settings/settings.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/pages/settings/page.dart';
import 'package:goodanime/pages/settings/widgets/discover_layout_sheet.dart';
import 'package:goodanime/pages/settings/widgets/notification_preferences_sheet.dart';
import 'package:goodanime/pages/settings/widgets/settings_ui_widgets.dart';
import 'package:goodanime/proto/api.pb.dart';
import 'package:goodanime/services/app_settings_service.dart';
import 'package:goodanime/services/update_service.dart';
import 'package:goodanime/services/user_service.dart';
import 'package:goodanime/theme/theme.dart';
import 'package:goodanime/utils/app_navigation.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Widget buildTestApp({required VoidCallback onSignOut}) {
    return MaterialApp(
      navigatorKey: AppNavigation.navigatorKey,
      scaffoldMessengerKey: AppNavigation.scaffoldMessengerKey,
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
  });

  tearDown(() {
    AppSettingsService.resetForTesting();
    UpdateService.resetForTesting();
    UserService.resetForTesting();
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
            .widget<SettingsSegmentedControl<String>>(
              find.byType(SettingsSegmentedControl<String>),
            );
        expect(displaySizeControl.selectedValue, equals('normal'));
        expect(
          displaySizeControl.options.map((o) => o.label).toList(),
          equals(['Small', 'Normal', 'Large', 'Huge']),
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
        expect(find.text('Notification Preferences'), findsOneWidget);
        expect(find.text('22 / 22 enabled'), findsOneWidget);

        await scrollSettingsTo(tester, find.text('Privacy'));
        expect(find.text('Privacy'), findsOneWidget);
        expect(find.text('Account Privacy'), findsOneWidget);
        expect(find.text('Manage on AniList'), findsOneWidget);
        expect(find.text('Restrict Messages to Following'), findsOneWidget);

        await scrollSettingsTo(tester, find.text('Sign Out'));
        expect(find.text('App Version & System'), findsOneWidget);
        expect(find.text('App version'), findsOneWidget);
        expect(find.text('Check for updates'), findsOneWidget);
        expect(find.text('Current app version'), findsOneWidget);
        expect(find.text('v0.11.0'), findsOneWidget);
        expect(find.text('Latest app version'), findsOneWidget);
        expect(find.text('Not checked'), findsOneWidget);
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

        await scrollSettingsTo(tester, find.text('Notification Preferences'));
        expect(find.text('22 / 22 enabled'), findsOneWidget);

        await tester.tap(find.text('Notification Preferences'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(NotificationPreferencesSheet), findsOneWidget);
        expect(find.text('Airing Episodes'), findsOneWidget);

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
  });
}

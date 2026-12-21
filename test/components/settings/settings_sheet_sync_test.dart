import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/components/settings/settings.dart';
import 'package:goodanime/pages/profile/widgets/profile_fab.dart';
import 'package:goodanime/proto/api.pb.dart';
import 'package:goodanime/services/app_settings_service.dart';
import 'package:goodanime/services/update_service.dart';
import 'package:goodanime/services/user_service.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef _SyncedOptionsCall = ({
  String? titleLanguage,
  String? staffNameLanguage,
  bool? displayAdultContent,
});

void main() {
  Widget buildTestApp({required VoidCallback onSignOut}) {
    return MaterialApp(
      home: Scaffold(
        floatingActionButton: ProfileFab(isSelf: true, onSignOut: onSignOut),
        body: const SizedBox.expand(),
      ),
    );
  }

  List<_SyncedOptionsCall> captureSyncedOptions() {
    final calls = <_SyncedOptionsCall>[];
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
          calls.add((
            titleLanguage: titleLanguage,
            staffNameLanguage: staffNameLanguage,
            displayAdultContent: displayAdultContent,
          ));
          return UpdateUserOptionsResponse(
            titleLanguage: titleLanguage ?? '',
            staffNameLanguage: staffNameLanguage ?? '',
            displayAdultContent: displayAdultContent ?? false,
          );
        };
    return calls;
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

  group('SettingsBottomSheet AniList sync', () {
    testWidgets(
      'updates title language immediately while open and syncs once on close with final value',
      (tester) async {
        final syncedCalls = captureSyncedOptions();

        await tester.pumpWidget(buildTestApp(onSignOut: () {}));
        await tester.tap(find.byIcon(LucideIcons.settings));
        await tester.pumpAndSettle();

        final titleControl = find.byType(
          SettingsSegmentedControl<TitleLanguage>,
        );
        await tester.tap(
          find.descendant(of: titleControl, matching: find.text('Native')),
        );
        await tester.pumpAndSettle();
        expect(
          AppSettingsService.titleLanguage.value,
          equals(TitleLanguage.native),
        );
        expect(syncedCalls, isEmpty);

        await tester.tap(
          find.descendant(of: titleControl, matching: find.text('English')),
        );
        await tester.pumpAndSettle();
        expect(
          AppSettingsService.titleLanguage.value,
          equals(TitleLanguage.english),
        );
        expect(syncedCalls, isEmpty);

        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        expect(find.byType(SettingsBottomSheet), findsNothing);
        expect(
          syncedCalls,
          equals([
            (
              titleLanguage: 'ENGLISH',
              staffNameLanguage: null,
              displayAdultContent: null,
            ),
          ]),
        );
      },
    );

    testWidgets(
      'does not sync when reverted to initial title language before closing',
      (tester) async {
        final syncedCalls = captureSyncedOptions();

        await tester.pumpWidget(buildTestApp(onSignOut: () {}));
        await tester.tap(find.byIcon(LucideIcons.settings));
        await tester.pumpAndSettle();

        final titleControl = find.byType(
          SettingsSegmentedControl<TitleLanguage>,
        );
        await tester.tap(
          find.descendant(of: titleControl, matching: find.text('English')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(of: titleControl, matching: find.text('Romaji')),
        );
        await tester.pumpAndSettle();

        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        expect(find.byType(SettingsBottomSheet), findsNothing);
        expect(syncedCalls, isEmpty);
      },
    );

    testWidgets('does not sync title language change when signing out', (
      tester,
    ) async {
      final syncedCalls = captureSyncedOptions();
      var signOutCount = 0;

      await tester.pumpWidget(buildTestApp(onSignOut: () => signOutCount++));
      await tester.tap(find.byIcon(LucideIcons.settings));
      await tester.pumpAndSettle();

      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sign Out'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Sign Out'));
      await tester.pumpAndSettle();

      expect(signOutCount, equals(1));
      expect(syncedCalls, isEmpty);
    });

    testWidgets(
      'updates staff name language immediately while open and batches both language changes into one sync on close',
      (tester) async {
        final syncedCalls = captureSyncedOptions();

        await tester.pumpWidget(buildTestApp(onSignOut: () {}));
        await tester.tap(find.byIcon(LucideIcons.settings));
        await tester.pumpAndSettle();

        final titleControl = find.byType(
          SettingsSegmentedControl<TitleLanguage>,
        );
        final staffControl = find.byType(
          SettingsSegmentedControl<StaffNameLanguage>,
        );

        await tester.ensureVisible(staffControl);
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(of: staffControl, matching: find.text('Romaji')),
        );
        await tester.pumpAndSettle();
        expect(
          AppSettingsService.staffNameLanguage.value,
          equals(StaffNameLanguage.romaji),
        );
        expect(syncedCalls, isEmpty);

        await tester.ensureVisible(titleControl);
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(of: titleControl, matching: find.text('Native')),
        );
        await tester.pumpAndSettle();
        expect(
          AppSettingsService.titleLanguage.value,
          equals(TitleLanguage.native),
        );
        expect(syncedCalls, isEmpty);

        await tester.ensureVisible(staffControl);
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(of: staffControl, matching: find.text('Native')),
        );
        await tester.pumpAndSettle();
        expect(
          AppSettingsService.staffNameLanguage.value,
          equals(StaffNameLanguage.native),
        );
        expect(syncedCalls, isEmpty);

        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        expect(find.byType(SettingsBottomSheet), findsNothing);
        expect(
          syncedCalls,
          equals([
            (
              titleLanguage: 'NATIVE',
              staffNameLanguage: 'NATIVE',
              displayAdultContent: null,
            ),
          ]),
        );
      },
    );

    testWidgets(
      'does not sync when staff and title languages are reverted or signed out',
      (tester) async {
        final syncedCalls = captureSyncedOptions();
        var signOutCount = 0;

        await tester.pumpWidget(buildTestApp(onSignOut: () => signOutCount++));
        await tester.tap(find.byIcon(LucideIcons.settings));
        await tester.pumpAndSettle();

        final staffControl = find.byType(
          SettingsSegmentedControl<StaffNameLanguage>,
        );
        await tester.ensureVisible(staffControl);
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(of: staffControl, matching: find.text('Romaji')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(of: staffControl, matching: find.text('Western')),
        );
        await tester.pumpAndSettle();

        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
        expect(syncedCalls, isEmpty);

        await tester.tap(find.byIcon(LucideIcons.settings));
        await tester.pumpAndSettle();
        await tester.ensureVisible(staffControl);
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(of: staffControl, matching: find.text('Native')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Sign Out'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(TextButton, 'Sign Out'));
        await tester.pumpAndSettle();

        expect(signOutCount, equals(1));
        expect(syncedCalls, isEmpty);
      },
    );

    testWidgets(
      'renders only master Show 18+ Content switch in Quick Settings, updates immediately, and syncs on close',
      (tester) async {
        final syncedCalls = captureSyncedOptions();

        await tester.pumpWidget(buildTestApp(onSignOut: () {}));
        await tester.tap(find.byIcon(LucideIcons.settings));
        await tester.pumpAndSettle();

        final sheetScrollable = find.descendant(
          of: find.byType(SettingsBottomSheet),
          matching: find.byType(Scrollable),
        );
        await tester.scrollUntilVisible(
          find.text('Show 18+ Content'),
          100,
          scrollable: sheetScrollable,
        );
        await tester.pumpAndSettle();

        expect(find.text('Show 18+ Content'), findsOneWidget);
        final adultSwitch = find.byType(Switch);
        expect(adultSwitch, findsOneWidget);
        expect(tester.widget<Switch>(adultSwitch).value, isFalse);

        await tester.tap(adultSwitch);
        await tester.pumpAndSettle();

        expect(AppSettingsService.displayAdultContent.value, isTrue);
        expect(find.byType(Switch), findsOneWidget);
        expect(find.text('Include in Search by Default'), findsNothing);
        expect(find.text("Show Others' 18+ Activities"), findsNothing);
        expect(find.text('Include in Discover & Top Charts'), findsNothing);
        expect(tester.widget<Switch>(adultSwitch).value, isTrue);
        expect(syncedCalls, isEmpty);

        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        expect(find.byType(SettingsBottomSheet), findsNothing);
        expect(
          syncedCalls,
          equals([
            (
              titleLanguage: null,
              staffNameLanguage: null,
              displayAdultContent: true,
            ),
          ]),
        );
      },
    );

    testWidgets(
      'does not sync Show 18+ Content when reverted before closing or signing out',
      (tester) async {
        final syncedCalls = captureSyncedOptions();
        var signOutCount = 0;

        await tester.pumpWidget(buildTestApp(onSignOut: () => signOutCount++));
        await tester.tap(find.byIcon(LucideIcons.settings));
        await tester.pumpAndSettle();

        final sheetScrollable = find.descendant(
          of: find.byType(SettingsBottomSheet),
          matching: find.byType(Scrollable),
        );
        await tester.scrollUntilVisible(
          find.text('Show 18+ Content'),
          100,
          scrollable: sheetScrollable,
        );
        await tester.pumpAndSettle();

        final adultSwitch = find.byType(Switch).first;
        await tester.tap(adultSwitch);
        await tester.pumpAndSettle();
        await tester.tap(adultSwitch);
        await tester.pumpAndSettle();

        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
        expect(syncedCalls, isEmpty);

        await tester.tap(find.byIcon(LucideIcons.settings));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Show 18+ Content'),
          100,
          scrollable: sheetScrollable,
        );
        await tester.pumpAndSettle();
        await tester.tap(adultSwitch);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Sign Out'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(TextButton, 'Sign Out'));
        await tester.pumpAndSettle();

        expect(signOutCount, equals(1));
        expect(syncedCalls, isEmpty);
      },
    );
  });
}

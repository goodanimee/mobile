import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/components/settings/settings.dart';
import 'package:goodanime/pages/profile/widgets/profile_fab.dart';
import 'package:goodanime/proto/api.pb.dart';
import 'package:goodanime/services/app_settings_service.dart';
import 'package:goodanime/services/user_service.dart';
import 'package:goodanime/theme/theme.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Widget buildTestApp({required VoidCallback onSignOut}) {
    return MaterialApp(
      home: Scaffold(
        floatingActionButton: ProfileFab(isSelf: true, onSignOut: onSignOut),
        body: const SizedBox.expand(),
      ),
    );
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppSettingsService.resetForTesting();
    UserService.resetForTesting();
  });

  tearDown(() {
    AppSettingsService.resetForTesting();
    UserService.resetForTesting();
  });

  group('SettingsBottomSheet and ProfileFab', () {
    testWidgets(
      'self ProfileFab shows settings icon and opens SettingsBottomSheet',
      (tester) async {
        await tester.pumpWidget(buildTestApp(onSignOut: () {}));

        expect(find.byIcon(LucideIcons.settings), findsOneWidget);
        expect(find.byIcon(LucideIcons.logOut), findsNothing);

        await tester.tap(find.byIcon(LucideIcons.settings));
        await tester.pumpAndSettle();

        expect(find.byType(SettingsBottomSheet), findsOneWidget);
        expect(find.text('App Settings'), findsOneWidget);
        expect(find.text('Button position'), findsOneWidget);
        expect(find.text('Left'), findsOneWidget);
        expect(find.text('Right'), findsOneWidget);
        expect(find.text('Sign Out'), findsOneWidget);
      },
    );

    testWidgets(
      'tapping Left in Handedness updates AppSettingsService to left-handed mode',
      (tester) async {
        await tester.pumpWidget(buildTestApp(onSignOut: () {}));

        await tester.tap(find.byIcon(LucideIcons.settings));
        await tester.pumpAndSettle();

        expect(
          AppSettingsService.handedness.value,
          equals(HandednessMode.right),
        );

        await tester.tap(find.text('Left'));
        await tester.pumpAndSettle();

        expect(
          AppSettingsService.handedness.value,
          equals(HandednessMode.left),
        );

        final animatedAlign = find.descendant(
          of: find.byType(SettingsSegmentedControl<HandednessMode>),
          matching: find.byType(AnimatedAlign),
        );
        final pillContainer = tester.widget<Container>(
          find.descendant(of: animatedAlign, matching: find.byType(Container)),
        );
        final decoration = pillContainer.decoration! as BoxDecoration;
        expect(decoration.color, equals(borderColor.withValues(alpha: 0.25)));
        expect(decoration.border, equals(Border.all(color: borderColor)));

        final leftText = tester.widget<Text>(find.text('Left'));
        expect(leftText.style?.color, equals(textPrimary));
      },
    );

    testWidgets(
      'cancelling sign out confirmation keeps sheet open without calling onSignOut',
      (tester) async {
        var signOutCount = 0;

        await tester.pumpWidget(buildTestApp(onSignOut: () => signOutCount++));

        await tester.tap(find.byIcon(LucideIcons.settings));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Sign Out'));
        await tester.pumpAndSettle();

        expect(find.text('Are you sure you want to sign out?'), findsOneWidget);

        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();

        expect(signOutCount, equals(0));
        expect(find.byType(SettingsBottomSheet), findsOneWidget);
        expect(find.text('Are you sure you want to sign out?'), findsNothing);
      },
    );

    testWidgets('confirming sign out closes sheet and calls onSignOut once', (
      tester,
    ) async {
      var signOutCount = 0;

      await tester.pumpWidget(buildTestApp(onSignOut: () => signOutCount++));

      await tester.tap(find.byIcon(LucideIcons.settings));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sign Out'));
      await tester.pumpAndSettle();

      expect(find.text('Are you sure you want to sign out?'), findsOneWidget);

      await tester.tap(find.widgetWithText(TextButton, 'Sign Out'));
      await tester.pumpAndSettle();

      expect(signOutCount, equals(1));
      expect(find.byType(SettingsBottomSheet), findsNothing);
    });

    testWidgets(
      'renders Media Title Language options in order Native, Romaji, English',
      (tester) async {
        await tester.pumpWidget(buildTestApp(onSignOut: () {}));

        await tester.tap(find.byIcon(LucideIcons.settings));
        await tester.pumpAndSettle();

        expect(find.text('Media Title Language'), findsOneWidget);
        final control = tester.widget<SettingsSegmentedControl<TitleLanguage>>(
          find.byType(SettingsSegmentedControl<TitleLanguage>),
        );
        expect(
          control.options.map((o) => (o.value, o.label)).toList(),
          equals([
            (TitleLanguage.native, 'Native'),
            (TitleLanguage.romaji, 'Romaji'),
            (TitleLanguage.english, 'English'),
          ]),
        );
      },
    );

    testWidgets(
      'updates title language immediately while open and syncs once on close with final value',
      (tester) async {
        final syncedCalls =
            <({String? titleLanguage, String? staffNameLanguage})>[];
        UserService.updateUserOptionsOverride =
            ({
              String? titleLanguage,
              String? staffNameLanguage,
              bool? displayAdultContent,
              required String token,
            }) async {
              syncedCalls.add((
                titleLanguage: titleLanguage,
                staffNameLanguage: staffNameLanguage,
              ));
              return UpdateUserOptionsResponse(
                titleLanguage: titleLanguage ?? '',
                staffNameLanguage: staffNameLanguage ?? '',
              );
            };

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
          equals([(titleLanguage: 'ENGLISH', staffNameLanguage: null)]),
        );
      },
    );

    testWidgets(
      'does not sync when reverted to initial title language before closing',
      (tester) async {
        final syncedCalls =
            <({String? titleLanguage, String? staffNameLanguage})>[];
        UserService.updateUserOptionsOverride =
            ({
              String? titleLanguage,
              String? staffNameLanguage,
              bool? displayAdultContent,
              required String token,
            }) async {
              syncedCalls.add((
                titleLanguage: titleLanguage,
                staffNameLanguage: staffNameLanguage,
              ));
              return UpdateUserOptionsResponse(
                titleLanguage: titleLanguage ?? '',
                staffNameLanguage: staffNameLanguage ?? '',
              );
            };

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
      final syncedCalls =
          <({String? titleLanguage, String? staffNameLanguage})>[];
      UserService.updateUserOptionsOverride =
          ({
            String? titleLanguage,
            String? staffNameLanguage,
            bool? displayAdultContent,
            required String token,
          }) async {
            syncedCalls.add((
              titleLanguage: titleLanguage,
              staffNameLanguage: staffNameLanguage,
            ));
            return UpdateUserOptionsResponse(
              titleLanguage: titleLanguage ?? '',
              staffNameLanguage: staffNameLanguage ?? '',
            );
          };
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
      'renders Staff & Character Names options in order Native, Romaji, Western',
      (tester) async {
        await tester.pumpWidget(buildTestApp(onSignOut: () {}));

        await tester.tap(find.byIcon(LucideIcons.settings));
        await tester.pumpAndSettle();

        expect(find.text('Staff & Character Names'), findsOneWidget);
        final control = tester
            .widget<SettingsSegmentedControl<StaffNameLanguage>>(
              find.byType(SettingsSegmentedControl<StaffNameLanguage>),
            );
        expect(
          control.options.map((o) => (o.value, o.label)).toList(),
          equals([
            (StaffNameLanguage.native, 'Native'),
            (StaffNameLanguage.romaji, 'Romaji'),
            (StaffNameLanguage.romajiWestern, 'Western'),
          ]),
        );
      },
    );

    testWidgets(
      'updates staff name language immediately while open and batches both language changes into one sync on close',
      (tester) async {
        final syncedCalls =
            <({String? titleLanguage, String? staffNameLanguage})>[];
        UserService.updateUserOptionsOverride =
            ({
              String? titleLanguage,
              String? staffNameLanguage,
              bool? displayAdultContent,
              required String token,
            }) async {
              syncedCalls.add((
                titleLanguage: titleLanguage,
                staffNameLanguage: staffNameLanguage,
              ));
              return UpdateUserOptionsResponse(
                titleLanguage: titleLanguage ?? '',
                staffNameLanguage: staffNameLanguage ?? '',
              );
            };

        await tester.pumpWidget(buildTestApp(onSignOut: () {}));

        await tester.tap(find.byIcon(LucideIcons.settings));
        await tester.pumpAndSettle();

        final titleControl = find.byType(
          SettingsSegmentedControl<TitleLanguage>,
        );
        final staffControl = find.byType(
          SettingsSegmentedControl<StaffNameLanguage>,
        );

        await tester.tap(
          find.descendant(of: staffControl, matching: find.text('Romaji')),
        );
        await tester.pumpAndSettle();
        expect(
          AppSettingsService.staffNameLanguage.value,
          equals(StaffNameLanguage.romaji),
        );
        expect(syncedCalls, isEmpty);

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
          equals([(titleLanguage: 'NATIVE', staffNameLanguage: 'NATIVE')]),
        );
      },
    );

    testWidgets(
      'does not sync when staff and title languages are reverted or signed out',
      (tester) async {
        final syncedCalls =
            <({String? titleLanguage, String? staffNameLanguage})>[];
        UserService.updateUserOptionsOverride =
            ({
              String? titleLanguage,
              String? staffNameLanguage,
              bool? displayAdultContent,
              required String token,
            }) async {
              syncedCalls.add((
                titleLanguage: titleLanguage,
                staffNameLanguage: staffNameLanguage,
              ));
              return UpdateUserOptionsResponse(
                titleLanguage: titleLanguage ?? '',
                staffNameLanguage: staffNameLanguage ?? '',
              );
            };
        var signOutCount = 0;

        await tester.pumpWidget(buildTestApp(onSignOut: () => signOutCount++));

        await tester.tap(find.byIcon(LucideIcons.settings));
        await tester.pumpAndSettle();

        final staffControl = find.byType(
          SettingsSegmentedControl<StaffNameLanguage>,
        );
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
      'dragging top handle resizes SettingsBottomSheet and fling down closes it',
      (tester) async {
        tester.view.physicalSize = const Size(400, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(buildTestApp(onSignOut: () {}));

        await tester.tap(find.byIcon(LucideIcons.settings));
        await tester.pumpAndSettle();

        final initialHeight = tester
            .getSize(find.byType(SettingsBottomSheet))
            .height;
        expect(initialHeight, closeTo(560.0, 2.0));

        await tester.drag(find.text('App Settings'), const Offset(0, -140));
        await tester.pumpAndSettle();

        final expandedHeight = tester
            .getSize(find.byType(SettingsBottomSheet))
            .height;
        expect(expandedHeight, greaterThan(initialHeight));

        await tester.drag(find.text('App Settings'), const Offset(0, 100));
        await tester.pumpAndSettle();

        final shrunkHeight = tester
            .getSize(find.byType(SettingsBottomSheet))
            .height;
        expect(shrunkHeight, lessThan(expandedHeight));
        expect(find.byType(SettingsBottomSheet), findsOneWidget);

        await tester.fling(
          find.text('App Settings'),
          const Offset(0, 300),
          1000,
        );
        await tester.pumpAndSettle();

        expect(find.byType(SettingsBottomSheet), findsNothing);
      },
    );

    testWidgets(
      'renders Show 18+ Content switch, updates immediately, and syncs on close',
      (tester) async {
        final syncedCalls =
            <
              ({
                String? titleLanguage,
                String? staffNameLanguage,
                bool? displayAdultContent,
              })
            >[];
        UserService.updateUserOptionsOverride =
            ({
              String? titleLanguage,
              String? staffNameLanguage,
              bool? displayAdultContent,
              required String token,
            }) async {
              syncedCalls.add((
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
        final syncedCalls = <bool?>[];
        UserService.updateUserOptionsOverride =
            ({
              String? titleLanguage,
              String? staffNameLanguage,
              bool? displayAdultContent,
              required String token,
            }) async {
              syncedCalls.add(displayAdultContent);
              return UpdateUserOptionsResponse(
                displayAdultContent: displayAdultContent ?? false,
              );
            };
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

        final adultSwitch = find.byType(Switch);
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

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
              bool? includeAdultContentInSearch,
              bool? displayAdultActivities,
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
              bool? includeAdultContentInSearch,
              bool? displayAdultActivities,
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
            bool? includeAdultContentInSearch,
            bool? displayAdultActivities,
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
              bool? includeAdultContentInSearch,
              bool? displayAdultActivities,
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
              bool? includeAdultContentInSearch,
              bool? displayAdultActivities,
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
              bool? includeAdultContentInSearch,
              bool? displayAdultActivities,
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
        expect(find.byType(Switch), findsNWidgets(4));
        expect(tester.widget<Switch>(adultSwitch.first).value, isTrue);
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
              bool? includeAdultContentInSearch,
              bool? displayAdultActivities,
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

    testWidgets(
      'hides 18+ sub-options when master is OFF, aligns switches and tree gaps when ON, and syncs only AniList-backed changes',
      (tester) async {
        final syncedCalls =
            <
              ({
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
                displayAdultContent: displayAdultContent,
                includeAdultContentInSearch: includeAdultContentInSearch,
                displayAdultActivities: displayAdultActivities,
              ));
              return UpdateUserOptionsResponse(
                displayAdultContent: displayAdultContent ?? false,
                includeAdultContentInSearch:
                    includeAdultContentInSearch ?? false,
                displayAdultActivities: displayAdultActivities ?? false,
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

        expect(find.text('Include in Search by Default'), findsNothing);
        expect(find.text("Show Others' 18+ Activities"), findsNothing);
        expect(find.text('Include in Discover & Top Charts'), findsNothing);
        expect(find.byType(Switch), findsOneWidget);

        await tester.tap(find.byType(Switch).first);
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Include in Discover & Top Charts'),
          100,
          scrollable: sheetScrollable,
        );
        await tester.pumpAndSettle();

        expect(find.text('Include in Search by Default'), findsOneWidget);
        expect(find.text("Show Others' 18+ Activities"), findsOneWidget);
        expect(find.text('Include in Discover & Top Charts'), findsOneWidget);

        final switches = find.byType(Switch);
        expect(switches, findsNWidgets(4));

        final right0 = tester.getTopRight(switches.at(0)).dx;
        final right1 = tester.getTopRight(switches.at(1)).dx;
        final right2 = tester.getTopRight(switches.at(2)).dx;
        final right3 = tester.getTopRight(switches.at(3)).dx;
        expect(right1, closeTo(right0, 0.5));
        expect(right2, closeTo(right0, 0.5));
        expect(right3, closeTo(right0, 0.5));

        final masterRect = tester.getRect(
          find.text('Enable adult anime and manga across the app'),
        );
        final sub1TitleRect = tester.getRect(
          find.text('Include in Search by Default'),
        );
        final sub1SubRect = tester.getRect(
          find.text('Show 18+ results without toggling the Adult filter'),
        );
        final sub2TitleRect = tester.getRect(
          find.text("Show Others' 18+ Activities"),
        );
        final sub2SubRect = tester.getRect(
          find.text("Show other users' adult updates in feeds and stories"),
        );
        final sub3TitleRect = tester.getRect(
          find.text('Include in Discover & Top Charts'),
        );
        final sub3SubRect = tester.getRect(
          find.text('Allow 18+ media in Home Discover and Top Charts'),
        );

        final masterToSub1Gap = sub1TitleRect.top - masterRect.bottom;
        final sub1ToSub2Gap = sub2TitleRect.top - sub1SubRect.bottom;
        final sub2ToSub3Gap = sub3TitleRect.top - sub2SubRect.bottom;
        expect(masterToSub1Gap, greaterThan(sub1ToSub2Gap));
        expect(sub1ToSub2Gap, closeTo(sub2ToSub3Gap, 0.5));

        for (final entry in [
          (
            title: 'Include in Search by Default',
            titleRect: sub1TitleRect,
            subRect: sub1SubRect,
          ),
          (
            title: "Show Others' 18+ Activities",
            titleRect: sub2TitleRect,
            subRect: sub2SubRect,
          ),
          (
            title: 'Include in Discover & Top Charts',
            titleRect: sub3TitleRect,
            subRect: sub3SubRect,
          ),
        ]) {
          final titleFinder = find.text(entry.title);
          final intrinsicAncestors = find.ancestor(
            of: titleFinder,
            matching: find.byType(IntrinsicHeight),
          );
          final rowFinder = intrinsicAncestors.first;
          final outerRowFinder = intrinsicAncestors.at(1);
          final rowSwitchFinder = find.descendant(
            of: outerRowFinder,
            matching: find.byType(Switch),
          );
          expect(rowSwitchFinder, findsOneWidget);
          final switchCenterY = tester.getCenter(rowSwitchFinder).dy;
          final textCenterY = (entry.titleRect.top + entry.subRect.bottom) / 2;
          expect(switchCenterY, closeTo(textCenterY, 2.0));

          final branchPaintFinder = find.descendant(
            of: rowFinder,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is CustomPaint &&
                  treeBranchYForTesting(widget.painter) != null,
            ),
          );
          expect(branchPaintFinder, findsOneWidget);
          expect(tester.getSize(branchPaintFinder).width, equals(26.0));
          expect(
            tester.getTopLeft(branchPaintFinder).dy,
            closeTo(entry.titleRect.top, 0.5),
          );
          expect(
            tester.getBottomLeft(branchPaintFinder).dy,
            greaterThanOrEqualTo(entry.subRect.bottom - 0.5),
          );

          final branchY = treeBranchYForTesting(
            tester.widget<CustomPaint>(branchPaintFinder).painter,
          );
          expect(branchY, isNotNull);

          final titleText = tester.widget<Text>(titleFinder);
          final firstLineHeight =
              titleText.style!.fontSize! * (titleText.style!.height ?? 1.0);
          final branchGlobalY =
              tester.getTopLeft(branchPaintFinder).dy + branchY!;
          expect(branchGlobalY, greaterThan(entry.titleRect.top));
          expect(branchGlobalY, lessThan(entry.subRect.top));
          expect(
            branchGlobalY,
            closeTo(entry.titleRect.top + firstLineHeight / 2, 0.5),
          );
        }

        await tester.tap(switches.at(3));
        await tester.pumpAndSettle();
        expect(AppSettingsService.includeAdultContentInDiscover.value, isTrue);

        await tester.tap(switches.at(1));
        await tester.pumpAndSettle();
        await tester.tap(switches.at(2));
        await tester.pumpAndSettle();

        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        expect(
          syncedCalls,
          equals([
            (
              displayAdultContent: true,
              includeAdultContentInSearch: true,
              displayAdultActivities: true,
            ),
          ]),
        );

        syncedCalls.clear();
        await tester.tap(find.byIcon(LucideIcons.settings));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Include in Discover & Top Charts'),
          100,
          scrollable: sheetScrollable,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byType(Switch).at(3));
        await tester.pumpAndSettle();
        expect(AppSettingsService.includeAdultContentInDiscover.value, isFalse);

        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        expect(syncedCalls, isEmpty);
      },
    );
  });
}

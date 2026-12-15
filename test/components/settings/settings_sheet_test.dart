import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/components/settings/settings.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/pages/profile/widgets/profile_fab.dart';
import 'package:goodanime/proto/api.pb.dart';
import 'package:goodanime/services/app_settings_service.dart';
import 'package:goodanime/services/update_service.dart';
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
    UpdateService.resetForTesting();
    UpdateService.currentVersionOverride = () async => '0.11.0';
    UserService.resetForTesting();
  });

  tearDown(() {
    AppSettingsService.resetForTesting();
    UpdateService.resetForTesting();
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
        expect(find.text('Quick Settings'), findsOneWidget);
        expect(find.text('All Settings'), findsOneWidget);
        expect(find.text('(v0.11.0)'), findsOneWidget);
        expect(find.text('UPDATE'), findsNothing);
        expect(find.text('Button position'), findsOneWidget);
        expect(find.text('Left'), findsOneWidget);
        expect(find.text('Right'), findsOneWidget);
        expect(find.text('App-only'), findsNothing);
        expect(find.text('AniList'), findsNothing);
        expect(find.text('Sign Out'), findsOneWidget);

        final buttonPosColumn = find.ancestor(
          of: find.text('Button position'),
          matching: find.byType(Column),
        );
        expect(
          find.descendant(
            of: buttonPosColumn.first,
            matching: find.byType(AnilistSyncIcon),
          ),
          findsNothing,
        );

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
        expect(find.text('AniList'), findsNothing);
        expect(find.text('App-only'), findsNothing);
        expect(
          find.descendant(
            of: find.byType(SettingsBottomSheet),
            matching: find.byType(AnilistSyncIcon),
          ),
          findsNWidgets(3),
        );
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

        await tester.drag(find.text('Quick Settings'), const Offset(0, -140));
        await tester.pumpAndSettle();

        final expandedHeight = tester
            .getSize(find.byType(SettingsBottomSheet))
            .height;
        expect(expandedHeight, greaterThan(initialHeight));

        await tester.drag(find.text('Quick Settings'), const Offset(0, 100));
        await tester.pumpAndSettle();

        final shrunkHeight = tester
            .getSize(find.byType(SettingsBottomSheet))
            .height;
        expect(shrunkHeight, lessThan(expandedHeight));
        expect(find.byType(SettingsBottomSheet), findsOneWidget);

        await tester.fling(
          find.text('Quick Settings'),
          const Offset(0, 300),
          1000,
        );
        await tester.pumpAndSettle();

        expect(find.byType(SettingsBottomSheet), findsNothing);
      },
    );

    testWidgets(
      'renders All Settings button, Update chip, and zero overflow at 360x780',
      (tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        UpdateService.availableUpdate.value = const ReleaseInfo(
          tagName: 'v0.12.0',
          htmlUrl: 'https://example.com/release',
        );
        var openAllSettingsCount = 0;

        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => SettingsBottomSheet.show(
                      context,
                      onSignOut: () {},
                      onOpenAllSettings: () => openAllSettingsCount++,
                    ),
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Quick Settings'), findsOneWidget);
        expect(find.text('All Settings'), findsOneWidget);
        expect(find.text('(v0.11.0)'), findsOneWidget);
        expect(find.text('UPDATE'), findsOneWidget);

        final allSettingsMaterial = tester.widget<Material>(
          find
              .ancestor(
                of: find.text('All Settings'),
                matching: find.byType(Material),
              )
              .first,
        );
        expect(allSettingsMaterial.color, equals(Colors.transparent));
        expect(
          allSettingsMaterial.shape,
          equals(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: const BorderSide(color: cardBorderColor),
            ),
          ),
        );

        final quickSettingsRect = tester.getRect(find.text('Quick Settings'));
        final versionRect = tester.getRect(find.text('(v0.11.0)'));
        final updateTextRect = tester.getRect(find.text('UPDATE'));
        final updateChipRect = tester.getRect(
          find
              .ancestor(
                of: find.text('UPDATE'),
                matching: find.byType(Material),
              )
              .first,
        );
        final allSettingsRect = tester.getRect(find.text('All Settings'));
        expect(allSettingsRect.left, greaterThan(quickSettingsRect.right));
        expect(
          updateChipRect.left > versionRect.right ||
              updateChipRect.top >= versionRect.bottom,
          isTrue,
        );
        expect(
          allSettingsRect.left,
          greaterThanOrEqualTo(updateChipRect.right),
        );
        expect(
          updateTextRect.center.dy,
          closeTo(updateChipRect.center.dy, 0.5),
        );

        await tester.tap(find.text('All Settings'));
        await tester.pumpAndSettle();

        expect(openAllSettingsCount, equals(1));
        expect(find.byType(SettingsBottomSheet), findsNothing);
      },
    );

    testWidgets(
      'positions version and UPDATE chip between Quick Settings and All Settings when wide enough',
      (tester) async {
        tester.view.physicalSize = const Size(800, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        UpdateService.availableUpdate.value = const ReleaseInfo(
          tagName: 'v0.12.0',
          htmlUrl: 'https://example.com/release',
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SettingsBottomSheet(
                onSignOut: () {},
                onOpenAllSettings: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final quickSettingsRect = tester.getRect(find.text('Quick Settings'));
        final versionRect = tester.getRect(find.text('(v0.11.0)'));
        final updateTextRect = tester.getRect(find.text('UPDATE'));
        final updateChipRect = tester.getRect(
          find
              .ancestor(
                of: find.text('UPDATE'),
                matching: find.byType(Material),
              )
              .first,
        );
        final allSettingsRect = tester.getRect(find.text('All Settings'));

        expect(allSettingsRect.left, greaterThan(quickSettingsRect.right));
        expect(versionRect.left, greaterThan(quickSettingsRect.right));
        expect(updateChipRect.left, greaterThan(versionRect.right));
        expect(updateChipRect.right, lessThan(allSettingsRect.left));
        expect(
          updateTextRect.center.dy,
          closeTo(updateChipRect.center.dy, 0.5),
        );
        expect(
          updateChipRect.center.dy,
          closeTo(quickSettingsRect.center.dy, 1.5),
        );
        expect(updateChipRect.center.dy, closeTo(versionRect.center.dy, 1.5));
      },
    );

    testWidgets(
      'wraps all 4 Quick Settings items in matching SettingsCard containers',
      (tester) async {
        tester.view.physicalSize = const Size(400, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SettingsBottomSheet(
                onSignOut: () {},
                onOpenAllSettings: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final cards = find.descendant(
          of: find.byType(SettingsBottomSheet),
          matching: find.byType(SettingsCard),
        );
        expect(cards, findsNWidgets(4));

        for (final label in [
          'Button position',
          'Media Title Language',
          'Staff & Character Names',
          'Show 18+ Content',
        ]) {
          expect(
            find.ancestor(
              of: find.text(label),
              matching: find.byType(SettingsCard),
            ),
            findsOneWidget,
          );
        }

        for (var i = 0; i < 4; i++) {
          final container = tester.widget<Container>(
            find
                .descendant(of: cards.at(i), matching: find.byType(Container))
                .first,
          );
          final decoration = container.decoration! as BoxDecoration;
          expect(decoration.color, equals(bgColor));
          expect(decoration.borderRadius, equals(BorderRadius.circular(12)));
          expect(decoration.border, equals(Border.all(color: cardBorderColor)));
          expect(
            container.padding,
            equals(const EdgeInsets.symmetric(horizontal: 14, vertical: 12)),
          );
        }

        final trackContainer = tester.widget<Container>(
          find
              .descendant(
                of: find.byType(SettingsSegmentedControl<HandednessMode>),
                matching: find.byType(Container),
              )
              .first,
        );
        final trackDecoration = trackContainer.decoration! as BoxDecoration;
        expect(trackDecoration.color, equals(surfaceElevated));
      },
    );

    testWidgets(
      'tapping AnilistSyncIcon shows frosted tooltip and dismisses on tap again, outside tap, and after 3s',
      (tester) async {
        await tester.pumpWidget(buildTestApp(onSignOut: () {}));
        await tester.tap(find.byIcon(LucideIcons.settings));
        await tester.pumpAndSettle();

        final syncIcon = find.byType(AnilistSyncIcon).first;
        await tester.tap(syncIcon);
        await tester.pumpAndSettle();

        const tooltipText = 'This setting syncs with your Anilist account';
        expect(find.text(tooltipText), findsOneWidget);
        expect(
          find.ancestor(
            of: find.text(tooltipText),
            matching: find.byType(BackdropFilter),
          ),
          findsOneWidget,
        );

        await tester.tap(syncIcon);
        await tester.pumpAndSettle();
        expect(find.text(tooltipText), findsNothing);

        await tester.tap(syncIcon);
        await tester.pumpAndSettle();
        expect(find.text(tooltipText), findsOneWidget);

        await tester.tap(find.text('Quick Settings'));
        await tester.pumpAndSettle();
        expect(find.text(tooltipText), findsNothing);

        await tester.tap(syncIcon);
        await tester.pumpAndSettle();
        expect(find.text(tooltipText), findsOneWidget);

        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
        expect(find.text(tooltipText), findsNothing);
      },
    );

    testWidgets('tapping UPDATE chip launches UpdateDialog', (tester) async {
      UpdateService.availableUpdate.value = const ReleaseInfo(
        tagName: 'v0.12.0',
        htmlUrl: 'https://example.com/release',
      );

      await tester.pumpWidget(buildTestApp(onSignOut: () {}));
      await tester.tap(find.byIcon(LucideIcons.settings));
      await tester.pumpAndSettle();

      await tester.tap(find.text('UPDATE'));
      await tester.pumpAndSettle();

      expect(find.byType(UpdateDialog), findsOneWidget);
      expect(find.text('You can now update to version 0.12.0'), findsOneWidget);

      await tester.tap(find.text('Later'));
      await tester.pumpAndSettle();

      expect(find.byType(UpdateDialog), findsNothing);
      expect(find.byType(SettingsBottomSheet), findsOneWidget);
    });

    testWidgets(
      'renders only master Show 18+ Content switch in Quick Settings, updates immediately, and syncs on close',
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
  });

  group('AdultContentSettingsCard', () {
    testWidgets(
      'hides 18+ sub-options when master is OFF, aligns switches and tree gaps when ON, and shows AniList sync icons',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: AdultContentSettingsCard(),
              ),
            ),
          ),
        );

        expect(find.text('Show 18+ Content'), findsOneWidget);
        expect(find.byType(AnilistSyncIcon), findsOneWidget);
        expect(find.text('AniList'), findsNothing);
        expect(find.text('App-only'), findsNothing);
        expect(find.text('Include in Search by Default'), findsNothing);
        expect(find.text("Show Others' 18+ Activities"), findsNothing);
        expect(find.text('Include in Discover & Top Charts'), findsNothing);
        expect(find.byType(Switch), findsOneWidget);

        await tester.tap(find.byType(Switch).first);
        await tester.pumpAndSettle();

        expect(find.text('Include in Search by Default'), findsOneWidget);
        expect(find.text("Show Others' 18+ Activities"), findsOneWidget);
        expect(find.text('Include in Discover & Top Charts'), findsOneWidget);
        expect(find.byType(AnilistSyncIcon), findsNWidgets(3));
        expect(find.text('AniList'), findsNothing);
        expect(find.text('App-only'), findsNothing);

        final discoverRow = find
            .ancestor(
              of: find.text('Include in Discover & Top Charts'),
              matching: find.byType(Column),
            )
            .first;
        expect(
          find.descendant(
            of: discoverRow,
            matching: find.byType(AnilistSyncIcon),
          ),
          findsNothing,
        );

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
        expect(AppSettingsService.includeAdultContentInSearch.value, isTrue);

        await tester.tap(switches.at(2));
        await tester.pumpAndSettle();
        expect(AppSettingsService.displayAdultActivities.value, isTrue);
      },
    );
  });
}

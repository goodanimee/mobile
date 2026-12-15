import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/components/settings/settings.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/pages/profile/widgets/profile_fab.dart';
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

  void setSurface(
    WidgetTester tester,
    Size size, {
    FakeViewPadding? padding,
    double? textScale,
  }) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    if (padding != null) {
      tester.view.padding = padding;
      addTearDown(tester.view.resetPadding);
    }
    if (textScale != null) {
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    }
  }

  Future<void> openSheet(WidgetTester tester, {VoidCallback? onSignOut}) async {
    await tester.pumpWidget(buildTestApp(onSignOut: onSignOut ?? () {}));
    await tester.tap(find.byIcon(LucideIcons.settings));
    await tester.pumpAndSettle();
  }

  ScrollPosition sheetScrollPosition(WidgetTester tester) {
    final scrollable = find.descendant(
      of: find.byType(SettingsBottomSheet),
      matching: find.byType(SingleChildScrollView),
    );
    return tester
        .widget<SingleChildScrollView>(scrollable)
        .controller!
        .position;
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
        await openSheet(tester);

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

        await openSheet(tester, onSignOut: () => signOutCount++);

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

      await openSheet(tester, onSignOut: () => signOutCount++);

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
        await openSheet(tester);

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
      'renders Staff & Character Names options in order Native, Romaji, Western',
      (tester) async {
        await openSheet(tester);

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
      'dragging top handle resizes SettingsBottomSheet and fling down closes it',
      (tester) async {
        setSurface(tester, const Size(400, 800));
        await openSheet(tester);

        final initialHeight = tester
            .getSize(find.byType(SettingsBottomSheet))
            .height;
        expect(initialHeight, greaterThan(0.0));
        expect(initialHeight, lessThan(800.0));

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
        setSurface(tester, const Size(360, 780));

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
        setSurface(tester, const Size(800, 800));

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
        setSurface(tester, const Size(400, 900));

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
      'fits tightly to content without dead space or scrolling on tall viewport 400x1000',
      (tester) async {
        setSurface(
          tester,
          const Size(400, 1000),
          padding: const FakeViewPadding(top: 24, bottom: 20),
        );

        await openSheet(tester);

        expect(tester.takeException(), isNull);
        final sheetHeight = tester
            .getSize(find.byType(SettingsBottomSheet))
            .height;
        expect(sheetHeight, lessThan(700.0));
        expect(sheetScrollPosition(tester).maxScrollExtent, equals(0.0));

        for (final label in [
          'Button position',
          'Media Title Language',
          'Staff & Character Names',
          'Show 18+ Content',
          'Sign Out',
        ]) {
          expect(find.text(label), findsOneWidget);
          expect(
            tester.getRect(find.text(label)).bottom,
            lessThanOrEqualTo(980.0),
          );
        }
      },
    );

    testWidgets(
      'expands to full safe-area height and scrolls cleanly on small zoomed viewport 360x480',
      (tester) async {
        setSurface(
          tester,
          const Size(360, 480),
          padding: const FakeViewPadding(top: 24, bottom: 20),
          textScale: 1.4,
        );

        await openSheet(tester);

        expect(tester.takeException(), isNull);
        final sheetHeight = tester
            .getSize(find.byType(SettingsBottomSheet))
            .height;
        expect(sheetHeight, closeTo(456.0, 2.0));
        expect(sheetScrollPosition(tester).maxScrollExtent, greaterThan(0.0));

        await tester.scrollUntilVisible(
          find.text('Show 18+ Content'),
          100,
          scrollable: find.descendant(
            of: find.byType(SettingsBottomSheet),
            matching: find.byType(Scrollable),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Show 18+ Content'), findsOneWidget);
        expect(find.text('Sign Out'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'dynamically resizes sheet when header grows unless user already dragged',
      (tester) async {
        setSurface(tester, const Size(340, 900));

        await openSheet(tester);

        final initialHeight = tester
            .getSize(find.byType(SettingsBottomSheet))
            .height;
        expect(sheetScrollPosition(tester).maxScrollExtent, equals(0.0));

        UpdateService.availableUpdate.value = const ReleaseInfo(
          tagName: 'v0.12.0',
          htmlUrl: 'https://example.com/release',
        );
        await tester.pumpAndSettle();

        final grownHeight = tester
            .getSize(find.byType(SettingsBottomSheet))
            .height;
        expect(find.text('UPDATE'), findsOneWidget);
        expect(grownHeight, greaterThan(initialHeight));
        expect(sheetScrollPosition(tester).maxScrollExtent, equals(0.0));

        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
        UpdateService.availableUpdate.value = null;

        await tester.tap(find.byIcon(LucideIcons.settings));
        await tester.pumpAndSettle();

        await tester.drag(find.text('Quick Settings'), const Offset(0, -140));
        await tester.pumpAndSettle();
        final draggedHeight = tester
            .getSize(find.byType(SettingsBottomSheet))
            .height;
        expect(draggedHeight, greaterThan(grownHeight));

        UpdateService.availableUpdate.value = const ReleaseInfo(
          tagName: 'v0.12.0',
          htmlUrl: 'https://example.com/release',
        );
        await tester.pumpAndSettle();

        expect(find.text('UPDATE'), findsOneWidget);
        expect(
          tester.getSize(find.byType(SettingsBottomSheet)).height,
          closeTo(draggedHeight, 1.0),
        );
      },
    );
  });
}

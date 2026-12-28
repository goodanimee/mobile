import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/components/cards/cards.dart';
import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/components/settings/settings.dart';
import 'package:goodanime/main.dart';
import 'package:goodanime/pages/login/page.dart';
import 'package:goodanime/pages/profile/widgets/profile_fab.dart';
import 'package:goodanime/pages/settings/page.dart';
import 'package:goodanime/services/app_settings_service.dart';
import 'package:goodanime/services/update_service.dart';
import 'package:goodanime/services/user_service.dart';
import 'package:goodanime/theme/theme.dart';
import 'package:goodanime/utils/app_navigation.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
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

  group('DisplaySize and AppSettingsService', () {
    test('exposes expected scale factors and storage fallbacks', () {
      expect(DisplaySize.small.scaleFactor, equals(0.80));
      expect(DisplaySize.normal.scaleFactor, equals(1.00));
      expect(DisplaySize.large.scaleFactor, equals(1.20));
      expect(DisplaySize.huge.scaleFactor, equals(1.50));

      expect(DisplaySize.fromStorageValue('small'), equals(DisplaySize.small));
      expect(
        DisplaySize.fromStorageValue(' NORMAL '),
        equals(DisplaySize.normal),
      );
      expect(DisplaySize.fromStorageValue('Large'), equals(DisplaySize.large));
      expect(DisplaySize.fromStorageValue('huge'), equals(DisplaySize.huge));
      expect(
        DisplaySize.fromStorageValue('unknown'),
        equals(DisplaySize.normal),
      );
      expect(DisplaySize.fromStorageValue(null), equals(DisplaySize.normal));
    });

    test('setDisplaySize persists and restores across load()', () async {
      expect(AppSettingsService.displaySize.value, equals(DisplaySize.normal));

      await AppSettingsService.setDisplaySize(DisplaySize.huge);
      expect(AppSettingsService.displaySize.value, equals(DisplaySize.huge));

      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getString(AppSettingsService.displaySizePrefKey),
        equals('huge'),
      );

      AppSettingsService.resetForTesting();
      expect(AppSettingsService.displaySize.value, equals(DisplaySize.normal));

      await AppSettingsService.load();
      expect(AppSettingsService.displaySize.value, equals(DisplaySize.huge));
    });
  });

  group('MyApp display size scaling', () {
    testWidgets(
      'preserves ambient TextScaler at normal and multiplies live for small, large, and huge',
      (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 1.15;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await tester.pumpWidget(const MyApp());
        await tester.pumpAndSettle();

        expect(find.byType(LoginPage), findsOneWidget);
        final initialScaler = MediaQuery.textScalerOf(
          tester.element(find.byType(LoginPage)),
        );
        expect(initialScaler.scale(1.0), closeTo(1.15, 0.001));

        await AppSettingsService.setDisplaySize(DisplaySize.small);
        await tester.pumpAndSettle();
        expect(
          MediaQuery.textScalerOf(
            tester.element(find.byType(LoginPage)),
          ).scale(1.0),
          closeTo(1.15 * 0.80, 0.001),
        );

        await AppSettingsService.setDisplaySize(DisplaySize.large);
        await tester.pumpAndSettle();
        expect(
          MediaQuery.textScalerOf(
            tester.element(find.byType(LoginPage)),
          ).scale(1.0),
          closeTo(1.15 * 1.20, 0.001),
        );

        await AppSettingsService.setDisplaySize(DisplaySize.huge);
        await tester.pumpAndSettle();
        expect(
          MediaQuery.textScalerOf(
            tester.element(find.byType(LoginPage)),
          ).scale(1.0),
          closeTo(1.15 * 1.50, 0.001),
        );

        await AppSettingsService.setDisplaySize(DisplaySize.normal);
        await tester.pumpAndSettle();
        expect(
          MediaQuery.textScalerOf(tester.element(find.byType(LoginPage))),
          equals(initialScaler),
        );
      },
    );
  });

  group('Huge display size layout safety at 360x780', () {
    testWidgets('SettingsPage updates DisplaySize and has zero overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.platformDispatcher.textScaleFactorTestValue =
          DisplaySize.huge.scaleFactor;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await AppSettingsService.setDisplaySize(DisplaySize.huge);

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: AppNavigation.navigatorKey,
          builder: FloatingNotificationHost.builder,
          home: SettingsPage(onSignOut: () {}),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Settings'), findsOneWidget);

      await tester.tap(find.text('Large'));
      await tester.pumpAndSettle();
      expect(AppSettingsService.displaySize.value, equals(DisplaySize.large));

      await tester.tap(find.text('Huge'));
      await tester.pumpAndSettle();
      expect(AppSettingsService.displaySize.value, equals(DisplaySize.huge));

      final scrollable = find.descendant(
        of: find.byType(SettingsPage),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.text('Sign Out'),
        200,
        scrollable: scrollable.first,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('SettingsBottomSheet has zero overflow at Huge display size', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.platformDispatcher.textScaleFactorTestValue =
          DisplaySize.huge.scaleFactor;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            floatingActionButton: ProfileFab(isSelf: true, onSignOut: () {}),
            body: const SizedBox.expand(),
          ),
        ),
      );
      await tester.tap(find.byIcon(LucideIcons.settings));
      await tester.pumpAndSettle();

      expect(find.byType(SettingsBottomSheet), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'MediaCard scales title container and keeps adultBadge above title bar at Huge display size',
      (tester) async {
        tester.view.physicalSize = const Size(500, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          const MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(
                size: Size(500, 780),
                textScaler: TextScaler.linear(1.5),
              ),
              child: Scaffold(
                body: Center(
                  child: SizedBox(
                    width: 126,
                    height: 184,
                    child: MediaCard(
                      imageUrl: '',
                      isAdult: true,
                      title:
                          'Steins;Gate: Load Region of Deja Vu Extended Title',
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(AdultBadge), findsOneWidget);

        final titleBarFinder = find
            .ancestor(
              of: find.text(
                'Steins;Gate: Load Region of Deja Vu Extended Title',
              ),
              matching: find.byType(Container),
            )
            .first;
        final titleBarRect = tester.getRect(titleBarFinder);
        final adultBadgeRect = tester.getRect(find.byType(AdultBadge));
        expect(adultBadgeRect.bottom, lessThanOrEqualTo(titleBarRect.top));
        expect(adultBadgeRect.bottom, closeTo(titleBarRect.top - 6.0, 0.5));
        expect(titleBarRect.width, equals(123.0));

        final titleBox = tester.getSize(
          find
              .ancestor(
                of: find.text(
                  'Steins;Gate: Load Region of Deja Vu Extended Title',
                ),
                matching: find.byType(ConstrainedBox),
              )
              .first,
        );
        final expectedMinHeight =
            1.5 * fontSmall(tester.element(find.byType(MediaCard))) * 1.2 * 2;
        expect(titleBox.height, greaterThanOrEqualTo(expectedMinHeight - 0.5));
      },
    );
  });
}

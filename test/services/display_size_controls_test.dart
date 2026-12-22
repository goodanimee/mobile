import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/detail/detail.dart';
import 'package:goodanime/components/navigation/floating_nav_bars.dart';
import 'package:goodanime/components/navigation/navigation.dart';
import 'package:goodanime/services/app_settings_service.dart';
import 'package:goodanime/services/custom_list_service.dart';
import 'package:goodanime/services/media_list_controller.dart';
import 'package:goodanime/services/notification_service.dart';
import 'package:goodanime/theme/theme.dart';
import 'package:goodanime/utils/utils.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _scaledPhoneApp({
  required double scale,
  required Widget child,
  EdgeInsets padding = EdgeInsets.zero,
}) {
  return MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(360, 780),
        padding: padding,
        textScaler: TextScaler.linear(scale),
      ),
      child: Scaffold(body: child),
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppSettingsService.resetForTesting();
    NotificationService.clear();
    MediaListController.resetAll();
    CustomListService.instance.reset();
  });

  tearDown(() {
    NotificationService.clear();
    MediaListController.resetAll();
    CustomListService.instance.reset();
    AppSettingsService.resetForTesting();
  });

  group('Control scaling typography helpers', () {
    testWidgets(
      'clamps controlScale to 0.90-1.25 and tightens scaledNavGap at larger sizes',
      (tester) async {
        Future<({double scale, double fab, double icon, double gap})> readFor(
          DisplaySize displaySize,
        ) async {
          late double scale;
          late double fab;
          late double icon;
          late double gap;
          await tester.pumpWidget(
            _scaledPhoneApp(
              scale: displaySize.scaleFactor,
              child: Builder(
                builder: (context) {
                  scale = controlScale(context);
                  fab = scaledFabSize(context);
                  icon = scaledIconSize(context, 22.0);
                  gap = scaledNavGap(context);
                  return const SizedBox.shrink();
                },
              ),
            ),
          );
          return (scale: scale, fab: fab, icon: icon, gap: gap);
        }

        final small = await readFor(DisplaySize.small);
        final normal = await readFor(DisplaySize.normal);
        final large = await readFor(DisplaySize.large);
        final huge = await readFor(DisplaySize.huge);

        expect(small.scale, equals(0.90));
        expect(normal.scale, equals(1.00));
        expect(large.scale, equals(1.20));
        expect(huge.scale, equals(1.25));

        expect(small.fab, lessThan(normal.fab));
        expect(large.fab, greaterThan(normal.fab));
        expect(huge.fab, greaterThan(large.fab));

        expect(small.icon, lessThan(normal.icon));
        expect(large.icon, greaterThan(normal.icon));
        expect(huge.icon, greaterThan(large.icon));

        expect(small.gap, equals(normal.gap));
        expect(large.gap, lessThan(normal.gap));
        expect(huge.gap, lessThan(large.gap));
        expect(huge.gap, greaterThanOrEqualTo(4.0));
      },
    );
  });

  group('AppFab and AppFab.stat scaling', () {
    testWidgets(
      'scales monotonically across DisplaySize values and renders 99999 without overflow at Small and Huge on 360x780',
      (tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final fabWidths = <double>[];
        for (final displaySize in DisplaySize.values) {
          await tester.pumpWidget(
            _scaledPhoneApp(
              scale: displaySize.scaleFactor,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppFab(
                      onTap: () {},
                      child: Builder(
                        builder: (context) => Icon(
                          LucideIcons.plus,
                          size: scaledIconSize(context, 22.0),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    AppFab.stat(
                      onTap: () {},
                      icon: Builder(
                        builder: (context) => Icon(
                          LucideIcons.heart,
                          size: scaledIconSize(context, 18.0),
                        ),
                      ),
                      count: 99999,
                    ),
                  ],
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(
            find.text(StringUtils.formatCompactNumber(99999)),
            findsOneWidget,
          );
          fabWidths.add(tester.getSize(find.byType(AppFab).first).width);
        }

        expect(fabWidths[0], lessThan(fabWidths[1]));
        expect(fabWidths[1], lessThan(fabWidths[2]));
        expect(fabWidths[2], lessThan(fabWidths[3]));
      },
    );
  });

  group('Expanded FloatingNav bounds at 360x780', () {
    testWidgets(
      'fits strictly within 320px dock row width across all DisplaySize values and both handedness modes',
      (tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        NotificationService.unreadCount.value = 120;
        final sections = List.generate(
          6,
          (i) => QuickNavSection(
            icon: LucideIcons.circle,
            label: 'Section $i',
            isSelected: i == 0,
            onTap: () {},
          ),
        );

        for (final handedness in HandednessMode.values) {
          await AppSettingsService.setHandedness(handedness);
          final badgeSizes = <DisplaySize, Size>{};
          for (final displaySize in DisplaySize.values) {
            await tester.pumpWidget(
              _scaledPhoneApp(
                scale: displaySize.scaleFactor,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    FloatingControlsDock(
                      children: [
                        FloatingNav(
                          key: ValueKey(
                            '${handedness.name}_${displaySize.name}',
                          ),
                          selectedIndex: 1,
                          onTap: (_) {},
                          quickNavSections: sections,
                          isGridMode: false,
                          onToggleGridMode: () {},
                          mediaType: 'ANIME',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);

            await tester.tap(find.byIcon(LucideIcons.menu));
            await tester.pumpAndSettle();

            expect(tester.takeException(), isNull);
            expect(find.byType(FloatingNavBar), findsOneWidget);
            expect(find.byType(FloatingQuickNavBar), findsOneWidget);
            expect(find.text('99+'), findsOneWidget);
            expect(find.byIcon(LucideIcons.folderCog), findsOneWidget);

            final notifFabRect = tester.getRect(
              find.ancestor(
                of: find.byIcon(LucideIcons.bell),
                matching: find.byType(AppFab),
              ),
            );
            final badgeRect = tester.getRect(
              find
                  .ancestor(
                    of: find.text('99+'),
                    matching: find.byType(Container),
                  )
                  .first,
            );
            expect(badgeRect.left, greaterThanOrEqualTo(notifFabRect.left));
            expect(badgeRect.right, lessThanOrEqualTo(notifFabRect.right));
            expect(badgeRect.top, greaterThanOrEqualTo(notifFabRect.top));
            expect(badgeRect.bottom, lessThanOrEqualTo(notifFabRect.bottom));
            badgeSizes[displaySize] = badgeRect.size;

            final navRect = tester.getRect(find.byType(FloatingNav));
            expect(navRect.width, lessThanOrEqualTo(320.0));
            expect(
              navRect.left,
              greaterThanOrEqualTo(
                FloatingControlsDock.defaultHorizontalInset - 0.5,
              ),
            );
            expect(
              navRect.right,
              lessThanOrEqualTo(
                360.0 - FloatingControlsDock.defaultHorizontalInset + 0.5,
              ),
            );
          }

          expect(
            badgeSizes[DisplaySize.huge]!.height,
            greaterThan(badgeSizes[DisplaySize.small]!.height),
          );
          expect(
            badgeSizes[DisplaySize.huge]!.width,
            greaterThan(badgeSizes[DisplaySize.small]!.width),
          );
        }
      },
    );
  });

  group('DetailHeader icon scaling', () {
    testWidgets(
      'scales back and favourite icons by controlScale without clipping or overflow at Huge on 360x780',
      (tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          _scaledPhoneApp(
            scale: DisplaySize.huge.scaleFactor,
            padding: const EdgeInsets.only(top: 24),
            child: DetailHeader(
              title: 'Sousou no Frieren Long Title That Ellipsizes Cleanly',
              onBack: () {},
              isFavourite: true,
              favouritesCount: 12345,
              onToggleFavourite: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        final backIcon = tester.widget<Icon>(
          find.byIcon(LucideIcons.arrowLeft),
        );
        expect(backIcon.size, equals(30.0));
        final favButton = tester.widget<FavouriteIconButton>(
          find.byType(FavouriteIconButton),
        );
        expect(favButton.size, equals(30.0));
      },
    );
  });
}

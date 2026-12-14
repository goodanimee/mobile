import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/custom_lists/custom_lists.dart';
import 'package:goodanime/components/navigation/navigation.dart';
import 'package:goodanime/services/app_settings_service.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppSettingsService.resetForTesting();
  });

  tearDown(AppSettingsService.resetForTesting);

  group('FloatingControlsDock and FloatingNav handedness', () {
    testWidgets(
      'FloatingControlsDock switches corner live and passes opposite-side taps through',
      (tester) async {
        var leftTargetTapCount = 0;
        var rightTargetTapCount = 0;
        const dockChildKey = Key('dock-child');
        const leftTapKey = Key('left-tap-target');
        const rightTapKey = Key('right-tap-target');

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [
                  Positioned(
                    bottom: 24,
                    left: 20,
                    child: GestureDetector(
                      key: leftTapKey,
                      behavior: HitTestBehavior.opaque,
                      onTap: () => leftTargetTapCount++,
                      child: const SizedBox(width: 52, height: 52),
                    ),
                  ),
                  Positioned(
                    bottom: 24,
                    right: 20,
                    child: GestureDetector(
                      key: rightTapKey,
                      behavior: HitTestBehavior.opaque,
                      onTap: () => rightTargetTapCount++,
                      child: const SizedBox(width: 52, height: 52),
                    ),
                  ),
                  Positioned.fill(
                    child: FloatingControlsDock(
                      children: const [
                        SizedBox(key: dockChildKey, width: 52, height: 52),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        final screenWidth =
            tester.view.physicalSize.width / tester.view.devicePixelRatio;
        expect(
          tester.getTopRight(find.byKey(dockChildKey)).dx,
          equals(screenWidth - 20.0),
        );

        await tester.tap(find.byKey(leftTapKey));
        await tester.pump();
        expect(leftTargetTapCount, equals(1));

        await AppSettingsService.setHandedness(HandednessMode.left);
        await tester.pump();

        expect(tester.getTopLeft(find.byKey(dockChildKey)).dx, equals(20.0));

        await tester.tap(find.byKey(rightTapKey));
        await tester.pump();
        expect(rightTargetTapCount, equals(1));
      },
    );

    testWidgets(
      'FloatingNav in left-handed mode anchors FABs on left and preserves fixed nav icon order',
      (tester) async {
        await AppSettingsService.setHandedness(HandednessMode.left);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [
                  Positioned.fill(
                    child: FloatingControlsDock(
                      children: [
                        FloatingNav(
                          selectedIndex: 0,
                          onTap: (_) {},
                          quickNavSections: [
                            QuickNavSection(
                              icon: LucideIcons.flame,
                              label: 'Trending',
                              onTap: () {},
                              isSelected: true,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        final collapsedMenuFab = find.ancestor(
          of: find.byIcon(LucideIcons.menu),
          matching: find.byType(AppFab),
        );
        expect(tester.getTopLeft(collapsedMenuFab).dx, equals(20.0));

        await tester.tap(collapsedMenuFab);
        await tester.pumpAndSettle();

        final expandedMenuFab = find.ancestor(
          of: find.byIcon(LucideIcons.x),
          matching: find.byType(AppFab),
        );
        final notificationsFab = find.ancestor(
          of: find.byIcon(LucideIcons.bell),
          matching: find.byType(AppFab),
        );
        final quickNavIcon = find.byIcon(LucideIcons.flame);

        final menuFabLeft = tester.getTopLeft(expandedMenuFab).dx;
        final menuFabRight = tester.getTopRight(expandedMenuFab).dx;

        expect(menuFabLeft, equals(20.0));
        expect(tester.getTopLeft(notificationsFab).dx, equals(menuFabLeft));
        expect(
          tester.getTopLeft(quickNavIcon).dx,
          greaterThanOrEqualTo(menuFabLeft),
        );
        expect(
          tester.getTopRight(quickNavIcon).dx,
          lessThanOrEqualTo(menuFabRight),
        );

        final homeDx = tester.getCenter(find.byIcon(LucideIcons.house)).dx;
        final animeDx = tester.getCenter(find.byIcon(LucideIcons.tv)).dx;
        final mangaDx = tester.getCenter(find.byIcon(LucideIcons.library)).dx;
        final searchDx = tester.getCenter(find.byIcon(LucideIcons.search)).dx;
        final profileDx = tester
            .getCenter(find.byIcon(LucideIcons.circleUser))
            .dx;

        expect(homeDx, greaterThan(menuFabRight));
        expect(homeDx, lessThan(animeDx));
        expect(animeDx, lessThan(mangaDx));
        expect(mangaDx, lessThan(searchDx));
        expect(searchDx, lessThan(profileDx));
      },
    );

    testWidgets(
      'CustomListPanel mirrors side between right-handed and left-handed modes',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [
                  Positioned.fill(
                    child: FloatingControlsDock(
                      children: [
                        FloatingNav(
                          selectedIndex: 1,
                          onTap: (_) {},
                          mediaType: 'ANIME',
                          customLists: const ['Favorites'],
                          showCustomListManagement: false,
                          quickNavSections: [
                            QuickNavSection(
                              icon: LucideIcons.flame,
                              label: 'Watching',
                              onTap: () {},
                              isSelected: true,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        await tester.tap(find.byIcon(LucideIcons.menu));
        await tester.pumpAndSettle();

        final quickNavFolderIcon = find.descendant(
          of: find.byTooltip('Custom Lists'),
          matching: find.byIcon(LucideIcons.folderCog),
        );

        await tester.tap(quickNavFolderIcon);
        await tester.pumpAndSettle();

        expect(find.byType(CustomListPanel), findsOneWidget);
        expect(
          tester.getTopRight(find.byType(CustomListPanel)).dx,
          lessThan(tester.getTopLeft(quickNavFolderIcon).dx),
        );

        await AppSettingsService.setHandedness(HandednessMode.left);
        await tester.pumpAndSettle();

        expect(
          tester.getTopLeft(find.byType(CustomListPanel)).dx,
          greaterThan(tester.getTopRight(quickNavFolderIcon).dx),
        );
      },
    );

    testWidgets(
      'compact 360x640 viewport and view-toggle FAB stay aligned and overflow-free in left-handed mode',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await AppSettingsService.setHandedness(HandednessMode.left);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [
                  Positioned.fill(
                    child: FloatingControlsDock(
                      children: [
                        FloatingNav(
                          selectedIndex: 1,
                          onTap: (_) {},
                          isGridMode: false,
                          onToggleGridMode: () {},
                          mediaType: 'ANIME',
                          customLists: const ['Favorites'],
                          showCustomListManagement: false,
                          quickNavSections: [
                            QuickNavSection(
                              icon: LucideIcons.flame,
                              label: 'Watching',
                              onTap: () {},
                              isSelected: true,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        final viewToggleFab = find.ancestor(
          of: find.byIcon(LucideIcons.grid2X2),
          matching: find.byType(AppFab),
        );
        expect(tester.getTopLeft(viewToggleFab).dx, equals(20.0));

        await tester.tap(find.byIcon(LucideIcons.menu));
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(LucideIcons.folderCog));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(
          tester.getTopRight(find.byType(CustomListPanel)).dx,
          lessThanOrEqualTo(360.0),
        );
        expect(
          tester.getTopRight(find.byIcon(LucideIcons.circleUser)).dx,
          lessThanOrEqualTo(360.0),
        );
      },
    );
  });
}

import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/custom_lists/custom_lists.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/components/navigation/navigation.dart';
import 'package:goodanime/components/settings/settings.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:goodanime/pages/profile/page.dart';
import 'package:goodanime/pages/profile/widgets/profile_sticky_header.dart';
import 'package:goodanime/pages/studio/page.dart';
import 'package:goodanime/proto/api.pb.dart';
import 'package:goodanime/services/app_settings_service.dart';
import 'package:goodanime/services/user_service.dart';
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

    testWidgets(
      'StudioPage displays handedness-aware FloatingNav in loading, loaded, and error states',
      (tester) async {
        await AppSettingsService.setHandedness(HandednessMode.left);

        final loadingCompleter = Completer<Studio>();
        addTearDown(() {
          if (!loadingCompleter.isCompleted) {
            loadingCompleter.complete(
              const Studio(
                id: 1,
                name: 'Bones',
                favourites: 0,
                isFavourite: false,
                media: null,
              ),
            );
          }
        });

        await tester.pumpWidget(
          MaterialApp(
            home: StudioPage(
              key: const ValueKey('studio-loading'),
              studioId: 1,
              fetchStudioOverride: (_, _) => loadingCompleter.future,
            ),
          ),
        );
        await tester.pump();

        expect(find.byType(FloatingNav), findsOneWidget);
        final loadingMenuFab = find.ancestor(
          of: find.byIcon(LucideIcons.menu),
          matching: find.byType(AppFab),
        );
        expect(tester.getTopLeft(loadingMenuFab).dx, equals(20.0));

        await tester.pumpWidget(
          MaterialApp(
            home: StudioPage(
              key: const ValueKey('studio-loaded'),
              studioId: 1,
              fetchStudioOverride: (_, _) async => const Studio(
                id: 1,
                name: 'Bones',
                favourites: 0,
                isFavourite: false,
                media: null,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Bones'), findsOneWidget);
        expect(find.byType(FloatingNav), findsOneWidget);
        final loadedMenuFab = find.ancestor(
          of: find.byIcon(LucideIcons.menu),
          matching: find.byType(AppFab),
        );
        expect(tester.getTopLeft(loadedMenuFab).dx, equals(20.0));

        await tester.pumpWidget(
          MaterialApp(
            home: StudioPage(
              key: const ValueKey('studio-error'),
              studioId: 1,
              fetchStudioOverride: (_, _) async =>
                  throw Exception('load failed'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AppErrorView), findsOneWidget);
        expect(find.byType(FloatingNav), findsOneWidget);
        final errorMenuFab = find.ancestor(
          of: find.byIcon(LucideIcons.menu),
          matching: find.byType(AppFab),
        );
        expect(tester.getTopLeft(errorMenuFab).dx, equals(20.0));
      },
    );

    testWidgets(
      'ProfilePage displays FloatingNav during loading and error states only when showFloatingNav is true',
      (tester) async {
        await AppSettingsService.setHandedness(HandednessMode.left);

        final loadingCompleterTrue = Completer<UserProfile?>();
        addTearDown(() {
          if (!loadingCompleterTrue.isCompleted) {
            loadingCompleterTrue.complete(null);
          }
        });

        await tester.pumpWidget(
          MaterialApp(
            home: ProfilePage(
              key: const ValueKey('profile-loading-true'),
              showFloatingNav: true,
              fetchViewerIdOverride: () async => 1,
              fetchProfileOverride:
                  ({
                    int? userId,
                    String? username,
                    bool forceRefresh = false,
                  }) => loadingCompleterTrue.future,
            ),
          ),
        );
        await tester.pump();

        expect(find.byType(FloatingNav), findsOneWidget);
        final loadingMenuFab = find.ancestor(
          of: find.byIcon(LucideIcons.menu),
          matching: find.byType(AppFab),
        );
        expect(tester.getTopLeft(loadingMenuFab).dx, equals(20.0));

        await tester.pumpWidget(
          MaterialApp(
            home: ProfilePage(
              key: const ValueKey('profile-error-true'),
              showFloatingNav: true,
              fetchViewerIdOverride: () async => 1,
              fetchProfileOverride:
                  ({
                    int? userId,
                    String? username,
                    bool forceRefresh = false,
                  }) async => throw Exception('failed'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AppErrorView), findsOneWidget);
        expect(find.byType(FloatingNav), findsOneWidget);

        final loadingCompleterFalse = Completer<UserProfile?>();
        addTearDown(() {
          if (!loadingCompleterFalse.isCompleted) {
            loadingCompleterFalse.complete(null);
          }
        });

        await tester.pumpWidget(
          MaterialApp(
            home: ProfilePage(
              key: const ValueKey('profile-loading-false'),
              showFloatingNav: false,
              fetchViewerIdOverride: () async => 1,
              fetchProfileOverride:
                  ({
                    int? userId,
                    String? username,
                    bool forceRefresh = false,
                  }) => loadingCompleterFalse.future,
            ),
          ),
        );
        await tester.pump();

        expect(find.byType(FloatingNav), findsNothing);

        await tester.pumpWidget(
          MaterialApp(
            home: ProfilePage(
              key: const ValueKey('profile-error-false'),
              showFloatingNav: false,
              fetchViewerIdOverride: () async => 1,
              fetchProfileOverride:
                  ({
                    int? userId,
                    String? username,
                    bool forceRefresh = false,
                  }) async => throw Exception('failed'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AppErrorView), findsOneWidget);
        expect(find.byType(FloatingNav), findsNothing);
      },
    );

    testWidgets(
      'long-pressing Menu FAB shows FabDragOverlay and dragging across center switches handedness',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [
                  Positioned.fill(
                    child: FloatingControlsDock(
                      children: [FloatingNav(selectedIndex: 0, onTap: (_) {})],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        final screenWidth =
            tester.view.physicalSize.width / tester.view.devicePixelRatio;
        Finder menuFabFinder() => find.ancestor(
          of: find.byIcon(LucideIcons.menu),
          matching: find.byType(AppFab),
        );

        expect(
          tester.getTopRight(menuFabFinder()).dx,
          equals(screenWidth - 20.0),
        );

        final dragToLeft = await tester.startGesture(
          tester.getCenter(menuFabFinder()),
        );
        await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
        await tester.pump();

        expect(find.byType(FabDragOverlay), findsOneWidget);
        expect(find.byType(BackdropFilter), findsOneWidget);

        await dragToLeft.moveTo(
          Offset(100, tester.getCenter(menuFabFinder()).dy),
        );
        await tester.pump();
        await dragToLeft.up();
        await tester.pumpAndSettle();

        expect(find.byType(FabDragOverlay), findsNothing);
        expect(
          AppSettingsService.handedness.value,
          equals(HandednessMode.left),
        );
        expect(tester.getTopLeft(menuFabFinder()).dx, equals(20.0));

        final dragToRight = await tester.startGesture(
          tester.getCenter(menuFabFinder()),
        );
        await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
        await tester.pump();

        expect(find.byType(FabDragOverlay), findsOneWidget);

        await dragToRight.moveTo(
          Offset(screenWidth - 100, tester.getCenter(menuFabFinder()).dy),
        );
        await tester.pump();
        await dragToRight.up();
        await tester.pumpAndSettle();

        expect(find.byType(FabDragOverlay), findsNothing);
        expect(
          AppSettingsService.handedness.value,
          equals(HandednessMode.right),
        );
        expect(
          tester.getTopRight(menuFabFinder()).dx,
          equals(screenWidth - 20.0),
        );
      },
    );

    testWidgets(
      'ProfilePage pins Menu FAB at exact bottom Y across loading, error, and loaded states',
      (tester) async {
        tester.view.physicalSize = const Size(400, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        const mediaData = MediaQueryData(
          size: Size(400, 900),
          padding: EdgeInsets.only(bottom: 24.0),
        );

        Finder menuFabFinder() => find.ancestor(
          of: find.byIcon(LucideIcons.menu),
          matching: find.byType(AppFab),
        );

        final loadingCompleter = Completer<UserProfile?>();
        addTearDown(() {
          if (!loadingCompleter.isCompleted) {
            loadingCompleter.complete(null);
          }
        });

        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: mediaData,
              child: ProfilePage(
                key: const ValueKey('profile-pin-loading'),
                showFloatingNav: true,
                fetchViewerIdOverride: () async => 1,
                fetchProfileOverride:
                    ({
                      int? userId,
                      String? username,
                      bool forceRefresh = false,
                    }) => loadingCompleter.future,
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.byType(FloatingNav), findsOneWidget);
        expect(tester.getBottomRight(menuFabFinder()).dy, equals(852.0));

        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: mediaData,
              child: ProfilePage(
                key: const ValueKey('profile-pin-error'),
                showFloatingNav: true,
                fetchViewerIdOverride: () async => 1,
                fetchProfileOverride:
                    ({
                      int? userId,
                      String? username,
                      bool forceRefresh = false,
                    }) async => throw Exception('failed'),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AppErrorView), findsOneWidget);
        expect(tester.getBottomRight(menuFabFinder()).dy, equals(852.0));

        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: mediaData,
              child: ProfilePage(
                key: const ValueKey('profile-pin-loaded'),
                showFloatingNav: true,
                fetchViewerIdOverride: () async => 1,
                fetchProfileOverride:
                    ({
                      int? userId,
                      String? username,
                      bool forceRefresh = false,
                    }) async => const UserProfile(id: 1, name: 'Test'),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Test'), findsWidgets);
        expect(tester.getBottomRight(menuFabFinder()).dy, equals(852.0));
      },
    );

    testWidgets(
      'FloatingControlsDock applies bottom padding outside SafeArea without double-padding inside SafeArea',
      (tester) async {
        tester.view.physicalSize = const Size(400, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        const dockChildKey = Key('dock-padding-child');
        const mediaData = MediaQueryData(
          size: Size(400, 900),
          padding: EdgeInsets.only(bottom: 24.0),
        );

        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: mediaData,
              child: Scaffold(
                body: const Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned.fill(
                      child: FloatingControlsDock(
                        children: [
                          SizedBox(key: dockChildKey, width: 52, height: 52),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        expect(
          tester.getBottomRight(find.byKey(dockChildKey)).dy,
          equals(852.0),
        );

        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: mediaData,
              child: Scaffold(
                body: const SafeArea(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Positioned.fill(
                        child: FloatingControlsDock(
                          children: [
                            SizedBox(key: dockChildKey, width: 52, height: 52),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );

        expect(
          tester.getBottomRight(find.byKey(dockChildKey)).dy,
          equals(852.0),
        );
      },
    );

    testWidgets(
      'self ProfilePage on root route never shows back button on modal-triggered rebuild, while pushed other-user ProfilePage shows back button',
      (tester) async {
        UserService.updateUserOptionsOverride =
            ({
              String? titleLanguage,
              String? staffNameLanguage,
              bool? displayAdultContent,
              bool? includeAdultContentInSearch,
              bool? displayAdultActivities,
              bool? restrictMessagesToFollowing,
              required String token,
            }) async => UpdateUserOptionsResponse(
              titleLanguage: titleLanguage ?? '',
              staffNameLanguage: staffNameLanguage ?? '',
            );
        addTearDown(UserService.resetForTesting);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              floatingActionButton: Builder(
                builder: (context) => FloatingActionButton(
                  onPressed: () =>
                      SettingsBottomSheet.show(context, onSignOut: () {}),
                  child: const Icon(LucideIcons.settings),
                ),
              ),
              body: ProfilePage(
                userId: 1,
                fetchViewerIdOverride: () async => 1,
                fetchProfileOverride:
                    ({
                      int? userId,
                      String? username,
                      bool forceRefresh = false,
                    }) async => const UserProfile(id: 1, name: 'Self'),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(LucideIcons.arrowLeft), findsNothing);

        await tester.tap(find.byIcon(LucideIcons.settings));
        await tester.pumpAndSettle();

        expect(find.byType(SettingsBottomSheet), findsOneWidget);
        await AppSettingsService.setTitleLanguage(TitleLanguage.native);
        await tester.pumpAndSettle();

        expect(find.byIcon(LucideIcons.arrowLeft), findsNothing);

        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        expect(find.byType(SettingsBottomSheet), findsNothing);
        expect(find.byIcon(LucideIcons.arrowLeft), findsNothing);

        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ProfilePage(
                            userId: 2,
                            fetchViewerIdOverride: () async => 1,
                            fetchProfileOverride:
                                ({
                                  int? userId,
                                  String? username,
                                  bool forceRefresh = false,
                                }) async =>
                                    const UserProfile(id: 2, name: 'Other'),
                          ),
                        ),
                      );
                    },
                    child: const Text('Open Other'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open Other'));
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: find.byType(ProfileStickyHeader),
            matching: find.byIcon(LucideIcons.arrowLeft),
          ),
          findsOneWidget,
        );
      },
    );
  });
}

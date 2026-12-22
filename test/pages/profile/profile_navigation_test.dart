import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/components/navigation/navigation.dart';
import 'package:goodanime/components/settings/settings.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:goodanime/pages/profile/page.dart';
import 'package:goodanime/pages/profile/widgets/profile_sticky_header.dart';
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

  group('ProfilePage navigation and FAB pinning', () {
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
              String? timezone,
              int? activityMergeTime,
              bool? airingNotifications,
              Map<String, bool>? notificationOptions,
              String? about,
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

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:goodanime/pages/profile/page.dart';
import 'package:goodanime/services/app_settings_service.dart';
import 'package:goodanime/services/cache/cache.dart';
import 'package:goodanime/services/user_service.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    AppSettingsService.resetForTesting();
    UserService.resetForTesting();
    tempDir = Directory.systemTemp.createTempSync(
      'goodanime_profile_msg_restrict_',
    );
    CacheStore.instance.resetForTesting();
    CacheStore.instance.setCacheDirectoryForTesting(tempDir);
    UserService.fetchUserActivitiesOverride =
        ({
          required int userId,
          required int page,
          required int perPage,
          required List<String> typeIn,
          required String token,
        }) async => const UserActivityPage(
          pageInfo: PageInfo(hasNextPage: false, currentPage: 1),
          activities: <UserActivity>[],
        );
  });

  tearDown(() {
    CacheStore.instance.resetForTesting();
    CacheStore.instance.setCacheDirectoryForTesting(null);
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
    AppSettingsService.resetForTesting();
    UserService.resetForTesting();
  });

  Future<void> openProfileActivityTab(
    WidgetTester tester, {
    required UserProfile profile,
    int viewerId = 1,
  }) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: ProfilePage(
          userId: profile.id,
          showFloatingNav: true,
          fetchViewerIdOverride: () async => viewerId,
          fetchProfileOverride:
              ({
                int? userId,
                String? username,
                bool forceRefresh = false,
              }) async => profile,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(LucideIcons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(LucideIcons.activity));
    await tester.pump();
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump(const Duration(milliseconds: 25));
    }
  }

  group('ProfilePage message restriction UI', () {
    testWidgets(
      'hides Send Message FAB and prompt card when target restricts messages and does not follow viewer',
      (tester) async {
        await openProfileActivityTab(
          tester,
          profile: const UserProfile(
            id: 2,
            name: 'Kurisu',
            restrictMessagesToFollowing: true,
          ),
        );

        expect(find.byTooltip('Send Message'), findsNothing);
        expect(find.text('Write a message...'), findsNothing);
      },
    );

    testWidgets(
      'shows Send Message FAB and prompt card when target restricts messages but follows viewer',
      (tester) async {
        await openProfileActivityTab(
          tester,
          profile: const UserProfile(
            id: 2,
            name: 'Kurisu',
            restrictMessagesToFollowing: true,
            isFollower: true,
          ),
        );

        expect(find.byTooltip('Send Message'), findsOneWidget);
        expect(find.text('Write a message...'), findsOneWidget);
      },
    );

    testWidgets(
      'shows Send Message FAB and prompt card when target does not restrict messages',
      (tester) async {
        await openProfileActivityTab(
          tester,
          profile: const UserProfile(id: 2, name: 'Kurisu'),
        );

        expect(find.byTooltip('Send Message'), findsOneWidget);
        expect(find.text('Write a message...'), findsOneWidget);
      },
    );

    testWidgets(
      'shows Create Status Post FAB and prompt card on self profile even when restrictMessagesToFollowing is true',
      (tester) async {
        await openProfileActivityTab(
          tester,
          profile: const UserProfile(
            id: 1,
            name: 'Okabe',
            restrictMessagesToFollowing: true,
          ),
        );

        expect(find.byTooltip('Create Status Post'), findsOneWidget);
        expect(find.text("Write what's on your mind..."), findsOneWidget);
      },
    );
  });
}

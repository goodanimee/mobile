import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:goodanime/pages/settings/page.dart';
import 'package:goodanime/pages/settings/widgets/settings_ui_widgets.dart';
import 'package:goodanime/proto/api.pb.dart';
import 'package:goodanime/proto/viewer.pb.dart' as pb_viewer;
import 'package:goodanime/services/app_settings_service.dart';
import 'package:goodanime/services/cache/cache.dart';
import 'package:goodanime/services/update_service.dart';
import 'package:goodanime/services/user_service.dart';
import 'package:goodanime/services/viewer_options_sync.dart';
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

  group('restrictMessagesToFollowing models and settings', () {
    test('Viewer and UserProfile roundtrip restrictMessagesToFollowing', () {
      const viewer = Viewer(
        id: 7,
        name: 'Okabe',
        avatarMedium: 'https://example.com/a.png',
        createdAt: 100,
        restrictMessagesToFollowing: true,
      );
      final viewerCopy = Viewer.fromProto(viewer.toProto());
      expect(viewerCopy.restrictMessagesToFollowing, isTrue);

      const profile = UserProfile(
        id: 8,
        name: 'Kurisu',
        isFollower: true,
        restrictMessagesToFollowing: true,
      );
      final profileCopy = UserProfile.fromProto(profile.toProto());
      expect(profileCopy.restrictMessagesToFollowing, isTrue);
      expect(
        profileCopy
            .copyWith(restrictMessagesToFollowing: false)
            .restrictMessagesToFollowing,
        isFalse,
      );
    });

    test(
      'UserProfile.canReceiveMessagesFromViewer checks restriction and isFollower',
      () {
        expect(
          const UserProfile(id: 1, name: 'A').canReceiveMessagesFromViewer,
          isTrue,
        );
        expect(
          const UserProfile(
            id: 2,
            name: 'B',
            isFollower: true,
          ).canReceiveMessagesFromViewer,
          isTrue,
        );
        expect(
          const UserProfile(
            id: 3,
            name: 'C',
            restrictMessagesToFollowing: true,
            isFollower: true,
          ).canReceiveMessagesFromViewer,
          isTrue,
        );
        expect(
          const UserProfile(
            id: 4,
            name: 'D',
            restrictMessagesToFollowing: true,
          ).canReceiveMessagesFromViewer,
          isFalse,
        );
      },
    );

    test(
      'AppSettingsService persists and seeds restrictMessagesToFollowing',
      () async {
        expect(AppSettingsService.restrictMessagesToFollowing.value, isFalse);

        await AppSettingsService.setRestrictMessagesToFollowing(true);
        expect(AppSettingsService.restrictMessagesToFollowing.value, isTrue);

        final prefs = await SharedPreferences.getInstance();
        expect(
          prefs.getBool(AppSettingsService.restrictMessagesToFollowingPrefKey),
          isTrue,
        );

        await seedViewerSettings(
          const Viewer(id: 1, name: 'u', avatarMedium: '', createdAt: 0),
        );
        expect(AppSettingsService.restrictMessagesToFollowing.value, isTrue);

        await seedViewerSettings(
          const Viewer(id: 1, name: 'u', avatarMedium: '', createdAt: 0),
          fromFreshNetwork: true,
        );
        expect(AppSettingsService.restrictMessagesToFollowing.value, isFalse);
        expect(
          prefs.getBool(AppSettingsService.restrictMessagesToFollowingPrefKey),
          isFalse,
        );

        await AppSettingsService.setRestrictMessagesToFollowing(true);
        AppSettingsService.resetForTesting();
        expect(AppSettingsService.restrictMessagesToFollowing.value, isFalse);
        await AppSettingsService.load();
        expect(AppSettingsService.restrictMessagesToFollowing.value, isTrue);
      },
    );

    test(
      'UserService.updateUserOptions patches cached viewer proto preserving timestamp',
      () async {
        final tempDir = await Directory.systemTemp.createTemp(
          'goodanime_restrict_msg_cache_',
        );
        final store = CacheStore.instance;
        store.resetForTesting();
        store.setCacheDirectoryForTesting(tempDir);
        addTearDown(() {
          store.resetForTesting();
          store.setCacheDirectoryForTesting(null);
          if (tempDir.existsSync()) {
            tempDir.deleteSync(recursive: true);
          }
        });

        final writeTime = DateTime(2026, 6, 1, 12);
        store.clock = () => writeTime;
        await store.writeProto(
          CacheNamespace.viewer,
          'v1:viewer',
          pb_viewer.Viewer(
            id: 42,
            name: 'Kurisu',
            restrictMessagesToFollowing: false,
          ),
        );

        store.clock = () => writeTime.add(const Duration(minutes: 10));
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
              restrictMessagesToFollowing: restrictMessagesToFollowing ?? false,
            );

        await UserService.updateUserOptions(restrictMessagesToFollowing: true);

        final cached = await store.readProto(
          CacheNamespace.viewer,
          'v1:viewer',
          pb_viewer.Viewer.fromBuffer,
        );
        expect(cached?.value.restrictMessagesToFollowing, isTrue);
        expect(cached?.updatedAt, equals(writeTime));
      },
    );
  });

  group('SettingsPage Restrict Messages to Following sync', () {
    Future<void> openAndScrollToRestrictSwitch(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: AppNavigation.navigatorKey,
          builder: FloatingNotificationHost.builder,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () =>
                      AppNavigation.toSettings(context, onSignOut: () {}),
                  child: const Text('Open Settings'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open Settings'));
      await tester.pumpAndSettle();

      final scrollable = find.descendant(
        of: find.byType(SettingsPage),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.text('Restrict Messages to Following'),
        200,
        scrollable: scrollable.first,
      );
      await tester.pumpAndSettle();
    }

    testWidgets(
      'toggling Restrict Messages to Following syncs on leave and skips when reverted',
      (tester) async {
        tester.view.physicalSize = const Size(420, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final syncedValues = <bool?>[];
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
            }) async {
              syncedValues.add(restrictMessagesToFollowing);
              return UpdateUserOptionsResponse(
                restrictMessagesToFollowing:
                    restrictMessagesToFollowing ?? false,
              );
            };

        await openAndScrollToRestrictSwitch(tester);

        final card = find
            .ancestor(
              of: find.text('Restrict Messages to Following'),
              matching: find.byType(SettingsSwitchCard),
            )
            .first;
        final toggle = find.descendant(of: card, matching: find.byType(Switch));
        expect(tester.widget<Switch>(toggle).value, isFalse);

        await tester.tap(toggle);
        await tester.pumpAndSettle();
        expect(AppSettingsService.restrictMessagesToFollowing.value, isTrue);
        expect(syncedValues, isEmpty);

        await tester.tap(find.byIcon(LucideIcons.arrowLeft));
        await tester.pumpAndSettle();
        expect(syncedValues, equals(<bool?>[true]));

        syncedValues.clear();
        await openAndScrollToRestrictSwitch(tester);
        final toggleAgain = find.descendant(
          of: find
              .ancestor(
                of: find.text('Restrict Messages to Following'),
                matching: find.byType(SettingsSwitchCard),
              )
              .first,
          matching: find.byType(Switch),
        );
        await tester.tap(toggleAgain);
        await tester.pumpAndSettle();
        await tester.tap(toggleAgain);
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(LucideIcons.arrowLeft));
        await tester.pumpAndSettle();
        expect(syncedValues, isEmpty);
      },
    );
  });
}

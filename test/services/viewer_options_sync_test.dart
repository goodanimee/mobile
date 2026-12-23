import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/components/settings/settings.dart';
import 'package:goodanime/models/user/viewer.dart';
import 'package:goodanime/pages/settings/page.dart';
import 'package:goodanime/pages/settings/utils/settings_options.dart';
import 'package:goodanime/proto/api.pb.dart';
import 'package:goodanime/proto/viewer.pb.dart' as pb_viewer;
import 'package:goodanime/services/app_settings_service.dart';
import 'package:goodanime/services/cache/cache.dart';
import 'package:goodanime/services/user_service.dart';
import 'package:goodanime/services/viewer_options_sync.dart';
import 'package:goodanime/utils/app_navigation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tempDir = await Directory.systemTemp.createTemp('goodanime_viewer_opts_');
    CacheStore.instance.resetForTesting();
    CacheStore.instance.setCacheDirectoryForTesting(tempDir);
    AppSettingsService.resetForTesting();
    UserService.resetForTesting();
  });

  tearDown(() async {
    await CacheStore.instance.flushForTesting();
    CacheStore.instance.resetForTesting();
    CacheStore.instance.setCacheDirectoryForTesting(null);
    AppSettingsService.resetForTesting();
    UserService.resetForTesting();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  Widget buildSettingsApp() {
    return MaterialApp(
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
    );
  }

  Future<void> scrollSettingsTo(WidgetTester tester, Finder target) async {
    final scrollable = find.descendant(
      of: find.byType(SettingsPage),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(target, 200, scrollable: scrollable.first);
    await tester.pumpAndSettle();
  }

  group('Viewer proto roundtrip', () {
    test('preserves privacy, timezone, and null activityMergeTime', () {
      final viewer = Viewer(
        id: 1,
        name: 'Alice',
        avatarMedium: 'https://example.com/a.png',
        createdAt: 100,
        privacy: 'SEMI_PUBLIC',
        timezone: '05:30',
      );
      final proto = viewer.toProto();
      expect(proto.privacy, 'SEMI_PUBLIC');
      expect(proto.timezone, '05:30');
      expect(proto.hasActivityMergeTime(), isFalse);

      final decoded = Viewer.fromProto(proto);
      expect(decoded.privacy, 'SEMI_PUBLIC');
      expect(decoded.timezone, '05:30');
      expect(decoded.activityMergeTime, isNull);
    });

    test('preserves activityMergeTime 0 and 29160', () {
      for (final minutes in <int>[0, 29160]) {
        final viewer = Viewer(
          id: 2,
          name: 'Bob',
          avatarMedium: '',
          createdAt: 200,
          privacy: 'PRIVATE',
          timezone: '-05:00',
          activityMergeTime: minutes,
        );
        final proto = viewer.toProto();
        expect(proto.hasActivityMergeTime(), isTrue);
        expect(proto.activityMergeTime, minutes);

        final decoded = Viewer.fromProto(proto);
        expect(decoded.activityMergeTime, minutes);
      }
    });
  });

  group('AccountPrivacy', () {
    test('parses all AniList values and seeds from viewer', () async {
      expect(AccountPrivacy.fromAnilistValue('PUBLIC'), AccountPrivacy.public);
      expect(
        AccountPrivacy.fromAnilistValue('SEMI_PUBLIC'),
        AccountPrivacy.semiPublic,
      );
      expect(
        AccountPrivacy.fromAnilistValue('PRIVATE'),
        AccountPrivacy.private,
      );
      expect(
        AccountPrivacy.fromAnilistValue('FOLLOWER_REQUESTS'),
        AccountPrivacy.followerRequests,
      );
      expect(AccountPrivacy.fromAnilistValue('UNKNOWN'), isNull);

      for (final privacy in AccountPrivacy.values) {
        await seedViewerSettings(
          Viewer(
            id: 1,
            name: 'u',
            avatarMedium: '',
            createdAt: 0,
            privacy: privacy.anilistValue,
          ),
          fromFreshNetwork: true,
        );
        expect(AppSettingsService.accountPrivacy.value, privacy);
      }
    });

    testWidgets('SettingsPage displays live Account Privacy label', (
      tester,
    ) async {
      await seedViewerSettings(
        const Viewer(
          id: 1,
          name: 'u',
          avatarMedium: '',
          createdAt: 0,
          privacy: 'SEMI_PUBLIC',
        ),
        fromFreshNetwork: true,
      );
      await tester.pumpWidget(buildSettingsApp());
      await tester.tap(find.text('Open Settings'));
      await tester.pumpAndSettle();

      await scrollSettingsTo(tester, find.text('Account Privacy'));
      expect(find.text('Semi-Public'), findsOneWidget);
    });
  });

  group('Timezone conversion and sync', () {
    test('normalizes AniList offsets and formats outgoing values', () {
      expect(
        AppSettingsService.normalizeTimezoneFromAnilist('05:30'),
        '+05:30',
      );
      expect(AppSettingsService.normalizeTimezoneFromAnilist('5:30'), '+05:30');
      expect(
        AppSettingsService.normalizeTimezoneFromAnilist('-00:00'),
        '+00:00',
      );
      expect(
        AppSettingsService.normalizeTimezoneFromAnilist('00:00'),
        '+00:00',
      );
      expect(
        AppSettingsService.normalizeTimezoneFromAnilist('-05:00'),
        '-05:00',
      );
      expect(AppSettingsService.normalizeTimezoneFromAnilist('   '), isNull);
      for (final invalid in <String>[
        'abc',
        'invalid',
        '+15:00',
        '+05:60',
        '+14:30',
      ]) {
        expect(
          AppSettingsService.normalizeTimezoneFromAnilist(invalid),
          isNull,
        );
      }

      expect(AppSettingsService.timezoneToAnilistValue('+05:30'), '05:30');
      expect(AppSettingsService.timezoneToAnilistValue('+00:00'), '00:00');
      expect(AppSettingsService.timezoneToAnilistValue('-05:00'), '-05:00');

      AppSettingsService.deviceTimezoneOffsetOverride = () =>
          const Duration(hours: 5, minutes: 30);
      expect(AppSettingsService.formatDeviceTimezoneOptionValue(), '+05:30');
      expect(AppSettingsService.timezoneToAnilistValue('device'), '05:30');
    });

    test('preserves device option when server offset matches device', () async {
      AppSettingsService.deviceTimezoneOffsetOverride = () =>
          const Duration(hours: -5);
      await AppSettingsService.setTimezone('device');

      await seedViewerSettings(
        const Viewer(
          id: 1,
          name: 'u',
          avatarMedium: '',
          createdAt: 0,
          timezone: '-05:00',
        ),
        fromFreshNetwork: true,
      );
      expect(AppSettingsService.timezone.value, 'device');

      await seedViewerSettings(
        const Viewer(
          id: 1,
          name: 'u',
          avatarMedium: '',
          createdAt: 0,
          timezone: '09:00',
        ),
        fromFreshNetwork: true,
      );
      expect(AppSettingsService.timezone.value, '+09:00');
    });

    test(
      'rejects invalid timezone values across load, set, and seed',
      () async {
        for (final invalid in <String>[
          'abc',
          'invalid',
          '+15:00',
          '+05:60',
          '+14:30',
        ]) {
          SharedPreferences.setMockInitialValues(<String, Object>{
            AppSettingsService.timezonePrefKey: invalid,
          });
          await AppSettingsService.load();
          expect(
            AppSettingsService.timezone.value,
            AppSettingsService.deviceTimezoneValue,
          );

          await AppSettingsService.setTimezone('+05:30');
          await AppSettingsService.setTimezone(invalid);
          expect(
            AppSettingsService.timezone.value,
            AppSettingsService.deviceTimezoneValue,
          );

          await AppSettingsService.setTimezone('+09:00');
          await seedViewerSettings(
            Viewer(
              id: 1,
              name: 'u',
              avatarMedium: '',
              createdAt: 0,
              timezone: invalid,
            ),
            fromFreshNetwork: true,
          );
          expect(AppSettingsService.timezone.value, '+09:00');
        }
      },
    );

    test('formats fallback label for non-standard server offsets', () {
      expect(formatTimezoneLabel('+05:15'), 'UTC+05:15');
      expect(formatTimezoneLabel('device'), 'Use Device Timezone');
    });

    test(
      'AnilistSettingsSyncSnapshot syncs timezone and rolls back on error',
      () async {
        String? sentTimezone;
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
              sentTimezone = timezone;
              return UpdateUserOptionsResponse(timezone: timezone ?? '');
            };

        await AppSettingsService.setTimezone('+00:00');
        final snapshot = AnilistSettingsSyncSnapshot.capture();
        await AppSettingsService.setTimezone('+05:30');
        await snapshot.syncIfChanged();
        expect(sentTimezone, '05:30');
        expect(AppSettingsService.timezone.value, '+05:30');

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
              throw Exception('network failure');
            };

        final failSnapshot = AnilistSettingsSyncSnapshot.capture();
        await AppSettingsService.setTimezone('-05:00');
        await failSnapshot.syncIfChanged();
        expect(AppSettingsService.timezone.value, '+05:30');
      },
    );
  });

  group('Activity merge time conversion and sync', () {
    test('normalizes minutes, custom values, and outgoing always value', () {
      expect(AppSettingsService.normalizeActivityMergeTimeFromMinutes(0), '0');
      expect(AppSettingsService.normalizeActivityMergeTimeFromMinutes(-5), '0');
      expect(
        AppSettingsService.normalizeActivityMergeTimeFromMinutes(20160),
        '20160',
      );
      expect(
        AppSettingsService.normalizeActivityMergeTimeFromMinutes(20161),
        'always',
      );
      expect(
        AppSettingsService.normalizeActivityMergeTimeFromMinutes(29160),
        'always',
      );
      expect(
        AppSettingsService.normalizeActivityMergeTimeFromMinutes(45),
        '45',
      );
      expect(formatActivityMergeTimeLabel('1'), '1 minute');
      expect(formatActivityMergeTimeLabel('45'), '45 minutes');
      expect(formatActivityMergeTimeLabel('always'), 'Always');
      expect(
        AppSettingsService.activityMergeTimeToAnilistMinutes('always'),
        29160,
      );
      expect(AppSettingsService.activityMergeTimeToAnilistMinutes('120'), 120);
      expect(
        AppSettingsService.activityMergeTimeToAnilistMinutes('-1'),
        isNull,
      );
    });

    test(
      'AnilistSettingsSyncSnapshot syncs merge time and rolls back on error',
      () async {
        int? sentMerge;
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
              sentMerge = activityMergeTime;
              return UpdateUserOptionsResponse(
                activityMergeTime: activityMergeTime ?? 0,
              );
            };

        await AppSettingsService.setActivityMergeTime('0');
        final snapshot = AnilistSettingsSyncSnapshot.capture();
        await AppSettingsService.setActivityMergeTime('always');
        await snapshot.syncIfChanged();
        expect(sentMerge, 29160);
        expect(AppSettingsService.activityMergeTime.value, 'always');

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
              throw Exception('network failure');
            };

        final failSnapshot = AnilistSettingsSyncSnapshot.capture();
        await AppSettingsService.setActivityMergeTime('120');
        await failSnapshot.syncIfChanged();
        expect(AppSettingsService.activityMergeTime.value, 'always');
      },
    );
  });

  group('UserService cache patching', () {
    test('patches viewer proto while preserving original timestamp', () async {
      final originalTime = DateTime(2026, 1, 1, 12);
      final initialViewer = pb_viewer.Viewer(
        id: 42,
        name: 'Tester',
        timezone: '00:00',
        activityMergeTime: 30,
      );
      await CacheStore.instance.writeProto(
        CacheNamespace.viewer,
        'v1:viewer',
        initialViewer,
        now: originalTime,
      );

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
            return UpdateUserOptionsResponse(
              timezone: timezone ?? '',
              activityMergeTime: activityMergeTime ?? 0,
            );
          };

      await UserService.updateUserOptions(
        timezone: '09:00',
        activityMergeTime: 29160,
      );

      final cached = await CacheStore.instance.readProto(
        CacheNamespace.viewer,
        'v1:viewer',
        pb_viewer.Viewer.fromBuffer,
      );
      expect(cached, isNotNull);
      expect(cached!.value.timezone, '09:00');
      expect(cached.value.activityMergeTime, 29160);
      expect(cached.updatedAt, originalTime);
    });
  });

  group('SettingsPage picker sync', () {
    testWidgets('updates timezone and merge time and batch-syncs on dispose', (
      tester,
    ) async {
      String? syncedTimezone;
      int? syncedMergeTime;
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
            syncedTimezone = timezone;
            syncedMergeTime = activityMergeTime;
            return UpdateUserOptionsResponse(
              timezone: timezone ?? '',
              activityMergeTime: activityMergeTime ?? 0,
            );
          };

      await AppSettingsService.setTimezone('+00:00');
      await AppSettingsService.setActivityMergeTime('0');

      await tester.pumpWidget(buildSettingsApp());
      await tester.tap(find.text('Open Settings'));
      await tester.pumpAndSettle();

      await scrollSettingsTo(tester, find.text('Timezone'));
      await tester.tap(find.text('Timezone'));
      await tester.pumpAndSettle();
      final tokyoOption = find.text('UTC+09:00 (JST/KST)');
      await tester.scrollUntilVisible(
        tokyoOption,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(tokyoOption);
      await tester.pumpAndSettle();
      await tester.tap(tokyoOption);
      await tester.pumpAndSettle();
      expect(AppSettingsService.timezone.value, '+09:00');

      await scrollSettingsTo(tester, find.text('Activity Merge Time'));
      await tester.tap(find.text('Activity Merge Time'));
      await tester.pumpAndSettle();
      final alwaysOption = find.text('Always');
      await tester.scrollUntilVisible(
        alwaysOption,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(alwaysOption);
      await tester.pumpAndSettle();
      await tester.tap(alwaysOption);
      await tester.pumpAndSettle();
      expect(AppSettingsService.activityMergeTime.value, 'always');

      AppNavigation.navigatorKey.currentState!.pop();
      await tester.pumpAndSettle();

      expect(syncedTimezone, '09:00');
      expect(syncedMergeTime, 29160);
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/api/ffi_core.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/components/settings/settings.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:goodanime/pages/settings/page.dart';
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
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    CacheStore.instance.disableDiskForTesting = true;
    await CacheStore.instance.clearAll();
    AppSettingsService.resetForTesting();
    UpdateService.resetForTesting();
    UpdateService.currentVersionOverride = () async => '0.11.0';
    UserService.resetForTesting();
  });

  tearDown(() async {
    await CacheStore.instance.clearAll();
    AppSettingsService.resetForTesting();
    UpdateService.resetForTesting();
    UserService.resetForTesting();
  });

  group('NotificationPreferencesState and Viewer proto', () {
    test('normalizes options, encodes/decodes JSON, and checks equality', () {
      final normalized = NotificationPreferencesState.normalizeOptions({
        'FOLLOWING': false,
        'AIRING': false,
        'UNKNOWN_TYPE': false,
      });
      expect(normalized.length, 21);
      expect(normalized.containsKey('AIRING'), isFalse);
      expect(normalized.containsKey('UNKNOWN_TYPE'), isFalse);
      expect(normalized['FOLLOWING'], isFalse);
      expect(normalized['ACTIVITY_MESSAGE'], isTrue);

      final encoded = NotificationPreferencesState.encodeOptionsJson(
        normalized,
      );
      final decoded = NotificationPreferencesState.decodeOptionsJson(encoded);
      expect(decoded, isNotNull);
      expect(
        NotificationPreferencesState.optionsEqual(normalized, decoded!),
        isTrue,
      );

      expect(NotificationPreferencesState.decodeOptionsJson(null), isNull);
      expect(NotificationPreferencesState.decodeOptionsJson('   '), isNull);
      expect(NotificationPreferencesState.decodeOptionsJson('{bad'), isNull);
      expect(NotificationPreferencesState.decodeOptionsJson('[1,2]'), isNull);

      final filtered = NotificationPreferencesState.decodeOptionsJson(
        '{"FOLLOWING":false,"ACTIVITY_LIKE":"nope","EXTRA":false}',
      );
      expect(filtered?['FOLLOWING'], isFalse);
      expect(filtered?['ACTIVITY_LIKE'], isTrue);
      expect(filtered?.length, 21);

      expect(
        NotificationPreferencesState.optionsEqual(const {}, {
          'FOLLOWING': true,
        }),
        isTrue,
      );
      expect(
        NotificationPreferencesState.optionsEqual(const {}, {
          'FOLLOWING': false,
        }),
        isFalse,
      );
    });

    test(
      'knownTypes matches the 21 keys in anilistNotificationPreferenceGroups',
      () {
        final groupTypes = {
          for (final group in anilistNotificationPreferenceGroups)
            for (final item in group.items) item.type,
        };
        expect(groupTypes.length, 21);
        expect(NotificationPreferencesState.knownTypes, equals(groupTypes));
      },
    );

    test(
      'Viewer proto round-trips notification preferences and legacy nulls',
      () {
        const legacy = Viewer(
          id: 1,
          name: 'Legacy',
          avatarMedium: '',
          createdAt: 1,
        );
        final legacyCopy = Viewer.fromProto(legacy.toProto());
        expect(legacyCopy.airingNotifications, isNull);
        expect(legacyCopy.notificationOptions, isEmpty);

        const viewer = Viewer(
          id: 2,
          name: 'Okabe',
          avatarMedium: 'https://example.com/a.png',
          createdAt: 2,
          airingNotifications: false,
          notificationOptions: {'FOLLOWING': false, 'ACTIVITY_LIKE': true},
        );
        final copy = Viewer.fromProto(viewer.toProto());
        expect(copy.airingNotifications, isFalse);
        expect(copy.notificationOptions['FOLLOWING'], isFalse);
        expect(copy.notificationOptions['ACTIVITY_LIKE'], isTrue);
      },
    );
  });

  group('AppSettingsService notification preferences', () {
    test('load, set, and seed preserve cache reads and legacy nulls', () async {
      await AppSettingsService.load();
      expect(AppSettingsService.notificationPreferences.value.enabledCount, 22);

      final custom = NotificationPreferencesState.fromAnilistOptions(
        airingNotifications: false,
        options: {'FOLLOWING': false, 'THREAD_LIKE': false},
      );
      await AppSettingsService.setNotificationPreferences(custom);

      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getBool(AppSettingsService.airingNotificationsPrefKey),
        isFalse,
      );
      expect(
        prefs.getString(AppSettingsService.notificationOptionsPrefKey),
        isNotNull,
      );

      AppSettingsService.resetForTesting();
      await AppSettingsService.load();
      expect(
        AppSettingsService.notificationPreferences.value.airingNotifications,
        isFalse,
      );
      expect(
        AppSettingsService.notificationPreferences.value.options['FOLLOWING'],
        isFalse,
      );
      expect(AppSettingsService.notificationPreferences.value.enabledCount, 19);

      await seedViewerSettings(
        const Viewer(
          id: 1,
          name: 'u',
          avatarMedium: '',
          createdAt: 0,
          airingNotifications: true,
          notificationOptions: {'FOLLOWING': true, 'THREAD_LIKE': true},
        ),
      );
      expect(
        AppSettingsService.notificationPreferences.value.airingNotifications,
        isFalse,
      );
      expect(
        AppSettingsService.notificationPreferences.value.options['FOLLOWING'],
        isFalse,
      );

      await seedViewerSettings(
        const Viewer(id: 1, name: 'u', avatarMedium: '', createdAt: 0),
        fromFreshNetwork: true,
      );
      expect(
        AppSettingsService.notificationPreferences.value.airingNotifications,
        isFalse,
      );
      expect(
        AppSettingsService.notificationPreferences.value.options['FOLLOWING'],
        isFalse,
      );

      await seedViewerSettings(
        const Viewer(
          id: 1,
          name: 'u',
          avatarMedium: '',
          createdAt: 0,
          airingNotifications: true,
          notificationOptions: {'FOLLOWING': true},
        ),
        fromFreshNetwork: true,
      );
      expect(
        AppSettingsService.notificationPreferences.value.airingNotifications,
        isTrue,
      );
      expect(
        AppSettingsService.notificationPreferences.value.options['FOLLOWING'],
        isTrue,
      );
    });

    test(
      'seed ignores options containing only AIRING or unknown keys',
      () async {
        await AppSettingsService.load();
        final prefs = await SharedPreferences.getInstance();

        await seedViewerSettings(
          const Viewer(
            id: 1,
            name: 'u',
            avatarMedium: '',
            createdAt: 0,
            notificationOptions: {'AIRING': false, 'UNKNOWN_TYPE': false},
          ),
        );
        expect(
          prefs.containsKey(AppSettingsService.notificationOptionsPrefKey),
          isFalse,
        );
        expect(
          AppSettingsService.notificationPreferences.value.enabledCount,
          22,
        );

        final custom = NotificationPreferencesState.fromAnilistOptions(
          airingNotifications: false,
          options: const {'FOLLOWING': false},
        );
        await AppSettingsService.setNotificationPreferences(custom);

        await seedViewerSettings(
          const Viewer(
            id: 1,
            name: 'u',
            avatarMedium: '',
            createdAt: 0,
            notificationOptions: {'AIRING': false, 'UNKNOWN_TYPE': false},
          ),
          fromFreshNetwork: true,
        );
        expect(
          AppSettingsService.notificationPreferences.value.options['FOLLOWING'],
          isFalse,
        );
      },
    );
  });

  group('patchViewerOptionsProto and UserService.updateUserOptions', () {
    test('patches viewer proto and returns null when unchanged', () {
      final base = pb_viewer.Viewer(
        id: 7,
        name: 'Okabe',
        airingNotifications: true,
      );
      final noop = patchViewerOptionsProto(
        base,
        UpdateUserOptionsResponse(),
        airingNotifications: true,
        notificationOptions: {'FOLLOWING': true},
      );
      expect(noop, isNull);

      final updated = patchViewerOptionsProto(
        base,
        UpdateUserOptionsResponse(
          airingNotifications: false,
          notificationOptions: [
            pb_viewer.NotificationOption(type: 'FOLLOWING', enabled: false),
          ],
        ),
        airingNotifications: false,
        notificationOptions: {'FOLLOWING': false},
      );
      expect(updated, isNotNull);
      expect(updated!.airingNotifications, isFalse);
      final following = updated.notificationOptions.firstWhere(
        (e) => e.type == 'FOLLOWING',
      );
      expect(following.enabled, isFalse);
    });

    test('UserService.updateUserOptions patches cached viewer', () async {
      await CacheStore.instance.writeProto(
        CacheNamespace.viewer,
        'v1:viewer',
        pb_viewer.Viewer(id: 7, name: 'Okabe', airingNotifications: true),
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
              airingNotifications: airingNotifications ?? true,
              notificationOptions: [
                if (notificationOptions != null)
                  for (final entry in notificationOptions.entries)
                    pb_viewer.NotificationOption(
                      type: entry.key,
                      enabled: entry.value,
                    ),
              ],
            );
          };

      await UserService.updateUserOptions(
        airingNotifications: false,
        notificationOptions: NotificationPreferencesState.normalizeOptions({
          'ACTIVITY_LIKE': false,
        }),
      );

      final cached = await CacheStore.instance.readProto(
        CacheNamespace.viewer,
        'v1:viewer',
        pb_viewer.Viewer.fromBuffer,
      );
      expect(cached?.value.airingNotifications, isFalse);
      final activityLike = cached?.value.notificationOptions.firstWhere(
        (e) => e.type == 'ACTIVITY_LIKE',
      );
      expect(activityLike?.enabled, isFalse);
    });

    test(
      'updateUserOptions skips unknown-only options and preserves TTL timestamp',
      () async {
        final originalTimestamp = DateTime.utc(2026, 1, 1, 12);
        await CacheStore.instance.writeProto(
          CacheNamespace.viewer,
          'v1:viewer',
          pb_viewer.Viewer(id: 7, name: 'Okabe', airingNotifications: true),
          now: originalTimestamp,
        );
        var callCount = 0;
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
              callCount++;
              return UpdateUserOptionsResponse(
                airingNotifications: airingNotifications ?? true,
              );
            };

        await UserService.updateUserOptions(
          notificationOptions: const {'AIRING': false, 'UNKNOWN_TYPE': false},
        );
        expect(callCount, 0);

        await UserService.updateUserOptions(airingNotifications: false);
        expect(callCount, 1);

        final cached = await CacheStore.instance.readProto(
          CacheNamespace.viewer,
          'v1:viewer',
          pb_viewer.Viewer.fromBuffer,
        );
        expect(cached?.value.airingNotifications, isFalse);
        expect(cached?.updatedAt, originalTimestamp);
      },
    );

    test(
      'patchViewerOptionsProto filters unknown keys, merges partials, and falls back',
      () {
        final base = pb_viewer.Viewer(
          id: 7,
          name: 'Okabe',
          notificationOptions: [
            pb_viewer.NotificationOption(type: 'FOLLOWING', enabled: false),
            pb_viewer.NotificationOption(type: 'THREAD_LIKE', enabled: false),
          ],
        );

        final ignored = patchViewerOptionsProto(
          base,
          UpdateUserOptionsResponse(
            notificationOptions: [
              pb_viewer.NotificationOption(type: 'AIRING', enabled: false),
              pb_viewer.NotificationOption(type: 'UNKNOWN', enabled: false),
            ],
          ),
          notificationOptions: const {'AIRING': false, 'UNKNOWN': false},
        );
        expect(ignored, isNull);

        final partial = patchViewerOptionsProto(
          base,
          UpdateUserOptionsResponse(
            notificationOptions: [
              pb_viewer.NotificationOption(type: 'AIRING', enabled: false),
              pb_viewer.NotificationOption(
                type: 'ACTIVITY_LIKE',
                enabled: false,
              ),
            ],
          ),
        );
        expect(partial, isNotNull);
        final partialMap = {
          for (final opt in partial!.notificationOptions) opt.type: opt.enabled,
        };
        expect(partialMap.containsKey('AIRING'), isFalse);
        expect(partialMap['FOLLOWING'], isFalse);
        expect(partialMap['THREAD_LIKE'], isFalse);
        expect(partialMap['ACTIVITY_LIKE'], isFalse);

        final fallback = patchViewerOptionsProto(
          base,
          UpdateUserOptionsResponse(
            notificationOptions: [
              pb_viewer.NotificationOption(type: 'AIRING', enabled: false),
            ],
          ),
          notificationOptions: const {'MEDIA_MERGE': false},
        );
        expect(fallback, isNotNull);
        final fallbackMap = {
          for (final opt in fallback!.notificationOptions)
            opt.type: opt.enabled,
        };
        expect(fallbackMap['FOLLOWING'], isFalse);
        expect(fallbackMap['THREAD_LIKE'], isFalse);
        expect(fallbackMap['MEDIA_MERGE'], isFalse);
      },
    );
  });

  group('AnilistSettingsSyncSnapshot notification batching', () {
    test('sends only changed fields, skips reverts, and rolls back', () async {
      final calls = <({bool? airing, Map<String, bool>? options})>[];
      Object? nextError;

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
            if (nextError != null) throw nextError;
            calls.add((
              airing: airingNotifications,
              options: notificationOptions,
            ));
            return UpdateUserOptionsResponse();
          };

      final initial = NotificationPreferencesState.defaults();
      await AppSettingsService.setNotificationPreferences(initial);

      final airingOnly = AnilistSettingsSyncSnapshot.capture();
      await AppSettingsService.setNotificationPreferences(
        initial.copyWith(airingNotifications: false),
      );
      await airingOnly.syncIfChanged();
      expect(calls.length, 1);
      expect(calls.last.airing, isFalse);
      expect(calls.last.options, isNull);

      calls.clear();
      final optionsOnly = AnilistSettingsSyncSnapshot.capture();
      await AppSettingsService.setNotificationPreferences(
        AppSettingsService.notificationPreferences.value.copyWith(
          options: {
            ...AppSettingsService.notificationPreferences.value.options,
            'FOLLOWING': false,
          },
        ),
      );
      await optionsOnly.syncIfChanged();
      expect(calls.length, 1);
      expect(calls.last.airing, isNull);
      expect(calls.last.options?['FOLLOWING'], isFalse);

      calls.clear();
      final revertSnap = AnilistSettingsSyncSnapshot.capture();
      final beforeRevert = AppSettingsService.notificationPreferences.value;
      await AppSettingsService.setNotificationPreferences(
        beforeRevert.copyWith(airingNotifications: true),
      );
      await AppSettingsService.setNotificationPreferences(beforeRevert);
      await revertSnap.syncIfChanged();
      expect(calls, isEmpty);

      nextError = Exception('boom');
      final failSnap = AnilistSettingsSyncSnapshot.capture();
      final beforeFail = AppSettingsService.notificationPreferences.value;
      await AppSettingsService.setNotificationPreferences(
        beforeFail.copyWith(
          airingNotifications: true,
          options: {...beforeFail.options, 'MEDIA_MERGE': false},
        ),
      );
      await failSnap.syncIfChanged();
      expect(
        AppSettingsService.notificationPreferences.value.airingNotifications,
        beforeFail.airingNotifications,
      );
      expect(
        AppSettingsService.notificationPreferences.value.options['MEDIA_MERGE'],
        isTrue,
      );

      nextError = const RateLimitException(10);
      final rateSnap = AnilistSettingsSyncSnapshot.capture();
      await AppSettingsService.setNotificationPreferences(
        beforeFail.copyWith(airingNotifications: true),
      );
      await rateSnap.syncIfChanged();
      expect(
        AppSettingsService.notificationPreferences.value.airingNotifications,
        beforeFail.airingNotifications,
      );
    });
  });

  group('SettingsPage notification preferences integration', () {
    testWidgets('reflects seeded count, persists toggles, and rolls back', (
      tester,
    ) async {
      await AppSettingsService.setNotificationPreferences(
        NotificationPreferencesState.fromAnilistOptions(
          airingNotifications: false,
          options: {'FOLLOWING': false},
        ),
      );

      var failSync = false;
      final synced = <({bool? airing, Map<String, bool>? options})>[];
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
            synced.add((
              airing: airingNotifications,
              options: notificationOptions,
            ));
            if (failSync) throw Exception('network error');
            return UpdateUserOptionsResponse();
          };

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: AppNavigation.navigatorKey,
          builder: FloatingNotificationHost.builder,
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SettingsPage(onSignOut: () {}),
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Notification Preferences'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('20 / 22 enabled'), findsOneWidget);

      await tester.tap(find.text('Notification Preferences'));
      await tester.pumpAndSettle();

      final airingSwitch = find.descendant(
        of: find
            .ancestor(
              of: find.text('Airing Episodes'),
              matching: find.byType(Row),
            )
            .first,
        matching: find.byType(Switch),
      );
      await tester.tap(airingSwitch);
      await tester.pumpAndSettle();

      expect(
        AppSettingsService.notificationPreferences.value.airingNotifications,
        isTrue,
      );

      final navigatorState = tester.state<NavigatorState>(
        find.byType(Navigator),
      );
      navigatorState.pop();
      await tester.pumpAndSettle();
      expect(find.text('21 / 22 enabled'), findsOneWidget);

      failSync = true;
      await tester.tap(find.byIcon(LucideIcons.arrowLeft));
      await tester.pumpAndSettle();

      expect(synced.length, 1);
      expect(synced.single.airing, isTrue);
      expect(synced.single.options, isNull);
      expect(
        AppSettingsService.notificationPreferences.value.airingNotifications,
        isFalse,
      );
    });
  });
}

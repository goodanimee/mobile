import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:goodanime/proto/api.pb.dart';
import 'package:goodanime/proto/user.pb.dart' as pb_user;
import 'package:goodanime/services/cache/cache.dart';
import 'package:goodanime/services/profile_cache_helpers.dart';
import 'package:goodanime/services/user_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tempDir = await Directory.systemTemp.createTemp('goodanime_bio_cache_');
    CacheStore.instance.resetForTesting();
    CacheStore.instance.setCacheDirectoryForTesting(tempDir);
    UserService.resetForTesting();
  });

  tearDown(() async {
    await CacheStore.instance.flushForTesting();
    CacheStore.instance.resetForTesting();
    CacheStore.instance.setCacheDirectoryForTesting(null);
    UserService.resetForTesting();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  UserProfile sampleProfile({String about = 'Old bio'}) {
    return UserProfile(id: 7, name: 'TestUser', about: about);
  }

  test(
    'patchCachedProfileBio is a no-op when cache entries are absent',
    () async {
      final beforeIdVersion = CacheStore.instance.entryVersion(
        CacheNamespace.userProfile,
        'v1:id:7',
      );
      final beforeNameVersion = CacheStore.instance.entryVersion(
        CacheNamespace.userProfile,
        'v1:name:testuser',
      );

      await patchCachedProfileBio(
        about: 'New bio',
        userId: 7,
        username: 'TestUser',
      );

      expect(
        CacheStore.instance.entryVersion(CacheNamespace.userProfile, 'v1:id:7'),
        beforeIdVersion,
      );
      expect(
        CacheStore.instance.entryVersion(
          CacheNamespace.userProfile,
          'v1:name:testuser',
        ),
        beforeNameVersion,
      );
      expect(
        await CacheStore.instance.readProto(
          CacheNamespace.userProfile,
          'v1:id:7',
          pb_user.UserProfile.fromBuffer,
        ),
        isNull,
      );
      expect(
        await CacheStore.instance.readProto(
          CacheNamespace.userProfile,
          'v1:name:testuser',
          pb_user.UserProfile.fromBuffer,
        ),
        isNull,
      );
    },
  );

  test(
    'patchCachedProfileBio patches username key and symmetric id key when userId is null',
    () async {
      final originalTime = DateTime(2026, 2, 1, 9);
      final proto = sampleProfile().toProto();

      await CacheStore.instance.writeProto(
        CacheNamespace.userProfile,
        'v1:name:testuser',
        proto,
        now: originalTime,
      );
      await patchCachedProfileBio(about: 'OnlyName', username: 'TestUser');

      final nameOnly = await CacheStore.instance.readProto(
        CacheNamespace.userProfile,
        'v1:name:testuser',
        pb_user.UserProfile.fromBuffer,
      );
      expect(nameOnly?.value.about, 'OnlyName');
      expect(nameOnly?.updatedAt, originalTime);

      await CacheStore.instance.writeProto(
        CacheNamespace.userProfile,
        'v1:id:7',
        proto,
        now: originalTime,
      );
      await patchCachedProfileBio(
        about: 'SymmetricFromName',
        username: 'TestUser',
      );

      final byId = await CacheStore.instance.readProto(
        CacheNamespace.userProfile,
        'v1:id:7',
        pb_user.UserProfile.fromBuffer,
      );
      final byName = await CacheStore.instance.readProto(
        CacheNamespace.userProfile,
        'v1:name:testuser',
        pb_user.UserProfile.fromBuffer,
      );
      expect(byName?.value.about, 'SymmetricFromName');
      expect(byId?.value.about, 'SymmetricFromName');
      expect(byId?.updatedAt, originalTime);
    },
  );

  test(
    'patchCachedProfileBio patches id key and symmetric username key when username is null',
    () async {
      final originalTime = DateTime(2026, 2, 1, 9, 15);
      final proto = sampleProfile().toProto();

      await CacheStore.instance.writeProto(
        CacheNamespace.userProfile,
        'v1:id:7',
        proto,
        now: originalTime,
      );
      await patchCachedProfileBio(about: 'OnlyId', userId: 7);

      final idOnly = await CacheStore.instance.readProto(
        CacheNamespace.userProfile,
        'v1:id:7',
        pb_user.UserProfile.fromBuffer,
      );
      expect(idOnly?.value.about, 'OnlyId');
      expect(idOnly?.updatedAt, originalTime);

      await CacheStore.instance.writeProto(
        CacheNamespace.userProfile,
        'v1:name:testuser',
        proto,
        now: originalTime,
      );
      await patchCachedProfileBio(about: 'SymmetricFromId', userId: 7);

      final byId = await CacheStore.instance.readProto(
        CacheNamespace.userProfile,
        'v1:id:7',
        pb_user.UserProfile.fromBuffer,
      );
      final byName = await CacheStore.instance.readProto(
        CacheNamespace.userProfile,
        'v1:name:testuser',
        pb_user.UserProfile.fromBuffer,
      );
      expect(byId?.value.about, 'SymmetricFromId');
      expect(byName?.value.about, 'SymmetricFromId');
      expect(byName?.updatedAt, originalTime);
    },
  );

  test(
    'patchCachedProfileBio does not increment entryVersion when about is unchanged',
    () async {
      final proto = sampleProfile(about: 'Same bio').toProto();
      await CacheStore.instance.writeProto(
        CacheNamespace.userProfile,
        'v1:id:7',
        proto,
      );
      await CacheStore.instance.writeProto(
        CacheNamespace.userProfile,
        'v1:name:testuser',
        proto,
      );

      final idVersionBefore = CacheStore.instance.entryVersion(
        CacheNamespace.userProfile,
        'v1:id:7',
      );
      final nameVersionBefore = CacheStore.instance.entryVersion(
        CacheNamespace.userProfile,
        'v1:name:testuser',
      );

      await patchCachedProfileBio(
        about: 'Same bio',
        userId: 7,
        username: 'TestUser',
      );

      expect(
        CacheStore.instance.entryVersion(CacheNamespace.userProfile, 'v1:id:7'),
        idVersionBefore,
      );
      expect(
        CacheStore.instance.entryVersion(
          CacheNamespace.userProfile,
          'v1:name:testuser',
        ),
        nameVersionBefore,
      );
    },
  );

  test(
    'UserService.updateUserBio falls back to requested about when response omits it',
    () async {
      final originalTime = DateTime(2026, 2, 1, 10);
      await CacheStore.instance.writeProto(
        CacheNamespace.userProfile,
        'v1:id:7',
        sampleProfile().toProto(),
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
            return UpdateUserOptionsResponse();
          };

      final saved = await UserService.updateUserBio(
        'Fallback bio',
        userId: 7,
        username: 'TestUser',
      );
      expect(saved, 'Fallback bio');

      final cached = await CacheStore.instance.readProto(
        CacheNamespace.userProfile,
        'v1:id:7',
        pb_user.UserProfile.fromBuffer,
      );
      expect(cached?.value.about, 'Fallback bio');
      expect(cached?.updatedAt, originalTime);
    },
  );

  test(
    'UserService.updateUserBio sends empty and non-empty bios preserving timestamp',
    () async {
      final originalTime = DateTime(2026, 2, 1, 10, 30);
      final initialProto = sampleProfile().toProto();

      await CacheStore.instance.writeProto(
        CacheNamespace.userProfile,
        'v1:id:7',
        initialProto,
        now: originalTime,
      );
      await CacheStore.instance.writeProto(
        CacheNamespace.userProfile,
        'v1:name:testuser',
        initialProto,
        now: originalTime,
      );

      final received = <String?>[];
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
            received.add(about);
            return UpdateUserOptionsResponse(about: about ?? '');
          };

      final savedNonEmpty = await UserService.updateUserBio(
        'After',
        userId: 7,
        username: 'TestUser',
      );
      expect(savedNonEmpty, 'After');
      expect(received, ['After']);

      final byId = await CacheStore.instance.readProto(
        CacheNamespace.userProfile,
        'v1:id:7',
        pb_user.UserProfile.fromBuffer,
      );
      final byName = await CacheStore.instance.readProto(
        CacheNamespace.userProfile,
        'v1:name:testuser',
        pb_user.UserProfile.fromBuffer,
      );
      expect(byId?.value.about, 'After');
      expect(byId?.updatedAt, originalTime);
      expect(byName?.value.about, 'After');
      expect(byName?.updatedAt, originalTime);

      final savedEmpty = await UserService.updateUserBio(
        '',
        userId: 7,
        username: 'TestUser',
      );
      expect(savedEmpty, '');
      expect(received, ['After', '']);

      final clearedById = await CacheStore.instance.readProto(
        CacheNamespace.userProfile,
        'v1:id:7',
        pb_user.UserProfile.fromBuffer,
      );
      final clearedByName = await CacheStore.instance.readProto(
        CacheNamespace.userProfile,
        'v1:name:testuser',
        pb_user.UserProfile.fromBuffer,
      );
      expect(clearedById?.value.about, '');
      expect(clearedById?.updatedAt, originalTime);
      expect(clearedByName?.value.about, '');
      expect(clearedByName?.updatedAt, originalTime);
    },
  );

  test(
    'SwrCache discards stale background refresh after concurrent patchCachedProfileBio',
    () async {
      final baseTime = DateTime(2026, 2, 1, 12);
      CacheStore.instance.clock = () => baseTime;

      await CacheStore.instance.writeProto(
        CacheNamespace.userProfile,
        'v1:id:7',
        sampleProfile(about: 'Stale cached bio').toProto(),
        now: baseTime,
      );

      CacheStore.instance.clock = () => baseTime.add(
        CacheNamespace.userProfile.ttl + const Duration(minutes: 1),
      );

      final refreshCompleter = Completer<UserProfile>();
      var bgCallbackCalled = false;

      final result =
          await SwrCache.getOrFetchModel<pb_user.UserProfile, UserProfile>(
            namespace: CacheNamespace.userProfile,
            key: 'v1:id:7',
            singleflightKey: 'userProfile:v1:id:7',
            decoder: pb_user.UserProfile.fromBuffer,
            fromProto: UserProfile.fromProto,
            toProto: (profile) => profile.toProto(),
            fetcher: (_) => refreshCompleter.future,
            onBackgroundUpdated: (_) => bgCallbackCalled = true,
          );

      expect(result.about, 'Stale cached bio');

      await patchCachedProfileBio(about: 'Edited bio', userId: 7);

      refreshCompleter.complete(sampleProfile(about: 'Old server bio'));
      await pumpEventQueue();
      await CacheStore.instance.flushForTesting();

      final cached = await CacheStore.instance.readProto(
        CacheNamespace.userProfile,
        'v1:id:7',
        pb_user.UserProfile.fromBuffer,
      );
      expect(bgCallbackCalled, isFalse);
      expect(cached?.value.about, 'Edited bio');
    },
  );

  test(
    'SwrCache foreground forceRefresh returns patched bio when joining invalidated flight',
    () async {
      final baseTime = DateTime(2026, 2, 1, 12);
      CacheStore.instance.clock = () => baseTime;

      await CacheStore.instance.writeProto(
        CacheNamespace.userProfile,
        'v1:id:7',
        sampleProfile(about: 'Stale cached bio').toProto(),
        now: baseTime,
      );

      CacheStore.instance.clock = () => baseTime.add(
        CacheNamespace.userProfile.ttl + const Duration(minutes: 1),
      );

      final refreshCompleter = Completer<UserProfile>();

      final bgTrigger =
          await SwrCache.getOrFetchModel<pb_user.UserProfile, UserProfile>(
            namespace: CacheNamespace.userProfile,
            key: 'v1:id:7',
            singleflightKey: 'userProfile:v1:id:7',
            decoder: pb_user.UserProfile.fromBuffer,
            fromProto: UserProfile.fromProto,
            toProto: (profile) => profile.toProto(),
            fetcher: (_) => refreshCompleter.future,
          );
      expect(bgTrigger.about, 'Stale cached bio');

      final foregroundFuture =
          SwrCache.getOrFetchModel<pb_user.UserProfile, UserProfile>(
            namespace: CacheNamespace.userProfile,
            key: 'v1:id:7',
            singleflightKey: 'userProfile:v1:id:7',
            decoder: pb_user.UserProfile.fromBuffer,
            fromProto: UserProfile.fromProto,
            toProto: (profile) => profile.toProto(),
            fetcher: (_) => refreshCompleter.future,
            forceRefresh: true,
          );

      await patchCachedProfileBio(about: 'Edited bio', userId: 7);

      refreshCompleter.complete(sampleProfile(about: 'Old server bio'));
      final foregroundResult = await foregroundFuture;
      await CacheStore.instance.flushForTesting();

      expect(foregroundResult.about, 'Edited bio');
    },
  );

  test(
    'patchCachedProfileBio patches stale peer key even when primary key already matches',
    () async {
      final baseTime = DateTime(2026, 2, 1, 12);
      CacheStore.instance.clock = () => baseTime;

      await CacheStore.instance.writeProto(
        CacheNamespace.userProfile,
        'v1:id:7',
        sampleProfile(about: 'New bio').toProto(),
        now: baseTime,
      );
      await CacheStore.instance.writeProto(
        CacheNamespace.userProfile,
        'v1:name:testuser',
        sampleProfile().toProto(),
        now: baseTime,
      );

      await patchCachedProfileBio(about: 'New bio', userId: 7);

      final nameAfterIdPatch = await CacheStore.instance.readProto(
        CacheNamespace.userProfile,
        'v1:name:testuser',
        pb_user.UserProfile.fromBuffer,
      );
      expect(nameAfterIdPatch?.value.about, 'New bio');

      await CacheStore.instance.writeProto(
        CacheNamespace.userProfile,
        'v1:id:7',
        sampleProfile().toProto(),
        now: baseTime,
      );

      await patchCachedProfileBio(about: 'New bio', username: 'TestUser');

      final idAfterNamePatch = await CacheStore.instance.readProto(
        CacheNamespace.userProfile,
        'v1:id:7',
        pb_user.UserProfile.fromBuffer,
      );
      expect(idAfterNamePatch?.value.about, 'New bio');
    },
  );
}

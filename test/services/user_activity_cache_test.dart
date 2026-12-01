import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/api/ffi_core.dart';
import 'package:goodanime/models/activity_reply.dart';
import 'package:goodanime/models/common.dart';
import 'package:goodanime/models/user_activity.dart';
import 'package:goodanime/models/user_profile.dart';
import 'package:goodanime/models/user_statistics.dart';
import 'package:goodanime/models/viewer.dart';
import 'package:goodanime/proto/api.pb.dart';
import 'package:goodanime/services/activity_service.dart';
import 'package:goodanime/services/cache/cache.dart';
import 'package:goodanime/services/media_service.dart';
import 'package:goodanime/services/user_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Unit tests for [UserService] and [ActivityService] caching and mutations.
void main() {
  late Directory tempDir;
  late CacheStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tempDir = await Directory.systemTemp.createTemp('user_activity_cache_');
    store = CacheStore.instance;
    store.resetForTesting();
    store.setCacheDirectoryForTesting(tempDir);
    RateLimitGuard.resetForTesting();
    UserService.resetForTesting();
    ActivityService.resetForTesting();
    MediaService.toggleActivityLikeOverride = null;
  });

  tearDown(() async {
    MediaService.toggleActivityLikeOverride = null;
    ActivityService.resetForTesting();
    UserService.resetForTesting();
    RateLimitGuard.resetForTesting();
    store.resetForTesting();
    store.setCacheDirectoryForTesting(null);
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('UserService caching and mutations', () {
    test(
      'caches viewer for 60 minutes, preserves stale on error, and clears on sign-out',
      () async {
        var now = DateTime(2026, 6, 1, 10);
        store.clock = () => now;

        var fetchCalls = 0;
        UserService.fetchViewerOverride = (_) async {
          fetchCalls++;
          return Viewer(
            id: 77,
            name: 'Viewer$fetchCalls',
            avatarMedium: '',
            createdAt: 1700000000,
          );
        };

        final first = await UserService.getViewer();
        expect(first?.id, 77);
        expect(first?.name, 'Viewer1');
        expect(fetchCalls, 1);
        expect(await UserService.getCachedUserId(), 77);

        now = now.add(const Duration(minutes: 45));
        final cached = await UserService.getViewer();
        expect(cached?.name, 'Viewer1');
        expect(fetchCalls, 1);

        now = now.add(const Duration(minutes: 20));
        RateLimitGuard.remainingQuotaProvider = () => 15;
        expect((await UserService.getViewer())?.name, 'Viewer1');
        await Future<void>.delayed(Duration.zero);
        expect(fetchCalls, 1);

        UserService.fetchViewerOverride = (_) async {
          fetchCalls++;
          throw Exception('temporary network error');
        };
        RateLimitGuard.remainingQuotaProvider = () => 50;
        final forcedWhileFailing = await UserService.getViewer(
          forceRefresh: true,
        );
        expect(fetchCalls, 2);
        expect(forcedWhileFailing?.name, 'Viewer1');
        expect(await UserService.getCachedUserId(), 77);

        await UserService.clearCache();
        expect(await UserService.getCachedUserId(), isNull);

        UserService.fetchViewerOverride = (_) async {
          fetchCalls++;
          return const Viewer(
            id: 88,
            name: 'FreshViewer',
            avatarMedium: '',
            createdAt: 1700000100,
          );
        };
        final afterClear = await UserService.getViewer();
        expect(afterClear?.id, 88);
        expect(fetchCalls, 3);
      },
    );

    test(
      'caches UserProfile for 30m, rethrows RateLimitException, and patches toggleFollow',
      () async {
        var now = DateTime(2026, 6, 1, 10);
        store.clock = () => now;

        var calls = 0;
        UserService.fetchUserProfileOverride =
            ({userId, username, required token}) async {
              calls++;
              return UserProfile(
                id: userId ?? 501,
                name: username ?? 'Okabe',
                followersCount: 100,
              );
            };

        final profile = await UserService.getUserProfile(userId: 501);
        expect(profile?.name, 'Okabe');
        expect(profile?.isFollowing, isFalse);
        expect(calls, 1);

        now = now.add(const Duration(minutes: 20));
        final cached = await UserService.getUserProfile(userId: 501);
        expect(cached?.name, 'Okabe');
        expect(calls, 1);

        UserService.toggleFollowOverride = (userId, token) async =>
            ToggleFollowResponse(userId: userId, isFollowing: true);
        final isFollowing = await UserService.toggleFollow(501);
        expect(isFollowing, isTrue);

        final patched = await UserService.getUserProfile(userId: 501);
        expect(patched?.isFollowing, isTrue);
        expect(calls, 1);

        UserService.fetchUserProfileOverride =
            ({userId, username, required token}) async {
              throw const RateLimitException(42);
            };
        await expectLater(
          UserService.getUserProfile(userId: 999),
          throwsA(isA<RateLimitException>()),
        );

        UserService.fetchUserProfileOverride =
            ({userId, username, required token}) async {
              throw Exception('not found');
            };
        expect(await UserService.getUserProfile(userId: 998), isNull);
      },
    );

    test('caches UserStatistics for 30m via CacheStore', () async {
      var now = DateTime(2026, 6, 1, 10);
      store.clock = () => now;

      var calls = 0;
      UserService.fetchUserStatisticsOverride =
          ({required userId, required token}) async {
            calls++;
            return const UserStatistics(
              anime: UserMediaStatistics(
                count: 42,
                meanScore: 8.4,
                episodesWatched: 500,
              ),
            );
          };

      final first = await UserService.getUserStatistics(userId: 7);
      expect(first.anime.count, 42);
      expect(calls, 1);

      now = now.add(const Duration(minutes: 25));
      final second = await UserService.getUserStatistics(userId: 7);
      expect(second.anime.episodesWatched, 500);
      expect(calls, 1);
    });
  });

  group('ActivityService and MediaService activity caching & mutations', () {
    test(
      'caches activity detail & replies for 5m and patches on reply/like mutations',
      () async {
        var now = DateTime(2026, 6, 1, 10);
        store.clock = () => now;

        UserService.fetchViewerOverride = (_) async => const Viewer(
          id: 999,
          name: 'Me',
          avatarMedium: '',
          createdAt: 1700000000,
        );
        await UserService.getViewer();

        var activityCalls = 0;
        ActivityService.fetchActivityByIdOverride =
            ({required activityId, required token}) async {
              activityCalls++;
              return UserActivity(
                id: activityId,
                type: 'TEXT',
                textHtml: '<p>Hello AniList</p>',
                likeCount: 1,
                replyCount: 1,
              );
            };

        var repliesCalls = 0;
        ActivityService.fetchActivityRepliesOverride =
            ({
              required activityId,
              required page,
              required perPage,
              required token,
            }) async {
              repliesCalls++;
              return const ActivityRepliesPage(
                pageInfo: PageInfo(hasNextPage: false, currentPage: 1),
                total: 1,
                replies: [
                  ActivityReply(
                    id: 10,
                    userId: 101,
                    activityId: 42,
                    text: '<p>First</p>',
                  ),
                ],
              );
            };

        final act = await ActivityService.getActivityById(42);
        final repliesPage = await ActivityService.getActivityReplies(42);
        expect(act.replyCount, 1);
        expect(repliesPage.replies.single.text, '<p>First</p>');
        expect(activityCalls, 1);
        expect(repliesCalls, 1);

        now = now.add(const Duration(minutes: 3));
        expect((await ActivityService.getActivityById(42)).likeCount, 1);
        expect((await ActivityService.getActivityReplies(42)).total, 1);
        expect(activityCalls, 1);
        expect(repliesCalls, 1);

        ActivityService.saveActivityReplyOverride =
            ({
              required activityId,
              required text,
              replyId,
              required token,
            }) async => ActivityReply(
              id: replyId ?? 11,
              userId: 999,
              activityId: activityId,
              text: '<p>$text</p>',
            );

        await ActivityService.saveActivityReply(
          activityId: 42,
          text: 'Second reply',
        );

        final updatedAct = await ActivityService.getActivityById(42);
        final updatedReplies = await ActivityService.getActivityReplies(42);
        expect(updatedAct.replyCount, 2);
        expect(updatedReplies.total, 2);
        expect(updatedReplies.replies.length, 2);
        expect(updatedReplies.replies.last.id, 11);

        await ActivityService.saveActivityReply(
          activityId: 42,
          replyId: 11,
          text: 'Edited reply',
        );
        final editedReplies = await ActivityService.getActivityReplies(42);
        expect(editedReplies.total, 2);
        expect(editedReplies.replies.last.text, '<p>Edited reply</p>');

        ActivityService.toggleActivityReplyLikeOverride =
            ({required replyId, required token}) async =>
                ToggleActivityReplyLikeResponse(
                  replyId: replyId,
                  likedUserIds: const [999],
                );
        await ActivityService.toggleActivityReplyLike(10);
        final likedReplies = await ActivityService.getActivityReplies(42);
        expect(likedReplies.replies.first.isLiked, isTrue);
        expect(likedReplies.replies.first.likeCount, 1);

        MediaService.toggleActivityLikeOverride = (activityId, token) async =>
            ToggleActivityLikeResponse(
              activityId: activityId,
              likedUserIds: const [101, 999],
            );
        await MediaService.toggleActivityLike(42);
        final likedActivity = await ActivityService.getActivityById(42);
        expect(likedActivity.isLiked, isTrue);
        expect(likedActivity.likeCount, 2);
      },
    );
  });
}

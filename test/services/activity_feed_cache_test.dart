import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:goodanime/proto/api.pb.dart';
import 'package:goodanime/services/activity_service.dart';
import 'package:goodanime/services/cache/cache.dart';
import 'package:goodanime/services/media_service.dart';
import 'package:goodanime/services/user_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Unit tests for [ActivityService.getActivityFeed] 5-minute caching and SWR.
void main() {
  late Directory tempDir;
  late CacheStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tempDir = await Directory.systemTemp.createTemp('activity_feed_cache_');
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
    await store.flushForTesting();
    store.resetForTesting();
    store.setCacheDirectoryForTesting(null);
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'caches feed for 5 minutes and isolates keys by scope/filter/replies',
    () async {
      var now = DateTime(2026, 6, 1, 10);
      store.clock = () => now;

      UserService.fetchViewerOverride = (_) async => const Viewer(
        id: 42,
        name: 'Me',
        avatarMedium: '',
        createdAt: 1700000000,
      );
      await UserService.getViewer();

      var calls = 0;
      final recordedRequests =
          <
            ({bool isFollowing, bool hasReplies, List<String> typeIn, int page})
          >[];

      ActivityService.fetchActivityFeedOverride =
          ({
            required isFollowing,
            required hasReplies,
            required typeIn,
            required page,
            required perPage,
            required token,
          }) async {
            calls++;
            recordedRequests.add((
              isFollowing: isFollowing,
              hasReplies: hasReplies,
              typeIn: typeIn,
              page: page,
            ));
            return UserActivityPage(
              pageInfo: PageInfo(hasNextPage: true, currentPage: page),
              activities: [
                UserActivity(
                  id: calls * 100,
                  type: 'TEXT',
                  textHtml: '<p>Entry $calls</p>',
                  likeCount: 1,
                ),
              ],
            );
          };

      final followingAll = await ActivityService.getActivityFeed(
        scope: ActivityFeedScope.following,
      );
      expect(followingAll.activities.single.id, 100);
      expect(calls, 1);

      now = now.add(const Duration(minutes: 4));
      final cachedHit = await ActivityService.getActivityFeed(
        scope: ActivityFeedScope.following,
      );
      expect(cachedHit.activities.single.id, 100);
      expect(calls, 1);

      final globalAll = await ActivityService.getActivityFeed(
        scope: ActivityFeedScope.global,
      );
      expect(globalAll.activities.single.id, 200);
      expect(calls, 2);

      final followingPostsReplies = await ActivityService.getActivityFeed(
        scope: ActivityFeedScope.following,
        filter: ActivityFeedTypeFilter.posts,
        hasReplies: true,
      );
      expect(followingPostsReplies.activities.single.id, 300);
      expect(calls, 3);
      expect(recordedRequests.last.typeIn, <String>['TEXT']);
      expect(recordedRequests.last.hasReplies, isTrue);

      final forced = await ActivityService.getActivityFeed(
        scope: ActivityFeedScope.following,
        forceRefresh: true,
      );
      expect(forced.activities.single.id, 400);
      expect(calls, 4);

      MediaService.toggleActivityLikeOverride = (activityId, token) async =>
          ToggleActivityLikeResponse(
            activityId: activityId,
            likedUserIds: const [10, 42],
          );
      await MediaService.toggleActivityLike(400);
      final patchedFeed = await ActivityService.getActivityFeed(
        scope: ActivityFeedScope.following,
      );
      expect(patchedFeed.activities.single.isLiked, isTrue);
      expect(patchedFeed.activities.single.likeCount, 2);
      expect(calls, 4);
    },
  );

  test(
    'serves stale feed after 5 minutes and revalidates in background when quota permits',
    () async {
      var now = DateTime(2026, 6, 1, 10);
      store.clock = () => now;

      var calls = 0;
      ActivityService.fetchActivityFeedOverride =
          ({
            required isFollowing,
            required hasReplies,
            required typeIn,
            required page,
            required perPage,
            required token,
          }) async {
            calls++;
            return UserActivityPage(
              pageInfo: const PageInfo(hasNextPage: false, currentPage: 1),
              activities: [
                UserActivity(
                  id: calls,
                  type: 'TEXT',
                  textHtml: '<p>Pass $calls</p>',
                ),
              ],
            );
          };

      final initial = await ActivityService.getActivityFeed(
        scope: ActivityFeedScope.global,
      );
      expect(initial.activities.single.id, 1);
      expect(calls, 1);

      now = now.add(const Duration(minutes: 6));
      RateLimitGuard.remainingQuotaProvider = () => 15;
      final staleNoBg = await ActivityService.getActivityFeed(
        scope: ActivityFeedScope.global,
      );
      await Future<void>.delayed(Duration.zero);
      expect(staleNoBg.activities.single.id, 1);
      expect(calls, 1);

      RateLimitGuard.remainingQuotaProvider = () => 40;
      final refreshedCompleter = Completer<UserActivityPage>();
      final staleWithBg = await ActivityService.getActivityFeed(
        scope: ActivityFeedScope.global,
        onBackgroundUpdated: refreshedCompleter.complete,
      );
      expect(staleWithBg.activities.single.id, 1);

      final fresh = await refreshedCompleter.future;
      expect(fresh.activities.single.id, 2);
      expect(calls, 2);

      await store.flushForTesting();
      final afterSwr = await ActivityService.getActivityFeed(
        scope: ActivityFeedScope.global,
      );
      expect(afterSwr.activities.single.id, 2);
      expect(calls, 2);
    },
  );
}

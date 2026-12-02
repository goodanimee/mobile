import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:goodanime/proto/api.pb.dart' as pb_api;
import 'package:goodanime/services/activity_service.dart';
import 'package:goodanime/services/cache/cache.dart';
import 'package:goodanime/services/discovery_service.dart';
import 'package:goodanime/services/user_service.dart';
import 'package:goodanime/utils/season_utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  const viewer = UserActivityAuthor(id: 10, name: 'viewer');
  const otherUser = UserActivityAuthor(id: 20, name: 'other');

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'anilist_access_token': 'test-token',
    });
    tempDir = await Directory.systemTemp.createTemp('goodanime_act_svc_test_');
    CacheStore.instance.resetForTesting();
    CacheStore.instance.setCacheDirectoryForTesting(tempDir);
    RateLimitGuard.resetForTesting();
    ActivityService.resetForTesting();
    UserService.resetForTesting();

    await CacheStore.instance.writeProto(
      CacheNamespace.viewer,
      'v1:viewer',
      const Viewer(
        id: 10,
        name: 'viewer',
        avatarMedium: '',
        createdAt: 1700000000,
      ).toProto(),
    );
  });

  tearDown(() async {
    ActivityService.resetForTesting();
    UserService.resetForTesting();
    CacheStore.instance.resetForTesting();
    CacheStore.instance.setCacheDirectoryForTesting(null);
    RateLimitGuard.resetForTesting();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('ActivityService & UserService cache patching', () {
    test(
      'saveTextActivity creates and edits across all caches in-place',
      () async {
        const existingPost = UserActivity(
          id: 100,
          type: 'TEXT',
          textHtml: '<p>Old post</p>',
          textMarkdown: 'Old post',
          user: viewer,
        );
        const listAct = UserActivity(
          id: 101,
          type: 'ANIME_LIST',
          status: 'watched episode',
          progress: '1',
          user: viewer,
        );
        const page2Post = UserActivity(
          id: 102,
          type: 'TEXT',
          textHtml: '<p>Page 2</p>',
          textMarkdown: 'Page 2',
          user: viewer,
        );

        ActivityService.fetchActivityFeedOverride =
            ({
              required isFollowing,
              required hasReplies,
              required typeIn,
              required page,
              required perPage,
              required token,
            }) async {
              if (page == 2) {
                return const UserActivityPage(
                  pageInfo: PageInfo(hasNextPage: false, currentPage: 2),
                  activities: [page2Post],
                );
              }
              return const UserActivityPage(
                pageInfo: PageInfo(hasNextPage: true, currentPage: 1),
                activities: [existingPost, listAct],
              );
            };

        UserService.fetchUserActivitiesOverride =
            ({
              required userId,
              required page,
              required perPage,
              required typeIn,
              required token,
            }) async {
              if (page == 2) {
                return const UserActivityPage(
                  pageInfo: PageInfo(hasNextPage: false, currentPage: 2),
                  activities: [page2Post],
                );
              }
              return UserActivityPage(
                pageInfo: const PageInfo(hasNextPage: true, currentPage: 1),
                activities: typeIn.contains('ANIME_LIST')
                    ? const [listAct]
                    : const [existingPost, listAct],
              );
            };

        await ActivityService.getActivityFeed(
          scope: ActivityFeedScope.following,
        );
        await ActivityService.getActivityFeed(
          scope: ActivityFeedScope.following,
          filter: ActivityFeedTypeFilter.list,
        );
        await ActivityService.getActivityFeed(
          scope: ActivityFeedScope.following,
          filter: ActivityFeedTypeFilter.posts,
          hasReplies: true,
        );
        await ActivityService.getActivityFeed(
          scope: ActivityFeedScope.global,
          page: 2,
        );

        await UserService.getUserActivities(
          userId: 10,
          typeIn: UserActivityTypeFilter.all.apiTypes,
        );
        await UserService.getUserActivities(
          userId: 10,
          typeIn: UserActivityTypeFilter.statusPosts.apiTypes,
        );
        await UserService.getUserActivities(
          userId: 10,
          typeIn: UserActivityTypeFilter.listUpdates.apiTypes,
        );
        await UserService.getUserActivities(
          userId: 10,
          page: 2,
          typeIn: UserActivityTypeFilter.all.apiTypes,
        );

        const created = UserActivity(
          id: 200,
          type: 'TEXT',
          textHtml: '<p>Brand new status</p>',
          textMarkdown: 'Brand new status',
          user: viewer,
        );
        ActivityService.saveTextActivityOverride =
            ({int? id, required text, required token}) async => created;

        final saved = await ActivityService.saveTextActivity(
          text: 'Brand new status',
        );
        expect(saved.id, 200);

        var feedFetchCalls = 0;
        ActivityService.fetchActivityFeedOverride =
            ({
              required isFollowing,
              required hasReplies,
              required typeIn,
              required page,
              required perPage,
              required token,
            }) async {
              feedFetchCalls++;
              return const UserActivityPage(
                pageInfo: PageInfo(hasNextPage: false, currentPage: 1),
                activities: [],
              );
            };
        UserService.fetchUserActivitiesOverride =
            ({
              required userId,
              required page,
              required perPage,
              required typeIn,
              required token,
            }) async {
              feedFetchCalls++;
              return const UserActivityPage(
                pageInfo: PageInfo(hasNextPage: false, currentPage: 1),
                activities: [],
              );
            };

        final feedAll = await ActivityService.getActivityFeed(
          scope: ActivityFeedScope.following,
        );
        expect(feedAll.activities.map((a) => a.id), [200, 100, 101]);

        final feedList = await ActivityService.getActivityFeed(
          scope: ActivityFeedScope.following,
          filter: ActivityFeedTypeFilter.list,
        );
        expect(feedList.activities.map((a) => a.id), [100, 101]);

        final feedHasReplies = await ActivityService.getActivityFeed(
          scope: ActivityFeedScope.following,
          filter: ActivityFeedTypeFilter.posts,
          hasReplies: true,
        );
        expect(feedHasReplies.activities.map((a) => a.id), [100, 101]);

        final feedPage2 = await ActivityService.getActivityFeed(
          scope: ActivityFeedScope.global,
          page: 2,
        );
        expect(feedPage2.activities.map((a) => a.id), [102]);

        final userAll = await UserService.getUserActivities(
          userId: 10,
          typeIn: UserActivityTypeFilter.all.apiTypes,
        );
        expect(userAll.activities.map((a) => a.id), [200, 100, 101]);

        final userPosts = await UserService.getUserActivities(
          userId: 10,
          typeIn: UserActivityTypeFilter.statusPosts.apiTypes,
        );
        expect(userPosts.activities.map((a) => a.id), [200, 100, 101]);

        final userLists = await UserService.getUserActivities(
          userId: 10,
          typeIn: UserActivityTypeFilter.listUpdates.apiTypes,
        );
        expect(userLists.activities.map((a) => a.id), [101]);

        final userPage2 = await UserService.getUserActivities(
          userId: 10,
          page: 2,
          typeIn: UserActivityTypeFilter.all.apiTypes,
        );
        expect(userPage2.activities.map((a) => a.id), [102]);

        final detail = await ActivityService.getActivityById(200);
        expect(detail.textMarkdown, 'Brand new status');

        final editedPage2 = page2Post.copyWith(
          textHtml: '<p>Page 2 edited</p>',
          textMarkdown: 'Page 2 edited',
        );
        ActivityService.saveTextActivityOverride =
            ({int? id, required text, required token}) async => editedPage2;

        await ActivityService.saveTextActivity(id: 102, text: 'Page 2 edited');

        final updatedUserPage2 = await UserService.getUserActivities(
          userId: 10,
          page: 2,
          typeIn: UserActivityTypeFilter.all.apiTypes,
        );
        expect(
          updatedUserPage2.activities.single.textMarkdown,
          'Page 2 edited',
        );

        final updatedFeedPage2 = await ActivityService.getActivityFeed(
          scope: ActivityFeedScope.global,
          page: 2,
        );
        expect(
          updatedFeedPage2.activities.single.textMarkdown,
          'Page 2 edited',
        );
        expect(feedFetchCalls, 0);
      },
    );

    test('saveMessageActivity targets recipient profile wall only', () async {
      UserService.fetchUserActivitiesOverride =
          ({
            required userId,
            required page,
            required perPage,
            required typeIn,
            required token,
          }) async => const UserActivityPage(
            pageInfo: PageInfo(hasNextPage: false, currentPage: 1),
            activities: [],
          );

      await UserService.getUserActivities(
        userId: 20,
        typeIn: UserActivityTypeFilter.messages.apiTypes,
      );
      await UserService.getUserActivities(
        userId: 10,
        typeIn: UserActivityTypeFilter.messages.apiTypes,
      );

      const messageAct = UserActivity(
        id: 300,
        type: 'MESSAGE',
        textHtml: '<p>Hello friend</p>',
        textMarkdown: 'Hello friend',
        isPrivate: true,
        user: viewer,
        recipient: otherUser,
      );
      ActivityService.saveMessageActivityOverride =
          ({
            int? id,
            required recipientId,
            required message,
            required isPrivate,
            required token,
          }) async => messageAct;

      await ActivityService.saveMessageActivity(
        recipientId: 20,
        message: 'Hello friend',
        isPrivate: true,
      );

      final recipientWall = await UserService.getUserActivities(
        userId: 20,
        typeIn: UserActivityTypeFilter.messages.apiTypes,
      );
      expect(recipientWall.activities.map((a) => a.id), [300]);

      final senderWall = await UserService.getUserActivities(
        userId: 10,
        typeIn: UserActivityTypeFilter.messages.apiTypes,
      );
      expect(senderWall.activities, isEmpty);
    });

    test(
      'saveActivityReply and deleteActivityReply sync replyCount and replies',
      () async {
        const baseActivity = UserActivity(
          id: 400,
          type: 'TEXT',
          replyCount: 1,
          textHtml: '<p>Thread</p>',
          user: viewer,
        );
        const existingReply = ActivityReply(
          id: 1,
          userId: 10,
          activityId: 400,
          text: '<p>First</p>',
          textMarkdown: 'First',
        );

        ActivityService.fetchActivityByIdOverride =
            ({required activityId, required token}) async => baseActivity;
        ActivityService.fetchActivityRepliesOverride =
            ({
              required activityId,
              required page,
              required perPage,
              required token,
            }) async {
              if (page == 2) {
                return const ActivityRepliesPage(
                  pageInfo: PageInfo(hasNextPage: false, currentPage: 2),
                  total: 1,
                  replies: [
                    ActivityReply(
                      id: 2,
                      userId: 10,
                      activityId: 400,
                      text: '<p>Second</p>',
                      textMarkdown: 'Second',
                    ),
                  ],
                );
              }
              return const ActivityRepliesPage(
                pageInfo: PageInfo(hasNextPage: true, currentPage: 1),
                total: 1,
                replies: [existingReply],
              );
            };
        ActivityService.fetchActivityFeedOverride =
            ({
              required isFollowing,
              required hasReplies,
              required typeIn,
              required page,
              required perPage,
              required token,
            }) async => const UserActivityPage(
              pageInfo: PageInfo(hasNextPage: false, currentPage: 1),
              activities: [baseActivity],
            );
        UserService.fetchUserActivitiesOverride =
            ({
              required userId,
              required page,
              required perPage,
              required typeIn,
              required token,
            }) async => const UserActivityPage(
              pageInfo: PageInfo(hasNextPage: false, currentPage: 1),
              activities: [baseActivity],
            );

        await ActivityService.getActivityById(400);
        await ActivityService.getActivityReplies(400);
        await ActivityService.getActivityReplies(400, page: 2);
        await ActivityService.getActivityFeed(
          scope: ActivityFeedScope.following,
        );
        await UserService.getUserActivities(userId: 10);

        final now = DateTime.now().toUtc();
        final seasonKey = _currentHomeKey(10, now);
        await CacheStore.instance.writeProto(
          CacheNamespace.discovery,
          seasonKey,
          pb_api.GetHomeDiscoveryResponse(stories: [baseActivity.toProto()]),
        );

        ActivityService.saveActivityReplyOverride =
            ({
              required activityId,
              required text,
              int? replyId,
              required token,
            }) async => const ActivityReply(
              id: 2,
              userId: 10,
              activityId: 400,
              text: '<p>Second edited</p>',
              textMarkdown: 'Second edited',
            );

        await ActivityService.saveActivityReply(
          activityId: 400,
          text: 'Second edited',
          replyId: 2,
        );

        expect((await ActivityService.getActivityById(400)).replyCount, 1);
        expect(
          (await ActivityService.getActivityFeed(
            scope: ActivityFeedScope.following,
          )).activities.single.replyCount,
          1,
        );
        expect(
          (await UserService.getUserActivities(
            userId: 10,
          )).activities.single.replyCount,
          1,
        );
        final page2AfterEdit = await ActivityService.getActivityReplies(
          400,
          page: 2,
        );
        expect(page2AfterEdit.total, 1);
        expect(page2AfterEdit.replies.single.textMarkdown, 'Second edited');

        ActivityService.saveActivityReplyOverride =
            ({
              required activityId,
              required text,
              int? replyId,
              required token,
            }) async => const ActivityReply(
              id: 3,
              userId: 10,
              activityId: 400,
              text: '<p>Third</p>',
              textMarkdown: 'Third',
            );

        await ActivityService.saveActivityReply(activityId: 400, text: 'Third');

        expect((await ActivityService.getActivityById(400)).replyCount, 2);
        expect(
          (await ActivityService.getActivityFeed(
            scope: ActivityFeedScope.following,
          )).activities.single.replyCount,
          2,
        );
        expect(
          (await UserService.getUserActivities(
            userId: 10,
          )).activities.single.replyCount,
          2,
        );
        expect(
          (await DiscoveryService.getCachedHomeDiscovery(
            viewerId: 10,
            now: now,
          ))!.value.stories.single.replyCount,
          2,
        );
        final page1AfterCreate = await ActivityService.getActivityReplies(400);
        expect(page1AfterCreate.total, 2);
        expect(page1AfterCreate.replies.map((r) => r.id), [1, 3]);

        ActivityService.deleteActivityReplyOverride =
            ({required replyId, required token}) async => true;

        final deletedReply = await ActivityService.deleteActivityReply(
          activityId: 400,
          replyId: 3,
        );
        expect(deletedReply, isTrue);

        expect((await ActivityService.getActivityById(400)).replyCount, 1);
        expect(
          (await ActivityService.getActivityFeed(
            scope: ActivityFeedScope.following,
          )).activities.single.replyCount,
          1,
        );
        expect(
          (await UserService.getUserActivities(
            userId: 10,
          )).activities.single.replyCount,
          1,
        );
        expect(
          (await DiscoveryService.getCachedHomeDiscovery(
            viewerId: 10,
            now: now,
          ))!.value.stories.single.replyCount,
          1,
        );
        final page1AfterDelete = await ActivityService.getActivityReplies(400);
        expect(page1AfterDelete.total, 1);
        expect(page1AfterDelete.replies.map((r) => r.id), [1]);
      },
    );

    test(
      'deleteActivity removes entry from all caches and respects false',
      () async {
        const target = UserActivity(
          id: 500,
          type: 'ANIME_LIST',
          status: 'completed',
          user: viewer,
        );
        ActivityService.fetchActivityByIdOverride =
            ({required activityId, required token}) async => target;
        ActivityService.fetchActivityRepliesOverride =
            ({
              required activityId,
              required page,
              required perPage,
              required token,
            }) async => const ActivityRepliesPage(
              pageInfo: PageInfo(hasNextPage: false, currentPage: 1),
              total: 1,
              replies: [
                ActivityReply(
                  id: 50,
                  userId: 10,
                  activityId: 500,
                  text: 'nice',
                ),
              ],
            );
        ActivityService.fetchActivityFeedOverride =
            ({
              required isFollowing,
              required hasReplies,
              required typeIn,
              required page,
              required perPage,
              required token,
            }) async => const UserActivityPage(
              pageInfo: PageInfo(hasNextPage: false, currentPage: 1),
              activities: [target],
            );
        UserService.fetchUserActivitiesOverride =
            ({
              required userId,
              required page,
              required perPage,
              required typeIn,
              required token,
            }) async => const UserActivityPage(
              pageInfo: PageInfo(hasNextPage: false, currentPage: 1),
              activities: [target],
            );

        await ActivityService.getActivityById(500);
        await ActivityService.getActivityReplies(500);
        await ActivityService.getActivityFeed(
          scope: ActivityFeedScope.following,
        );
        await UserService.getUserActivities(userId: 10);

        final now = DateTime.now().toUtc();
        await CacheStore.instance.writeProto(
          CacheNamespace.discovery,
          _currentHomeKey(10, now),
          pb_api.GetHomeDiscoveryResponse(stories: [target.toProto()]),
        );

        ActivityService.deleteActivityOverride =
            ({required activityId, required token}) async => false;
        expect(await ActivityService.deleteActivity(500), isFalse);
        expect(
          (await ActivityService.getActivityFeed(
            scope: ActivityFeedScope.following,
          )).activities,
          hasLength(1),
        );

        ActivityService.deleteActivityOverride =
            ({required activityId, required token}) async => true;
        expect(await ActivityService.deleteActivity(500), isTrue);

        expect(
          await CacheStore.instance.readRaw(
            CacheNamespace.activityDetail,
            'v2:500',
          ),
          isNull,
        );
        expect(
          await CacheStore.instance.readRaw(
            CacheNamespace.activityReplies,
            'v2:500:1:25',
          ),
          isNull,
        );
        expect(
          (await ActivityService.getActivityFeed(
            scope: ActivityFeedScope.following,
          )).activities,
          isEmpty,
        );
        expect(
          (await UserService.getUserActivities(userId: 10)).activities,
          isEmpty,
        );
        expect(
          (await DiscoveryService.getCachedHomeDiscovery(
            viewerId: 10,
            now: now,
          ))!.value.stories,
          isEmpty,
        );

        await CacheStore.instance.clearAll();
        expect(
          await CacheStore.instance.readRaw(
            CacheNamespace.activities,
            'v2:10:1:25:',
          ),
          isNull,
        );
      },
    );
  });
}

String _currentHomeKey(int viewerId, DateTime targetNow) {
  final current = SeasonUtils.currentSeason(targetNow);
  final next = SeasonUtils.nextSeason(targetNow);
  final oneYearAgo = DateTime.utc(
    targetNow.year - 1,
    targetNow.month,
    targetNow.day,
  );
  final mangaEndDateGreater =
      oneYearAgo.year * 10000 + oneYearAgo.month * 100 + oneYearAgo.day;
  return 'v6:$viewerId:${current.season.apiValue}:${current.year}:'
      '${next.season.apiValue}:${next.year}:${targetNow.year}:$mangaEndDateGreater';
}

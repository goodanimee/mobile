import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:goodanime/proto/api.pb.dart' as pb_api;
import 'package:goodanime/services/activity_service.dart';
import 'package:goodanime/services/app_settings_service.dart';
import 'package:goodanime/services/cache/cache.dart';
import 'package:goodanime/services/discovery_service.dart';
import 'package:goodanime/services/user_service.dart';
import 'package:goodanime/utils/anilist_url_parser.dart';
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
    AppSettingsService.resetForTesting();
    ActivityService.resetForTesting();
    UserService.resetForTesting();
    PreviewCacheService.clearMemoryCache();
    PreviewCacheService.debugResolverOverride = null;
    PreviewCacheService.debugBatchResolverOverride = null;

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
    AppSettingsService.resetForTesting();
    ActivityService.resetForTesting();
    UserService.resetForTesting();
    PreviewCacheService.clearMemoryCache();
    PreviewCacheService.debugResolverOverride = null;
    PreviewCacheService.debugBatchResolverOverride = null;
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

        final page1UserAfterEdit = await UserService.getUserActivities(
          userId: 10,
          typeIn: UserActivityTypeFilter.all.apiTypes,
        );
        expect(page1UserAfterEdit.activities.map((a) => a.id), [200, 100, 101]);

        final page1FeedAfterEdit = await ActivityService.getActivityFeed(
          scope: ActivityFeedScope.following,
        );
        expect(page1FeedAfterEdit.activities.map((a) => a.id), [200, 100, 101]);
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

    test(
      'editing a page-2 message updates page 2 in-place without duplicating onto page 1',
      () async {
        const page1Msg = UserActivity(
          id: 601,
          type: 'MESSAGE',
          textHtml: '<p>Msg 1</p>',
          textMarkdown: 'Msg 1',
          user: viewer,
          recipient: otherUser,
        );
        const page2Msg = UserActivity(
          id: 602,
          type: 'MESSAGE',
          textHtml: '<p>Msg 2</p>',
          textMarkdown: 'Msg 2',
          user: viewer,
          recipient: otherUser,
        );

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
                  activities: [page2Msg],
                );
              }
              return const UserActivityPage(
                pageInfo: PageInfo(hasNextPage: true, currentPage: 1),
                activities: [page1Msg],
              );
            };

        await UserService.getUserActivities(
          userId: 20,
          typeIn: UserActivityTypeFilter.messages.apiTypes,
        );
        await UserService.getUserActivities(
          userId: 20,
          page: 2,
          typeIn: UserActivityTypeFilter.messages.apiTypes,
        );

        final edited = page2Msg.copyWith(
          textHtml: '<p>Msg 2 edited</p>',
          textMarkdown: 'Msg 2 edited',
        );
        ActivityService.saveMessageActivityOverride =
            ({
              int? id,
              required recipientId,
              required message,
              required isPrivate,
              required token,
            }) async => edited;

        await ActivityService.saveMessageActivity(
          id: 602,
          recipientId: 20,
          message: 'Msg 2 edited',
        );

        final p1 = await UserService.getUserActivities(
          userId: 20,
          typeIn: UserActivityTypeFilter.messages.apiTypes,
        );
        final p2 = await UserService.getUserActivities(
          userId: 20,
          page: 2,
          typeIn: UserActivityTypeFilter.messages.apiTypes,
        );
        expect(p1.activities.map((a) => a.id), [601]);
        expect(p2.activities.map((a) => a.id), [602]);
        expect(p2.activities.single.textMarkdown, 'Msg 2 edited');
      },
    );

    test(
      'cold-start L2 patching updates and deletes page-1 disk caches without prior fetches',
      () async {
        const existing = UserActivity(
          id: 700,
          type: 'TEXT',
          textHtml: '<p>Existing</p>',
          textMarkdown: 'Existing',
          user: viewer,
        );
        const page = UserActivityPage(
          pageInfo: PageInfo(hasNextPage: false, currentPage: 1),
          activities: [existing],
        );

        await CacheStore.instance.writeProto(
          CacheNamespace.activities,
          'v2:10:1:25:',
          page.toProto(),
        );
        await CacheStore.instance.writeProto(
          CacheNamespace.activities,
          'v2:10:1:25:TEXT',
          page.toProto(),
        );
        await CacheStore.instance.writeProto(
          CacheNamespace.activityFeed,
          'v2:following:10:all:r0:1:25',
          page.toFeedProto(),
        );
        await CacheStore.instance.writeProto(
          CacheNamespace.activityFeed,
          'v2:global:all:posts:r0:1:25',
          page.toFeedProto(),
        );
        await CacheStore.instance.flushForTesting();

        Future<void> simulateColdRestart() async {
          ActivityService.resetForTesting();
          UserService.resetForTesting();
          CacheStore.instance.resetForTesting();
          CacheStore.instance.setCacheDirectoryForTesting(tempDir);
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
        }

        await simulateColdRestart();

        const created = UserActivity(
          id: 701,
          type: 'TEXT',
          textHtml: '<p>Cold post</p>',
          textMarkdown: 'Cold post',
          user: viewer,
        );
        ActivityService.saveTextActivityOverride =
            ({int? id, required text, required token}) async => created;
        await ActivityService.saveTextActivity(text: 'Cold post');

        final userAllAfterCreate = await CacheStore.instance.readProto(
          CacheNamespace.activities,
          'v2:10:1:25:',
          pb_api.GetUserActivitiesResponse.fromBuffer,
        );
        final userPostsAfterCreate = await CacheStore.instance.readProto(
          CacheNamespace.activities,
          'v2:10:1:25:TEXT',
          pb_api.GetUserActivitiesResponse.fromBuffer,
        );
        final feedFollowingAfterCreate = await CacheStore.instance.readProto(
          CacheNamespace.activityFeed,
          'v2:following:10:all:r0:1:25',
          pb_api.GetActivityFeedResponse.fromBuffer,
        );
        final feedGlobalAfterCreate = await CacheStore.instance.readProto(
          CacheNamespace.activityFeed,
          'v2:global:all:posts:r0:1:25',
          pb_api.GetActivityFeedResponse.fromBuffer,
        );

        expect(
          UserActivityPage.fromProto(
            userAllAfterCreate!.value,
          ).activities.map((a) => a.id),
          [701, 700],
        );
        expect(
          UserActivityPage.fromProto(
            userPostsAfterCreate!.value,
          ).activities.map((a) => a.id),
          [701, 700],
        );
        expect(
          UserActivityPage.fromFeedProto(
            feedFollowingAfterCreate!.value,
          ).activities.map((a) => a.id),
          [701, 700],
        );
        expect(
          UserActivityPage.fromFeedProto(
            feedGlobalAfterCreate!.value,
          ).activities.map((a) => a.id),
          [701, 700],
        );
        await CacheStore.instance.flushForTesting();

        await simulateColdRestart();

        ActivityService.deleteActivityOverride =
            ({required activityId, required token}) async => true;
        expect(await ActivityService.deleteActivity(701), isTrue);

        final userAllAfterDelete = await CacheStore.instance.readProto(
          CacheNamespace.activities,
          'v2:10:1:25:',
          pb_api.GetUserActivitiesResponse.fromBuffer,
        );
        final userPostsAfterDelete = await CacheStore.instance.readProto(
          CacheNamespace.activities,
          'v2:10:1:25:TEXT',
          pb_api.GetUserActivitiesResponse.fromBuffer,
        );
        final feedFollowingAfterDelete = await CacheStore.instance.readProto(
          CacheNamespace.activityFeed,
          'v2:following:10:all:r0:1:25',
          pb_api.GetActivityFeedResponse.fromBuffer,
        );
        final feedGlobalAfterDelete = await CacheStore.instance.readProto(
          CacheNamespace.activityFeed,
          'v2:global:all:posts:r0:1:25',
          pb_api.GetActivityFeedResponse.fromBuffer,
        );

        expect(
          UserActivityPage.fromProto(
            userAllAfterDelete!.value,
          ).activities.map((a) => a.id),
          [700],
        );
        expect(
          UserActivityPage.fromProto(
            userPostsAfterDelete!.value,
          ).activities.map((a) => a.id),
          [700],
        );
        expect(
          UserActivityPage.fromFeedProto(
            feedFollowingAfterDelete!.value,
          ).activities.map((a) => a.id),
          [700],
        );
        expect(
          UserActivityPage.fromFeedProto(
            feedGlobalAfterDelete!.value,
          ).activities.map((a) => a.id),
          [700],
        );
      },
    );

    test(
      'updatedActivityStream emits isCreate true on create and false on edit',
      () async {
        final events = <ActivityUpdateEvent>[];
        final sub = ActivityService.updatedActivityStream.listen(events.add);
        addTearDown(sub.cancel);

        ActivityService.saveTextActivityOverride =
            ({int? id, required text, required token}) async => UserActivity(
              id: id ?? 800,
              type: 'TEXT',
              textMarkdown: text,
              user: viewer,
            );
        ActivityService.saveMessageActivityOverride =
            ({
              int? id,
              required recipientId,
              required message,
              required isPrivate,
              required token,
            }) async => UserActivity(
              id: id ?? 801,
              type: 'MESSAGE',
              textMarkdown: message,
              isPrivate: isPrivate,
              user: viewer,
              recipient: otherUser,
            );

        await ActivityService.saveTextActivity(text: 'Created text');
        await ActivityService.saveTextActivity(id: 800, text: 'Edited text');
        await ActivityService.saveMessageActivity(
          recipientId: 20,
          message: 'Created message',
        );
        await ActivityService.saveMessageActivity(
          id: 801,
          recipientId: 20,
          message: 'Edited message',
        );

        await Future<void>.delayed(Duration.zero);
        expect(events, hasLength(4));
        expect(events[0].activity.id, 800);
        expect(events[0].isCreate, isTrue);
        expect(events[1].activity.id, 800);
        expect(events[1].isCreate, isFalse);
        expect(events[2].activity.id, 801);
        expect(events[2].isCreate, isTrue);
        expect(events[3].activity.id, 801);
        expect(events[3].isCreate, isFalse);
      },
    );

    test(
      'PreviewCacheService.seedPreview serves L1 synchronously and L2 after L1 clear without batch lookup',
      () async {
        var batchCalls = 0;
        PreviewCacheService.debugBatchResolverOverride = (targets) async {
          batchCalls++;
          return const <AnilistRouteTarget, AnilistLinkPreview>{};
        };

        const media = MediaMin(
          id: 21,
          type: 'ANIME',
          title: Title(
            english: 'One Piece',
            native: 'ONE PIECE',
            romaji: 'One Piece',
            userPreferred: 'One Piece',
          ),
          averageScore: 88,
          coverImage: CoverImage(
            medium: '',
            large: '',
            extraLarge: '',
            color: '',
          ),
          episodes: 1100,
          chapters: 0,
          volumes: 0,
          format: 'TV',
          isAdult: false,
          isFavourite: false,
          siteUrl: 'https://anilist.co/anime/21',
        );
        const target = AnilistRouteTarget(
          type: AnilistEntityType.anime,
          id: 21,
        );

        await PreviewCacheService.seedPreview(
          target,
          const AnilistMediaPreview(media),
        );

        final l1 = PreviewCacheService.getCachedMemory(target);
        expect(l1, isA<AnilistMediaPreview>());
        expect((l1! as AnilistMediaPreview).media.id, 21);

        final resolvedFromL1 = await PreviewCacheService.resolve(target);
        expect(resolvedFromL1, isA<AnilistMediaPreview>());
        expect(batchCalls, 0);

        PreviewCacheService.clearMemoryCache();
        expect(PreviewCacheService.getCachedMemory(target), isNull);

        final resolvedFromL2 = await PreviewCacheService.resolve(target);
        expect(resolvedFromL2, isA<AnilistMediaPreview>());
        expect((resolvedFromL2! as AnilistMediaPreview).media.id, 21);
        expect(
          PreviewCacheService.getCachedMemory(target),
          isA<AnilistMediaPreview>(),
        );
        expect(batchCalls, 0);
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
  return 'v7:$viewerId:sfw:${current.season.apiValue}:${current.year}:'
      '${next.season.apiValue}:${next.year}:${targetNow.year}:$mangaEndDateGreater';
}

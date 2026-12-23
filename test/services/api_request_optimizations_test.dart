import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/models/notification/app_notification.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:goodanime/proto/api.pb.dart' as pb_api;
import 'package:goodanime/proto/media.pb.dart' as pb_media;
import 'package:goodanime/proto/media_activity.pb.dart' as pb_act;
import 'package:goodanime/proto/media_character.pb.dart' as pb_char;
import 'package:goodanime/proto/media_min.pb.dart' as pb_min;
import 'package:goodanime/proto/media_review.pb.dart' as pb_review;
import 'package:goodanime/proto/media_staff.pb.dart' as pb_staff;
import 'package:goodanime/proto/media_studio.pb.dart' as pb_studio;
import 'package:goodanime/proto/user.pb.dart' as pb_user;
import 'package:goodanime/services/activity_service.dart';
import 'package:goodanime/services/auth_service.dart';
import 'package:goodanime/services/cache/cache.dart';
import 'package:goodanime/services/media_service.dart';
import 'package:goodanime/services/notification_poll_service.dart';
import 'package:goodanime/services/notification_service.dart';
import 'package:goodanime/services/search_service.dart';
import 'package:goodanime/services/user_service.dart';
import 'package:goodanime/utils/anilist_url_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';

NotificationPage _samplePage(int page, List<int> ids) => NotificationPage(
  pageInfo: PageInfo(currentPage: page, hasNextPage: page == 1),
  items: [
    for (final id in ids)
      AppNotification(
        id: id,
        type: 'AIRING',
        createdAt: 1700000000,
        episode: id,
        contexts: const ['Episode ', ' of '],
        context: 'Notification $id',
      ),
  ],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late DateTime fakeNow;

  setUp(() async {
    fakeNow = DateTime.utc(2026, 12, 23, 12);
    SharedPreferences.setMockInitialValues(<String, Object>{});
    CacheStore.instance.resetForTesting();
    CacheStore.instance.disableDiskForTesting = true;
    CacheStore.instance.clock = () => fakeNow;
    NotificationService.resetForTesting();
    NotificationService.clock = () => fakeNow;
    NotificationPollService.resetForTesting();
    NotificationPollService.clock = () => fakeNow;
    RateLimitGuard.resetForTesting();
    RateLimitGuard.remainingQuotaProvider = () => 90;
    UserService.resetForTesting();
    MediaService.resetForTesting();
    ActivityService.resetForTesting();
    PreviewCacheService.clearMemoryCache();
    PreviewCacheService.debugResolverOverride = null;
    PreviewCacheService.debugBatchResolverOverride = null;
    await AuthService.saveToken('test-token', expiresInSeconds: 3600);
  });

  tearDown(() {
    CacheStore.instance.resetForTesting();
    NotificationService.resetForTesting();
    NotificationPollService.resetForTesting();
    RateLimitGuard.resetForTesting();
    UserService.resetForTesting();
    MediaService.resetForTesting();
    ActivityService.resetForTesting();
    PreviewCacheService.clearMemoryCache();
    PreviewCacheService.debugResolverOverride = null;
    PreviewCacheService.debugBatchResolverOverride = null;
  });

  test(
    'concurrent refreshUnreadCount(force: true) calls coalesce via singleflight',
    () async {
      final completer = Completer<int>();
      var calls = 0;
      NotificationService.fetchUnreadCountOverride = ({required token}) {
        calls++;
        return completer.future;
      };

      final f1 = NotificationService.refreshUnreadCount(force: true);
      final f2 = NotificationService.refreshUnreadCount(force: true);
      final f3 = NotificationService.refreshUnreadCount(force: true);
      await Future<void>.delayed(Duration.zero);
      expect(calls, 1);

      completer.complete(4);
      final results = await Future.wait([f1, f2, f3]);
      expect(results, [4, 4, 4]);
      expect(NotificationService.unreadCount.value, 4);
      expect(NotificationService.hasRecentUnreadSync, isTrue);
    },
  );

  test(
    'getNotifications(page: 2) caches via SwrCache and avoids refetch within TTL',
    () async {
      var calls = 0;
      NotificationService.fetchNotificationsOverride =
          ({
            required page,
            required perPage,
            required typeIn,
            required resetNotificationCount,
            required token,
          }) async {
            calls++;
            expect(page, 2);
            expect(resetNotificationCount, isFalse);
            return _samplePage(2, const [20, 19]);
          };

      final first = await NotificationService.getNotifications(
        category: NotificationCategory.all,
        page: 2,
      );
      expect(first.items.map((e) => e.id).toList(), [20, 19]);
      expect(calls, 1);

      final second = await NotificationService.getNotifications(
        category: NotificationCategory.all,
        page: 2,
      );
      expect(second.items.map((e) => e.id).toList(), [20, 19]);
      expect(calls, 1);
    },
  );

  test(
    'checkNowForeground skips fetch when unreadCount is 0, recently synced, and watermark seeded',
    () async {
      var fetchCalls = 0;
      NotificationPollService.fetchLatestOverride =
          ({
            required page,
            required perPage,
            required typeIn,
            required resetNotificationCount,
            required token,
          }) async {
            fetchCalls++;
            return _samplePage(1, const [100]);
          };

      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(
        NotificationPollService.lastSeenNotificationIdPrefKey,
        99,
      );
      NotificationService.seedUnreadCount(0, fromFreshNetwork: true);

      final skipped = await NotificationPollService.checkNowForeground();
      expect(skipped, isEmpty);
      expect(fetchCalls, 0);

      final forced = await NotificationPollService.checkNowForeground(
        force: true,
      );
      expect(forced.map((e) => e.id).toList(), [100]);
      expect(fetchCalls, 1);

      await prefs.setInt(
        NotificationPollService.lastSeenNotificationIdPrefKey,
        100,
      );
      await prefs.remove(NotificationPollService.lastNotificationPollMsPrefKey);
      NotificationService.seedUnreadCount(2, fromFreshNetwork: true);
      await NotificationPollService.checkNowForeground();
      expect(fetchCalls, 2);

      await prefs.remove(NotificationPollService.lastSeenNotificationIdPrefKey);
      await prefs.remove(NotificationPollService.lastNotificationPollMsPrefKey);
      NotificationService.seedUnreadCount(0, fromFreshNetwork: true);
      await NotificationPollService.checkNowForeground();
      expect(fetchCalls, 3);
    },
  );

  test(
    'getUserProfile shares username and id aliases without duplicate fetches',
    () async {
      var calls = 0;
      UserService.fetchUserProfileOverride =
          ({userId, username, required token}) async {
            calls++;
            return const UserProfile(id: 77, name: 'Alice');
          };

      final byId = await UserService.getUserProfile(userId: 77);
      expect(byId?.id, 77);
      expect(calls, 1);

      final byName = await UserService.getUserProfile(username: 'alice');
      expect(byName?.id, 77);
      expect(calls, 1);

      UserService.resetForTesting();
      CacheStore.instance.resetForTesting();
      CacheStore.instance.disableDiskForTesting = true;
      CacheStore.instance.clock = () => fakeNow;

      var calls2 = 0;
      UserService.fetchUserProfileOverride =
          ({userId, username, required token}) async {
            calls2++;
            return const UserProfile(id: 88, name: 'Bob');
          };

      final fetchedByName = await UserService.getUserProfile(username: 'Bob');
      expect(fetchedByName?.id, 88);
      expect(calls2, 1);

      final cachedById = await UserService.getUserProfile(userId: 88);
      expect(cachedById?.name, 'Bob');
      expect(calls2, 1);
    },
  );

  test(
    'PreviewCacheService reuses domain caches without invoking remote batch',
    () async {
      var batchCalls = 0;
      PreviewCacheService.debugBatchResolverOverride = (targets) async {
        batchCalls++;
        return const {};
      };

      await CacheStore.instance.writeProto(
        CacheNamespace.mediaDetails,
        'v1:555',
        pb_media.Media(
          base: pb_min.MediaMin(
            id: 555,
            title: pb_min.Title(romaji: 'Cached Show'),
          ),
        ),
      );
      await CacheStore.instance.writeProto(
        CacheNamespace.userProfile,
        'v1:id:77',
        const UserProfile(id: 77, name: 'Alice').toProto(),
      );

      final mediaPreview = await PreviewCacheService.resolve(
        const AnilistRouteTarget(type: AnilistEntityType.anime, id: 555),
      );
      final userPreview = await PreviewCacheService.resolve(
        const AnilistRouteTarget(type: AnilistEntityType.user, id: 77),
      );

      expect(mediaPreview, isA<AnilistMediaPreview>());
      expect((mediaPreview as AnilistMediaPreview).media.id, 555);
      expect(userPreview, isA<AnilistUserPreview>());
      expect((userPreview as AnilistUserPreview).profile.name, 'Alice');
      expect(PreviewCacheService.cachedUserIdForUsername('alice'), 77);
      expect(batchCalls, 0);
    },
  );

  test(
    'PreviewCacheService batches targets queued within 60ms into one call',
    () async {
      var batchCalls = 0;
      final batchedTargets = <AnilistRouteTarget>[];
      PreviewCacheService.debugBatchResolverOverride = (targets) async {
        batchCalls++;
        batchedTargets.addAll(targets);
        return {
          for (final t in targets)
            t: AnilistMediaPreview(
              MediaMin.fromProto(
                pb_min.MediaMin(
                  id: t.id!,
                  title: pb_min.Title(romaji: 'Show ${t.id}'),
                ),
              ),
            ),
        };
      };

      const t1 = AnilistRouteTarget(type: AnilistEntityType.anime, id: 101);
      const t2 = AnilistRouteTarget(type: AnilistEntityType.anime, id: 102);

      final f1 = PreviewCacheService.resolve(t1);
      await Future<void>.delayed(const Duration(milliseconds: 25));
      final f2 = PreviewCacheService.resolve(t2);

      final results = await Future.wait([f1, f2]);
      expect(batchCalls, 1);
      expect(batchedTargets, containsAll([t1, t2]));
      expect((results[0] as AnilistMediaPreview).media.id, 101);
      expect((results[1] as AnilistMediaPreview).media.id, 102);
    },
  );

  test(
    'SearchService.cacheKeyForRequest normalizes case, whitespace, and list order',
    () {
      final reqA = pb_api.FetchMediaSearchRequest(
        query: '  Cowboy Bebop  ',
        genreIn: ['Sci-Fi', 'Action'],
        genreNotIn: ['Horror', 'Ecchi'],
        formatIn: ['TV', 'MOVIE'],
        tagIn: ['Space', 'Bounty Hunters'],
        sort: ['SCORE_DESC', 'POPULARITY_DESC'],
      );
      final reqB = pb_api.FetchMediaSearchRequest(
        query: 'cowboy bebop',
        genreIn: ['Action', 'Sci-Fi'],
        genreNotIn: ['Ecchi', 'Horror'],
        formatIn: ['MOVIE', 'TV'],
        tagIn: ['Bounty Hunters', 'Space'],
        sort: ['POPULARITY_DESC', 'SCORE_DESC'],
      );

      final keyA = SearchService.cacheKeyForRequest('media', reqA);
      final keyB = SearchService.cacheKeyForRequest('media', reqB);
      expect(keyA, keyB);
      expect(reqA.query, '  Cowboy Bebop  ');
      expect(reqA.genreIn, ['Sci-Fi', 'Action']);

      final emptyA = pb_api.FetchUserSearchRequest(query: '   ');
      final emptyB = pb_api.FetchUserSearchRequest();
      expect(
        SearchService.cacheKeyForRequest('users', emptyA),
        SearchService.cacheKeyForRequest('users', emptyB),
      );
    },
  );

  test(
    'MediaService.rateReview patches cached mediaDetails review vote fields',
    () async {
      await CacheStore.instance.writeProto(
        CacheNamespace.mediaDetails,
        'v1:42',
        pb_media.Media(
          base: pb_min.MediaMin(
            id: 42,
            title: pb_min.Title(romaji: 'Test Show'),
          ),
          reviews: pb_review.ReviewConnection(
            nodes: [
              pb_review.ReviewNode(
                id: 900,
                rating: 10,
                ratingAmount: 12,
                userRating: pb_review
                    .ReviewUserRating
                    .REVIEW_USER_RATING_NO_VOTE_UNSPECIFIED,
              ),
            ],
          ),
        ),
      );
      MediaService.rateReviewOverride = (reviewId, rating, token) async {
        return ReviewNode(
          id: reviewId,
          score: 85,
          rating: 11,
          ratingAmount: 13,
          summary: 'Great',
          userRating: rating,
          body: 'Full body',
        );
      };

      await MediaService.rateReview(900, ReviewUserRating.upVote, mediaId: 42);

      final cached = await CacheStore.instance.readProto(
        CacheNamespace.mediaDetails,
        'v1:42',
        pb_media.Media.fromBuffer,
      );
      expect(cached, isNotNull);
      final node = cached!.value.reviews.nodes.single;
      expect(node.rating, 11);
      expect(node.ratingAmount, 13);
      expect(
        node.userRating,
        pb_review.ReviewUserRating.REVIEW_USER_RATING_UP_VOTE,
      );
    },
  );

  test(
    'ActivityService.patchCachedActivityLike patches tracked media activity cache',
    () async {
      const key = 'v1:media_act:42:1';
      ActivityService.trackMediaActivityCacheKey(key);
      await CacheStore.instance.writeProto(
        CacheNamespace.activities,
        key,
        pb_api.FetchMediaActivitiesResponse(
          activities: [
            pb_act.ListActivity(id: 501, isLiked: false, likeCount: 2),
            pb_act.ListActivity(id: 502, isLiked: false, likeCount: 0),
          ],
        ),
      );

      await ActivityService.patchCachedActivityLike(501, const [
        7,
        8,
        9,
      ], viewerId: 7);

      final cached = await CacheStore.instance.readProto(
        CacheNamespace.activities,
        key,
        pb_api.FetchMediaActivitiesResponse.fromBuffer,
      );
      expect(cached, isNotNull);
      final target = cached!.value.activities.firstWhere((a) => a.id == 501);
      final other = cached.value.activities.firstWhere((a) => a.id == 502);
      expect(target.isLiked, isTrue);
      expect(target.likeCount, 3);
      expect(other.isLiked, isFalse);
      expect(other.likeCount, 0);
    },
  );

  test(
    'UserService.removeFromCachedViewerFavourites removes unfavourited entries',
    () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('cached_viewer_id', 77);
      await CacheStore.instance.writeProto(
        CacheNamespace.viewer,
        'v1:viewer',
        const Viewer(
          id: 77,
          name: 'Alice',
          avatarMedium: '',
          createdAt: 0,
        ).toProto(),
      );

      const favKey = 'v1:77:all:1:25';
      await CacheStore.instance.writeProto(
        CacheNamespace.userFavourites,
        favKey,
        pb_user.UserFavourites(
          anime: pb_user.FavouriteMediaConnection(
            total: 2,
            nodes: [pb_min.MediaMin(id: 10), pb_min.MediaMin(id: 20)],
          ),
          characters: pb_user.FavouriteCharacterConnection(
            total: 2,
            nodes: [pb_char.Character(id: 30), pb_char.Character(id: 40)],
          ),
          staff: pb_user.FavouriteStaffConnection(
            total: 2,
            nodes: [pb_staff.Staff(id: 50), pb_staff.Staff(id: 60)],
          ),
          studios: pb_user.FavouriteStudioConnection(
            total: 2,
            nodes: [pb_studio.Studio(id: 70), pb_studio.Studio(id: 80)],
          ),
        ),
      );

      await UserService.removeFromCachedViewerFavourites(
        animeId: 10,
        characterId: 40,
        staffId: 50,
        studioId: 80,
      );

      final cached = await CacheStore.instance.readProto(
        CacheNamespace.userFavourites,
        favKey,
        pb_user.UserFavourites.fromBuffer,
      );
      expect(cached, isNotNull);
      expect(cached!.value.anime.total, 1);
      expect(cached.value.anime.nodes.map((n) => n.id).toList(), [20]);
      expect(cached.value.characters.total, 1);
      expect(cached.value.characters.nodes.map((n) => n.id).toList(), [30]);
      expect(cached.value.staff.total, 1);
      expect(cached.value.staff.nodes.map((n) => n.id).toList(), [60]);
      expect(cached.value.studios.total, 1);
      expect(cached.value.studios.nodes.map((n) => n.id).toList(), [70]);
    },
  );

  test(
    'getNotifications(page: 2, forceRefresh: true) coalesces, writes cache, and isolates non-default perPage',
    () async {
      final completer = Completer<NotificationPage>();
      var calls = 0;
      NotificationService.fetchNotificationsOverride =
          ({
            required page,
            required perPage,
            required typeIn,
            required resetNotificationCount,
            required token,
          }) {
            calls++;
            if (perPage == 25) return completer.future;
            return Future<NotificationPage>.value(
              _samplePage(page, const [301]),
            );
          };

      final f1 = NotificationService.getNotifications(
        category: NotificationCategory.all,
        page: 2,
        forceRefresh: true,
      );
      final f2 = NotificationService.getNotifications(
        category: NotificationCategory.all,
        page: 2,
        forceRefresh: true,
      );
      await Future<void>.delayed(Duration.zero);
      expect(calls, 1);
      completer.complete(_samplePage(2, const [201, 200]));
      await Future.wait([f1, f2]);

      final cached = await NotificationService.getNotifications(
        category: NotificationCategory.all,
        page: 2,
      );
      expect(cached.items.map((e) => e.id).toList(), [201, 200]);
      expect(calls, 1);

      final customPerPage = await NotificationService.getNotifications(
        category: NotificationCategory.all,
        page: 2,
        perPage: 10,
      );
      expect(customPerPage.items.map((e) => e.id).toList(), [301]);
      expect(calls, 2);
    },
  );

  test(
    'getUserProfile does not mirror stale L2 username hit into v1:id key',
    () async {
      await CacheStore.instance.writeProto(
        CacheNamespace.userProfile,
        'v1:name:staleuser',
        const UserProfile(id: 99, name: 'StaleUser').toProto(),
        now: fakeNow.subtract(const Duration(hours: 2)),
      );
      final completer = Completer<UserProfile>();
      UserService.fetchUserProfileOverride =
          ({userId, username, required token}) => completer.future;

      final staleResult = await UserService.getUserProfile(
        username: 'StaleUser',
      );
      expect(staleResult?.id, 99);

      final mirroredBeforeRefresh = await CacheStore.instance.readProto(
        CacheNamespace.userProfile,
        'v1:id:99',
        pb_user.UserProfile.fromBuffer,
      );
      expect(mirroredBeforeRefresh, isNull);

      completer.complete(const UserProfile(id: 99, name: 'StaleUser'));
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      final mirroredAfterRefresh = await CacheStore.instance.readProto(
        CacheNamespace.userProfile,
        'v1:id:99',
        pb_user.UserProfile.fromBuffer,
      );
      expect(mirroredAfterRefresh, isNotNull);
    },
  );
}

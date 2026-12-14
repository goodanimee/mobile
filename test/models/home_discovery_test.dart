import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/discovery/discovery.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/proto/api.pb.dart' as pb;
import 'package:goodanime/proto/common.pb.dart' as pb_common;
import 'package:goodanime/proto/media_min.pb.dart' as pb_media;

void main() {
  MediaMin buildMedia(int id, String title, {bool isAdult = false}) {
    return MediaMin(
      id: id,
      type: 'ANIME',
      title: Title(
        english: title,
        native: title,
        romaji: title,
        userPreferred: title,
      ),
      averageScore: 85,
      coverImage: const CoverImage(
        medium: 'https://img.com/med.jpg',
        large: 'https://img.com/lg.jpg',
        extraLarge: 'https://img.com/xl.jpg',
        color: '#4488ff',
      ),
      episodes: 12,
      chapters: 0,
      volumes: 0,
      format: 'TV',
      isAdult: isAdult,
      isFavourite: false,
      siteUrl: 'https://anilist.co/anime/$id',
      startYear: 2026,
    );
  }

  group('UserStoryGroup.groupActivities', () {
    const userAlice = UserActivityAuthor(id: 1, name: 'alice');
    const userBob = UserActivityAuthor(id: 2, name: 'bob');
    const userCara = UserActivityAuthor(id: 3, name: 'cara');
    final frieren = buildMedia(101, 'Frieren');
    final dandadan = buildMedia(102, 'Dandadan');

    test(
      'filters non-list activities, orders stories oldest-to-newest, and sorts unseen groups first',
      () {
        final raw = <UserActivity>[
          UserActivity(
            id: 50,
            type: 'TEXT',
            createdAt: 2000,
            textHtml: '<p>Status post</p>',
            user: userAlice,
          ),
          UserActivity(
            id: 12,
            type: 'ANIME_LIST',
            createdAt: 1500,
            status: 'watched episode',
            progress: '2',
            user: userAlice,
            media: frieren,
          ),
          UserActivity(
            id: 10,
            type: 'ANIME_LIST',
            createdAt: 1200,
            status: 'watched episode',
            progress: '1',
            user: userAlice,
            media: frieren,
          ),
          UserActivity(
            id: 25,
            type: 'ANIME_LIST',
            createdAt: 1800,
            status: 'watched episode',
            progress: '5',
            user: userBob,
            media: dandadan,
          ),
          UserActivity(
            id: 30,
            type: 'ANIME_LIST',
            createdAt: 1400,
            status: 'plans to watch',
            user: userCara,
            media: dandadan,
          ),
        ];

        final seenMap = <int, int>{userBob.id: 25, userAlice.id: 10};

        final groups = UserStoryGroup.groupActivities(
          raw,
          seenMaxActivityIdByUser: seenMap,
        );

        expect(groups.map((g) => g.user.id).toList(), [
          userAlice.id,
          userCara.id,
          userBob.id,
        ]);

        final aliceGroup = groups[0];
        expect(aliceGroup.stories.map((s) => s.id).toList(), [10, 12]);
        expect(aliceGroup.latestCreatedAt, 1500);
        expect(aliceGroup.latestActivityId, 12);
        expect(aliceGroup.hasUnseen(seenMap), isTrue);
        expect(aliceGroup.firstUnseenIndex(seenMap), 1);

        final caraGroup = groups[1];
        expect(caraGroup.hasUnseen(seenMap), isTrue);
        expect(caraGroup.firstUnseenIndex(seenMap), 0);

        final bobGroup = groups[2];
        expect(bobGroup.hasUnseen(seenMap), isFalse);
        expect(bobGroup.firstUnseenIndex(seenMap), 0);
      },
    );

    test(
      'deduplicates by activity id and collapses consecutive identical status/progress per user',
      () {
        final raw = <UserActivity>[
          UserActivity(
            id: 100,
            type: 'ANIME_LIST',
            createdAt: 1000,
            status: 'Watched Episode',
            progress: '3',
            user: userAlice,
            media: frieren,
          ),
          UserActivity(
            id: 100,
            type: 'ANIME_LIST',
            createdAt: 1000,
            status: 'Watched Episode',
            progress: '3',
            user: userAlice,
            media: frieren,
          ),
          UserActivity(
            id: 101,
            type: 'ANIME_LIST',
            createdAt: 1050,
            status: 'watched episode',
            progress: '3',
            user: userAlice,
            media: frieren,
          ),
          UserActivity(
            id: 102,
            type: 'ANIME_LIST',
            createdAt: 1100,
            status: 'watched episode',
            progress: '4',
            user: userAlice,
            media: frieren,
          ),
        ];

        final groups = UserStoryGroup.groupActivities(raw);
        expect(groups, hasLength(1));
        expect(groups.single.stories.map((s) => s.id).toList(), [101, 102]);
      },
    );

    test('preserves adult media activities in story groups', () {
      final adultAnime = buildMedia(666, 'Adult Title', isAdult: true);
      final raw = <UserActivity>[
        UserActivity(
          id: 200,
          type: 'ANIME_LIST',
          createdAt: 1000,
          status: 'watched episode',
          progress: '1',
          user: userAlice,
          media: adultAnime,
        ),
        UserActivity(
          id: 201,
          type: 'ANIME_LIST',
          createdAt: 1050,
          status: 'watched episode',
          progress: '1',
          user: userBob,
          media: frieren,
        ),
      ];

      final groups = UserStoryGroup.groupActivities(raw);
      expect(groups.map((g) => g.user.id).toList(), [userBob.id, userAlice.id]);
      expect(groups[1].stories.single.media?.isAdult, isTrue);
    });

    test(
      'filterStoriesForMode filters unreadOnly, readOnly, and all deterministically',
      () {
        final stories = <UserActivity>[
          UserActivity(
            id: 10,
            type: 'ANIME_LIST',
            createdAt: 1000,
            status: 'watched episode',
            progress: '1',
            user: userAlice,
            media: frieren,
          ),
          UserActivity(
            id: 20,
            type: 'ANIME_LIST',
            createdAt: 1100,
            status: 'watched episode',
            progress: '2',
            user: userAlice,
            media: frieren,
          ),
          UserActivity(
            id: 30,
            type: 'ANIME_LIST',
            createdAt: 1200,
            status: 'watched episode',
            progress: '3',
            user: userAlice,
            media: dandadan,
          ),
        ];
        final seen = <int, int>{userAlice.id: 20};

        expect(
          UserStoryGroup.filterStoriesForMode(
            stories,
            userId: userAlice.id,
            seenMaxActivityIdByUser: seen,
            mode: StoryViewerFilterMode.unreadOnly,
          ).map((s) => s.id).toList(),
          [30],
        );
        expect(
          UserStoryGroup.filterStoriesForMode(
            stories,
            userId: userAlice.id,
            seenMaxActivityIdByUser: seen,
            mode: StoryViewerFilterMode.readOnly,
          ).map((s) => s.id).toList(),
          [10, 20],
        );
        expect(
          UserStoryGroup.filterStoriesForMode(
            stories,
            userId: userAlice.id,
            seenMaxActivityIdByUser: seen,
            mode: StoryViewerFilterMode.all,
          ).map((s) => s.id).toList(),
          [10, 20, 30],
        );
        expect(
          UserStoryGroup.filterStoriesForMode(
            stories,
            userId: userBob.id,
            seenMaxActivityIdByUser: seen,
            mode: StoryViewerFilterMode.readOnly,
          ).map((s) => s.id).toList(),
          [10, 20, 30],
        );
      },
    );

    test(
      'buildViewerSession separates unread and read groups and remaps initialIndex',
      () {
        const userDave = UserActivityAuthor(id: 4, name: 'dave');
        UserActivity story(int id, UserActivityAuthor user, MediaMin media) =>
            UserActivity(
              id: id,
              type: 'ANIME_LIST',
              createdAt: 1000 + id,
              status: 'watched episode',
              progress: '1',
              user: user,
              media: media,
            );

        final unreadAlice = UserStoryGroup(
          user: userAlice,
          stories: [
            story(10, userAlice, frieren),
            story(11, userAlice, dandadan),
          ],
        );
        final unreadBob = UserStoryGroup(
          user: userBob,
          stories: [story(20, userBob, frieren), story(21, userBob, dandadan)],
        );
        final readCara = UserStoryGroup(
          user: userCara,
          stories: [story(30, userCara, frieren)],
        );
        final readDave = UserStoryGroup(
          user: userDave,
          stories: [
            story(40, userDave, frieren),
            story(41, userDave, dandadan),
          ],
        );

        final allGroups = <UserStoryGroup>[
          unreadAlice,
          unreadBob,
          readCara,
          readDave,
        ];
        final seen = <int, int>{
          userAlice.id: 10,
          userBob.id: 20,
          userCara.id: 30,
          userDave.id: 41,
        };

        final unreadSession = UserStoryGroup.buildViewerSession(
          allGroups: allGroups,
          initialGroupIndex: 1,
          seenMaxActivityIdByUser: seen,
        );
        expect(unreadSession.filterMode, StoryViewerFilterMode.unreadOnly);
        expect(unreadSession.initialIndex, 1);
        expect(unreadSession.groups.map((g) => g.user.id).toList(), [
          userAlice.id,
          userBob.id,
        ]);
        expect(unreadSession.groups[0].stories.map((s) => s.id).toList(), [11]);
        expect(unreadSession.groups[1].stories.map((s) => s.id).toList(), [21]);

        final readSession = UserStoryGroup.buildViewerSession(
          allGroups: allGroups,
          initialGroupIndex: 3,
          seenMaxActivityIdByUser: seen,
        );
        expect(readSession.filterMode, StoryViewerFilterMode.readOnly);
        expect(readSession.initialIndex, 1);
        expect(readSession.groups.map((g) => g.user.id).toList(), [
          userCara.id,
          userDave.id,
        ]);
        expect(readSession.groups[0].stories.map((s) => s.id).toList(), [30]);
        expect(readSession.groups[1].stories.map((s) => s.id).toList(), [
          40,
          41,
        ]);
      },
    );
  });

  group('AiringScheduleItem & HomeDiscoveryData', () {
    final animeA = buildMedia(1, 'Anime A');
    final animeB = buildMedia(2, 'Anime B');
    final animeC = buildMedia(3, 'Anime C');

    test('roundtrips AiringScheduleItem through protobuf', () {
      final item = AiringScheduleItem(
        id: 900,
        airingAt: 1700003600,
        timeUntilAiring: 3600,
        episode: 7,
        media: animeA,
        onUserList: true,
        userListStatus: 'CURRENT',
      );

      final restored = AiringScheduleItem.fromProto(item.toProto());
      expect(restored.id, 900);
      expect(restored.airingAt, 1700003600);
      expect(restored.timeUntilAiring, 3600);
      expect(restored.episode, 7);
      expect(restored.media.id, 1);
      expect(restored.onUserList, isTrue);
      expect(restored.userListStatus, 'CURRENT');
    });

    test(
      'filters user list airing soon to 7-day window, excludes dropped/completed, deduplicates by media id, and caps at 25',
      () {
        const now = 1700000000;
        final animeD = buildMedia(4, 'Anime D');
        final animeBeyond7d = buildMedia(7, 'Anime Beyond 7d');
        final animeDropped = buildMedia(5, 'Dropped Anime');
        final animeCompleted = buildMedia(6, 'Completed Anime');

        final protoResp = pb.GetHomeDiscoveryResponse(
          airingSoon: [
            AiringScheduleItem(
              id: 1,
              airingAt: now - 10,
              timeUntilAiring: -10,
              episode: 1,
              media: animeA,
              onUserList: true,
              userListStatus: 'CURRENT',
            ).toProto(),
            AiringScheduleItem(
              id: 2,
              airingAt: now + 7200,
              timeUntilAiring: 7200,
              episode: 3,
              media: animeA,
              onUserList: true,
              userListStatus: 'CURRENT',
            ).toProto(),
            AiringScheduleItem(
              id: 3,
              airingAt: now + 3600,
              timeUntilAiring: 3600,
              episode: 2,
              media: animeA,
              onUserList: true,
              userListStatus: 'CURRENT',
            ).toProto(),
            AiringScheduleItem(
              id: 4,
              airingAt: now + 3 * 86400,
              timeUntilAiring: 3 * 86400,
              episode: 5,
              media: animeB,
              onUserList: true,
              userListStatus: 'PLANNING',
            ).toProto(),
            AiringScheduleItem(
              id: 5,
              airingAt: now + 7 * 86400,
              timeUntilAiring: 7 * 86400,
              episode: 1,
              media: animeC,
              userListStatus: 'PAUSED',
            ).toProto(),
            AiringScheduleItem(
              id: 6,
              airingAt: now + 5 * 86400,
              timeUntilAiring: 5 * 86400,
              episode: 2,
              media: animeD,
              onUserList: true,
              userListStatus: 'REPEATING',
            ).toProto(),
            AiringScheduleItem(
              id: 9,
              airingAt: now + 7 * 86400 + 1,
              timeUntilAiring: 7 * 86400 + 1,
              episode: 1,
              media: animeBeyond7d,
              onUserList: true,
              userListStatus: 'CURRENT',
            ).toProto(),
            AiringScheduleItem(
              id: 7,
              airingAt: now + 1800,
              timeUntilAiring: 1800,
              episode: 4,
              media: animeDropped,
              onUserList: true,
              userListStatus: 'DROPPED',
            ).toProto(),
            AiringScheduleItem(
              id: 8,
              airingAt: now + 1800,
              timeUntilAiring: 1800,
              episode: 12,
              media: animeCompleted,
              onUserList: true,
              userListStatus: 'COMPLETED',
            ).toProto(),
          ],
          trendingAnime: [animeA.toProto() as pb_media.MediaMin],
          trendingAnimeHasNextPage: true,
          nextSeasonAnimeHasNextPage: true,
        );

        final data = HomeDiscoveryData.fromProto(protoResp);
        expect(data.trendingAnime, hasLength(1));
        expect(data.trendingAnimeHasNextPage, isTrue);
        expect(data.nextSeasonAnimeHasNextPage, isTrue);
        expect(data.trendingMangaHasNextPage, isFalse);

        final userAiringBackendOnly = data.filterUserListAiringSoon(
          nowEpochSeconds: now,
        );
        expect(userAiringBackendOnly.map((e) => e.id).toList(), [3, 4, 6]);

        final userAiringWithLocalAndExclusion = data.filterUserListAiringSoon(
          nowEpochSeconds: now,
          localUserAnimeIds: {animeC.id, animeBeyond7d.id},
          excludedAnimeIds: {animeD.id},
        );
        expect(userAiringWithLocalAndExclusion.map((e) => e.id).toList(), [
          3,
          4,
          5,
        ]);

        final thirtyItems = List<AiringScheduleItem>.generate(30, (index) {
          final id = index + 100;
          return AiringScheduleItem(
            id: id,
            airingAt: now + (index + 1) * 3600,
            timeUntilAiring: (index + 1) * 3600,
            episode: 1,
            media: buildMedia(id, 'Series $id'),
            onUserList: true,
            userListStatus: 'CURRENT',
          );
        });
        final cappedData = HomeDiscoveryData(airingSoon: thirtyItems);
        final capped = cappedData.filterUserListAiringSoon(
          nowEpochSeconds: now,
        );
        expect(capped, hasLength(HomeDiscoveryData.maxAiringSoonItems));
        expect(capped.first.id, 100);
        expect(capped.last.id, 124);
      },
    );

    test(
      'maps DiscoverySectionPageResult from protobuf and exposes section apiValue keys',
      () {
        expect(
          DiscoveryCarouselSectionType.currentSeasonAnime.apiValue,
          'current_season_anime',
        );
        expect(
          DiscoveryCarouselSectionType.trendingAnime.apiValue,
          'trending_anime',
        );
        expect(
          DiscoveryCarouselSectionType.nextSeasonAnime.apiValue,
          'next_season_anime',
        );
        expect(
          DiscoveryCarouselSectionType.newThisYearManga.apiValue,
          'new_this_year_manga',
        );
        expect(
          DiscoveryCarouselSectionType.recentlyFinishedManga.apiValue,
          'recently_finished_manga',
        );
        expect(
          DiscoveryCarouselSectionType.trendingManga.apiValue,
          'trending_manga',
        );
        expect(
          DiscoveryCarouselSectionType.newlyAddedAnime.apiValue,
          'newly_added_anime',
        );
        expect(
          DiscoveryCarouselSectionType.newlyAddedManga.apiValue,
          'newly_added_manga',
        );

        final pageProto = pb.GetDiscoverySectionPageResponse(
          media: [
            animeA.toProto() as pb_media.MediaMin,
            animeB.toProto() as pb_media.MediaMin,
            buildMedia(999, 'Adult Entry', isAdult: true).toProto()
                as pb_media.MediaMin,
          ],
          pageInfo: pb_common.PageInfo(currentPage: 2, hasNextPage: true),
        );
        final pageResult = DiscoverySectionPageResult.fromProto(pageProto);
        expect(pageResult.currentPage, 2);
        expect(pageResult.hasNextPage, isTrue);
        expect(pageResult.items.map((m) => m.id).toList(), [1, 2]);
      },
    );

    test(
      'filters out adult media across HomeDiscoveryData.fromProto and filterUserListAiringSoon',
      () {
        const now = 1700000000;
        final adultMedia = buildMedia(888, 'Adult Series', isAdult: true);
        final protoResp = pb.GetHomeDiscoveryResponse(
          stories: [
            UserActivity(
              id: 1,
              type: 'ANIME_LIST',
              createdAt: now - 60,
              status: 'watched episode',
              progress: '1',
              user: const UserActivityAuthor(id: 10, name: 'u10'),
              media: adultMedia,
            ).toProto(),
          ],
          airingSoon: [
            AiringScheduleItem(
              id: 10,
              airingAt: now + 3600,
              timeUntilAiring: 3600,
              episode: 1,
              media: adultMedia,
              onUserList: true,
              userListStatus: 'CURRENT',
            ).toProto(),
          ],
          currentSeasonAnime: [
            animeA.toProto() as pb_media.MediaMin,
            adultMedia.toProto() as pb_media.MediaMin,
          ],
          trendingAnime: [
            animeA.toProto() as pb_media.MediaMin,
            adultMedia.toProto() as pb_media.MediaMin,
          ],
          trendingManga: [adultMedia.toProto() as pb_media.MediaMin],
          nextSeasonAnime: [adultMedia.toProto() as pb_media.MediaMin],
          newThisYearManga: [
            animeB.toProto() as pb_media.MediaMin,
            adultMedia.toProto() as pb_media.MediaMin,
          ],
          recentlyFinishedManga: [
            animeA.toProto() as pb_media.MediaMin,
            adultMedia.toProto() as pb_media.MediaMin,
          ],
          newlyAddedAnime: [adultMedia.toProto() as pb_media.MediaMin],
          newlyAddedManga: [adultMedia.toProto() as pb_media.MediaMin],
          recommendedAnime: [
            animeA.toProto() as pb_media.MediaMin,
            adultMedia.toProto() as pb_media.MediaMin,
          ],
          recommendedManga: [
            animeB.toProto() as pb_media.MediaMin,
            adultMedia.toProto() as pb_media.MediaMin,
          ],
          currentSeasonAnimeHasNextPage: true,
          newThisYearMangaHasNextPage: true,
          recentlyFinishedMangaHasNextPage: true,
        );

        final fromProto = HomeDiscoveryData.fromProto(protoResp);
        expect(fromProto.stories, hasLength(1));
        expect(fromProto.stories.single.media?.isAdult, isTrue);
        expect(fromProto.airingSoon, isEmpty);
        expect(fromProto.currentSeasonAnime.map((m) => m.id).toList(), [
          animeA.id,
        ]);
        expect(fromProto.currentSeasonAnimeHasNextPage, isTrue);
        expect(fromProto.trendingAnime.map((m) => m.id).toList(), [animeA.id]);
        expect(fromProto.trendingManga, isEmpty);
        expect(fromProto.nextSeasonAnime, isEmpty);
        expect(fromProto.newThisYearManga.map((m) => m.id).toList(), [
          animeB.id,
        ]);
        expect(fromProto.newThisYearMangaHasNextPage, isTrue);
        expect(fromProto.recentlyFinishedManga.map((m) => m.id).toList(), [
          animeA.id,
        ]);
        expect(fromProto.recentlyFinishedMangaHasNextPage, isTrue);
        expect(fromProto.newlyAddedAnime, isEmpty);
        expect(fromProto.newlyAddedManga, isEmpty);
        expect(fromProto.recommendedAnime.map((m) => m.id).toList(), [
          animeA.id,
        ]);
        expect(fromProto.recommendedManga.map((m) => m.id).toList(), [
          animeB.id,
        ]);

        final roundtrip = HomeDiscoveryData.fromProto(fromProto.toProto());
        expect(roundtrip.currentSeasonAnime.map((m) => m.id).toList(), [
          animeA.id,
        ]);
        expect(roundtrip.currentSeasonAnimeHasNextPage, isTrue);
        expect(roundtrip.newThisYearManga.map((m) => m.id).toList(), [
          animeB.id,
        ]);
        expect(roundtrip.newThisYearMangaHasNextPage, isTrue);
        expect(roundtrip.recentlyFinishedManga.map((m) => m.id).toList(), [
          animeA.id,
        ]);
        expect(roundtrip.recentlyFinishedMangaHasNextPage, isTrue);
        expect(roundtrip.trendingAnime.map((m) => m.id).toList(), [animeA.id]);
        expect(roundtrip.recommendedAnime.map((m) => m.id).toList(), [
          animeA.id,
        ]);
        expect(roundtrip.recommendedManga.map((m) => m.id).toList(), [
          animeB.id,
        ]);

        final directData = HomeDiscoveryData(
          airingSoon: [
            AiringScheduleItem(
              id: 20,
              airingAt: now + 3600,
              timeUntilAiring: 3600,
              episode: 1,
              media: adultMedia,
              onUserList: true,
              userListStatus: 'CURRENT',
            ),
          ],
        );
        expect(
          directData.filterUserListAiringSoon(
            nowEpochSeconds: now,
            localUserAnimeIds: {adultMedia.id},
          ),
          isEmpty,
        );
      },
    );

    test(
      'filterRecommendedAnime and filterRecommendedManga exclude listed, adult, and duplicate items',
      () {
        final mangaA = buildMedia(10, 'Manga A');
        final mangaB = buildMedia(11, 'Manga B');
        final adultEntry = buildMedia(99, 'Adult Rec', isAdult: true);

        final data = HomeDiscoveryData(
          recommendedAnime: [animeA, animeB, animeA, animeC, adultEntry],
          recommendedManga: [mangaA, mangaB, mangaA, adultEntry],
        );

        final filteredAnime = data.filterRecommendedAnime(
          excludedMediaIds: {animeB.id},
        );
        expect(filteredAnime.map((m) => m.id).toList(), [animeA.id, animeC.id]);

        final filteredManga = data.filterRecommendedManga(
          excludedMediaIds: {mangaA.id},
        );
        expect(filteredManga.map((m) => m.id).toList(), [mangaB.id]);
      },
    );
  });

  group('HomeDiscoveryData section helpers', () {
    test(
      'itemsForSection and sectionHasNextPage cover all sections and filter adult media',
      () {
        final adultEntry = buildMedia(999, 'Adult Entry', isAdult: true);
        final data = HomeDiscoveryData(
          currentSeasonAnime: [buildMedia(1, 'S1'), adultEntry],
          trendingAnime: [buildMedia(2, 'S2'), adultEntry],
          nextSeasonAnime: [buildMedia(3, 'S3'), adultEntry],
          newThisYearManga: [buildMedia(4, 'S4'), adultEntry],
          recentlyFinishedManga: [buildMedia(5, 'S5'), adultEntry],
          trendingManga: [buildMedia(6, 'S6'), adultEntry],
          newlyAddedAnime: [buildMedia(7, 'S7'), adultEntry],
          newlyAddedManga: [buildMedia(8, 'S8'), adultEntry],
          currentSeasonAnimeHasNextPage: true,
          nextSeasonAnimeHasNextPage: true,
          recentlyFinishedMangaHasNextPage: true,
          newlyAddedAnimeHasNextPage: true,
        );

        final expectedBySection =
            <DiscoveryCarouselSectionType, ({int id, bool hasMore})>{
              DiscoveryCarouselSectionType.currentSeasonAnime: (
                id: 1,
                hasMore: true,
              ),
              DiscoveryCarouselSectionType.trendingAnime: (
                id: 2,
                hasMore: false,
              ),
              DiscoveryCarouselSectionType.nextSeasonAnime: (
                id: 3,
                hasMore: true,
              ),
              DiscoveryCarouselSectionType.newThisYearManga: (
                id: 4,
                hasMore: false,
              ),
              DiscoveryCarouselSectionType.recentlyFinishedManga: (
                id: 5,
                hasMore: true,
              ),
              DiscoveryCarouselSectionType.trendingManga: (
                id: 6,
                hasMore: false,
              ),
              DiscoveryCarouselSectionType.newlyAddedAnime: (
                id: 7,
                hasMore: true,
              ),
              DiscoveryCarouselSectionType.newlyAddedManga: (
                id: 8,
                hasMore: false,
              ),
            };

        for (final section in DiscoveryCarouselSectionType.values) {
          final expected = expectedBySection[section]!;
          expect(data.itemsForSection(section).map((m) => m.id).toList(), [
            expected.id,
          ]);
          expect(data.sectionHasNextPage(section), expected.hasMore);
        }
      },
    );

    test(
      'withSection updates target section without mutating other sections',
      () {
        final original = HomeDiscoveryData(
          currentSeasonAnime: [buildMedia(1, 'Current')],
          trendingAnime: [buildMedia(2, 'Trending')],
          trendingAnimeHasNextPage: true,
        );

        final updated = original.withSection(
          DiscoveryCarouselSectionType.currentSeasonAnime,
          items: [buildMedia(10, 'Updated Current')],
          hasNextPage: true,
        );

        expect(
          updated
              .itemsForSection(DiscoveryCarouselSectionType.currentSeasonAnime)
              .map((m) => m.id)
              .toList(),
          [10],
        );
        expect(
          updated.sectionHasNextPage(
            DiscoveryCarouselSectionType.currentSeasonAnime,
          ),
          isTrue,
        );
        expect(
          updated
              .itemsForSection(DiscoveryCarouselSectionType.trendingAnime)
              .map((m) => m.id)
              .toList(),
          [2],
        );
        expect(
          updated.sectionHasNextPage(
            DiscoveryCarouselSectionType.trendingAnime,
          ),
          isTrue,
        );
        expect(
          original
              .itemsForSection(DiscoveryCarouselSectionType.currentSeasonAnime)
              .map((m) => m.id)
              .toList(),
          [1],
        );
        expect(
          original.sectionHasNextPage(
            DiscoveryCarouselSectionType.currentSeasonAnime,
          ),
          isFalse,
        );
      },
    );

    test(
      'appendSectionPage deduplicates, filters adult items, and clears hasNextPage on empty page',
      () {
        final item1 = buildMedia(1, 'One');
        final item2 = buildMedia(2, 'Two');
        final item3 = buildMedia(3, 'Three');
        final adultItem = buildMedia(99, 'Adult', isAdult: true);

        final base = HomeDiscoveryData(
          trendingAnime: [item1, item2],
          trendingAnimeHasNextPage: true,
        );

        final appended = base.appendSectionPage(
          DiscoveryCarouselSectionType.trendingAnime,
          DiscoverySectionPageResult(
            items: [item2, item3, adultItem],
            hasNextPage: true,
            currentPage: 2,
          ),
        );

        expect(
          appended
              .itemsForSection(DiscoveryCarouselSectionType.trendingAnime)
              .map((m) => m.id)
              .toList(),
          [1, 2, 3],
        );
        expect(
          appended.sectionHasNextPage(
            DiscoveryCarouselSectionType.trendingAnime,
          ),
          isTrue,
        );

        final exhausted = appended.appendSectionPage(
          DiscoveryCarouselSectionType.trendingAnime,
          const DiscoverySectionPageResult(
            items: <MediaMin>[],
            hasNextPage: true,
            currentPage: 3,
          ),
        );

        expect(
          exhausted
              .itemsForSection(DiscoveryCarouselSectionType.trendingAnime)
              .map((m) => m.id)
              .toList(),
          [1, 2, 3],
        );
        expect(
          exhausted.sectionHasNextPage(
            DiscoveryCarouselSectionType.trendingAnime,
          ),
          isFalse,
        );
      },
    );
  });
}

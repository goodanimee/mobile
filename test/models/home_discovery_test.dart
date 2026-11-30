import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/models/home_discovery.dart';
import 'package:goodanime/models/media_min.dart';
import 'package:goodanime/models/user_activity.dart';
import 'package:goodanime/proto/api.pb.dart' as pb;
import 'package:goodanime/proto/media_min.pb.dart' as pb_media;

void main() {
  MediaMin buildMedia(int id, String title) {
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
      isAdult: false,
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
      'filters user list airing soon across multi-day horizons, excludes dropped/completed, deduplicates by media id, and caps at 25',
      () {
        const now = 1700000000;
        final animeD = buildMedia(4, 'Anime D');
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
              airingAt: now + 10 * 86400,
              timeUntilAiring: 10 * 86400,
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
        );

        final data = HomeDiscoveryData.fromProto(protoResp);
        expect(data.trendingAnime, hasLength(1));

        final userAiringBackendOnly = data.filterUserListAiringSoon(
          nowEpochSeconds: now,
        );
        expect(userAiringBackendOnly.map((e) => e.id).toList(), [3, 4, 6]);

        final userAiringWithLocalAndExclusion = data.filterUserListAiringSoon(
          nowEpochSeconds: now,
          localUserAnimeIds: {animeC.id},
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
  });
}

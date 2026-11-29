import '../proto/api.pb.dart' as pb;
import '../proto/media_min.pb.dart' as pb_media;
import 'media_min.dart';
import 'user_activity.dart';

/// Grouped list of recent media list story activities for a single followed user.
class UserStoryGroup {
  /// Author of the stories in this group.
  final UserActivityAuthor user;

  /// Chronological stories ordered oldest-to-newest for sequential playback.
  final List<UserActivity> stories;

  /// Creates a user story group.
  const UserStoryGroup({required this.user, required this.stories});

  /// Maximum `createdAt` timestamp across all [stories] in epoch seconds.
  int get latestCreatedAt {
    var maxVal = 0;
    for (final story in stories) {
      if (story.createdAt > maxVal) {
        maxVal = story.createdAt;
      }
    }
    return maxVal;
  }

  /// Maximum activity `id` across all [stories].
  int get latestActivityId {
    var maxId = 0;
    for (final story in stories) {
      if (story.id > maxId) {
        maxId = story.id;
      }
    }
    return maxId;
  }

  /// Whether this user has at least one story newer than their recorded seen ID.
  bool hasUnseen(Map<int, int> seenMaxActivityIdByUser) {
    final seenMaxId = seenMaxActivityIdByUser[user.id] ?? 0;
    return latestActivityId > seenMaxId;
  }

  /// Index of the first unseen story for [user], or `0` when all are seen.
  int firstUnseenIndex(Map<int, int> seenMaxActivityIdByUser) {
    final seenMaxId = seenMaxActivityIdByUser[user.id] ?? 0;
    for (var i = 0; i < stories.length; i++) {
      if (stories[i].id > seenMaxId) {
        return i;
      }
    }
    return 0;
  }

  /// Groups, deduplicates, and sorts raw activities into story rings per user.
  static List<UserStoryGroup> groupActivities(
    List<UserActivity> rawActivities, {
    Map<int, int> seenMaxActivityIdByUser = const <int, int>{},
  }) {
    final seenActivityIds = <int>{};
    final activitiesByUser = <int, List<UserActivity>>{};

    for (final activity in rawActivities) {
      if (activity.kind != UserActivityKind.list) continue;
      final author = activity.user;
      final media = activity.media;
      if (author == null || author.id <= 0) continue;
      if (media == null || media.id <= 0) continue;
      if (!seenActivityIds.add(activity.id)) continue;

      activitiesByUser
          .putIfAbsent(author.id, () => <UserActivity>[])
          .add(activity);
    }

    final groups = <UserStoryGroup>[];
    for (final entry in activitiesByUser.entries) {
      final userStories = entry.value
        ..sort((a, b) {
          final cmp = a.createdAt.compareTo(b.createdAt);
          if (cmp != 0) return cmp;
          return a.id.compareTo(b.id);
        });

      final collapsed = <UserActivity>[];
      for (final current in userStories) {
        if (collapsed.isNotEmpty) {
          final prev = collapsed.last;
          final sameMedia = prev.media!.id == current.media!.id;
          final sameStatus =
              prev.status.toLowerCase() == current.status.toLowerCase();
          final sameProgress = prev.progress == current.progress;
          if (sameMedia && sameStatus && sameProgress) {
            collapsed[collapsed.length - 1] = current;
            continue;
          }
        }
        collapsed.add(current);
      }

      if (collapsed.isNotEmpty) {
        groups.add(
          UserStoryGroup(user: collapsed.last.user!, stories: collapsed),
        );
      }
    }

    groups.sort((a, b) {
      final aUnseen = a.hasUnseen(seenMaxActivityIdByUser);
      final bUnseen = b.hasUnseen(seenMaxActivityIdByUser);
      if (aUnseen != bUnseen) {
        return aUnseen ? -1 : 1;
      }
      final createdCmp = b.latestCreatedAt.compareTo(a.latestCreatedAt);
      if (createdCmp != 0) return createdCmp;
      return b.latestActivityId.compareTo(a.latestActivityId);
    });

    return groups;
  }
}

/// Upcoming anime broadcast schedule entry.
class AiringScheduleItem {
  /// Airing schedule node ID.
  final int id;

  /// Broadcast timestamp in epoch seconds.
  final int airingAt;

  /// Seconds remaining until broadcast at fetch time.
  final int timeUntilAiring;

  /// Upcoming episode number.
  final int episode;

  /// Associated anime media summary.
  final MediaMin media;

  /// Whether the anime is on the authenticated viewer's list.
  final bool onUserList;

  /// Viewer's list status for this anime, if present.
  final String userListStatus;

  /// Creates an airing schedule item.
  const AiringScheduleItem({
    required this.id,
    required this.airingAt,
    required this.timeUntilAiring,
    required this.episode,
    required this.media,
    this.onUserList = false,
    this.userListStatus = '',
  });

  /// Creates an [AiringScheduleItem] from its protobuf representation.
  factory AiringScheduleItem.fromProto(pb.AiringScheduleItem proto) {
    return AiringScheduleItem(
      id: proto.id,
      airingAt: proto.airingAt,
      timeUntilAiring: proto.timeUntilAiring,
      episode: proto.episode,
      media: MediaMin.fromProto(proto.media),
      onUserList: proto.onUserList,
      userListStatus: proto.userListStatus,
    );
  }

  /// Converts this schedule item to its protobuf representation.
  pb.AiringScheduleItem toProto() {
    return pb.AiringScheduleItem(
      id: id,
      airingAt: airingAt,
      timeUntilAiring: timeUntilAiring,
      episode: episode,
      media: media.toProto() as pb_media.MediaMin,
      onUserList: onUserList,
      userListStatus: userListStatus,
    );
  }

  /// Whether this episode airs within `[nowEpochSeconds, nowEpochSeconds + 86400]`.
  bool isWithin24Hours(int nowEpochSeconds) {
    return airingAt >= nowEpochSeconds && airingAt <= nowEpochSeconds + 86400;
  }

  /// Whether this anime belongs to the user's list via backend flag or local IDs.
  bool isOnUserList(Set<int> localUserAnimeIds) {
    return onUserList || localUserAnimeIds.contains(media.id);
  }
}

/// Aggregated payload for the Home Discovery & Stories feed.
class HomeDiscoveryData {
  /// Recent list activities from followed users for the stories bar.
  final List<UserActivity> stories;

  /// Upcoming episode broadcasts within the requested window.
  final List<AiringScheduleItem> airingSoon;

  /// Currently trending anime.
  final List<MediaMin> trendingAnime;

  /// Currently trending manga.
  final List<MediaMin> trendingManga;

  /// Top popular anime scheduled for the upcoming season.
  final List<MediaMin> nextSeasonAnime;

  /// Recently created anime entries on AniList.
  final List<MediaMin> newlyAddedAnime;

  /// Recently created manga entries on AniList.
  final List<MediaMin> newlyAddedManga;

  /// Creates a home discovery data bundle.
  const HomeDiscoveryData({
    this.stories = const <UserActivity>[],
    this.airingSoon = const <AiringScheduleItem>[],
    this.trendingAnime = const <MediaMin>[],
    this.trendingManga = const <MediaMin>[],
    this.nextSeasonAnime = const <MediaMin>[],
    this.newlyAddedAnime = const <MediaMin>[],
    this.newlyAddedManga = const <MediaMin>[],
  });

  /// Creates [HomeDiscoveryData] from a `GetHomeDiscoveryResponse` protobuf.
  factory HomeDiscoveryData.fromProto(pb.GetHomeDiscoveryResponse proto) {
    return HomeDiscoveryData(
      stories: proto.stories.map(UserActivity.fromProto).toList(),
      airingSoon: proto.airingSoon.map(AiringScheduleItem.fromProto).toList(),
      trendingAnime: proto.trendingAnime.map(MediaMin.fromProto).toList(),
      trendingManga: proto.trendingManga.map(MediaMin.fromProto).toList(),
      nextSeasonAnime: proto.nextSeasonAnime.map(MediaMin.fromProto).toList(),
      newlyAddedAnime: proto.newlyAddedAnime.map(MediaMin.fromProto).toList(),
      newlyAddedManga: proto.newlyAddedManga.map(MediaMin.fromProto).toList(),
    );
  }

  /// Filters [airingSoon] to user-list anime airing in the next 24 hours.
  List<AiringScheduleItem> filterUserListAiringSoon({
    required int nowEpochSeconds,
    Set<int> localUserAnimeIds = const <int>{},
  }) {
    final matching = airingSoon
        .where(
          (item) =>
              item.isWithin24Hours(nowEpochSeconds) &&
              item.isOnUserList(localUserAnimeIds),
        )
        .toList();
    return _sortAndDeduplicateByMedia(matching);
  }

  /// Filters [airingSoon] to all anime airing in the next 24 hours.
  List<AiringScheduleItem> filterGeneralAiringSoon({
    required int nowEpochSeconds,
  }) {
    final matching = airingSoon
        .where((item) => item.isWithin24Hours(nowEpochSeconds))
        .toList();
    return _sortAndDeduplicateByMedia(matching);
  }

  static List<AiringScheduleItem> _sortAndDeduplicateByMedia(
    List<AiringScheduleItem> items,
  ) {
    items.sort((a, b) {
      final airingCmp = a.airingAt.compareTo(b.airingAt);
      if (airingCmp != 0) return airingCmp;
      final epCmp = a.episode.compareTo(b.episode);
      if (epCmp != 0) return epCmp;
      return a.id.compareTo(b.id);
    });

    final seenMediaIds = <int>{};
    final deduplicated = <AiringScheduleItem>[];
    for (final item in items) {
      if (seenMediaIds.add(item.media.id)) {
        deduplicated.add(item);
      }
    }
    return deduplicated;
  }
}

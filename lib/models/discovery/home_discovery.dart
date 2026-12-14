import '../../proto/api.pb.dart' as pb;
import '../../proto/media_min.pb.dart' as pb_media;
import '../activity/activity.dart';
import '../common/common.dart';
import '../media/media.dart';

/// Identifiers for paginated discovery media carousels below Up Next.
enum DiscoveryCarouselSectionType {
  /// Current season anime carousel.
  currentSeasonAnime('current_season_anime'),

  /// Trending anime carousel.
  trendingAnime('trending_anime'),

  /// Next season anime carousel.
  nextSeasonAnime('next_season_anime'),

  /// Manga started during the current year carousel.
  newThisYearManga('new_this_year_manga'),

  /// Manga finished within the past year carousel.
  recentlyFinishedManga('recently_finished_manga'),

  /// Trending manga carousel.
  trendingManga('trending_manga'),

  /// Newly added anime carousel.
  newlyAddedAnime('newly_added_anime'),

  /// Newly added manga carousel.
  newlyAddedManga('newly_added_manga');

  /// Backend API section key sent in `GetDiscoverySectionPageRequest`.
  final String apiValue;

  const DiscoveryCarouselSectionType(this.apiValue);
}

/// Paginated response payload for a single discovery carousel section.
class DiscoverySectionPageResult {
  /// Media items returned for the requested page.
  final List<MediaMin> items;

  /// Whether another page of results is available.
  final bool hasNextPage;

  /// Current 1-based page number.
  final int currentPage;

  /// Creates a discovery section page result.
  const DiscoverySectionPageResult({
    required this.items,
    required this.hasNextPage,
    required this.currentPage,
  });

  /// Creates a [DiscoverySectionPageResult] from its protobuf response.
  factory DiscoverySectionPageResult.fromProto(
    pb.GetDiscoverySectionPageResponse proto, {
    bool allowAdult = false,
  }) {
    final pageInfo = PageInfo.fromProto(
      proto.hasPageInfo() ? proto.pageInfo : null,
    );
    return DiscoverySectionPageResult(
      items: HomeDiscoveryData._filterMediaByAdult(
        proto.media,
        allowAdult: allowAdult,
      ),
      hasNextPage: pageInfo.hasNextPage,
      currentPage: pageInfo.currentPage,
    );
  }
}

/// Story filtering modes separating unread and read viewer sessions.
enum StoryViewerFilterMode {
  /// Show all discovered and hydrated stories.
  all,

  /// Show only stories newer than each user's recorded seen high-water mark.
  unreadOnly,

  /// Show only stories at or below each user's recorded seen high-water mark.
  readOnly,
}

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

  /// Filters [stories] for [userId] according to [mode] and [seenMaxActivityIdByUser].
  static List<UserActivity> filterStoriesForMode(
    List<UserActivity> stories, {
    required int userId,
    required Map<int, int> seenMaxActivityIdByUser,
    required StoryViewerFilterMode mode,
  }) {
    final seenMaxId = seenMaxActivityIdByUser[userId] ?? 0;
    return switch (mode) {
      StoryViewerFilterMode.all => List<UserActivity>.from(stories),
      StoryViewerFilterMode.unreadOnly =>
        stories.where((s) => s.id > seenMaxId).toList(),
      StoryViewerFilterMode.readOnly =>
        seenMaxId > 0
            ? stories.where((s) => s.id <= seenMaxId).toList()
            : List<UserActivity>.from(stories),
    };
  }

  /// Builds a segregated unread-only or read-only viewer session from [allGroups].
  static ({
    List<UserStoryGroup> groups,
    int initialIndex,
    StoryViewerFilterMode filterMode,
  })
  buildViewerSession({
    required List<UserStoryGroup> allGroups,
    required int initialGroupIndex,
    required Map<int, int> seenMaxActivityIdByUser,
  }) {
    if (allGroups.isEmpty) {
      return (
        groups: const <UserStoryGroup>[],
        initialIndex: 0,
        filterMode: StoryViewerFilterMode.all,
      );
    }

    final safeIndex = initialGroupIndex.clamp(0, allGroups.length - 1);
    final tapped = allGroups[safeIndex];
    final isTappedUnread = tapped.hasUnseen(seenMaxActivityIdByUser);
    final mode = isTappedUnread
        ? StoryViewerFilterMode.unreadOnly
        : StoryViewerFilterMode.readOnly;

    final filteredGroups = <UserStoryGroup>[];
    for (final group in allGroups) {
      if (group.hasUnseen(seenMaxActivityIdByUser) != isTappedUnread) {
        continue;
      }
      final filteredStories = filterStoriesForMode(
        group.stories,
        userId: group.user.id,
        seenMaxActivityIdByUser: seenMaxActivityIdByUser,
        mode: mode,
      );
      if (filteredStories.isEmpty) continue;
      filteredGroups.add(
        UserStoryGroup(user: group.user, stories: filteredStories),
      );
    }

    final foundIndex = filteredGroups.indexWhere(
      (g) => g.user.id == tapped.user.id,
    );
    return (
      groups: filteredGroups,
      initialIndex: foundIndex >= 0 ? foundIndex : 0,
      filterMode: mode,
    );
  }

  /// Groups, deduplicates, and sorts raw activities into story rings per user.
  static List<UserStoryGroup> groupActivities(
    List<UserActivity> rawActivities, {
    Map<int, int> seenMaxActivityIdByUser = const <int, int>{},
    bool allowAdult = true,
  }) {
    final seenActivityIds = <int>{};
    final activitiesByUser = <int, List<UserActivity>>{};

    for (final activity in rawActivities) {
      if (activity.kind != UserActivityKind.list) continue;
      final author = activity.user;
      final media = activity.media;
      if (author == null || author.id <= 0) continue;
      if (media == null || media.id <= 0) continue;
      if (!allowAdult && media.isAdult) continue;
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
  static const Set<String> _eligibleAiringStatuses = <String>{
    'CURRENT',
    'REPEATING',
    'PLANNING',
    'PAUSED',
  };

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
      media: media.toMinProto(),
      onUserList: onUserList,
      userListStatus: userListStatus,
    );
  }

  /// Whether this episode airs within `[nowEpochSeconds, nowEpochSeconds + maxWindowSeconds]`.
  bool isUpcoming(
    int nowEpochSeconds, {
    int maxWindowSeconds = HomeDiscoveryData.airingWindowSeconds,
  }) {
    return airingAt >= nowEpochSeconds &&
        airingAt <= nowEpochSeconds + maxWindowSeconds;
  }

  /// Whether [userListStatus] is empty or in `{CURRENT, REPEATING, PLANNING, PAUSED}`.
  bool get isEligibleStatus {
    return userListStatus.isEmpty ||
        _eligibleAiringStatuses.contains(userListStatus.toUpperCase());
  }

  /// Whether this anime belongs to the user's list via backend flag or local IDs.
  bool isOnUserList(Set<int> localUserAnimeIds) {
    return onUserList || localUserAnimeIds.contains(media.id);
  }
}

/// Aggregated payload for the Home Discovery & Stories feed.
class HomeDiscoveryData {
  /// Maximum number of deduplicated upcoming user-list anime entries to display.
  static const int maxAiringSoonItems = 25;

  /// Lookahead window in seconds for upcoming user-list broadcasts (7 days).
  static const int airingWindowSeconds = 7 * 86400;

  /// Recent list activities from followed users for the stories bar.
  final List<UserActivity> stories;

  /// Upcoming episode broadcasts within the requested window.
  final List<AiringScheduleItem> airingSoon;

  /// Top popular anime airing in the current broadcast season.
  final List<MediaMin> currentSeasonAnime;

  /// Currently trending anime.
  final List<MediaMin> trendingAnime;

  /// Currently trending manga.
  final List<MediaMin> trendingManga;

  /// Top popular anime scheduled for the upcoming season.
  final List<MediaMin> nextSeasonAnime;

  /// Top popular manga serialized during the current calendar year.
  final List<MediaMin> newThisYearManga;

  /// Top popular manga finished within the trailing 12 months.
  final List<MediaMin> recentlyFinishedManga;

  /// Recently created anime entries on AniList.
  final List<MediaMin> newlyAddedAnime;

  /// Recently created manga entries on AniList.
  final List<MediaMin> newlyAddedManga;

  /// Personalized anime recommendations based on viewer taste.
  final List<MediaMin> recommendedAnime;

  /// Personalized manga recommendations based on viewer taste.
  final List<MediaMin> recommendedManga;

  /// Whether additional pages exist for [currentSeasonAnime].
  final bool currentSeasonAnimeHasNextPage;

  /// Whether additional pages exist for [trendingAnime].
  final bool trendingAnimeHasNextPage;

  /// Whether additional pages exist for [trendingManga].
  final bool trendingMangaHasNextPage;

  /// Whether additional pages exist for [nextSeasonAnime].
  final bool nextSeasonAnimeHasNextPage;

  /// Whether additional pages exist for [newThisYearManga].
  final bool newThisYearMangaHasNextPage;

  /// Whether additional pages exist for [recentlyFinishedManga].
  final bool recentlyFinishedMangaHasNextPage;

  /// Whether additional pages exist for [newlyAddedAnime].
  final bool newlyAddedAnimeHasNextPage;

  /// Whether additional pages exist for [newlyAddedManga].
  final bool newlyAddedMangaHasNextPage;

  /// Creates a home discovery data bundle.
  const HomeDiscoveryData({
    this.stories = const <UserActivity>[],
    this.airingSoon = const <AiringScheduleItem>[],
    this.currentSeasonAnime = const <MediaMin>[],
    this.trendingAnime = const <MediaMin>[],
    this.trendingManga = const <MediaMin>[],
    this.nextSeasonAnime = const <MediaMin>[],
    this.newThisYearManga = const <MediaMin>[],
    this.recentlyFinishedManga = const <MediaMin>[],
    this.newlyAddedAnime = const <MediaMin>[],
    this.newlyAddedManga = const <MediaMin>[],
    this.recommendedAnime = const <MediaMin>[],
    this.recommendedManga = const <MediaMin>[],
    this.currentSeasonAnimeHasNextPage = false,
    this.trendingAnimeHasNextPage = false,
    this.trendingMangaHasNextPage = false,
    this.nextSeasonAnimeHasNextPage = false,
    this.newThisYearMangaHasNextPage = false,
    this.recentlyFinishedMangaHasNextPage = false,
    this.newlyAddedAnimeHasNextPage = false,
    this.newlyAddedMangaHasNextPage = false,
  });

  static List<MediaMin> _filterMediaByAdult(
    Iterable<pb_media.MediaMin> raw, {
    required bool allowAdult,
  }) {
    final mapped = raw.map(MediaMin.fromProto);
    if (allowAdult) return mapped.toList();
    return mapped.where((m) => !m.isAdult).toList();
  }

  /// Creates [HomeDiscoveryData] from a `GetHomeDiscoveryResponse` protobuf.
  factory HomeDiscoveryData.fromProto(
    pb.GetHomeDiscoveryResponse proto, {
    bool allowAdult = false,
  }) {
    return HomeDiscoveryData(
      stories: proto.stories.map(UserActivity.fromProto).toList(),
      airingSoon: proto.airingSoon
          .map(AiringScheduleItem.fromProto)
          .where((a) => allowAdult || !a.media.isAdult)
          .toList(),
      currentSeasonAnime: _filterMediaByAdult(
        proto.currentSeasonAnime,
        allowAdult: allowAdult,
      ),
      trendingAnime: _filterMediaByAdult(
        proto.trendingAnime,
        allowAdult: allowAdult,
      ),
      trendingManga: _filterMediaByAdult(
        proto.trendingManga,
        allowAdult: allowAdult,
      ),
      nextSeasonAnime: _filterMediaByAdult(
        proto.nextSeasonAnime,
        allowAdult: allowAdult,
      ),
      newThisYearManga: _filterMediaByAdult(
        proto.newThisYearManga,
        allowAdult: allowAdult,
      ),
      recentlyFinishedManga: _filterMediaByAdult(
        proto.recentlyFinishedManga,
        allowAdult: allowAdult,
      ),
      newlyAddedAnime: _filterMediaByAdult(
        proto.newlyAddedAnime,
        allowAdult: allowAdult,
      ),
      newlyAddedManga: _filterMediaByAdult(
        proto.newlyAddedManga,
        allowAdult: allowAdult,
      ),
      recommendedAnime: _filterMediaByAdult(
        proto.recommendedAnime,
        allowAdult: allowAdult,
      ),
      recommendedManga: _filterMediaByAdult(
        proto.recommendedManga,
        allowAdult: allowAdult,
      ),
      currentSeasonAnimeHasNextPage: proto.currentSeasonAnimeHasNextPage,
      trendingAnimeHasNextPage: proto.trendingAnimeHasNextPage,
      trendingMangaHasNextPage: proto.trendingMangaHasNextPage,
      nextSeasonAnimeHasNextPage: proto.nextSeasonAnimeHasNextPage,
      newThisYearMangaHasNextPage: proto.newThisYearMangaHasNextPage,
      recentlyFinishedMangaHasNextPage: proto.recentlyFinishedMangaHasNextPage,
      newlyAddedAnimeHasNextPage: proto.newlyAddedAnimeHasNextPage,
      newlyAddedMangaHasNextPage: proto.newlyAddedMangaHasNextPage,
    );
  }

  /// Converts this discovery data bundle to its protobuf representation.
  pb.GetHomeDiscoveryResponse toProto() {
    return pb.GetHomeDiscoveryResponse(
      stories: stories.map((s) => s.toProto()),
      airingSoon: airingSoon.map((a) => a.toProto()),
      currentSeasonAnime: currentSeasonAnime.map((m) => m.toMinProto()),
      trendingAnime: trendingAnime.map((m) => m.toMinProto()),
      trendingManga: trendingManga.map((m) => m.toMinProto()),
      nextSeasonAnime: nextSeasonAnime.map((m) => m.toMinProto()),
      newThisYearManga: newThisYearManga.map((m) => m.toMinProto()),
      recentlyFinishedManga: recentlyFinishedManga.map((m) => m.toMinProto()),
      newlyAddedAnime: newlyAddedAnime.map((m) => m.toMinProto()),
      newlyAddedManga: newlyAddedManga.map((m) => m.toMinProto()),
      recommendedAnime: recommendedAnime.map((m) => m.toMinProto()),
      recommendedManga: recommendedManga.map((m) => m.toMinProto()),
      currentSeasonAnimeHasNextPage: currentSeasonAnimeHasNextPage,
      trendingAnimeHasNextPage: trendingAnimeHasNextPage,
      trendingMangaHasNextPage: trendingMangaHasNextPage,
      nextSeasonAnimeHasNextPage: nextSeasonAnimeHasNextPage,
      newThisYearMangaHasNextPage: newThisYearMangaHasNextPage,
      recentlyFinishedMangaHasNextPage: recentlyFinishedMangaHasNextPage,
      newlyAddedAnimeHasNextPage: newlyAddedAnimeHasNextPage,
      newlyAddedMangaHasNextPage: newlyAddedMangaHasNextPage,
    );
  }

  /// Creates a copy of this discovery data bundle with updated fields.
  HomeDiscoveryData copyWith({
    List<UserActivity>? stories,
    List<AiringScheduleItem>? airingSoon,
    List<MediaMin>? currentSeasonAnime,
    List<MediaMin>? trendingAnime,
    List<MediaMin>? trendingManga,
    List<MediaMin>? nextSeasonAnime,
    List<MediaMin>? newThisYearManga,
    List<MediaMin>? recentlyFinishedManga,
    List<MediaMin>? newlyAddedAnime,
    List<MediaMin>? newlyAddedManga,
    List<MediaMin>? recommendedAnime,
    List<MediaMin>? recommendedManga,
    bool? currentSeasonAnimeHasNextPage,
    bool? trendingAnimeHasNextPage,
    bool? trendingMangaHasNextPage,
    bool? nextSeasonAnimeHasNextPage,
    bool? newThisYearMangaHasNextPage,
    bool? recentlyFinishedMangaHasNextPage,
    bool? newlyAddedAnimeHasNextPage,
    bool? newlyAddedMangaHasNextPage,
  }) {
    return HomeDiscoveryData(
      stories: stories ?? this.stories,
      airingSoon: airingSoon ?? this.airingSoon,
      currentSeasonAnime: currentSeasonAnime ?? this.currentSeasonAnime,
      trendingAnime: trendingAnime ?? this.trendingAnime,
      trendingManga: trendingManga ?? this.trendingManga,
      nextSeasonAnime: nextSeasonAnime ?? this.nextSeasonAnime,
      newThisYearManga: newThisYearManga ?? this.newThisYearManga,
      recentlyFinishedManga:
          recentlyFinishedManga ?? this.recentlyFinishedManga,
      newlyAddedAnime: newlyAddedAnime ?? this.newlyAddedAnime,
      newlyAddedManga: newlyAddedManga ?? this.newlyAddedManga,
      recommendedAnime: recommendedAnime ?? this.recommendedAnime,
      recommendedManga: recommendedManga ?? this.recommendedManga,
      currentSeasonAnimeHasNextPage:
          currentSeasonAnimeHasNextPage ?? this.currentSeasonAnimeHasNextPage,
      trendingAnimeHasNextPage:
          trendingAnimeHasNextPage ?? this.trendingAnimeHasNextPage,
      trendingMangaHasNextPage:
          trendingMangaHasNextPage ?? this.trendingMangaHasNextPage,
      nextSeasonAnimeHasNextPage:
          nextSeasonAnimeHasNextPage ?? this.nextSeasonAnimeHasNextPage,
      newThisYearMangaHasNextPage:
          newThisYearMangaHasNextPage ?? this.newThisYearMangaHasNextPage,
      recentlyFinishedMangaHasNextPage:
          recentlyFinishedMangaHasNextPage ??
          this.recentlyFinishedMangaHasNextPage,
      newlyAddedAnimeHasNextPage:
          newlyAddedAnimeHasNextPage ?? this.newlyAddedAnimeHasNextPage,
      newlyAddedMangaHasNextPage:
          newlyAddedMangaHasNextPage ?? this.newlyAddedMangaHasNextPage,
    );
  }

  /// Returns media items for [section], filtering adult entries unless [allowAdult] is true.
  List<MediaMin> itemsForSection(
    DiscoveryCarouselSectionType section, {
    bool allowAdult = false,
  }) {
    final items = switch (section) {
      DiscoveryCarouselSectionType.currentSeasonAnime => currentSeasonAnime,
      DiscoveryCarouselSectionType.trendingAnime => trendingAnime,
      DiscoveryCarouselSectionType.nextSeasonAnime => nextSeasonAnime,
      DiscoveryCarouselSectionType.newThisYearManga => newThisYearManga,
      DiscoveryCarouselSectionType.recentlyFinishedManga =>
        recentlyFinishedManga,
      DiscoveryCarouselSectionType.trendingManga => trendingManga,
      DiscoveryCarouselSectionType.newlyAddedAnime => newlyAddedAnime,
      DiscoveryCarouselSectionType.newlyAddedManga => newlyAddedManga,
    };
    if (allowAdult) return List<MediaMin>.from(items);
    return items.where((m) => !m.isAdult).toList();
  }

  /// Returns whether additional pages exist for [section].
  bool sectionHasNextPage(DiscoveryCarouselSectionType section) {
    return switch (section) {
      DiscoveryCarouselSectionType.currentSeasonAnime =>
        currentSeasonAnimeHasNextPage,
      DiscoveryCarouselSectionType.trendingAnime => trendingAnimeHasNextPage,
      DiscoveryCarouselSectionType.nextSeasonAnime =>
        nextSeasonAnimeHasNextPage,
      DiscoveryCarouselSectionType.newThisYearManga =>
        newThisYearMangaHasNextPage,
      DiscoveryCarouselSectionType.recentlyFinishedManga =>
        recentlyFinishedMangaHasNextPage,
      DiscoveryCarouselSectionType.trendingManga => trendingMangaHasNextPage,
      DiscoveryCarouselSectionType.newlyAddedAnime =>
        newlyAddedAnimeHasNextPage,
      DiscoveryCarouselSectionType.newlyAddedManga =>
        newlyAddedMangaHasNextPage,
    };
  }

  /// Returns a copy with [items] and [hasNextPage] updated for [section].
  HomeDiscoveryData withSection(
    DiscoveryCarouselSectionType section, {
    required List<MediaMin> items,
    required bool hasNextPage,
  }) {
    return switch (section) {
      DiscoveryCarouselSectionType.currentSeasonAnime => copyWith(
        currentSeasonAnime: items,
        currentSeasonAnimeHasNextPage: hasNextPage,
      ),
      DiscoveryCarouselSectionType.trendingAnime => copyWith(
        trendingAnime: items,
        trendingAnimeHasNextPage: hasNextPage,
      ),
      DiscoveryCarouselSectionType.nextSeasonAnime => copyWith(
        nextSeasonAnime: items,
        nextSeasonAnimeHasNextPage: hasNextPage,
      ),
      DiscoveryCarouselSectionType.newThisYearManga => copyWith(
        newThisYearManga: items,
        newThisYearMangaHasNextPage: hasNextPage,
      ),
      DiscoveryCarouselSectionType.recentlyFinishedManga => copyWith(
        recentlyFinishedManga: items,
        recentlyFinishedMangaHasNextPage: hasNextPage,
      ),
      DiscoveryCarouselSectionType.trendingManga => copyWith(
        trendingManga: items,
        trendingMangaHasNextPage: hasNextPage,
      ),
      DiscoveryCarouselSectionType.newlyAddedAnime => copyWith(
        newlyAddedAnime: items,
        newlyAddedAnimeHasNextPage: hasNextPage,
      ),
      DiscoveryCarouselSectionType.newlyAddedManga => copyWith(
        newlyAddedManga: items,
        newlyAddedMangaHasNextPage: hasNextPage,
      ),
    };
  }

  /// Appends [page] items to [section], optionally filtering adult entries and deduplicating by ID.
  HomeDiscoveryData appendSectionPage(
    DiscoveryCarouselSectionType section,
    DiscoverySectionPageResult page, {
    bool allowAdult = false,
  }) {
    final seenIds = <int>{};
    final merged = <MediaMin>[];
    for (final item in itemsForSection(section, allowAdult: allowAdult)) {
      if (!allowAdult && item.isAdult) continue;
      if (seenIds.add(item.id)) {
        merged.add(item);
      }
    }
    for (final item in page.items) {
      if (!allowAdult && item.isAdult) continue;
      if (seenIds.add(item.id)) {
        merged.add(item);
      }
    }
    final hasMore = page.hasNextPage && page.items.isNotEmpty;
    return withSection(section, items: merged, hasNextPage: hasMore);
  }

  /// Filters [airingSoon] to eligible user-list anime airing within the 7-day window.
  List<AiringScheduleItem> filterUserListAiringSoon({
    required int nowEpochSeconds,
    Set<int> localUserAnimeIds = const <int>{},
    Set<int> excludedAnimeIds = const <int>{},
    int limit = maxAiringSoonItems,
    bool allowAdult = false,
  }) {
    final matching = airingSoon
        .where(
          (item) =>
              (allowAdult || !item.media.isAdult) &&
              item.isUpcoming(nowEpochSeconds) &&
              !excludedAnimeIds.contains(item.media.id) &&
              item.isEligibleStatus &&
              item.isOnUserList(localUserAnimeIds),
        )
        .toList();
    final deduplicated = _sortAndDeduplicateByMedia(matching);
    if (limit >= 0 && deduplicated.length > limit) {
      return deduplicated.take(limit).toList();
    }
    return deduplicated;
  }

  /// Filters [recommendedAnime] excluding listed, duplicate, and optionally adult entries.
  List<MediaMin> filterRecommendedAnime({
    Set<int> excludedMediaIds = const <int>{},
    bool allowAdult = false,
  }) => _filterRecommendedMedia(
    recommendedAnime,
    excludedMediaIds,
    allowAdult: allowAdult,
  );

  /// Filters [recommendedManga] excluding listed, duplicate, and optionally adult entries.
  List<MediaMin> filterRecommendedManga({
    Set<int> excludedMediaIds = const <int>{},
    bool allowAdult = false,
  }) => _filterRecommendedMedia(
    recommendedManga,
    excludedMediaIds,
    allowAdult: allowAdult,
  );

  static List<MediaMin> _filterRecommendedMedia(
    List<MediaMin> items,
    Set<int> excludedMediaIds, {
    required bool allowAdult,
  }) {
    final seenIds = <int>{};
    final filtered = <MediaMin>[];
    for (final item in items) {
      if (!allowAdult && item.isAdult) continue;
      if (excludedMediaIds.contains(item.id)) continue;
      if (seenIds.add(item.id)) {
        filtered.add(item);
      }
    }
    return filtered;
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

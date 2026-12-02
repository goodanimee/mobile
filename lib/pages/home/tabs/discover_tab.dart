import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/discovery/discovery.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:material_ui/material_ui.dart';

import '../../../api/ffi_core.dart';
import '../../../services/activity_service.dart';
import '../../../services/cache/cache.dart';
import '../../../services/discovery_service.dart';
import '../../../services/media_list_controller.dart';
import '../../../services/media_list_service.dart';
import '../../../services/user_service.dart';
import '../../../theme/theme.dart';
import '../../../utils/app_navigation.dart';
import '../../../utils/season_utils.dart';
import '../widgets/current_activity_section.dart';
import '../widgets/discovery_carousel_section.dart';
import '../widgets/season_badge.dart';
import '../widgets/stories_bar.dart';
import '../widgets/story_viewer_page.dart';

/// Main FYP Discovery & Stories tab.
class DiscoverTab extends StatefulWidget {
  /// Optional callback invoked when the user opens the Following activity feed.
  final VoidCallback? onOpenFollowingFeed;

  /// Optional test override for fetching discovery data.
  final Future<HomeDiscoveryData> Function()? fetchDiscovery;

  /// Optional test override for fetching subsequent pages of a carousel section.
  final Future<DiscoverySectionPageResult> Function(
    DiscoveryCarouselSectionType section,
    int page,
  )?
  fetchSectionPage;

  /// Optional test override for loading seen story activity IDs.
  final Future<Map<int, int>> Function()? loadSeenStories;

  /// Optional test override for persisting a seen story activity ID.
  final Future<Map<int, int>> Function({
    required int userId,
    required int activityId,
  })?
  markStorySeen;

  /// Optional test override for current activity entries.
  final List<MediaListEntryWithMedia>? currentEntriesOverride;

  /// Optional test override for current activity `+1` progress increment.
  final Future<void> Function(MediaListEntryWithMedia entry)?
  onIncrementCurrentOverride;

  /// Optional test override for the reference epoch timestamp in seconds.
  final int? nowEpochOverride;

  /// Creates the discover tab.
  const DiscoverTab({
    super.key,
    this.onOpenFollowingFeed,
    this.fetchDiscovery,
    this.fetchSectionPage,
    this.loadSeenStories,
    this.markStorySeen,
    this.currentEntriesOverride,
    this.onIncrementCurrentOverride,
    this.nowEpochOverride,
  });

  @override
  State<DiscoverTab> createState() => _DiscoverTabState();
}

class _DiscoverTabState extends State<DiscoverTab> {
  static const Set<MediaListStatus> _eligibleAiringStatuses = <MediaListStatus>{
    MediaListStatus.current,
    MediaListStatus.repeating,
    MediaListStatus.planning,
    MediaListStatus.paused,
  };

  static const Set<MediaListStatus> _excludedAiringStatuses = <MediaListStatus>{
    MediaListStatus.dropped,
    MediaListStatus.completed,
  };

  final Map<DiscoveryCarouselSectionType, int> _sectionPage =
      <DiscoveryCarouselSectionType, int>{};
  final Map<DiscoveryCarouselSectionType, bool> _sectionHasMore =
      <DiscoveryCarouselSectionType, bool>{};
  final Set<DiscoveryCarouselSectionType> _loadingSections =
      <DiscoveryCarouselSectionType>{};

  HomeDiscoveryData? _data;
  Map<int, int> _seenStories = <int, int>{};
  bool _isLoading = true;
  String? _error;
  Timer? _retryTimer;
  StreamSubscription<int>? _deletedSub;
  StreamSubscription<ActivityUpdateEvent>? _updatedSub;

  @override
  void initState() {
    super.initState();
    if (widget.currentEntriesOverride == null) {
      MediaListController.anime.addListener(_onMediaListChanged);
      MediaListController.manga.addListener(_onMediaListChanged);
    }
    _deletedSub = ActivityService.deletedActivityStream.listen((activityId) {
      final currentData = _data;
      if (!mounted || currentData == null) return;
      if (!currentData.stories.any((s) => s.id == activityId)) return;
      setState(() {
        _data = currentData.copyWith(
          stories: currentData.stories
              .where((s) => s.id != activityId)
              .toList(growable: false),
        );
      });
    });
    _updatedSub = ActivityService.updatedActivityStream.listen((event) {
      final updated = event.activity;
      final currentData = _data;
      if (!mounted || currentData == null) return;
      if (!currentData.stories.any((s) => s.id == updated.id)) return;
      setState(() {
        _data = currentData.copyWith(
          stories: currentData.stories
              .map((s) => s.id == updated.id ? updated : s)
              .toList(growable: false),
        );
      });
    });
    unawaited(_loadData());
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    _deletedSub?.cancel();
    _updatedSub?.cancel();
    if (widget.currentEntriesOverride == null) {
      MediaListController.anime.removeListener(_onMediaListChanged);
      MediaListController.manga.removeListener(_onMediaListChanged);
    }
    super.dispose();
  }

  void _onMediaListChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  int get _nowEpoch {
    if (widget.nowEpochOverride != null) {
      return widget.nowEpochOverride!;
    }
    return DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
  }

  DateTime get _nowDateTime {
    return DateTime.fromMillisecondsSinceEpoch(_nowEpoch * 1000, isUtc: true);
  }

  Future<Set<int>> _resolveEligibleUserAnimeIdsForFetch() async {
    if (widget.currentEntriesOverride != null) {
      return _collectEligibleUserAnimeIds();
    }
    if (MediaListController.anime.lists.isNotEmpty) {
      return _collectEligibleUserAnimeIds(MediaListController.anime.lists);
    }
    try {
      final userId = await UserService.getUserId();
      if (userId == null) {
        return <int>{};
      }
      final lists = await MediaListService.getLists(userId, 'ANIME');
      return _collectEligibleUserAnimeIds(lists);
    } catch (_) {
      return <int>{};
    }
  }

  void _resetPaginationState(HomeDiscoveryData loadedData) {
    _loadingSections.clear();
    for (final section in DiscoveryCarouselSectionType.values) {
      _sectionPage[section] = 1;
      _sectionHasMore[section] = _initialSectionHasMore(loadedData, section);
    }
  }

  bool _initialSectionHasMore(
    HomeDiscoveryData data,
    DiscoveryCarouselSectionType section,
  ) {
    return switch (section) {
      DiscoveryCarouselSectionType.currentSeasonAnime =>
        data.currentSeasonAnimeHasNextPage,
      DiscoveryCarouselSectionType.trendingAnime =>
        data.trendingAnimeHasNextPage,
      DiscoveryCarouselSectionType.nextSeasonAnime =>
        data.nextSeasonAnimeHasNextPage,
      DiscoveryCarouselSectionType.newThisYearManga =>
        data.newThisYearMangaHasNextPage,
      DiscoveryCarouselSectionType.recentlyFinishedManga =>
        data.recentlyFinishedMangaHasNextPage,
      DiscoveryCarouselSectionType.trendingManga =>
        data.trendingMangaHasNextPage,
      DiscoveryCarouselSectionType.newlyAddedAnime =>
        data.newlyAddedAnimeHasNextPage,
      DiscoveryCarouselSectionType.newlyAddedManga =>
        data.newlyAddedMangaHasNextPage,
    };
  }

  static List<MediaMin> _nonAdult(List<MediaMin> items) {
    return items.where((m) => !m.isAdult).toList();
  }

  List<MediaMin> _itemsForSection(
    HomeDiscoveryData data,
    DiscoveryCarouselSectionType section,
  ) {
    return switch (section) {
      DiscoveryCarouselSectionType.currentSeasonAnime => _nonAdult(
        data.currentSeasonAnime,
      ),
      DiscoveryCarouselSectionType.trendingAnime => _nonAdult(
        data.trendingAnime,
      ),
      DiscoveryCarouselSectionType.nextSeasonAnime => _nonAdult(
        data.nextSeasonAnime,
      ),
      DiscoveryCarouselSectionType.newThisYearManga => _nonAdult(
        data.newThisYearManga,
      ),
      DiscoveryCarouselSectionType.recentlyFinishedManga => _nonAdult(
        data.recentlyFinishedManga,
      ),
      DiscoveryCarouselSectionType.trendingManga => _nonAdult(
        data.trendingManga,
      ),
      DiscoveryCarouselSectionType.newlyAddedAnime => _nonAdult(
        data.newlyAddedAnime,
      ),
      DiscoveryCarouselSectionType.newlyAddedManga => _nonAdult(
        data.newlyAddedManga,
      ),
    };
  }

  HomeDiscoveryData _withSectionUpdate(
    HomeDiscoveryData data,
    DiscoveryCarouselSectionType section,
    List<MediaMin> items,
    bool hasNextPage,
  ) {
    return switch (section) {
      DiscoveryCarouselSectionType.currentSeasonAnime => data.copyWith(
        currentSeasonAnime: items,
        currentSeasonAnimeHasNextPage: hasNextPage,
      ),
      DiscoveryCarouselSectionType.trendingAnime => data.copyWith(
        trendingAnime: items,
        trendingAnimeHasNextPage: hasNextPage,
      ),
      DiscoveryCarouselSectionType.nextSeasonAnime => data.copyWith(
        nextSeasonAnime: items,
        nextSeasonAnimeHasNextPage: hasNextPage,
      ),
      DiscoveryCarouselSectionType.newThisYearManga => data.copyWith(
        newThisYearManga: items,
        newThisYearMangaHasNextPage: hasNextPage,
      ),
      DiscoveryCarouselSectionType.recentlyFinishedManga => data.copyWith(
        recentlyFinishedManga: items,
        recentlyFinishedMangaHasNextPage: hasNextPage,
      ),
      DiscoveryCarouselSectionType.trendingManga => data.copyWith(
        trendingManga: items,
        trendingMangaHasNextPage: hasNextPage,
      ),
      DiscoveryCarouselSectionType.newlyAddedAnime => data.copyWith(
        newlyAddedAnime: items,
        newlyAddedAnimeHasNextPage: hasNextPage,
      ),
      DiscoveryCarouselSectionType.newlyAddedManga => data.copyWith(
        newlyAddedManga: items,
        newlyAddedMangaHasNextPage: hasNextPage,
      ),
    };
  }

  static List<MediaMin> _mergeDeduplicatedMedia(
    List<MediaMin> existing,
    List<MediaMin> incoming,
  ) {
    final seenIds = <int>{};
    final merged = <MediaMin>[];
    for (final item in existing) {
      if (item.isAdult) continue;
      if (seenIds.add(item.id)) {
        merged.add(item);
      }
    }
    for (final item in incoming) {
      if (item.isAdult) continue;
      if (seenIds.add(item.id)) {
        merged.add(item);
      }
    }
    return merged;
  }

  Future<void> _loadMoreSection(DiscoveryCarouselSectionType section) async {
    if (_data == null) return;
    if (!(_sectionHasMore[section] ?? false)) return;
    if (_loadingSections.contains(section)) return;

    setState(() {
      _loadingSections.add(section);
    });

    final nextPage = (_sectionPage[section] ?? 1) + 1;
    try {
      final result = widget.fetchSectionPage != null
          ? await widget.fetchSectionPage!(section, nextPage)
          : await DiscoveryService.getDiscoverySectionPage(
              section: section,
              page: nextPage,
              now: _nowDateTime,
              onBackgroundError: (error) {
                if (mounted && error is RateLimitException) {
                  AppNavigation.showRateLimitToast();
                }
              },
            );

      if (!mounted) return;
      final currentData = _data;
      if (currentData == null) return;

      final merged = _mergeDeduplicatedMedia(
        _itemsForSection(currentData, section),
        result.items,
      );
      final hasMore = result.hasNextPage && result.items.isNotEmpty;

      setState(() {
        _data = _withSectionUpdate(currentData, section, merged, hasMore);
        _sectionPage[section] = result.currentPage > 0
            ? result.currentPage
            : nextPage;
        _sectionHasMore[section] = hasMore;
      });
    } on RateLimitException {
      if (mounted) {
        AppNavigation.showRateLimitToast();
      }
    } catch (_) {
    } finally {
      if (mounted) {
        setState(() {
          _loadingSections.remove(section);
        });
      }
    }
  }

  Future<Map<int, int>> _loadSeenStories() {
    return widget.loadSeenStories != null
        ? widget.loadSeenStories!()
        : DiscoveryService.getSeenStoryActivityIds();
  }

  Future<void> _loadData({bool forceRefresh = false}) async {
    _retryTimer?.cancel();
    _retryTimer = null;

    if (_data == null) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    if (!forceRefresh && widget.fetchDiscovery == null) {
      final cacheResults = await Future.wait<Object?>([
        DiscoveryService.getCachedHomeDiscovery(now: _nowDateTime),
        _loadSeenStories(),
      ]);
      if (!mounted) return;
      final cached = cacheResults[0] as CachedRead<HomeDiscoveryData>?;
      final seen = Map<int, int>.from(cacheResults[1]! as Map<int, int>);
      if (cached != null) {
        setState(() {
          _data = cached.value;
          _seenStories = seen;
          _resetPaginationState(cached.value);
          _isLoading = false;
          _error = null;
        });
        if (cached.isFresh || !RateLimitGuard.canRunBackgroundRefresh()) {
          return;
        }
      }
    }

    try {
      final Future<HomeDiscoveryData> discoveryFuture;
      if (widget.fetchDiscovery != null) {
        discoveryFuture = widget.fetchDiscovery!();
      } else {
        final eligibleIds = await _resolveEligibleUserAnimeIdsForFetch();
        discoveryFuture = DiscoveryService.getHomeDiscovery(
          now: _nowDateTime,
          airingMediaIds: eligibleIds.toList(),
          forceRefresh: forceRefresh || _data != null,
        );
      }

      final results = await Future.wait<Object>([
        discoveryFuture,
        _loadSeenStories(),
      ]);

      if (!mounted) return;
      final loadedData = results[0] as HomeDiscoveryData;
      setState(() {
        _data = loadedData;
        _seenStories = Map<int, int>.from(results[1] as Map<int, int>);
        _resetPaginationState(loadedData);
        _isLoading = false;
        _error = null;
      });
    } on RateLimitException catch (e) {
      if (!mounted) return;
      if (_data != null) {
        setState(() {
          _isLoading = false;
          _error = null;
        });
        AppNavigation.showRateLimitToast();
        return;
      }
      setState(() {
        _isLoading = true;
        _error = null;
      });
      AppNavigation.showDelayedLoadToast();
      final retrySeconds = e.retryAfterSeconds > 0 ? e.retryAfterSeconds : 60;
      _retryTimer = Timer(
        Duration(seconds: retrySeconds),
        () => unawaited(_loadData()),
      );
    } catch (e) {
      if (!mounted) return;
      if (_data != null) {
        setState(() => _isLoading = false);
        return;
      }
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Set<int> _collectUserAnimeIds(
    Set<MediaListStatus> targetStatuses, {
    List<MediaList>? listsOverride,
    bool skipAdult = false,
  }) {
    final ids = <int>{};
    if (widget.currentEntriesOverride != null) {
      for (final entry in widget.currentEntriesOverride!) {
        if (skipAdult && entry.media.isAdult) continue;
        if (entry.media.type.toUpperCase() != 'ANIME') continue;
        final status = entry.status;
        if (status != null && targetStatuses.contains(status)) {
          ids.add(entry.media.id);
        }
      }
      return ids;
    }

    final lists = listsOverride ?? MediaListController.anime.lists;
    for (final list in lists) {
      if (list.isCustomList) continue;
      for (final entry in list.entries) {
        if (skipAdult && entry.media.isAdult) continue;
        final status = entry.status ?? list.status;
        if (status != null && targetStatuses.contains(status)) {
          ids.add(entry.media.id);
        }
      }
    }
    return ids;
  }

  Set<int> _collectEligibleUserAnimeIds([List<MediaList>? listsOverride]) =>
      _collectUserAnimeIds(
        _eligibleAiringStatuses,
        listsOverride: listsOverride,
        skipAdult: true,
      );

  Set<int> _collectExcludedUserAnimeIds([List<MediaList>? listsOverride]) {
    final eligible = _collectEligibleUserAnimeIds(listsOverride);
    return _collectUserAnimeIds(
      _excludedAiringStatuses,
      listsOverride: listsOverride,
    )..removeAll(eligible);
  }

  Set<int> _collectAllUserMediaIds(
    List<MediaList> lists, {
    String? overrideMediaType,
  }) {
    final ids = <int>{};
    if (widget.currentEntriesOverride != null) {
      for (final entry in widget.currentEntriesOverride!) {
        if (overrideMediaType != null &&
            entry.media.type.toUpperCase() != overrideMediaType) {
          continue;
        }
        ids.add(entry.media.id);
      }
      return ids;
    }

    for (final list in lists) {
      for (final entry in list.entries) {
        ids.add(entry.media.id);
      }
    }
    return ids;
  }

  void _applyOptimisticSeen(int userId, int activityId) {
    if (!mounted) return;
    final currentMax = _seenStories[userId] ?? 0;
    if (activityId > currentMax) {
      setState(() {
        _seenStories = <int, int>{..._seenStories, userId: activityId};
      });
    }
  }

  Future<void> _handleStorySeen(int userId, int activityId) async {
    final currentMax = _seenStories[userId] ?? 0;
    if (activityId > currentMax && mounted) {
      if (SchedulerBinding.instance.schedulerPhase ==
          SchedulerPhase.persistentCallbacks) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _applyOptimisticSeen(userId, activityId);
        });
      } else {
        _applyOptimisticSeen(userId, activityId);
      }
    }

    final updated = widget.markStorySeen != null
        ? await widget.markStorySeen!(userId: userId, activityId: activityId)
        : await DiscoveryService.markStorySeen(
            userId: userId,
            activityId: activityId,
          );
    if (mounted) {
      setState(() {
        _seenStories = Map<int, int>.from(updated);
      });
    }
  }

  void _handleActivityUpdated(UserActivity updatedActivity) {
    final currentData = _data;
    if (currentData == null || !mounted) return;
    final updatedStories = currentData.stories
        .map((s) => s.id == updatedActivity.id ? updatedActivity : s)
        .toList();
    setState(() {
      _data = currentData.copyWith(stories: updatedStories);
    });
    unawaited(
      DiscoveryService.patchCachedStoryActivity(
        updatedActivity,
        now: _nowDateTime,
      ),
    );
  }

  Future<void> _openStoryViewer(
    List<UserStoryGroup> groups,
    int initialGroupIndex,
  ) async {
    final snapshotSeen = Map<int, int>.from(_seenStories);
    final session = UserStoryGroup.buildViewerSession(
      allGroups: groups,
      initialGroupIndex: initialGroupIndex,
      seenMaxActivityIdByUser: snapshotSeen,
    );
    if (session.groups.isEmpty) return;

    await Navigator.of(context).push<void>(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) =>
            StoryViewerPage(
              groups: session.groups,
              initialGroupIndex: session.initialIndex,
              seenMaxActivityIdByUser: snapshotSeen,
              onStorySeen: _handleStorySeen,
              onActivityUpdated: _handleActivityUpdated,
            ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  Widget _buildPaginatedCarousel({
    required String title,
    required DiscoveryCarouselSectionType section,
    required List<MediaMin> items,
    Widget? titleTrailing,
  }) {
    return DiscoveryCarouselSection(
      title: title,
      items: items,
      titleTrailing: titleTrailing,
      hasMore: _sectionHasMore[section] ?? false,
      isLoadingMore: _loadingSections.contains(section),
      onLoadMore: () => _loadMoreSection(section),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _data == null) {
      return _buildLoadingSkeleton(context);
    }

    if (_error != null && _data == null) {
      return AppErrorView(
        message: 'Failed to load discovery feed: $_error',
        onRetry: () => _loadData(forceRefresh: true),
      );
    }

    final data = _data ?? const HomeDiscoveryData();
    final now = _nowEpoch;
    final currentSeason = SeasonUtils.currentSeason(_nowDateTime);
    final nextSeason = SeasonUtils.nextSeason(_nowDateTime);
    final eligibleAnimeIds = _collectEligibleUserAnimeIds();
    final excludedAnimeIds = _collectExcludedUserAnimeIds();

    final storyGroups = UserStoryGroup.groupActivities(
      data.stories,
      seenMaxActivityIdByUser: _seenStories,
    );
    final userAiring = data.filterUserListAiringSoon(
      nowEpochSeconds: now,
      localUserAnimeIds: eligibleAnimeIds,
      excludedAnimeIds: excludedAnimeIds,
    );
    final currentSeasonAnime = _nonAdult(data.currentSeasonAnime);
    final trendingAnime = _nonAdult(data.trendingAnime);
    final nextSeasonAnime = _nonAdult(data.nextSeasonAnime);
    final newThisYearManga = _nonAdult(data.newThisYearManga);
    final recentlyFinishedManga = _nonAdult(data.recentlyFinishedManga);
    final trendingManga = _nonAdult(data.trendingManga);
    final excludedAllAnimeIds = _collectAllUserMediaIds(
      MediaListController.anime.lists,
      overrideMediaType: 'ANIME',
    );
    final excludedAllMangaIds = _collectAllUserMediaIds(
      MediaListController.manga.lists,
      overrideMediaType: 'MANGA',
    );
    final recommendedAnime = data.filterRecommendedAnime(
      excludedMediaIds: excludedAllAnimeIds,
    );
    final recommendedManga = data.filterRecommendedManga(
      excludedMediaIds: excludedAllMangaIds,
    );
    final newlyAddedAnime = _nonAdult(data.newlyAddedAnime);
    final newlyAddedManga = _nonAdult(data.newlyAddedManga);

    return RefreshIndicator(
      onRefresh: () => _loadData(forceRefresh: true),
      color: paletteBlue,
      backgroundColor: hoverBgColor,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 16, bottom: 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StoriesBar(
              groups: storyGroups,
              seenMaxActivityIdByUser: _seenStories,
              onTapGroup: (index) => _openStoryViewer(storyGroups, index),
              onOpenFollowingFeed: widget.onOpenFollowingFeed,
            ),
            const SizedBox(height: 20),
            CurrentActivitySection(
              entriesOverride: widget.currentEntriesOverride,
              onIncrementOverride: widget.onIncrementCurrentOverride,
            ),
            if (userAiring.isNotEmpty) ...[
              const SizedBox(height: 24),
              DiscoveryCarouselSection.airing(
                title: 'Up Next',
                items: userAiring,
                nowEpochSeconds: now,
              ),
            ],
            if (currentSeasonAnime.isNotEmpty) ...[
              const SizedBox(height: 24),
              _buildPaginatedCarousel(
                title: 'This Season',
                section: DiscoveryCarouselSectionType.currentSeasonAnime,
                items: currentSeasonAnime,
                titleTrailing: SeasonBadge(seasonYear: currentSeason),
              ),
            ],
            if (nextSeasonAnime.isNotEmpty) ...[
              const SizedBox(height: 24),
              _buildPaginatedCarousel(
                title: 'Coming Soon',
                section: DiscoveryCarouselSectionType.nextSeasonAnime,
                items: nextSeasonAnime,
                titleTrailing: SeasonBadge(seasonYear: nextSeason),
              ),
            ],
            if (newThisYearManga.isNotEmpty) ...[
              const SizedBox(height: 24),
              _buildPaginatedCarousel(
                title: 'Hot Manga',
                section: DiscoveryCarouselSectionType.newThisYearManga,
                items: newThisYearManga,
                titleTrailing: YearBadge(year: _nowDateTime.year),
              ),
            ],
            if (recentlyFinishedManga.isNotEmpty) ...[
              const SizedBox(height: 24),
              _buildPaginatedCarousel(
                title: 'Recently Finished Manga',
                section: DiscoveryCarouselSectionType.recentlyFinishedManga,
                items: recentlyFinishedManga,
              ),
            ],
            if (trendingAnime.isNotEmpty) ...[
              const SizedBox(height: 24),
              _buildPaginatedCarousel(
                title: 'Trending Anime',
                section: DiscoveryCarouselSectionType.trendingAnime,
                items: trendingAnime,
              ),
            ],
            if (trendingManga.isNotEmpty) ...[
              const SizedBox(height: 24),
              _buildPaginatedCarousel(
                title: 'Trending Manga',
                section: DiscoveryCarouselSectionType.trendingManga,
                items: trendingManga,
              ),
            ],
            if (recommendedAnime.isNotEmpty) ...[
              const SizedBox(height: 24),
              DiscoveryCarouselSection(
                title: 'Recommended Anime',
                items: recommendedAnime,
              ),
            ],
            if (recommendedManga.isNotEmpty) ...[
              const SizedBox(height: 24),
              DiscoveryCarouselSection(
                title: 'Recommended Manga',
                items: recommendedManga,
              ),
            ],
            if (newlyAddedAnime.isNotEmpty) ...[
              const SizedBox(height: 24),
              _buildPaginatedCarousel(
                title: 'Fresh Anime',
                section: DiscoveryCarouselSectionType.newlyAddedAnime,
                items: newlyAddedAnime,
              ),
            ],
            if (newlyAddedManga.isNotEmpty) ...[
              const SizedBox(height: 24),
              _buildPaginatedCarousel(
                title: 'Fresh Manga',
                section: DiscoveryCarouselSectionType.newlyAddedManga,
                items: newlyAddedManga,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingSkeleton(BuildContext context) {
    final avatarSize = getResponsiveSize(context, 62);
    final cardWidth = getResponsiveSize(context, 126);
    final cardHeight = getResponsiveSize(context, 184);

    return SkeletonShimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 16, bottom: 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: SkeletonBox(width: 140, height: 20),
            ),
            SizedBox(
              height: getResponsiveSize(context, 90),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: 6,
                separatorBuilder: (context, index) => const SizedBox(width: 14),
                itemBuilder: (context, index) {
                  return Column(
                    children: [
                      SkeletonBox(
                        width: avatarSize,
                        height: avatarSize,
                        borderRadius: avatarSize / 2,
                      ),
                      const SizedBox(height: 8),
                      const SkeletonBox(width: 48, height: 10),
                    ],
                  );
                },
              ),
            ),
            for (var section = 0; section < 3; section++) ...[
              const SizedBox(height: 24),
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: SkeletonBox(width: 160, height: 20),
              ),
              SizedBox(
                height: cardHeight,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: 4,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    return SkeletonBox(
                      width: cardWidth,
                      height: cardHeight,
                      borderRadius: 12,
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/discovery/discovery.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:material_ui/material_ui.dart';

import '../../../api/ffi_core.dart';
import '../../../services/activity_service.dart';
import '../../../services/app_settings_service.dart';
import '../../../services/cache/cache.dart';
import '../../../services/discovery_service.dart';
import '../../../services/media_list_controller.dart';
import '../../../services/media_list_service.dart';
import '../../../services/user_service.dart';
import '../../../theme/theme.dart';
import '../../../utils/app_navigation.dart';
import '../../../utils/paged_list_controller.dart';
import '../../../utils/season_utils.dart';
import '../story_viewer_page.dart';
import '../widgets/current_activity_section.dart';
import '../widgets/discovery_carousel_section.dart';
import '../widgets/season_badge.dart';
import '../widgets/stories_bar.dart';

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
  final Set<DiscoveryCarouselSectionType> _loadingSections =
      <DiscoveryCarouselSectionType>{};

  HomeDiscoveryData? _data;
  Map<int, int> _seenStories = <int, int>{};
  bool _isLoading = true;
  String? _error;
  final RateLimitRetryRunner _retryRunner = RateLimitRetryRunner();
  StreamSubscription<int>? _deletedSub;
  StreamSubscription<ActivityUpdateEvent>? _updatedSub;

  @override
  void initState() {
    super.initState();
    AppSettingsService.adultDiscoverListenable.addListener(
      _onAdultDiscoverChanged,
    );
    AppSettingsService.adultActivitiesListenable.addListener(
      _onAdultActivitiesChanged,
    );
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
    AppSettingsService.adultDiscoverListenable.removeListener(
      _onAdultDiscoverChanged,
    );
    AppSettingsService.adultActivitiesListenable.removeListener(
      _onAdultActivitiesChanged,
    );
    _retryRunner.dispose();
    _deletedSub?.cancel();
    _updatedSub?.cancel();
    if (widget.currentEntriesOverride == null) {
      MediaListController.anime.removeListener(_onMediaListChanged);
      MediaListController.manga.removeListener(_onMediaListChanged);
    }
    super.dispose();
  }

  void _onAdultDiscoverChanged() {
    if (!mounted) return;
    unawaited(_loadData());
  }

  void _onAdultActivitiesChanged() {
    if (mounted) {
      setState(() {});
    }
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

  void _resetPaginationState() {
    _loadingSections.clear();
    for (final section in DiscoveryCarouselSectionType.values) {
      _sectionPage[section] = 1;
    }
  }

  Future<void> _loadMoreSection(DiscoveryCarouselSectionType section) async {
    if (_data == null) return;
    if (!_data!.sectionHasNextPage(section)) return;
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
      if (currentData == null || !currentData.sectionHasNextPage(section)) {
        return;
      }

      setState(() {
        _data = currentData.appendSectionPage(
          section,
          result,
          allowAdult: AppSettingsService.effectiveIncludeAdultInDiscover,
        );
        _sectionPage[section] = result.currentPage > 0
            ? result.currentPage
            : nextPage;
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
    _retryRunner.cancel();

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
          _resetPaginationState();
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
        _resetPaginationState();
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
      _retryRunner.schedule(e.retryAfterSeconds, () => unawaited(_loadData()));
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
        skipAdult: !AppSettingsService.effectiveIncludeAdultInDiscover,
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

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _data == null) {
      return Skeleton.discover();
    }

    if (_error != null && _data == null) {
      return AppErrorView(
        message: 'Failed to load discovery feed: $_error',
        onRetry: () => _loadData(forceRefresh: true),
      );
    }

    final data = _data ?? const HomeDiscoveryData();
    final allowDiscoverAdult =
        AppSettingsService.effectiveIncludeAdultInDiscover;
    final allowActivityAdult =
        AppSettingsService.effectiveDisplayAdultActivities;
    final now = _nowEpoch;
    final currentSeason = SeasonUtils.currentSeason(_nowDateTime);
    final nextSeason = SeasonUtils.nextSeason(_nowDateTime);
    final eligibleAnimeIds = _collectEligibleUserAnimeIds();
    final excludedAnimeIds = _collectExcludedUserAnimeIds();

    final storyGroups = UserStoryGroup.groupActivities(
      data.stories,
      seenMaxActivityIdByUser: _seenStories,
      allowAdult: allowActivityAdult,
    );
    final userAiring = data.filterUserListAiringSoon(
      nowEpochSeconds: now,
      localUserAnimeIds: eligibleAnimeIds,
      excludedAnimeIds: excludedAnimeIds,
      allowAdult: allowDiscoverAdult,
    );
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
      allowAdult: allowDiscoverAdult,
    );
    final recommendedManga = data.filterRecommendedManga(
      excludedMediaIds: excludedAllMangaIds,
      allowAdult: allowDiscoverAdult,
    );

    final sections = <_CarouselSectionSpec>[
      _CarouselSectionSpec(
        title: 'This Season',
        items: data.itemsForSection(
          DiscoveryCarouselSectionType.currentSeasonAnime,
          allowAdult: allowDiscoverAdult,
        ),
        section: DiscoveryCarouselSectionType.currentSeasonAnime,
        titleTrailing: SeasonBadge(seasonYear: currentSeason),
      ),
      _CarouselSectionSpec(
        title: 'Coming Soon',
        items: data.itemsForSection(
          DiscoveryCarouselSectionType.nextSeasonAnime,
          allowAdult: allowDiscoverAdult,
        ),
        section: DiscoveryCarouselSectionType.nextSeasonAnime,
        titleTrailing: SeasonBadge(seasonYear: nextSeason),
      ),
      _CarouselSectionSpec(
        title: 'Hot Manga',
        items: data.itemsForSection(
          DiscoveryCarouselSectionType.newThisYearManga,
          allowAdult: allowDiscoverAdult,
        ),
        section: DiscoveryCarouselSectionType.newThisYearManga,
        titleTrailing: YearBadge(year: _nowDateTime.year),
      ),
      _CarouselSectionSpec(
        title: 'Recently Finished Manga',
        items: data.itemsForSection(
          DiscoveryCarouselSectionType.recentlyFinishedManga,
          allowAdult: allowDiscoverAdult,
        ),
        section: DiscoveryCarouselSectionType.recentlyFinishedManga,
      ),
      _CarouselSectionSpec(
        title: 'Trending Anime',
        items: data.itemsForSection(
          DiscoveryCarouselSectionType.trendingAnime,
          allowAdult: allowDiscoverAdult,
        ),
        section: DiscoveryCarouselSectionType.trendingAnime,
      ),
      _CarouselSectionSpec(
        title: 'Trending Manga',
        items: data.itemsForSection(
          DiscoveryCarouselSectionType.trendingManga,
          allowAdult: allowDiscoverAdult,
        ),
        section: DiscoveryCarouselSectionType.trendingManga,
      ),
      _CarouselSectionSpec(title: 'Recommended Anime', items: recommendedAnime),
      _CarouselSectionSpec(title: 'Recommended Manga', items: recommendedManga),
      _CarouselSectionSpec(
        title: 'Fresh Anime',
        items: data.itemsForSection(
          DiscoveryCarouselSectionType.newlyAddedAnime,
          allowAdult: allowDiscoverAdult,
        ),
        section: DiscoveryCarouselSectionType.newlyAddedAnime,
      ),
      _CarouselSectionSpec(
        title: 'Fresh Manga',
        items: data.itemsForSection(
          DiscoveryCarouselSectionType.newlyAddedManga,
          allowAdult: allowDiscoverAdult,
        ),
        section: DiscoveryCarouselSectionType.newlyAddedManga,
      ),
    ];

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
            for (final spec in sections)
              if (spec.items.isNotEmpty) ...[
                const SizedBox(height: 24),
                DiscoveryCarouselSection(
                  title: spec.title,
                  items: spec.items,
                  titleTrailing: spec.titleTrailing,
                  hasMore:
                      spec.section != null &&
                      data.sectionHasNextPage(spec.section!),
                  isLoadingMore:
                      spec.section != null &&
                      _loadingSections.contains(spec.section!),
                  onLoadMore: spec.section != null
                      ? () => _loadMoreSection(spec.section!)
                      : null,
                ),
              ],
          ],
        ),
      ),
    );
  }
}

class _CarouselSectionSpec {
  final String title;
  final List<MediaMin> items;
  final DiscoveryCarouselSectionType? section;
  final Widget? titleTrailing;

  const _CarouselSectionSpec({
    required this.title,
    required this.items,
    this.section,
    this.titleTrailing,
  });
}

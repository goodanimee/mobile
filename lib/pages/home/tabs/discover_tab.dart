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
import '../story_viewer_page.dart';
import '../widgets/current_activity_section.dart';
import '../widgets/discover_sections_builder.dart';
import '../widgets/discovery_carousel_section.dart';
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

  /// Creates the mutable state for [DiscoverTab].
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

  int _loadGeneration = 0;
  int _mediaListRevision = 0;
  bool _lastEffectiveAdultDiscover = false;
  HomeDiscoveryData? _data;
  Map<int, int> _seenStories = <int, int>{};
  bool _isLoading = true;
  String? _error;
  HomeDiscoveryData? _cData;
  Map<int, int>? _cSeen;
  bool? _cDiscoverAdult;
  bool? _cActivityAdult;
  int? _cNow;
  int? _cListRev;
  List<MediaListEntryWithMedia>? _cEntriesOverride;
  List<UserStoryGroup> _cStoryGroups = const [];
  List<AiringScheduleItem> _cUserAiring = const [];
  List<MediaMin> _cRecAnime = const [];
  List<MediaMin> _cRecManga = const [];
  final RateLimitRetryRunner _retryRunner = RateLimitRetryRunner();
  StreamSubscription<int>? _deletedSub;
  StreamSubscription<ActivityUpdateEvent>? _updatedSub;

  /// Subscribes to settings and activity streams and loads discovery data.
  @override
  void initState() {
    super.initState();
    _lastEffectiveAdultDiscover =
        AppSettingsService.effectiveIncludeAdultInDiscover;
    AppSettingsService.discoverLayout.addListener(_onDiscoverLayoutChanged);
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

  /// Removes listeners and cancels active subscriptions.
  @override
  void dispose() {
    AppSettingsService.discoverLayout.removeListener(_onDiscoverLayoutChanged);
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

  void _onDiscoverLayoutChanged() {
    if (!mounted) return;
    setState(() {});
    if (widget.fetchDiscovery == null) {
      unawaited(_fillMissingSections());
    }
  }

  Future<void> _fillMissingSections() async {
    final generation = _loadGeneration;
    try {
      final layout = AppSettingsService.discoverLayout.value;
      final eligibleIds = await _resolveEligibleUserAnimeIdsForFetch();
      if (!mounted || generation != _loadGeneration) return;
      final updated = await DiscoveryService.getHomeDiscovery(
        now: _nowDateTime,
        airingMediaIds: eligibleIds.toList(),
        layout: layout,
        includeLive: false,
      );
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _data = updated;
      });
    } catch (_) {}
  }

  void _onAdultDiscoverChanged() {
    if (!mounted) return;
    final next = AppSettingsService.effectiveIncludeAdultInDiscover;
    if (next == _lastEffectiveAdultDiscover) return;
    _lastEffectiveAdultDiscover = next;
    unawaited(_loadData());
  }

  void _onAdultActivitiesChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _onMediaListChanged() {
    _mediaListRevision++;
    if (mounted) {
      setState(() {});
    }
  }

  int get _nowEpoch {
    if (widget.nowEpochOverride != null) {
      return widget.nowEpochOverride!;
    }
    return (DateTime.now().toUtc().millisecondsSinceEpoch ~/ 60000) * 60;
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

    final generation = _loadGeneration;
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
                if (mounted &&
                    generation == _loadGeneration &&
                    error is RateLimitException) {
                  AppNavigation.showRateLimitToast();
                }
              },
            );

      if (!mounted || generation != _loadGeneration) return;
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
      if (mounted && generation == _loadGeneration) {
        AppNavigation.showRateLimitToast();
      }
    } catch (_) {
    } finally {
      if (mounted && generation == _loadGeneration) {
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
    final generation = ++_loadGeneration;
    _retryRunner.cancel();

    if (_data == null || _loadingSections.isNotEmpty) {
      setState(() {
        _loadingSections.clear();
        if (_data == null) {
          _isLoading = true;
          _error = null;
        }
      });
    }

    if (!forceRefresh && widget.fetchDiscovery == null) {
      final cacheResults = await Future.wait<Object?>([
        DiscoveryService.getCachedHomeDiscovery(now: _nowDateTime),
        _loadSeenStories(),
      ]);
      if (!mounted || generation != _loadGeneration) return;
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
      final extraRefreshFutures = <Future<void>>[];
      if (widget.fetchDiscovery != null) {
        discoveryFuture = widget.fetchDiscovery!();
      } else {
        final layout = AppSettingsService.discoverLayout.value;
        if (forceRefresh && widget.currentEntriesOverride == null) {
          extraRefreshFutures.add(
            MediaListController.manga
                .fetchLists(forceRefresh: true)
                .catchError((_) {}),
          );
          if (layout.enabled.contains(DiscoverSectionKey.upNext)) {
            await MediaListController.anime
                .fetchLists(forceRefresh: true)
                .catchError((_) {});
            if (!mounted || generation != _loadGeneration) return;
          } else {
            extraRefreshFutures.add(
              MediaListController.anime
                  .fetchLists(forceRefresh: true)
                  .catchError((_) {}),
            );
          }
        }
        final eligibleIds = await _resolveEligibleUserAnimeIdsForFetch();
        if (!mounted || generation != _loadGeneration) return;
        discoveryFuture = DiscoveryService.getHomeDiscovery(
          now: _nowDateTime,
          airingMediaIds: eligibleIds.toList(),
          forceRefresh: forceRefresh || _data != null,
          layout: layout,
        );
      }

      final results = await Future.wait<Object>([
        discoveryFuture,
        _loadSeenStories(),
        if (extraRefreshFutures.isNotEmpty)
          Future.wait<void>(extraRefreshFutures),
      ]);

      if (!mounted || generation != _loadGeneration) return;
      final loadedData = results[0] as HomeDiscoveryData;
      setState(() {
        _data = loadedData;
        _seenStories = Map<int, int>.from(results[1] as Map<int, int>);
        _resetPaginationState();
        _isLoading = false;
        _error = null;
      });
    } on RateLimitException catch (e) {
      if (!mounted || generation != _loadGeneration) return;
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
      if (!mounted || generation != _loadGeneration) return;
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
        settings: const RouteSettings(name: '/story'),
        pageBuilder: (context, animation, secondaryAnimation) =>
            StoryViewerPage(
              groups: session.groups,
              initialGroupIndex: session.initialIndex,
              seenMaxActivityIdByUser: snapshotSeen,
              onStorySeen: _handleStorySeen,
              onActivityUpdated: _handleActivityUpdated,
            ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return _StoryRouteTransition(animation: animation, child: child);
        },
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  /// Builds the scrollable Discover tab content.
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
    if (!identical(_cData, data) ||
        !identical(_cSeen, _seenStories) ||
        _cDiscoverAdult != allowDiscoverAdult ||
        _cActivityAdult != allowActivityAdult ||
        _cNow != now ||
        _cListRev != _mediaListRevision ||
        !identical(_cEntriesOverride, widget.currentEntriesOverride)) {
      _cData = data;
      _cSeen = _seenStories;
      _cDiscoverAdult = allowDiscoverAdult;
      _cActivityAdult = allowActivityAdult;
      _cNow = now;
      _cListRev = _mediaListRevision;
      _cEntriesOverride = widget.currentEntriesOverride;
      _cStoryGroups = UserStoryGroup.groupActivities(
        data.stories,
        seenMaxActivityIdByUser: _seenStories,
        allowAdult: allowActivityAdult,
      );
      _cUserAiring = data.filterUserListAiringSoon(
        nowEpochSeconds: now,
        localUserAnimeIds: _collectEligibleUserAnimeIds(),
        excludedAnimeIds: _collectExcludedUserAnimeIds(),
        allowAdult: allowDiscoverAdult,
      );
      _cRecAnime = data.filterRecommendedAnime(
        excludedMediaIds: _collectAllUserMediaIds(
          MediaListController.anime.lists,
          overrideMediaType: 'ANIME',
        ),
        allowAdult: allowDiscoverAdult,
      );
      _cRecManga = data.filterRecommendedManga(
        excludedMediaIds: _collectAllUserMediaIds(
          MediaListController.manga.lists,
          overrideMediaType: 'MANGA',
        ),
        allowAdult: allowDiscoverAdult,
      );
    }

    final sections = buildDiscoverCarouselSections(
      layout: AppSettingsService.discoverLayout.value,
      data: data,
      userAiring: _cUserAiring,
      recommendedAnime: _cRecAnime,
      recommendedManga: _cRecManga,
      nowDateTime: _nowDateTime,
      allowAdult: allowDiscoverAdult,
    );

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
              groups: _cStoryGroups,
              seenMaxActivityIdByUser: _seenStories,
              onTapGroup: (index) => _openStoryViewer(_cStoryGroups, index),
              onOpenFollowingFeed: widget.onOpenFollowingFeed,
            ),
            const SizedBox(height: 20),
            CurrentActivitySection(
              entriesOverride: widget.currentEntriesOverride,
              onIncrementOverride: widget.onIncrementCurrentOverride,
            ),
            for (final spec in sections)
              Padding(
                key: ValueKey<DiscoverSectionKey>(spec.key),
                padding: const EdgeInsets.only(top: 24),
                child: spec.isAiring
                    ? DiscoveryCarouselSection.airing(
                        title: spec.title,
                        items: spec.airingItems,
                        nowEpochSeconds: now,
                      )
                    : DiscoveryCarouselSection(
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
              ),
          ],
        ),
      ),
    );
  }
}

class _StoryRouteTransition extends StatefulWidget {
  final Animation<double> animation;
  final Widget child;

  const _StoryRouteTransition({required this.animation, required this.child});

  @override
  State<_StoryRouteTransition> createState() => _StoryRouteTransitionState();
}

class _StoryRouteTransitionState extends State<_StoryRouteTransition> {
  late CurvedAnimation _curved;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _initAnimations();
  }

  void _initAnimations() {
    _curved = CurvedAnimation(
      parent: widget.animation,
      curve: kCurveEnter,
      reverseCurve: kCurveExit,
    );
    _scale = Tween<double>(begin: 0.96, end: 1.0).animate(_curved);
  }

  @override
  void didUpdateWidget(_StoryRouteTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation != widget.animation) {
      _curved.dispose();
      _initAnimations();
    }
  }

  @override
  void dispose() {
    _curved.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _curved,
      child: ScaleTransition(scale: _scale, child: widget.child),
    );
  }
}

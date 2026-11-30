import 'dart:async';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../components/error_view.dart';
import '../../../components/floating_nav.dart';
import '../../../components/skeleton.dart';
import '../../../models/home_discovery.dart';
import '../../../models/media_list.dart';
import '../../../models/user_activity.dart';
import '../../../services/discovery_service.dart';
import '../../../services/media_list_controller.dart';
import '../../../theme/theme.dart';
import '../../../utils/season_utils.dart';
import '../widgets/current_activity_section.dart';
import '../widgets/discovery_carousel_section.dart';
import '../widgets/stories_bar.dart';
import '../widgets/story_viewer_page.dart';

/// Main FYP Discovery & Stories tab rendered at index 0 of [HomePage].
class DiscoverTab extends StatefulWidget {
  /// Optional callback invoked when quick-navigation sections update.
  final void Function(List<QuickNavSection> sections)? onQuickNavChanged;

  /// Optional test override for fetching discovery data.
  final Future<HomeDiscoveryData> Function()? fetchDiscovery;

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
    this.onQuickNavChanged,
    this.fetchDiscovery,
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
  final GlobalKey _storiesKey = GlobalKey();
  final GlobalKey _currentKey = GlobalKey();
  final GlobalKey _userAiringKey = GlobalKey();
  final GlobalKey _trendingKey = GlobalKey();
  final GlobalKey _nextSeasonKey = GlobalKey();
  final GlobalKey _newKey = GlobalKey();
  final GlobalKey _generalAiringKey = GlobalKey();

  HomeDiscoveryData? _data;
  Map<int, int> _seenStories = <int, int>{};
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.currentEntriesOverride == null) {
      MediaListController.anime.addListener(_onMediaListChanged);
      MediaListController.manga.addListener(_onMediaListChanged);
    }
    unawaited(_loadData());
  }

  @override
  void dispose() {
    if (widget.currentEntriesOverride == null) {
      MediaListController.anime.removeListener(_onMediaListChanged);
      MediaListController.manga.removeListener(_onMediaListChanged);
    }
    super.dispose();
  }

  void _onMediaListChanged() {
    if (mounted) {
      setState(() {});
      _scheduleQuickNavUpdate();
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

  Future<void> _loadData() async {
    if (_data == null) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final results = await Future.wait<Object>([
        widget.fetchDiscovery != null
            ? widget.fetchDiscovery!()
            : DiscoveryService.getHomeDiscovery(now: _nowDateTime),
        widget.loadSeenStories != null
            ? widget.loadSeenStories!()
            : DiscoveryService.getSeenStoryActivityIds(),
      ]);

      if (!mounted) return;
      setState(() {
        _data = results[0] as HomeDiscoveryData;
        _seenStories = Map<int, int>.from(results[1] as Map<int, int>);
        _isLoading = false;
        _error = null;
      });
      _scheduleQuickNavUpdate();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Set<int> _collectLocalUserAnimeIds() {
    final ids = <int>{};
    if (widget.currentEntriesOverride != null) {
      for (final entry in widget.currentEntriesOverride!) {
        if (entry.media.type.toUpperCase() == 'ANIME') {
          ids.add(entry.media.id);
        }
      }
      return ids;
    }

    for (final list in MediaListController.anime.lists) {
      for (final entry in list.entries) {
        ids.add(entry.media.id);
      }
    }
    return ids;
  }

  void _scheduleQuickNavUpdate() {
    if (widget.onQuickNavChanged == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.onQuickNavChanged == null) return;
      final data = _data;
      if (data == null) return;

      final now = _nowEpoch;
      final localAnimeIds = _collectLocalUserAnimeIds();
      final storyGroups = UserStoryGroup.groupActivities(
        data.stories,
        seenMaxActivityIdByUser: _seenStories,
      );
      final userAiring = data.filterUserListAiringSoon(
        nowEpochSeconds: now,
        localUserAnimeIds: localAnimeIds,
      );
      final generalAiring = data.filterGeneralAiringSoon(nowEpochSeconds: now);

      final sections = <QuickNavSection>[
        if (storyGroups.isNotEmpty)
          QuickNavSection(
            icon: LucideIcons.circlePlay,
            label: 'Friends Activity',
            onTap: () => _scrollToKey(_storiesKey),
          ),
        QuickNavSection(
          icon: LucideIcons.playCircle,
          label: 'Current',
          onTap: () => _scrollToKey(_currentKey),
        ),
        if (userAiring.isNotEmpty)
          QuickNavSection(
            icon: LucideIcons.calendarClock,
            label: 'Airing on List',
            onTap: () => _scrollToKey(_userAiringKey),
          ),
        if (data.trendingAnime.isNotEmpty || data.trendingManga.isNotEmpty)
          QuickNavSection(
            icon: LucideIcons.flame,
            label: 'Trending',
            onTap: () => _scrollToKey(_trendingKey),
          ),
        if (data.nextSeasonAnime.isNotEmpty)
          QuickNavSection(
            icon: LucideIcons.sparkles,
            label: 'Next Season',
            onTap: () => _scrollToKey(_nextSeasonKey),
          ),
        if (data.newlyAddedAnime.isNotEmpty || data.newlyAddedManga.isNotEmpty)
          QuickNavSection(
            icon: LucideIcons.badgePlus,
            label: 'Newly Added',
            onTap: () => _scrollToKey(_newKey),
          ),
        if (generalAiring.isNotEmpty)
          QuickNavSection(
            icon: LucideIcons.calendarClock,
            label: 'Airing Soon',
            onTap: () => _scrollToKey(_generalAiringKey),
          ),
      ];

      widget.onQuickNavChanged!(sections);
    });
  }

  void _scrollToKey(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return;
    unawaited(
      Scrollable.ensureVisible(
        ctx,
        duration: kAnimStandard,
        curve: kCurveEnter,
      ),
    );
  }

  Future<void> _handleStorySeen(int userId, int activityId) async {
    final currentMax = _seenStories[userId] ?? 0;
    if (activityId > currentMax && mounted) {
      setState(() {
        _seenStories = <int, int>{..._seenStories, userId: activityId};
      });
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
      _data = HomeDiscoveryData(
        stories: updatedStories,
        airingSoon: currentData.airingSoon,
        trendingAnime: currentData.trendingAnime,
        trendingManga: currentData.trendingManga,
        nextSeasonAnime: currentData.nextSeasonAnime,
        newlyAddedAnime: currentData.newlyAddedAnime,
        newlyAddedManga: currentData.newlyAddedManga,
      );
    });
  }

  Future<void> _openStoryViewer(
    List<UserStoryGroup> groups,
    int initialGroupIndex,
  ) async {
    final snapshotSeen = Map<int, int>.from(_seenStories);
    await Navigator.of(context).push<void>(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) =>
            StoryViewerPage(
              groups: groups,
              initialGroupIndex: initialGroupIndex,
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
      return _buildLoadingSkeleton(context);
    }

    if (_error != null && _data == null) {
      return AppErrorView(
        message: 'Failed to load discovery feed: $_error',
        onRetry: _loadData,
      );
    }

    final data = _data ?? const HomeDiscoveryData();
    final now = _nowEpoch;
    final nextSeasonLabel = SeasonUtils.nextSeason(_nowDateTime).label;
    final localAnimeIds = _collectLocalUserAnimeIds();

    final storyGroups = UserStoryGroup.groupActivities(
      data.stories,
      seenMaxActivityIdByUser: _seenStories,
    );
    final userAiring = data.filterUserListAiringSoon(
      nowEpochSeconds: now,
      localUserAnimeIds: localAnimeIds,
    );
    final generalAiring = data.filterGeneralAiringSoon(nowEpochSeconds: now);

    return RefreshIndicator(
      onRefresh: _loadData,
      color: paletteBlue,
      backgroundColor: hoverBgColor,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 16, bottom: 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (storyGroups.isNotEmpty) ...[
              KeyedSubtree(
                key: _storiesKey,
                child: StoriesBar(
                  groups: storyGroups,
                  seenMaxActivityIdByUser: _seenStories,
                  onTapGroup: (index) => _openStoryViewer(storyGroups, index),
                ),
              ),
              const SizedBox(height: 20),
            ],
            KeyedSubtree(
              key: _currentKey,
              child: CurrentActivitySection(
                entriesOverride: widget.currentEntriesOverride,
                onIncrementOverride: widget.onIncrementCurrentOverride,
              ),
            ),
            if (userAiring.isNotEmpty) ...[
              const SizedBox(height: 24),
              KeyedSubtree(
                key: _userAiringKey,
                child: DiscoveryCarouselSection.airing(
                  title: 'Airing Soon on Your List',
                  items: userAiring,
                  nowEpochSeconds: now,
                ),
              ),
            ],
            if (data.trendingAnime.isNotEmpty) ...[
              const SizedBox(height: 24),
              KeyedSubtree(
                key: _trendingKey,
                child: DiscoveryCarouselSection(
                  title: 'Trending Anime',
                  items: data.trendingAnime,
                ),
              ),
            ],
            if (data.nextSeasonAnime.isNotEmpty) ...[
              const SizedBox(height: 24),
              KeyedSubtree(
                key: _nextSeasonKey,
                child: DiscoveryCarouselSection(
                  title: 'Next Season - $nextSeasonLabel',
                  items: data.nextSeasonAnime,
                ),
              ),
            ],
            if (data.trendingManga.isNotEmpty) ...[
              const SizedBox(height: 24),
              DiscoveryCarouselSection(
                title: 'Trending Manga',
                items: data.trendingManga,
              ),
            ],
            if (data.newlyAddedAnime.isNotEmpty) ...[
              const SizedBox(height: 24),
              KeyedSubtree(
                key: _newKey,
                child: DiscoveryCarouselSection(
                  title: 'Newly Added Anime',
                  items: data.newlyAddedAnime,
                ),
              ),
            ],
            if (data.newlyAddedManga.isNotEmpty) ...[
              const SizedBox(height: 24),
              DiscoveryCarouselSection(
                title: 'Newly Added Manga',
                items: data.newlyAddedManga,
              ),
            ],
            if (generalAiring.isNotEmpty) ...[
              const SizedBox(height: 24),
              KeyedSubtree(
                key: _generalAiringKey,
                child: DiscoveryCarouselSection.airing(
                  title: 'Airing Soon',
                  items: generalAiring,
                  nowEpochSeconds: now,
                ),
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

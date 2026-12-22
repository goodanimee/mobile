import 'package:goodanime/components/navigation/navigation.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/discovery/discovery.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'discover_tab.dart';
import 'feed_tab.dart';
import 'top_charts_tab.dart';

/// Callback notifying [HomePage] when quick-navigation sections update.
typedef HomeHubQuickNavCallback = void Function(List<QuickNavSection> sections);

/// Callback notifying [HomePage] about Feed sub-tab visibility and scope.
typedef HomeHubFeedStateCallback =
    void Function(
      bool isFeedActive,
      ActivityFeedScope scope,
      VoidCallback toggleScope,
    );

/// Home tab container hosting the `Discover`, `Feed`, and `Top Charts` sub-tabs.
class HomeHubTab extends StatefulWidget {
  /// Initial sub-tab index (`0` Discover, `1` Feed, `2` Top Charts).
  final int initialSubTab;

  /// Callback invoked when the active Home sub-tab changes.
  final ValueChanged<int>? onSubTabChanged;

  /// Callback invoked when the vertical quick-navigation tabs update.
  final HomeHubQuickNavCallback? onQuickNavChanged;

  /// Callback invoked when Feed sub-tab active status or scope changes.
  final HomeHubFeedStateCallback? onFeedStateChanged;

  /// Optional test override for fetching discovery data.
  final Future<HomeDiscoveryData> Function()? fetchDiscovery;

  /// Optional test override for fetching paginated discovery sections.
  final Future<DiscoverySectionPageResult> Function(
    DiscoveryCarouselSectionType section,
    int page,
  )?
  fetchSectionPage;

  /// Optional test override for loading seen story activity IDs.
  final Future<Map<int, int>> Function()? loadSeenStories;

  /// Optional test override for marking a story activity as seen.
  final Future<Map<int, int>> Function({
    required int userId,
    required int activityId,
  })?
  markStorySeen;

  /// Optional test override for current activity entries.
  final List<MediaListEntryWithMedia>? currentEntriesOverride;

  /// Optional test override for incrementing current activity progress.
  final Future<void> Function(MediaListEntryWithMedia entry)?
  onIncrementCurrentOverride;

  /// Optional test override for the reference epoch timestamp in seconds.
  final int? nowEpochOverride;

  /// Optional test override for fetching feed pages.
  final FetchActivityFeedCallback? fetchFeed;

  /// Optional test override for toggling activity likes on the feed.
  final ToggleFeedActivityLikeCallback? toggleFeedLike;

  /// Creates the home hub tab.
  const HomeHubTab({
    super.key,
    this.initialSubTab = 0,
    this.onSubTabChanged,
    this.onQuickNavChanged,
    this.onFeedStateChanged,
    this.fetchDiscovery,
    this.fetchSectionPage,
    this.loadSeenStories,
    this.markStorySeen,
    this.currentEntriesOverride,
    this.onIncrementCurrentOverride,
    this.nowEpochOverride,
    this.fetchFeed,
    this.toggleFeedLike,
  });

  /// Creates the mutable state for [HomeHubTab].
  @override
  State<HomeHubTab> createState() => HomeHubTabState();
}

/// Public state for [HomeHubTab] exposing sub-tab back navigation handling.
class HomeHubTabState extends State<HomeHubTab> {
  final GlobalKey<ActivityFeedTabState> _feedTabKey =
      GlobalKey<ActivityFeedTabState>();
  int _selectedSubTab = 0;
  bool _discoverInitialized = false;
  bool _feedInitialized = false;
  bool _topChartsInitialized = false;
  ActivityFeedScope _feedScope = ActivityFeedScope.following;

  @override
  void initState() {
    super.initState();
    _selectedSubTab = widget.initialSubTab.clamp(0, 2);
    _discoverInitialized = _selectedSubTab == 0;
    _feedInitialized = _selectedSubTab == 1;
    _topChartsInitialized = _selectedSubTab == 2;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _emitQuickNav();
      _emitFeedState();
    });
  }

  /// Navigates back to Discover from Feed or Top Charts when active.
  bool handleBack() {
    if (_selectedSubTab == 0) return false;
    _selectSubTab(0);
    return true;
  }

  /// Opens the Feed tab's status post composer when mounted.
  Future<void> openStatusComposer() {
    return _feedTabKey.currentState?.openStatusComposer() ??
        Future<void>.value();
  }

  void _selectSubTab(int index) {
    final clamped = index.clamp(0, 2);
    final shouldInitDiscover = clamped == 0 && !_discoverInitialized;
    final shouldInitFeed = clamped == 1 && !_feedInitialized;
    final shouldInitTopCharts = clamped == 2 && !_topChartsInitialized;
    if (_selectedSubTab == clamped &&
        !shouldInitDiscover &&
        !shouldInitFeed &&
        !shouldInitTopCharts) {
      return;
    }
    setState(() {
      _selectedSubTab = clamped;
      if (clamped == 0) {
        _discoverInitialized = true;
      } else if (clamped == 1) {
        _feedInitialized = true;
      } else if (clamped == 2) {
        _topChartsInitialized = true;
      }
    });
    widget.onSubTabChanged?.call(_selectedSubTab);
    _emitQuickNav();
    _emitFeedState();
  }

  void _openFollowingFeed() {
    setState(() {
      _selectedSubTab = 1;
      _feedInitialized = true;
      _feedScope = ActivityFeedScope.following;
    });
    widget.onSubTabChanged?.call(_selectedSubTab);
    _emitQuickNav();
    _emitFeedState();
  }

  void _toggleFeedScope() {
    setState(() {
      _feedScope = _feedScope == ActivityFeedScope.following
          ? ActivityFeedScope.global
          : ActivityFeedScope.following;
    });
    _emitFeedState();
  }

  void _emitQuickNav() {
    widget.onQuickNavChanged?.call(
      QuickNavSection.fromTabs(
        tabs: const [
          (icon: LucideIcons.sparkles, label: 'Discover'),
          (icon: LucideIcons.newspaper, label: 'Feed'),
          (icon: LucideIcons.barChart3, label: 'Top Charts'),
        ],
        selectedIndex: _selectedSubTab,
        onSelect: _selectSubTab,
      ),
    );
  }

  void _emitFeedState() {
    widget.onFeedStateChanged?.call(
      _selectedSubTab == 1,
      _feedScope,
      _toggleFeedScope,
    );
  }

  /// Builds the home hub sub-tab stack.
  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: _selectedSubTab,
      children: [
        if (_discoverInitialized)
          DiscoverTab(
            onOpenFollowingFeed: _openFollowingFeed,
            fetchDiscovery: widget.fetchDiscovery,
            fetchSectionPage: widget.fetchSectionPage,
            loadSeenStories: widget.loadSeenStories,
            markStorySeen: widget.markStorySeen,
            currentEntriesOverride: widget.currentEntriesOverride,
            onIncrementCurrentOverride: widget.onIncrementCurrentOverride,
            nowEpochOverride: widget.nowEpochOverride,
          )
        else
          const SizedBox.shrink(),
        if (_feedInitialized)
          ActivityFeedTab(
            key: _feedTabKey,
            scope: _feedScope,
            onToggleScope: _toggleFeedScope,
            fetchFeed: widget.fetchFeed,
            toggleLike: widget.toggleFeedLike,
          )
        else
          const SizedBox.shrink(),
        if (_topChartsInitialized)
          const TopChartsTab()
        else
          const SizedBox.shrink(),
      ],
    );
  }
}

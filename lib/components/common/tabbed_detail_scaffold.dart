import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';
import '../../utils/app_navigation.dart';
import '../navigation/navigation.dart';
import 'detail_header.dart';
import 'paged_scroll_listener.dart';

/// Shared scaffold with sticky detail header, paged scroll view, and floating navigation.
class TabbedDetailScaffold extends StatelessWidget {
  /// Title shown in the top detail header.
  final String title;

  /// Callback invoked when the back button is tapped.
  final VoidCallback onBack;

  /// Whether the entity is marked as favourite.
  final bool isFavourite;

  /// Total favourite count shown in the header.
  final int favouritesCount;

  /// Callback invoked when the favourite button is tapped.
  final VoidCallback onToggleFavourite;

  /// Whether the favourite toggle request is loading.
  final bool isFavouriteLoading;

  /// Whether the favourite action is visible in the header.
  final bool showFavourite;

  /// Tab definitions rendered inside the floating quick navigation.
  final List<({IconData icon, String label})> tabs;

  /// Index of the currently selected tab.
  final int selectedTabIndex;

  /// Callback invoked when a tab is selected.
  final ValueChanged<int> onTabSelected;

  /// Scroll controller attached to the main scroll view.
  final ScrollController scrollController;

  /// Active tab body widget.
  final Widget body;

  /// Whether more items can be loaded for the active tab.
  final bool hasMore;

  /// Whether the active tab is currently fetching more items.
  final bool isFetchingMore;

  /// Callback invoked when approaching the end of the scroll view.
  final VoidCallback? onLoadMore;

  /// Optional extra floating action button displayed above [FloatingNav].
  final Widget? extraFab;

  /// Creates a tabbed detail scaffold.
  const TabbedDetailScaffold({
    super.key,
    required this.title,
    required this.onBack,
    required this.isFavourite,
    required this.favouritesCount,
    required this.onToggleFavourite,
    required this.isFavouriteLoading,
    required this.showFavourite,
    required this.tabs,
    required this.selectedTabIndex,
    required this.onTabSelected,
    required this.scrollController,
    required this.body,
    this.hasMore = false,
    this.isFetchingMore = false,
    this.onLoadMore,
    this.extraFab,
  });

  @override
  Widget build(BuildContext context) {
    final quickNavItems = QuickNavSection.fromTabs(
      tabs: tabs,
      selectedIndex: selectedTabIndex,
      onSelect: onTabSelected,
      scrollController: scrollController,
    );

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          PagedScrollListener(
            hasMore: hasMore,
            isLoading: isFetchingMore,
            onLoadMore: onLoadMore ?? () {},
            child: CustomScrollView(
              controller: scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: MediaQuery.of(context).padding.top + 56 + 16,
                  ),
                ),
                SliverToBoxAdapter(child: body),
                const SliverToBoxAdapter(child: SizedBox(height: 128)),
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: DetailHeader(
              title: title,
              onBack: onBack,
              isFavourite: isFavourite,
              favouritesCount: favouritesCount,
              onToggleFavourite: onToggleFavourite,
              isFavouriteLoading: isFavouriteLoading,
              showFavourite: showFavourite,
            ),
          ),
          Positioned(
            bottom: 24,
            right: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                ?extraFab,
                FloatingNav(
                  selectedIndex: -1,
                  onTap: (index) => AppNavigation.handleNavTap(context, index),
                  quickNavSections: quickNavItems,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

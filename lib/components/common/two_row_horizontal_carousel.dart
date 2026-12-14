import 'package:material_ui/material_ui.dart';

import 'app_empty_state.dart';
import 'loading_indicator.dart';
import 'paged_scroll_listener.dart';

/// A two-row horizontally scrolling grid carousel with optional pagination and empty state.
class TwoRowHorizontalCarousel<T> extends StatelessWidget {
  /// Items rendered in the carousel.
  final List<T> items;

  /// Total height of the two-row carousel.
  final double height;

  /// Width of each card cell.
  final double cardWidth;

  /// Spacing between rows and columns.
  final double spacing;

  /// Builder for each item cell.
  final Widget Function(BuildContext context, T item, int index) itemBuilder;

  /// Whether additional pages can be loaded.
  final bool hasMore;

  /// Whether a page fetch is currently in progress.
  final bool isLoadingMore;

  /// Callback invoked when approaching the trailing edge.
  final VoidCallback? onLoadMore;

  /// Optional message displayed when [items] is empty.
  final String? emptyMessage;

  /// Optional icon displayed above [emptyMessage].
  final IconData? emptyIcon;

  /// Creates a two-row horizontal carousel.
  const TwoRowHorizontalCarousel({
    super.key,
    required this.items,
    required this.height,
    required this.cardWidth,
    required this.itemBuilder,
    this.spacing = 12.0,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.onLoadMore,
    this.emptyMessage,
    this.emptyIcon,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty && !isLoadingMore) {
      if (emptyMessage != null) {
        return AppEmptyState(
          message: emptyMessage!,
          icon: emptyIcon,
          padding: const EdgeInsets.symmetric(vertical: 32),
        );
      }
      return const SizedBox.shrink();
    }

    final rowHeight = (height - spacing) / 2;
    final childAspectRatio = rowHeight / cardWidth;

    return SizedBox(
      height: height,
      child: PagedScrollListener(
        axis: Axis.horizontal,
        onLoadMore: onLoadMore ?? () {},
        hasMore: hasMore,
        isLoading: isLoadingMore,
        child: GridView.builder(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.zero,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: childAspectRatio,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
          ),
          itemCount: items.length + (isLoadingMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == items.length) {
              return const SizedBox(
                width: 80,
                child: Center(child: AppLoadingIndicator(topPadding: 0)),
              );
            }
            return itemBuilder(context, items[index], index);
          },
        ),
      ),
    );
  }
}

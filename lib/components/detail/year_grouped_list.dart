import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';
import '../feedback/feedback.dart';

/// Displays items grouped under release year section headers with card spacing and loading tail.
class YearGroupedList<T extends Object> extends StatelessWidget {
  /// Flat list of items to group by [yearOf].
  final List<T>? items;

  /// Extracts a release year from an item when [groupedItems] is not provided.
  final int? Function(T item)? yearOf;

  /// Pre-grouped year buckets preserving caller-defined section and item order.
  final Map<String, List<T>>? groupedItems;

  /// Builder for each item card.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// Message shown when there are no items to render.
  final String emptyMessage;

  /// Whether additional pages are currently loading.
  final bool isLoadingMore;

  /// Whether the internal list shrinks to wrap its contents.
  final bool shrinkWrap;

  /// Scroll physics applied to the underlying [ListView].
  final ScrollPhysics? physics;

  /// Optional fixed height override for each item card container.
  final double? cardHeight;

  /// Optional bottom spacer height appended when not loading more.
  final double bottomSpacerWhenDone;

  /// Padding around the list view.
  final EdgeInsetsGeometry padding;

  /// Padding around the empty state message.
  final EdgeInsetsGeometry emptyPadding;

  /// Optional font size override for [emptyMessage].
  final double? emptyFontSize;

  /// Creates a year-grouped list widget.
  const YearGroupedList({
    super.key,
    this.items,
    this.yearOf,
    this.groupedItems,
    required this.itemBuilder,
    required this.emptyMessage,
    this.isLoadingMore = false,
    this.shrinkWrap = true,
    this.physics = const NeverScrollableScrollPhysics(),
    this.cardHeight,
    this.bottomSpacerWhenDone = 0,
    this.padding = const EdgeInsets.symmetric(
      horizontal: kPageHorizontalPadding,
      vertical: 16,
    ),
    this.emptyPadding = const EdgeInsets.symmetric(
      horizontal: kPageHorizontalPadding,
      vertical: 40,
    ),
    this.emptyFontSize,
  }) : assert(
         groupedItems != null || (items != null && yearOf != null),
         'Either groupedItems or both items and yearOf must be provided.',
       );

  /// Groups [items] by year label in insertion order, using [fallbackLabel] when null.
  static Map<String, List<T>> groupByYear<T>(
    Iterable<T> items,
    int? Function(T item) yearOf, {
    String fallbackLabel = 'TBA',
  }) {
    final grouped = <String, List<T>>{};
    for (final item in items) {
      final year = yearOf(item)?.toString() ?? fallbackLabel;
      grouped.putIfAbsent(year, () => []).add(item);
    }
    return grouped;
  }

  /// Flattens grouped year buckets into alternating year headers and items.
  static List<Object> flattenGroups<T extends Object>(
    Map<String, List<T>> grouped,
  ) {
    final flatList = <Object>[];
    grouped.forEach((year, groupItems) {
      flatList.add(year);
      flatList.addAll(groupItems);
    });
    return flatList;
  }

  /// Builds the year-grouped list view.
  @override
  Widget build(BuildContext context) {
    final grouped = groupedItems ?? groupByYear(items ?? const [], yearOf!);
    final flatList = flattenGroups(grouped);

    if (flatList.isEmpty) {
      return Padding(
        padding: emptyPadding,
        child: Center(
          child: Text(
            emptyMessage,
            style: TextStyle(
              color: textMuted,
              fontSize: emptyFontSize ?? fontLarge(context),
            ),
          ),
        ),
      );
    }

    final hasTail = isLoadingMore || bottomSpacerWhenDone > 0;
    final itemCount = flatList.length + (hasTail ? 1 : 0);

    return ListView.builder(
      shrinkWrap: shrinkWrap,
      physics: physics,
      padding: padding,
      itemCount: itemCount,
      itemBuilder: (context, index) {
        if (index == flatList.length) {
          if (isLoadingMore) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(child: AppLoadingIndicator(topPadding: 0)),
            );
          }
          return SizedBox(height: bottomSpacerWhenDone);
        }

        final element = flatList[index];
        if (element is String) {
          return Padding(
            padding: const EdgeInsets.only(top: 20, bottom: 8),
            child: Text(
              element,
              style: TextStyle(
                color: textSecondary,
                fontSize: fontLarge(context),
                fontWeight: FontWeight.bold,
              ),
            ),
          );
        }

        final item = element as T;
        final resolvedCardHeight =
            cardHeight ?? horizontalMediaCardHeight(context);
        return Padding(
          padding: const EdgeInsets.symmetric(
            vertical: kHorizontalCardVerticalGap,
          ),
          child: SizedBox(
            height: resolvedCardHeight,
            child: itemBuilder(context, item),
          ),
        );
      },
    );
  }
}

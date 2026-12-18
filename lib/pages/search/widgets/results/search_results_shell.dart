import 'dart:async';

import 'package:goodanime/components/feedback/feedback.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../services/cache/cache.dart';
import '../../../../theme/theme.dart';
import '../../../../utils/anilist_url_parser.dart';

/// Shared container shell for typed search result lists.
class SearchResultsShell<T> extends StatelessWidget {
  /// The items to render.
  final List<T> items;

  /// Whether an initial search request is active.
  final bool isSearching;

  /// Whether a pagination request is active.
  final bool isSearchingMore;

  /// Optional error message from the last search attempt.
  final String? searchError;

  /// Callback invoked when the retry action is pressed.
  final VoidCallback onRetry;

  /// Builder for an individual result card.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// Creates a search results shell.
  const SearchResultsShell({
    super.key,
    required this.items,
    required this.isSearching,
    required this.isSearchingMore,
    required this.searchError,
    required this.onRetry,
    required this.itemBuilder,
  });

  /// Seeds the preview cache for [id] when positive and invokes [onSelectEntityUrl].
  static void selectEntity({
    required AnilistEntityType type,
    required int? id,
    required String url,
    required AnilistLinkPreview Function() previewBuilder,
    required ValueChanged<String> onSelectEntityUrl,
  }) {
    if (id != null && id > 0) {
      unawaited(
        PreviewCacheService.seedPreview(
          AnilistRouteTarget(type: type, id: id),
          previewBuilder(),
        ),
      );
    }
    onSelectEntityUrl(url);
  }

  /// Builds the search results shell.
  @override
  Widget build(BuildContext context) {
    if (isSearching) {
      return Skeleton.list(
        padding: const EdgeInsets.symmetric(horizontal: kPageHorizontalPadding),
      );
    }
    if (searchError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40.0),
          child: AppErrorView(message: searchError!, onRetry: onRetry),
        ),
      );
    }
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40.0),
          child: Text(
            'No results found',
            style: TextStyle(color: textMuted, fontSize: fontBody(context)),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: kPageHorizontalPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final item in items)
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: kHorizontalCardVerticalGap,
              ),
              child: itemBuilder(context, item),
            ),
          if (isSearchingMore)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16.0),
              child: AppLoadingIndicator(),
            ),
        ],
      ),
    );
  }
}

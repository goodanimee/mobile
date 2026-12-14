import 'package:goodanime/components/cards/cards.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../services/cache/cache.dart';
import '../../../../utils/anilist_url_parser.dart';
import '../../../../utils/app_navigation.dart';
import 'search_results_shell.dart';

/// A widget that displays the list of studio search results.
class StudioResultsList extends StatelessWidget {
  /// The list of studio results to display.
  final List<Studio> studioResults;

  /// Whether a search is currently in progress.
  final bool isSearching;

  /// Whether a paginated load more search is in progress.
  final bool isSearchingMore;

  /// Optional error message.
  final String? searchError;

  /// Callback to retry the search after an error.
  final VoidCallback onRetry;

  /// Optional picker callback invoked with the studio's AniList URL.
  final ValueChanged<String>? onSelectEntityUrl;

  /// Creates a studio results list.
  const StudioResultsList({
    super.key,
    required this.studioResults,
    required this.isSearching,
    required this.isSearchingMore,
    required this.searchError,
    required this.onRetry,
    this.onSelectEntityUrl,
  });

  @override
  Widget build(BuildContext context) {
    return SearchResultsShell<Studio>(
      items: studioResults,
      isSearching: isSearching,
      isSearchingMore: isSearchingMore,
      searchError: searchError,
      onRetry: onRetry,
      itemBuilder: (context, studio) => StudioCard(
        studio: studio,
        onTap: onSelectEntityUrl != null
            ? () => SearchResultsShell.selectEntity(
                type: AnilistEntityType.studio,
                id: studio.id,
                url: 'https://anilist.co/studio/${studio.id}',
                previewBuilder: () => AnilistStudioPreview(studio),
                onSelectEntityUrl: onSelectEntityUrl!,
              )
            : () => AppNavigation.toStudio(context, studio.id),
      ),
    );
  }
}

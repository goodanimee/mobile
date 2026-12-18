import 'dart:async';

import 'package:goodanime/components/cards/cards.dart';
import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../services/cache/cache.dart';
import '../../../../utils/anilist_url_parser.dart';
import '../../../../utils/app_navigation.dart';
import '../../../../utils/app_options.dart';
import 'search_results_shell.dart';

/// A widget that displays the list of media search results.
class SearchResultsList extends StatelessWidget {
  /// The list of media results to display.
  final List<MediaMin> mediaResults;

  /// Whether a search is currently in progress.
  final bool isSearching;

  /// Whether a paginated load more search is in progress.
  final bool isSearchingMore;

  /// Optional error message.
  final String? searchError;

  /// Callback to retry the search after an error.
  final VoidCallback onRetry;

  /// Optional picker callback invoked with the entity's AniList URL instead of navigating.
  final ValueChanged<String>? onSelectEntityUrl;

  /// Creates a search results list.
  const SearchResultsList({
    super.key,
    required this.mediaResults,
    required this.isSearching,
    required this.isSearchingMore,
    required this.searchError,
    required this.onRetry,
    this.onSelectEntityUrl,
  });

  /// Builds the media search results list.
  @override
  Widget build(BuildContext context) {
    return SearchResultsShell<MediaMin>(
      items: mediaResults,
      isSearching: isSearching,
      isSearchingMore: isSearchingMore,
      searchError: searchError,
      onRetry: onRetry,
      itemBuilder: (context, media) => SizedBox(
        height: RelationCard.preferredHeight(context),
        child: RelationCard.fromMedia(
          media: media,
          trailing: media.averageScore > 0
              ? ScoreBadge.fromAverageScore(media.averageScore)
              : null,
          onTap: onSelectEntityUrl != null
              ? () => SearchResultsShell.selectEntity(
                  type: media.type.toUpperCase() == 'MANGA'
                      ? AnilistEntityType.manga
                      : AnilistEntityType.anime,
                  id: media.id,
                  url:
                      'https://anilist.co/${media.type.toLowerCase()}/${media.id}',
                  previewBuilder: () => AnilistMediaPreview(media),
                  onSelectEntityUrl: onSelectEntityUrl!,
                )
              : () => AppNavigation.toMedia(context, media.id),
          onLongPress: onSelectEntityUrl != null
              ? null
              : () => unawaited(showMediaOptionsForMedia(context, media)),
        ),
      ),
    );
  }
}

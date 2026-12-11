import 'dart:async';

import 'package:goodanime/components/cards/cards.dart';
import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../services/cache/cache.dart';
import '../../../../theme/theme.dart';
import '../../../../utils/anilist_url_parser.dart';
import '../../../../utils/app_navigation.dart';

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
    final double paddingVal = getResponsiveSize(context, 16.0);
    if (isSearching) {
      return Skeleton.list(
        padding: EdgeInsets.symmetric(horizontal: paddingVal),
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
    if (studioResults.isEmpty) {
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

    final List<Widget> bars = [];
    for (final studio in studioResults) {
      bars.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: StudioCard(
            studio: studio,
            onTap: onSelectEntityUrl != null
                ? () {
                    if (studio.id > 0) {
                      unawaited(
                        PreviewCacheService.seedPreview(
                          AnilistRouteTarget(
                            type: AnilistEntityType.studio,
                            id: studio.id,
                          ),
                          AnilistStudioPreview(studio),
                        ),
                      );
                    }
                    onSelectEntityUrl!(
                      'https://anilist.co/studio/${studio.id}',
                    );
                  }
                : () => AppNavigation.toStudio(context, studio.id),
          ),
        ),
      );
    }

    if (isSearchingMore) {
      bars.add(
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 16.0),
          child: AppLoadingIndicator(),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: paddingVal),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: bars,
      ),
    );
  }
}

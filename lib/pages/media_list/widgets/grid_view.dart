import 'package:goodanime/models/media/media.dart';
import 'package:material_ui/material_ui.dart';

import '../../../components/badges.dart';
import '../../../components/error_view.dart';
import '../../../components/media_card.dart';
import '../../../utils/app_navigation.dart';

/// A grid view component representing a list of media items
class MediaListGridView extends StatelessWidget {
  /// The active name/title of the list section
  final String activeName;

  /// The list of media entries to display
  final List<MediaListEntryWithMedia> entries;

  /// The scroll controller for the custom scroll view
  final ScrollController scrollController;

  /// Callback to refresh the list
  final VoidCallback onRefresh;

  /// Callback when a card is long-pressed
  final void Function(BuildContext context, MediaListEntryWithMedia entry)?
  onLongPress;

  /// The text to show when list is empty
  final String emptyLabel;

  /// Creates a media list grid view widget
  const MediaListGridView({
    super.key,
    required this.activeName,
    required this.entries,
    required this.scrollController,
    required this.onRefresh,
    this.onLongPress,
    this.emptyLabel = 'No anime',
  });

  @override
  /// Builds the media list grid view widget
  Widget build(BuildContext context) {
    return CustomScrollView(
      controller: scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        if (entries.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: AppErrorView(
              message: '$emptyLabel currently in $activeName',
              topPadding: 0,
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.only(
              left: 16,
              right: 16,
              top: 12,
              bottom: 100,
            ),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 0.7,
              ),
              delegate: SliverChildBuilderDelegate((context, index) {
                final entry = entries[index];
                final media = entry.media;

                return MediaCard(
                  imageUrl: media.coverImage.large,
                  title: media.title.userPreferred,
                  colorStr: media.coverImage.color,
                  isAdult: media.isAdult,
                  isFavourite: media.isFavourite,
                  favouriteBadge: const FavouriteBadge(hasBackground: true),
                  adultBadge: const AdultBadge(),
                  onTap: () {
                    final mediaId = media.id;
                    if (mediaId != 0) {
                      AppNavigation.toMedia(
                        context,
                        mediaId,
                        onRefresh: onRefresh,
                      );
                    }
                  },
                  onLongPress: onLongPress != null
                      ? () => onLongPress!(context, entry)
                      : null,
                );
              }, childCount: entries.length),
            ),
          ),
      ],
    );
  }
}

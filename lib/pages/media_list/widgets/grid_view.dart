import 'package:goodanime/components/cards/cards.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/theme.dart';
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

  /// Returns the number of grid columns for the active [scale].
  static int crossAxisCountForScale(double scale) =>
      posterGridCrossAxisCount(scale);

  /// Builds the media list grid view widget.
  @override
  Widget build(BuildContext context) {
    final scale = displayScale(context);
    final crossAxisCount = crossAxisCountForScale(scale);
    final childAspectRatio = posterGridAspectRatio(scale);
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
              left: kPageHorizontalPadding,
              right: kPageHorizontalPadding,
              top: 12,
              bottom: 100,
            ),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                mainAxisSpacing: kPosterGridSpacing,
                crossAxisSpacing: kPosterGridSpacing,
                childAspectRatio: childAspectRatio,
              ),
              delegate: SliverChildBuilderDelegate((context, index) {
                final entry = entries[index];
                final media = entry.media;

                return MediaCard(
                  imageUrl: media.coverImage.large,
                  title: media.title.displayTitle,
                  colorStr: media.coverImage.color,
                  isAdult: media.isAdult,
                  isFavourite: media.isFavourite,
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

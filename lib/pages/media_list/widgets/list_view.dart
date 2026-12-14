import 'package:goodanime/components/cards/cards.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:material_ui/material_ui.dart';

import '../../../utils/app_navigation.dart';
import '../../../utils/app_options.dart';

/// A list view component representing a list of media items in a linear format
class MediaListView extends StatelessWidget {
  /// The active name/title of the list section
  final String activeName;

  /// The list of media entries to display
  final List<MediaListEntryWithMedia> entries;

  /// The scroll controller for the list view
  final ScrollController scrollController;

  /// Callback to refresh the list
  final VoidCallback onRefresh;

  /// Callback when a list entry is updated
  final void Function(int mediaId, MediaOptionsResult result)? onEntryUpdated;

  /// Callback when a card is long-pressed
  final void Function(BuildContext context, MediaListEntryWithMedia entry)?
  onLongPress;

  /// The text to show when list is empty
  final String emptyLabel;

  /// Creates a media list view widget
  const MediaListView({
    super.key,
    required this.activeName,
    required this.entries,
    required this.scrollController,
    required this.onRefresh,
    this.onEntryUpdated,
    this.onLongPress,
    this.emptyLabel = 'No anime',
  });

  @override
  /// Builds the media list view widget
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return ListView(
        controller: scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 16, bottom: 100),
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: AppErrorView(
              message: '$emptyLabel currently in $activeName',
              topPadding: 0,
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      controller: scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(top: 8, bottom: 100),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];

        return MediaListCard(
          entry: entry,
          onEntryUpdated: onEntryUpdated,
          onTap: () {
            final mediaId = entry.media.id;
            if (mediaId != 0) {
              AppNavigation.toMedia(context, mediaId, onRefresh: onRefresh);
            }
          },
          onLongPress: onLongPress != null
              ? () => onLongPress!(context, entry)
              : null,
        );
      },
    );
  }
}

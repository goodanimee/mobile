import 'package:goodanime/components/media_options/media_options.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:material_ui/material_ui.dart';

import '../services/media_list_controller.dart';

/// The result from the media options sheet
class MediaOptionsResult {
  /// Whether the entry was deleted
  final bool deleted;

  /// The updated entry (null if deleted)
  final MediaListEntryWithMedia? entry;

  /// Creates a result
  const MediaOptionsResult({this.deleted = false, this.entry});
}

/// Shows the media options bottom sheet
Future<MediaOptionsResult?> showMediaOptions(
  BuildContext context,
  MediaListEntryWithMedia entry,
) {
  return showModalBottomSheet<MediaOptionsResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext context) {
      return DraggableScrollableSheet(
        initialChildSize: 0.65,
        minChildSize: 0.3,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return MediaOptionsSheet(
            entry: entry,
            scrollController: scrollController,
          );
        },
      );
    },
  );
}

/// Resolves the authenticated user's list entry for [media] and shows its options sheet.
Future<MediaOptionsResult?> showMediaOptionsForMedia(
  BuildContext context,
  MediaMin media,
) async {
  if (media.id <= 0) return null;
  final mediaType = media.type.toUpperCase() == 'MANGA' ? 'MANGA' : 'ANIME';
  final controller = MediaListController.forType(mediaType);
  try {
    await controller.ensureCacheLoaded();
  } catch (_) {}
  if (!context.mounted) return null;

  final existing = controller.findEntryByMediaId(media.id);
  final entry =
      existing ??
      MediaListEntryWithMedia(
        id: 0,
        progress: 0,
        score: 0,
        repeat: 0,
        progressVolumes: 0,
        media: media,
      );

  final result = await showMediaOptions(context, entry);
  if (result != null) {
    await controller.updateEntry(media.id, result);
  }
  return result;
}

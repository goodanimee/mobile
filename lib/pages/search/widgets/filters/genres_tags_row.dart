import 'package:goodanime/models/media/media.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../theme/theme.dart';
import '../../utils/search_filter_helpers.dart';
import '../controls/search_filter_button.dart';

/// A row widget containing the Genres and Tags filters.
class GenresTagsRow extends StatelessWidget {
  /// Horizontal padding for the row.
  final double padding;

  /// Active genres selection map.
  final Map<String, bool?> genres;

  /// Active tags selection map.
  final Map<int, bool?> tags;

  /// All available media tags.
  final List<MediaTag> allTags;

  /// Callback to trigger the Genre bottom sheet.
  final VoidCallback showGenreBottomSheet;

  /// Callback to trigger the Tag bottom sheet.
  final VoidCallback showTagBottomSheet;

  /// Creates a genres and tags filter row.
  const GenresTagsRow({
    super.key,
    required this.padding,
    required this.genres,
    required this.tags,
    required this.allTags,
    required this.showGenreBottomSheet,
    required this.showTagBottomSheet,
  });

  @override
  Widget build(BuildContext context) {
    final emptyBadge = Icon(
      LucideIcons.plus,
      color: textSecondary,
      size: getResponsiveSize(context, 14.0),
    );

    final genreSummary = summarizeTriStateEntries<String>(
      entries: genres.entries,
      defaultLabel: 'Genres',
      singleLabelBuilder: (key) => key,
      emptyBadge: emptyBadge,
    );

    final tagSummary = summarizeTriStateEntries<int>(
      entries: tags.entries,
      defaultLabel: 'Tags',
      singleLabelBuilder: (tagId) {
        for (final tag in allTags) {
          if (tag.id == tagId) return tag.name;
        }
        return 'Tag';
      },
      emptyBadge: emptyBadge,
    );

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: padding),
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          spacing: 8.0,
          runSpacing: 8.0,
          children: [
            SearchFilterButton(
              label: genreSummary.label,
              onTap: showGenreBottomSheet,
              icon: genreSummary.icon,
              iconColor: genreSummary.iconColor,
              backgroundColor: genreSummary.backgroundColor,
              borderColor: genreSummary.borderColor,
              textColor: textPrimary,
              badge: genreSummary.badge,
            ),
            SearchFilterButton(
              label: tagSummary.label,
              onTap: showTagBottomSheet,
              icon: tagSummary.icon,
              iconColor: tagSummary.iconColor,
              backgroundColor: tagSummary.backgroundColor,
              borderColor: tagSummary.borderColor,
              textColor: textPrimary,
              badge: tagSummary.badge,
            ),
          ],
        ),
      ),
    );
  }
}

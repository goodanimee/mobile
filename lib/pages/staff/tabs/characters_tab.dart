import 'dart:async';

import 'package:goodanime/components/cards/cards.dart';
import 'package:goodanime/components/detail/detail.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:material_ui/material_ui.dart';

import '../../../utils/app_navigation.dart';
import '../../../utils/app_options.dart';
import '../../../utils/utils.dart';

/// Tab displaying characters voiced or portrayed by a staff member.
class StaffCharactersTab extends StatelessWidget {
  /// The staff data.
  final Staff staff;

  /// Whether more character items are currently loading.
  final bool isLoadingMore;

  /// Creates a staff characters tab.
  const StaffCharactersTab({
    super.key,
    required this.staff,
    required this.isLoadingMore,
  });

  @override
  Widget build(BuildContext context) {
    final edges = staff.characterMedia?.edges ?? [];
    final items = <_CharacterPlayItem>[];
    for (final edge in edges) {
      if (edge.node == null) continue;
      for (final char in edge.characters) {
        items.add(
          _CharacterPlayItem(
            character: char,
            media: edge.node!,
            role: edge.characterRole,
          ),
        );
      }
    }

    return YearGroupedList<_CharacterPlayItem>(
      items: items,
      yearOf: (item) => item.media.startYear,
      isLoadingMore: isLoadingMore,
      emptyMessage: 'No voiced characters found for this staff member',
      itemBuilder: (context, item) {
        final char = item.character;
        final media = item.media;
        final charName = char.name?.displayName ?? 'Unknown Character';
        final role = item.role ?? '';

        return RelationCard(
          imageUrl: char.image?.large ?? char.image?.medium ?? '',
          title: charName,
          format: role,
          subtitle: media.title.displayTitle,
          rightImageUrl: media.coverImage.preferredUrl,
          rightAlignSubtitle: true,
          color: ColorUtils.tryFromHex(media.coverImage.color),
          onTap: () {
            AppNavigation.toCharacter(
              context,
              characterId: char.id,
              character: CharacterMin(
                id: char.id,
                name: char.name != null
                    ? CharacterName(
                        full: char.name?.full ?? char.name?.userPreferred ?? '',
                        native: char.name?.native,
                        userPreferred: char.name?.userPreferred,
                        first: char.name?.first,
                        middle: char.name?.middle,
                        last: char.name?.last,
                        alternative: const [],
                        alternativeSpoiler: const [],
                      )
                    : null,
                image: char.image != null
                    ? CharacterImage(
                        large: char.image?.large,
                        medium: char.image?.medium,
                      )
                    : null,
              ),
            );
          },
          onRightTap: () {
            AppNavigation.toMedia(context, media.id);
          },
          onRightLongPress: () =>
              unawaited(showMediaOptionsForMedia(context, media)),
        );
      },
    );
  }
}

class _CharacterPlayItem {
  final StaffCharacter character;
  final MediaMin media;
  final String? role;

  const _CharacterPlayItem({
    required this.character,
    required this.media,
    this.role,
  });
}

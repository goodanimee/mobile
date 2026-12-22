import 'dart:async';

import 'package:goodanime/components/cards/cards.dart';
import 'package:goodanime/components/detail/detail.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:material_ui/material_ui.dart';

import '../../../services/app_settings_service.dart';
import '../../../utils/adult_content_filter.dart';
import '../../../utils/app_navigation.dart';
import '../../../utils/app_options.dart';
import '../../../utils/utils.dart';

/// Tab displaying media appearances and voice actor roles for a character.
class CharacterMediaTab extends StatelessWidget {
  /// The character data.
  final Character character;

  /// Whether more media items are currently loading.
  final bool isLoadingMore;

  /// Selected voice actor language filter.
  final String selectedLanguage;

  /// Whether the first loaded page contains at least one non-adult media entry.
  final bool hasNonAdultOnFirstPage;

  /// Creates a character media tab.
  const CharacterMediaTab({
    super.key,
    required this.character,
    required this.isLoadingMore,
    this.selectedLanguage = 'Japanese',
    this.hasNonAdultOnFirstPage = true,
  });

  @override
  Widget build(BuildContext context) {
    final edges = filterFilmographyByAdult<CharacterMediaEdge>(
      character.media?.edges ?? const [],
      displayAdult: AppSettingsService.displayAdultContent.value,
      hasNonAdultOnFirstPage: hasNonAdultOnFirstPage,
      isAdult: (edge) => edge.node?.isAdult ?? false,
    );
    final grouped = groupCharacterMediaByYear(edges);

    return YearGroupedList<CharacterMediaEdge>(
      groupedItems: grouped,
      isLoadingMore: isLoadingMore,
      emptyMessage: 'No media appearances found for this character',
      itemBuilder: (context, edge) {
        final media = edge.node!;
        final role = formatCharacterRole(edge.characterRole);
        final format = media.format.replaceAll('_', ' ');

        final va = resolveCharacterVoiceActor(
          edge.voiceActors,
          selectedLanguage,
        );
        final hasVa = va != null;

        final formatText = role.isNotEmpty && format.isNotEmpty
            ? '$format \u00B7 $role'
            : role.isNotEmpty
            ? role
            : format;

        final subtitle = hasVa ? (va.name?.displayName ?? '') : role;

        return RelationCard(
          imageUrl: media.coverImage.preferredUrl,
          title: media.title.displayTitle,
          nativeTitle: media.title.secondaryTitle,
          format: hasVa ? formatText : format,
          subtitle: subtitle,
          rightImageUrl: hasVa ? (va.image?.large ?? va.image?.medium) : null,
          rightAlignSubtitle: hasVa,
          color: ColorUtils.tryFromHex(media.coverImage.color),
          onTap: () => AppNavigation.toMedia(context, media.id),
          onLongPress: () =>
              unawaited(showMediaOptionsForMedia(context, media)),
          onRightTap: hasVa ? () => AppNavigation.toStaff(context, va) : null,
        );
      },
    );
  }
}

/// Groups character media appearances by release year and orders entries by role priority.
Map<String, List<CharacterMediaEdge>> groupCharacterMediaByYear(
  List<CharacterMediaEdge> edges,
) {
  final grouped = YearGroupedList.groupByYear<CharacterMediaEdge>(
    edges.where((edge) => edge.node != null),
    (edge) => edge.node!.startYear,
  );

  for (final entry in grouped.entries) {
    final indexed = entry.value.asMap().entries.toList();
    indexed.sort((a, b) {
      final pA = characterRolePriority(a.value.characterRole);
      final pB = characterRolePriority(b.value.characterRole);
      if (pA != pB) return pA.compareTo(pB);
      return a.key.compareTo(b.key);
    });
    grouped[entry.key] = indexed.map((e) => e.value).toList();
  }

  return grouped;
}

/// Flattens grouped character media appearances into alternating year headers and edges.
List<Object> flattenCharacterMediaByYear(List<CharacterMediaEdge> edges) {
  return YearGroupedList.flattenGroups(groupCharacterMediaByYear(edges));
}

/// Returns numeric sort priority for a character role (`MAIN` < `SUPPORTING` < `BACKGROUND`).
int characterRolePriority(String? role) {
  switch (role?.toUpperCase()) {
    case 'MAIN':
      return 0;
    case 'SUPPORTING':
      return 1;
    case 'BACKGROUND':
      return 2;
    default:
      return 3;
  }
}

/// Resolves the matching voice actor for [language] from [voiceActors].
StaffMin? resolveCharacterVoiceActor(
  List<StaffMin> voiceActors,
  String language,
) {
  if (voiceActors.isEmpty) return null;
  for (final va in voiceActors) {
    if (va.languageV2?.toLowerCase() == language.toLowerCase()) {
      return va;
    }
  }
  if (voiceActors.length == 1 && voiceActors.first.languageV2 == null) {
    return voiceActors.first;
  }
  return null;
}

/// Formats a raw AniList character role enum into display text.
String formatCharacterRole(String? role) {
  if (role == null || role.isEmpty) return '';
  switch (role.toUpperCase()) {
    case 'MAIN':
      return 'Main';
    case 'SUPPORTING':
      return 'Supporting';
    case 'BACKGROUND':
      return 'Background';
    default:
      return role[0].toUpperCase() + role.substring(1).toLowerCase();
  }
}

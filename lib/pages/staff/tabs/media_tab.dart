import 'dart:async';

import 'package:goodanime/components/cards/cards.dart';
import 'package:goodanime/components/detail/detail.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:material_ui/material_ui.dart';

import '../../../utils/app_navigation.dart';
import '../../../utils/app_options.dart';
import '../../../utils/utils.dart';

/// Tab displaying media productions that a staff member worked on.
class StaffMediaTab extends StatelessWidget {
  /// The staff data.
  final Staff staff;

  /// Whether more media items are currently loading.
  final bool isLoadingMore;

  /// Creates a staff media tab.
  const StaffMediaTab({
    super.key,
    required this.staff,
    required this.isLoadingMore,
  });

  @override
  Widget build(BuildContext context) {
    final edges = (staff.staffMedia?.edges ?? [])
        .where((edge) => edge.node != null)
        .toList();

    return YearGroupedList<StaffMediaEdge>(
      items: edges,
      yearOf: (edge) => edge.node!.startYear,
      isLoadingMore: isLoadingMore,
      emptyMessage: 'No media roles found for this staff member',
      itemBuilder: (context, edge) {
        final media = edge.node!;
        final role = edge.staffRole ?? '';
        final format = media.format.replaceAll('_', ' ');

        return RelationCard(
          imageUrl: media.coverImage.preferredUrl,
          title: media.title.displayTitle,
          nativeTitle: media.title.secondaryTitle,
          format: format,
          subtitle: role,
          color: ColorUtils.tryFromHex(media.coverImage.color),
          onTap: () => AppNavigation.toMedia(context, media.id),
          onLongPress: () =>
              unawaited(showMediaOptionsForMedia(context, media)),
        );
      },
    );
  }
}

import 'package:goodanime/components/cards/cards.dart';
import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../services/cache/cache.dart';
import '../../../../theme/theme.dart';
import '../../../../utils/anilist_url_parser.dart';
import '../../../../utils/app_navigation.dart';
import 'search_results_shell.dart';

/// A widget that displays the list of staff search results.
class StaffResultsList extends StatelessWidget {
  /// The list of staff results to display.
  final List<Staff> staffResults;

  /// Whether a search is currently in progress.
  final bool isSearching;

  /// Whether a paginated load more search is in progress.
  final bool isSearchingMore;

  /// Optional error message.
  final String? searchError;

  /// Callback to retry the search after an error.
  final VoidCallback onRetry;

  /// Optional picker callback invoked with the staff member's AniList URL.
  final ValueChanged<String>? onSelectEntityUrl;

  /// Creates a staff search results list.
  const StaffResultsList({
    super.key,
    required this.staffResults,
    required this.isSearching,
    required this.isSearchingMore,
    required this.searchError,
    required this.onRetry,
    this.onSelectEntityUrl,
  });

  /// Builds the staff search results list.
  @override
  Widget build(BuildContext context) {
    return SearchResultsShell<Staff>(
      items: staffResults,
      isSearching: isSearching,
      isSearchingMore: isSearchingMore,
      searchError: searchError,
      onRetry: onRetry,
      itemBuilder: (context, staff) {
        final primaryOccupations = staff.primaryOccupations.isNotEmpty
            ? staff.primaryOccupations.join(', ')
            : null;
        return SizedBox(
          height: RelationCard.preferredHeight(context),
          child: RelationCard(
            imageUrl: staff.image?.large ?? '',
            title: staff.name?.displayName ?? 'Unknown',
            nativeTitle: staff.name?.secondaryName,
            format: primaryOccupations,
            subtitle: '',
            trailing: (staff.favourites != null && staff.favourites! > 0)
                ? CompactIconCount(
                    icon: LucideIcons.heart,
                    iconColor: paletteRed,
                    count: staff.favourites!,
                  )
                : null,
            onTap: onSelectEntityUrl != null
                ? () => SearchResultsShell.selectEntity(
                    type: AnilistEntityType.staff,
                    id: staff.id,
                    url: 'https://anilist.co/staff/${staff.id}',
                    previewBuilder: () => AnilistStaffPreview(staff),
                    onSelectEntityUrl: onSelectEntityUrl!,
                  )
                : () => AppNavigation.toStaff(context, staff.toMin()),
          ),
        );
      },
    );
  }
}

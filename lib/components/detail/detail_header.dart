import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';
import '../../utils/utils.dart';
import 'favourite_icon_button.dart';

/// Sticky app bar header for detail screens with title and optional favourite action
class DetailHeader extends StatelessWidget {
  /// Header title text
  final String title;

  /// Callback when back button is pressed
  final VoidCallback onBack;

  /// Whether the item is marked as favourite
  final bool isFavourite;

  /// Total number of favourites
  final int favouritesCount;

  /// Callback to toggle favourite status
  final VoidCallback onToggleFavourite;

  /// Whether the favourite operation is in progress
  final bool isFavouriteLoading;

  /// Whether to display the favourite action
  final bool showFavourite;

  /// Creates a detail header
  const DetailHeader({
    super.key,
    required this.title,
    required this.onBack,
    this.isFavourite = false,
    this.favouritesCount = 0,
    required this.onToggleFavourite,
    this.isFavouriteLoading = false,
    this.showFavourite = true,
  });

  /// Builds the detail page sticky header.
  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final headerIconSize = 24.0 * controlScale(context);

    return Container(
      constraints: BoxConstraints(minHeight: topPadding + 56),
      padding: EdgeInsets.only(
        top: topPadding,
        left: 8,
        right: showFavourite ? 20 : 16,
      ),
      decoration: const BoxDecoration(
        color: bgColor,
        border: Border(bottom: BorderSide(color: cardBorderColor)),
      ),
      child: Row(
        children: [
          IconButton(
            icon: Icon(
              LucideIcons.arrowLeft,
              color: textPrimary,
              size: headerIconSize,
            ),
            onPressed: onBack,
          ),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: fontTitle(context),
                fontWeight: FontWeight.bold,
                color: textPrimary,
              ),
            ),
          ),
          if (showFavourite) ...[
            const SizedBox(width: 8),
            Text(
              '(${StringUtils.formatCompactNumber(favouritesCount)})',
              style: TextStyle(
                color: textSecondary,
                fontSize: fontBody(context),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 8),
            FavouriteIconButton(
              isFavourite: isFavourite,
              isLoading: isFavouriteLoading,
              size: headerIconSize,
              onTap: onToggleFavourite,
            ),
          ],
        ],
      ),
    );
  }
}

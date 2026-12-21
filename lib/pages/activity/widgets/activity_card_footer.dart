import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/theme.dart';
import '../../../utils/utils.dart';

/// Footer row showing an optional "Show more" link and activity action buttons.
class ActivityCardFooter extends StatelessWidget {
  /// Activity data rendered by this footer.
  final UserActivity activity;

  /// Whether the card body is clamped and should show a "Show more" link.
  final bool isOverflowing;

  /// Whether a like mutation is currently in flight.
  final bool isTogglingLike;

  /// Callback invoked when "Show more" is tapped.
  final VoidCallback onShowMore;

  /// Callback invoked when the comment button is tapped.
  final VoidCallback onOpenComments;

  /// Callback invoked when the like button is tapped.
  final VoidCallback onToggleLike;

  /// Creates an activity card footer row.
  const ActivityCardFooter({
    super.key,
    required this.activity,
    required this.isOverflowing,
    required this.isTogglingLike,
    required this.onShowMore,
    required this.onOpenComments,
    required this.onToggleLike,
  });

  /// Builds the footer row.
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (isOverflowing)
          GestureDetector(
            onTap: onShowMore,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                'Show more',
                style: TextStyle(
                  color: paletteBlue,
                  fontSize: fontCaption(context),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        const Spacer(),
        ActivityCardActionButtons(
          activity: activity,
          isTogglingLike: isTogglingLike,
          onOpenComments: onOpenComments,
          onToggleLike: onToggleLike,
        ),
      ],
    );
  }
}

/// Comment and like action buttons rendered in an activity card footer.
class ActivityCardActionButtons extends StatelessWidget {
  /// Activity data rendered by the action buttons.
  final UserActivity activity;

  /// Whether a like mutation is currently in flight.
  final bool isTogglingLike;

  /// Callback invoked when the comment button is tapped.
  final VoidCallback onOpenComments;

  /// Callback invoked when the like button is tapped.
  final VoidCallback onToggleLike;

  /// Creates activity card action buttons.
  const ActivityCardActionButtons({
    super.key,
    required this.activity,
    required this.isTogglingLike,
    required this.onOpenComments,
    required this.onToggleLike,
  });

  /// Builds the action buttons row.
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          key: ValueKey('activity-comment-${activity.id}'),
          onTap: onOpenComments,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  LucideIcons.messageSquare,
                  size: 18,
                  color: textMuted,
                ),
                const SizedBox(width: 6),
                Text(
                  StringUtils.formatCompactNumber(activity.replyCount),
                  style: TextStyle(
                    color: textMuted,
                    fontSize: fontCaption(context),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        GestureDetector(
          key: ValueKey('activity-like-${activity.id}'),
          onTap: isTogglingLike ? null : onToggleLike,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                LucideHeartIcon(
                  isFilled: activity.isLiked,
                  color: activity.isLiked ? paletteRed : textMuted,
                  size: 18,
                ),
                const SizedBox(width: 6),
                Text(
                  StringUtils.formatCompactNumber(activity.likeCount),
                  style: TextStyle(
                    color: activity.isLiked ? paletteRed : textMuted,
                    fontSize: fontCaption(context),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

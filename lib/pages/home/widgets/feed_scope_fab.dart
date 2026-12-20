import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/theme.dart';

/// Floating action button toggling between Following and Global activity feeds.
class FeedScopeFab extends StatelessWidget {
  /// Currently active feed scope.
  final ActivityFeedScope scope;

  /// Callback invoked when the scope toggle button is tapped.
  final VoidCallback onToggle;

  /// Creates a [FeedScopeFab].
  const FeedScopeFab({super.key, required this.scope, required this.onToggle});

  /// Builds the feed scope toggle floating action button.
  @override
  Widget build(BuildContext context) {
    final isFollowing = scope == ActivityFeedScope.following;
    final iconSize = scaledIconSize(context, 22.0);
    return AppFab(
      onTap: onToggle,
      tooltip: isFollowing
          ? 'Switch to Global Feed'
          : 'Switch to Following Feed',
      child: AnimatedSwitcher(
        duration: kAnimFast,
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Icon(
          isFollowing ? LucideIcons.globe : LucideIcons.users,
          key: ValueKey<ActivityFeedScope>(scope),
          color: textPrimary,
          size: iconSize,
        ),
      ),
    );
  }
}

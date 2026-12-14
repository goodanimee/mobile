import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/theme.dart';

/// Floating action button for user profile actions such as follow and sign out.
class ProfileFab extends StatelessWidget {
  /// Whether the profile belongs to the viewer.
  final bool isSelf;

  /// Whether the viewer is currently following this user.
  final bool isFollowing;

  /// Whether a follow status change is currently loading.
  final bool isFollowLoading;

  /// Callback when the follow/unfollow button is tapped.
  final VoidCallback? onToggleFollow;

  /// Callback when the sign out button is tapped.
  final VoidCallback? onSignOut;

  /// Creates a profile action floating button.
  const ProfileFab({
    super.key,
    required this.isSelf,
    this.isFollowing = false,
    this.isFollowLoading = false,
    this.onToggleFollow,
    this.onSignOut,
  });

  Future<void> _handleSignOutTap(BuildContext context) async {
    if (onSignOut == null) return;

    final confirmed = await showAppConfirmationDialog(
      context,
      title: 'Sign Out',
      message: 'Are you sure you want to sign out?',
      confirmLabel: 'Sign Out',
    );

    if (confirmed && onSignOut != null) {
      onSignOut!();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isSelf && onSignOut == null) {
      return const SizedBox.shrink();
    }
    if (!isSelf && onToggleFollow == null) {
      return const SizedBox.shrink();
    }

    final double iconSize = getResponsiveSize(context, 22.0);

    if (isSelf) {
      return AppFab(
        onTap: () => _handleSignOutTap(context),
        tooltip: 'Sign Out',
        child: Icon(
          LucideIcons.logOut,
          color: Colors.redAccent,
          size: iconSize,
        ),
      );
    }

    if (isFollowLoading) {
      return AppFab(
        onTap: null,
        child: SizedBox(
          width: iconSize * 0.85,
          height: iconSize * 0.85,
          child: const CircularProgressIndicator(
            strokeWidth: 2,
            color: paletteBlue,
          ),
        ),
      );
    }

    final iconColor = isFollowing ? paletteBlue : textPrimary;
    final iconData = isFollowing ? LucideIcons.userCheck : LucideIcons.userPlus;

    return AppFab(
      onTap: onToggleFollow,
      tooltip: isFollowing ? 'Unfollow' : 'Follow',
      child: Icon(iconData, color: iconColor, size: iconSize),
    );
  }
}

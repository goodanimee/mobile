import 'dart:async';

import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/settings/settings.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/theme.dart';
import '../../../utils/app_navigation.dart';

/// Floating action button for user profile actions such as follow and settings.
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

  /// Builds the profile action floating button.
  @override
  Widget build(BuildContext context) {
    if (isSelf && onSignOut == null) {
      return const SizedBox.shrink();
    }
    if (!isSelf && onToggleFollow == null) {
      return const SizedBox.shrink();
    }

    final double iconSize = scaledIconSize(context, 22.0);

    if (isSelf) {
      return AppFab(
        onTap: () => SettingsBottomSheet.show(
          context,
          onSignOut: onSignOut!,
          onOpenAllSettings: () => unawaited(
            AppNavigation.toSettings(context, onSignOut: onSignOut!),
          ),
        ),
        tooltip: 'Settings',
        child: Icon(LucideIcons.settings, color: textPrimary, size: iconSize),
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

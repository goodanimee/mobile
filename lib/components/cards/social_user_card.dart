import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';

/// Compact badge indicating a user follows the viewer.
class FollowsYouBadge extends StatelessWidget {
  /// Creates a "Follows you" badge.
  const FollowsYouBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: paletteBlue.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: paletteBlue.withValues(alpha: 0.4)),
      ),
      child: Text(
        'Follows you',
        style: TextStyle(
          fontSize: fontMicro(context),
          color: paletteBlue,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// User row card displaying avatar, username, follow badge, and follow toggle.
class SocialUserCard extends StatelessWidget {
  /// User profile summary rendered on the card.
  final SocialUser user;

  /// Whether [user] is the currently authenticated viewer.
  final bool isSelf;

  /// Whether a follow/unfollow request is in progress for [user].
  final bool isToggling;

  /// Callback when the card is tapped.
  final VoidCallback onTap;

  /// Callback when the follow toggle button is tapped.
  final VoidCallback onToggleFollow;

  /// Creates a social user card.
  const SocialUserCard({
    super.key,
    required this.user,
    required this.isSelf,
    required this.isToggling,
    required this.onTap,
    required this.onToggleFollow,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
        decoration: BoxDecoration(
          color: hoverBgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: cardBorderColor),
        ),
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: cardBorderColor, width: 1.5),
              ),
              child: ClipOval(
                child: AppNetworkImage(
                  imageUrl: user.avatarUrl,
                  width: 44,
                  height: 44,
                  fallbackIcon: LucideIcons.user,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    user.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: fontParagraph(context),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (user.isFollower) ...[
                    const SizedBox(height: 4),
                    const FollowsYouBadge(),
                  ],
                ],
              ),
            ),
            if (!isSelf) ...[
              const SizedBox(width: 10),
              _buildFollowButton(context),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFollowButton(BuildContext context) {
    final isFollowing = user.isFollowing;
    final double buttonSize = getResponsiveSize(context, 48.0);
    final double iconSize = getResponsiveSize(context, 22.0);
    final iconColor = isFollowing ? paletteBlue : textPrimary;
    final iconData = isFollowing ? LucideIcons.userCheck : LucideIcons.userPlus;

    return Tooltip(
      message: isFollowing ? 'Following' : 'Follow',
      child: Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: isToggling ? null : onToggleFollow,
          borderRadius: BorderRadius.circular(12),
          splashColor: pressBgColor,
          highlightColor: pressBgColor,
          child: Container(
            width: buttonSize,
            height: buttonSize,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: cardBorderColor),
            ),
            alignment: Alignment.center,
            child: isToggling
                ? SizedBox(
                    width: iconSize * 0.85,
                    height: iconSize * 0.85,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      color: paletteBlue,
                    ),
                  )
                : Icon(iconData, color: iconColor, size: iconSize),
          ),
        ),
      ),
    );
  }
}

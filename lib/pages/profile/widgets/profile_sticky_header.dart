import 'dart:ui';

import 'package:goodanime/models/user/user.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../theme/theme.dart';

/// A sticky top bar widget for the user profile page.
class ProfileStickyHeader extends StatelessWidget {
  /// User profile data to display.
  final UserProfile profile;

  /// Whether the sticky bar background and title are visible.
  final bool showStickyBar;

  /// Optional callback when navigating back.
  final VoidCallback? onBack;

  /// Creates a sticky header for the user profile page.
  const ProfileStickyHeader({
    super.key,
    required this.profile,
    required this.showStickyBar,
    this.onBack,
  });

  void _handleShare() {
    if (profile.name.isEmpty) return;
    final shareUrl = 'https://anilist.co/user/${profile.name}/';
    SharePlus.instance.share(ShareParams(text: shareUrl));
  }

  /// Builds the sticky header overlay for the profile page.
  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: kAnimFast,
          constraints: BoxConstraints(minHeight: topPadding + kTopBarMinHeight),
          padding: EdgeInsets.fromLTRB(
            onBack != null ? 16 : kPageHorizontalPadding,
            topPadding + 4,
            16,
            4,
          ),
          decoration: BoxDecoration(
            color: showStickyBar ? bgColor : transparentColor,
            border: Border(
              bottom: BorderSide(
                color: showStickyBar ? cardBorderColor : transparentColor,
              ),
            ),
          ),
          child: Row(
            children: [
              if (onBack != null) ...[
                GestureDetector(
                  onTap: onBack,
                  child: _buildGlassCircle(
                    child: Icon(
                      LucideIcons.arrowLeft,
                      color: textPrimary,
                      size: scaledIconSize(context, 24.0),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
              ],
              Expanded(
                child: AnimatedOpacity(
                  opacity: showStickyBar ? 1.0 : 0.0,
                  duration: kAnimFast,
                  child: Text(
                    profile.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: fontTitle(context),
                      fontWeight: FontWeight.bold,
                      color: textPrimary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              GestureDetector(
                onTap: _handleShare,
                child: _buildGlassCircle(
                  child: Icon(
                    LucideIcons.share2,
                    color: textPrimary,
                    size: scaledIconSize(context, 22.0),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGlassCircle({required Widget child}) {
    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: showStickyBar ? 0 : 10,
          sigmaY: showStickyBar ? 0 : 10,
        ),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: showStickyBar
                ? transparentColor
                : shadowColor.withValues(alpha: 0.4),
            shape: BoxShape.circle,
          ),
          child: child,
        ),
      ),
    );
  }
}

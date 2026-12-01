import 'package:goodanime/models/media/media.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import '../utils/app_navigation.dart';
import 'app_network_image.dart';
import 'lucide_icons_helper.dart';

/// Card to display user reviews
class ReviewCard extends StatelessWidget {
  /// The review data to display
  final ReviewNode review;

  /// Callback when tapped
  final VoidCallback? onTap;

  /// Callback when user profile is tapped
  final void Function(int userId, String username)? onUserTap;

  /// Creates a review card
  const ReviewCard({
    super.key,
    required this.review,
    this.onTap,
    this.onUserTap,
  });

  void _handleUserTap(BuildContext context) {
    final user = review.user;
    if (user == null) return;
    if (onUserTap != null) {
      onUserTap!(user.id, user.name);
    } else {
      AppNavigation.toProfile(context, userId: user.id, username: user.name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final avatarUrl = review.user?.avatarMedium ?? '';
    final username = review.user?.name ?? 'Anonymous';
    final scoreStr = (review.score / 10.0).toStringAsFixed(1);
    final ratingStr = '${review.rating}/${review.ratingAmount}';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: cardBorderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: MouseRegion(
                    cursor: review.user != null
                        ? SystemMouseCursors.click
                        : SystemMouseCursors.basic,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: review.user != null
                          ? () => _handleUserTap(context)
                          : null,
                      child: Row(
                        children: [
                          AppNetworkImage(
                            imageUrl: avatarUrl,
                            width: 24,
                            height: 24,
                            borderRadius: BorderRadius.circular(12),
                            fallbackIcon: LucideIcons.user,
                            checkDefault: true,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              username,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: textSecondary,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: cardBorderColor),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const LucideStarIcon(
                        isFilled: true,
                        size: 15,
                        color: scoreStar,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        scoreStr,
                        style: const TextStyle(
                          color: textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Text(
                review.summary,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: textMuted,
                  fontSize: 14,
                  height: 1.3,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(LucideIcons.thumbsUp, size: 14, color: textHint),
                const SizedBox(width: 4),
                Text(
                  ratingStr,
                  style: const TextStyle(color: textHint, fontSize: 13),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

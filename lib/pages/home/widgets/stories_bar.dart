import 'dart:math' as math;

import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/models/discovery/discovery.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/theme.dart';

/// Horizontal stories bar showing recent media list updates from followed users.
class StoriesBar extends StatelessWidget {
  /// Story groups ordered with unseen groups first.
  final List<UserStoryGroup> groups;

  /// Map of `userId -> maxSeenActivityId` used to render unseen gradient rings.
  final Map<int, int> seenMaxActivityIdByUser;

  /// Callback invoked when a user's story ring is tapped.
  final void Function(int groupIndex) onTapGroup;

  /// Optional callback invoked when the full Following feed link or button is tapped.
  final VoidCallback? onOpenFollowingFeed;

  /// Creates a stories bar.
  const StoriesBar({
    super.key,
    required this.groups,
    required this.seenMaxActivityIdByUser,
    required this.onTapGroup,
    this.onOpenFollowingFeed,
  });

  /// Builds the stories bar.
  @override
  Widget build(BuildContext context) {
    final avatarScale = displayScale(context, minScale: 0.85, maxScale: 1.25);
    final avatarOuterSize = getResponsiveSize(context, 66) * avatarScale;
    final avatarInnerSize = getResponsiveSize(context, 56) * avatarScale;
    final itemWidth = getResponsiveSize(context, 70) * avatarScale;
    final labelHeight =
        MediaQuery.textScalerOf(context).scale(fontMini(context)) * 1.4;
    final barHeight = math.max(
      getResponsiveSize(context, 96) * avatarScale,
      avatarOuterSize + 6 + labelHeight + 4,
    );
    final showSeeAll = onOpenFollowingFeed != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: SectionTitle(title: 'Friends', bottomPadding: 12),
        ),
        if (groups.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'No recent activity. ',
                  style: TextStyle(
                    color: textMuted,
                    fontSize: fontBody(context),
                  ),
                ),
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: onOpenFollowingFeed,
                    behavior: HitTestBehavior.opaque,
                    child: Text(
                      'See full feed',
                      style: TextStyle(
                        color: linkAccentColor,
                        fontSize: fontBody(context),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          SizedBox(
            height: barHeight,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: groups.length + (showSeeAll ? 1 : 0),
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                if (showSeeAll && index == groups.length) {
                  return SizedBox(
                    width: itemWidth,
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: onOpenFollowingFeed,
                        behavior: HitTestBehavior.opaque,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: avatarOuterSize,
                              height: avatarOuterSize,
                              decoration: BoxDecoration(
                                color: storySeeAllFill,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: storySeeAllBorder,
                                  width: 1.5,
                                ),
                              ),
                              child: Center(
                                child: Icon(
                                  LucideIcons.chevronRight,
                                  color: textPrimary,
                                  size: getResponsiveSize(context, 24),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'See All',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: textSecondary,
                                fontSize: fontMini(context),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                final group = groups[index];
                final isUnseen = group.hasUnseen(seenMaxActivityIdByUser);

                return SizedBox(
                  width: itemWidth,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () => onTapGroup(index),
                      behavior: HitTestBehavior.opaque,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: avatarOuterSize,
                            height: avatarOuterSize,
                            padding: EdgeInsets.all(isUnseen ? 2.5 : 1.5),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: isUnseen
                                  ? const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [paletteBlue, palettePurple],
                                    )
                                  : null,
                              color: isUnseen ? null : cardBorderColor,
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(2.5),
                              decoration: const BoxDecoration(
                                color: bgColor,
                                shape: BoxShape.circle,
                              ),
                              child: AppNetworkImage(
                                imageUrl: group.user.avatarUrl,
                                width: avatarInnerSize,
                                height: avatarInnerSize,
                                borderRadius: BorderRadius.circular(
                                  avatarInnerSize / 2,
                                ),
                                fallbackIcon: LucideIcons.user,
                                checkDefault: true,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            group.user.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: isUnseen ? textPrimary : textMuted,
                              fontSize: fontMini(context),
                              fontWeight: isUnseen
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

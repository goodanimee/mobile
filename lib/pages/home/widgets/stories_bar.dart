import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../components/app_network_image.dart';
import '../../../components/section_title.dart';
import '../../../models/home_discovery.dart';
import '../../../theme/theme.dart';

/// Horizontal stories bar showing recent media list updates from followed users.
class StoriesBar extends StatelessWidget {
  /// Story groups ordered with unseen groups first.
  final List<UserStoryGroup> groups;

  /// Map of `userId -> maxSeenActivityId` used to render unseen gradient rings.
  final Map<int, int> seenMaxActivityIdByUser;

  /// Callback invoked when a user's story ring is tapped.
  final void Function(int groupIndex) onTapGroup;

  /// Creates a stories bar.
  const StoriesBar({
    super.key,
    required this.groups,
    required this.seenMaxActivityIdByUser,
    required this.onTapGroup,
  });

  @override
  Widget build(BuildContext context) {
    if (groups.isEmpty) {
      return const SizedBox.shrink();
    }

    final barHeight = getResponsiveSize(context, 96);
    final itemWidth = getResponsiveSize(context, 70);
    final avatarOuterSize = getResponsiveSize(context, 66);
    final avatarInnerSize = getResponsiveSize(context, 56);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: SectionTitle(title: 'Friends Activity', bottomPadding: 12),
        ),
        SizedBox(
          height: barHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: groups.length,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final group = groups[index];
              final isUnseen = group.hasUnseen(seenMaxActivityIdByUser);
              final storyCount = group.stories.length;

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
                        Stack(
                          clipBehavior: Clip.none,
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
                            if (storyCount > 1)
                              Positioned(
                                right: -2,
                                bottom: 0,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                    vertical: 1.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: bgColor,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: isUnseen
                                          ? paletteBlue
                                          : cardBorderColor,
                                    ),
                                  ),
                                  child: Text(
                                    '$storyCount',
                                    style: TextStyle(
                                      color: isUnseen
                                          ? textPrimary
                                          : textSecondary,
                                      fontSize: fontMini(context),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                          ],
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

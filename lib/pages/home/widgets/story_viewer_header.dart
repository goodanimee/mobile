import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/discovery/discovery.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../theme/theme.dart';

/// Top progress bars, author identity, timestamp, and close button for [StoryViewerPage].
class StoryViewerHeader extends StatelessWidget {
  /// Story group whose author and segment count are rendered.
  final UserStoryGroup group;

  /// Active story entry in [group].
  final UserActivity story;

  /// Zero-based index of [story] within [group].
  final int activeStoryIndex;

  /// Whether this group page is currently visible in the viewer.
  final bool isCurrentPage;

  /// Progress animation driving the active story segment bar.
  final Animation<double> progressListenable;

  /// Callback invoked when the author row is tapped.
  final VoidCallback onTapAuthor;

  /// Callback invoked when the close button is tapped.
  final VoidCallback onClose;

  /// Creates a story viewer header.
  const StoryViewerHeader({
    super.key,
    required this.group,
    required this.story,
    required this.activeStoryIndex,
    required this.isCurrentPage,
    required this.progressListenable,
    required this.onTapAuthor,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final timeStr = story.createdAt > 0
        ? timeago.format(
            DateTime.fromMillisecondsSinceEpoch(story.createdAt * 1000),
          )
        : '';
    final avatarSize = getResponsiveSize(context, 36);

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: List.generate(group.stories.length, (idx) {
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: idx + 1 < group.stories.length ? 4 : 0,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: SizedBox(
                      height: 3,
                      child: AnimatedBuilder(
                        animation: progressListenable,
                        builder: (context, _) {
                          final double value;
                          if (idx < activeStoryIndex) {
                            value = 1.0;
                          } else if (idx > activeStoryIndex) {
                            value = 0.0;
                          } else {
                            value = isCurrentPage
                                ? progressListenable.value
                                : 0.0;
                          }
                          return LinearProgressIndicator(
                            value: value,
                            backgroundColor: textHint,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              textPrimary,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: onTapAuthor,
                    behavior: HitTestBehavior.opaque,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppNetworkImage(
                          imageUrl: group.user.avatarUrl,
                          width: avatarSize,
                          height: avatarSize,
                          borderRadius: BorderRadius.circular(avatarSize / 2),
                          fallbackIcon: LucideIcons.user,
                          checkDefault: true,
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            group.user.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: textPrimary,
                              fontSize: fontBody(context),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (timeStr.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Text(
                            timeStr,
                            style: TextStyle(
                              color: textMuted,
                              fontSize: fontSmall(context),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              IconButton(
                onPressed: onClose,
                icon: const Icon(LucideIcons.x, color: textPrimary),
                tooltip: 'Close',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

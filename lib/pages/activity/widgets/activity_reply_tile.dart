import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/html/html.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../theme/theme.dart';
import '../../../utils/utils.dart';

/// Renders a single activity reply with author header, markdown body, and actions.
class ActivityReplyTile extends StatelessWidget {
  /// Reply model to render.
  final ActivityReply reply;

  /// Callback invoked when the author avatar or username is tapped.
  final VoidCallback? onTapAuthor;

  /// Callback invoked when the Reply action is tapped.
  final VoidCallback onReply;

  /// Callback invoked when the like button is tapped.
  final VoidCallback onToggleLike;

  /// Optional callback invoked when the tile is long-pressed for moderation.
  final VoidCallback? onLongPress;

  /// Creates an activity reply tile.
  const ActivityReplyTile({
    super.key,
    required this.reply,
    this.onTapAuthor,
    required this.onReply,
    required this.onToggleLike,
    this.onLongPress,
  });

  /// Builds the activity reply tile.
  @override
  Widget build(BuildContext context) {
    final author = reply.user;
    final username = author?.name ?? 'Anonymous';
    final avatarUrl = author?.avatarUrl ?? '';
    final timeStr = reply.createdAt > 0
        ? timeago.format(
            DateTime.fromMillisecondsSinceEpoch(reply.createdAt * 1000),
          )
        : '';

    return GestureDetector(
      onLongPress: onLongPress,
      behavior: HitTestBehavior.opaque,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MouseRegion(
            cursor: author != null
                ? SystemMouseCursors.click
                : SystemMouseCursors.basic,
            child: GestureDetector(
              onTap: onTapAuthor,
              behavior: HitTestBehavior.opaque,
              child: AppNetworkImage(
                imageUrl: avatarUrl,
                width: 34,
                height: 34,
                borderRadius: BorderRadius.circular(17),
                fallbackIcon: LucideIcons.user,
                checkDefault: true,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: MouseRegion(
                        cursor: author != null
                            ? SystemMouseCursors.click
                            : SystemMouseCursors.basic,
                        child: GestureDetector(
                          onTap: onTapAuthor,
                          behavior: HitTestBehavior.opaque,
                          child: Text(
                            username,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: textPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: fontBody(context),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (timeStr.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Text(
                        timeStr,
                        style: TextStyle(
                          color: textHint,
                          fontSize: fontCompact(context),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                HtmlDescription(
                  markdown: reply.displayMarkdown,
                  style: TextStyle(
                    color: textSecondary,
                    fontSize: fontBody(context),
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: onReply,
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      'Reply',
                      style: TextStyle(
                        color: textMuted,
                        fontSize: fontSmall(context),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onToggleLike,
            behavior: HitTestBehavior.opaque,
            child: SizedBox(
              width: 36,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  LucideHeartIcon(
                    isFilled: reply.isLiked,
                    color: reply.isLiked ? paletteRed : textMuted,
                    size: 16,
                  ),
                  if (reply.likeCount > 0) ...[
                    const SizedBox(height: 2),
                    Text(
                      StringUtils.formatCompactNumber(reply.likeCount),
                      style: TextStyle(
                        color: reply.isLiked ? paletteRed : textMuted,
                        fontSize: fontMini(context),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

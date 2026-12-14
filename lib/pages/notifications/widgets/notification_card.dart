import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/models/notification/app_notification.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../theme/theme.dart';

/// Compact card widget displaying a single [AppNotification].
class NotificationCard extends StatelessWidget {
  /// Notification data to render.
  final AppNotification notification;

  /// Whether this notification should be highlighted as unread.
  final bool isUnread;

  /// Whether a follow-request response mutation is currently in progress.
  final bool isRespondingFollowRequest;

  /// Callback invoked when tapping the notification card.
  final VoidCallback? onTap;

  /// Callback invoked when tapping the leading user avatar.
  final VoidCallback? onTapAvatar;

  /// Callback invoked when approving or declining a pending follow request.
  final void Function(bool approve)? onRespondFollowRequest;

  /// Creates a notification card.
  const NotificationCard({
    super.key,
    required this.notification,
    this.isUnread = false,
    this.isRespondingFollowRequest = false,
    this.onTap,
    this.onTapAvatar,
    this.onRespondFollowRequest,
  });

  String _formatRelativeTime(int timestampSeconds) {
    if (timestampSeconds <= 0) return '';
    return timeago.format(
      DateTime.fromMillisecondsSinceEpoch(timestampSeconds * 1000),
    );
  }

  @override
  Widget build(BuildContext context) {
    final border = isUnread
        ? paletteBlue.withValues(alpha: 0.7)
        : cardBorderColor;
    final fill = isUnread
        ? paletteBlue.withValues(alpha: 0.08)
        : surfaceBackground;

    return Material(
      color: fill,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        splashColor: pressBgColor,
        highlightColor: pressBgColor,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border),
          ),
          child: Row(
            children: [
              _buildLeadingThumbnail(),
              const SizedBox(width: 12),
              Expanded(child: _buildMessageColumn(context)),
              if (notification.canRespondFollowRequest) ...[
                const SizedBox(width: 8),
                _buildFollowRequestActions(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLeadingThumbnail() {
    final url = notification.thumbnailUrl;
    if (url.isNotEmpty) {
      final image = notification.isCircularThumbnail
          ? AppNetworkImage(
              imageUrl: url,
              width: 42,
              height: 42,
              borderRadius: BorderRadius.circular(21),
              checkDefault: true,
              fallbackIcon: LucideIcons.user,
            )
          : AppNetworkImage(
              imageUrl: url,
              width: 42,
              height: 58,
              borderRadius: BorderRadius.circular(8),
            );
      if (onTapAvatar != null) {
        return GestureDetector(
          onTap: onTapAvatar,
          behavior: HitTestBehavior.opaque,
          child: image,
        );
      }
      return image;
    }

    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: hoverBgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: cardBorderColor),
      ),
      child: Icon(
        notification.type == 'MEDIA_DELETION'
            ? LucideIcons.trash2
            : LucideIcons.bell,
        size: 18,
        color: textMuted,
      ),
    );
  }

  Widget _buildMessageColumn(BuildContext context) {
    final timeText = _formatRelativeTime(notification.createdAt);
    final secondary = notification.secondaryText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text.rich(
          TextSpan(
            style: TextStyle(
              fontSize: fontBody(context),
              height: 1.35,
              color: textSecondary,
            ),
            children: notification.messageSegments
                .map(
                  (segment) => TextSpan(
                    text: segment.text,
                    style: TextStyle(
                      color: segment.emphasized ? textPrimary : textSecondary,
                      fontWeight: segment.emphasized
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        if (secondary != null) ...[
          const SizedBox(height: 4),
          Text(
            secondary,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: textMuted,
              fontSize: fontSmall(context),
              height: 1.3,
            ),
          ),
        ],
        if (timeText.isNotEmpty || notification.isExternalRoute) ...[
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (timeText.isNotEmpty)
                Text(
                  timeText,
                  style: TextStyle(
                    color: textMuted,
                    fontSize: fontSmall(context),
                  ),
                ),
              if (timeText.isNotEmpty && notification.isExternalRoute)
                const SizedBox(width: 6),
              if (notification.isExternalRoute)
                const Icon(
                  LucideIcons.externalLink,
                  size: 12,
                  color: textMuted,
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildFollowRequestActions() {
    if (isRespondingFollowRequest) {
      return const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2, color: paletteBlue),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildActionButton(
          tooltip: 'Approve',
          icon: LucideIcons.check,
          accentColor: paletteGreen,
          onTap: () => onRespondFollowRequest?.call(true),
        ),
        const SizedBox(width: 6),
        _buildActionButton(
          tooltip: 'Decline',
          icon: LucideIcons.x,
          accentColor: paletteRed,
          onTap: () => onRespondFollowRequest?.call(false),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required String tooltip,
    required IconData icon,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: accentColor.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          splashColor: pressBgColor,
          highlightColor: pressBgColor,
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: accentColor),
            ),
            child: Icon(icon, size: 16, color: textPrimary),
          ),
        ),
      ),
    );
  }
}

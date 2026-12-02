import 'dart:async';

import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/html/html.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../theme/theme.dart';
import '../../../utils/app_navigation.dart';
import '../../../utils/app_options.dart';
import '../../../utils/utils.dart';
import '../../activity/widgets/activity_comments_sheet.dart';

/// Callback signature for navigating to a user profile from an activity card.
typedef ActivityUserTapCallback = void Function(int userId, String username);

/// Card widget rendering a single [UserActivity] (`ListActivity`, `TextActivity`, or `MessageActivity`).
class UserActivityCard extends StatefulWidget {
  /// Activity data to display.
  final UserActivity activity;

  /// Whether a like mutation is currently in flight for this card.
  final bool isTogglingLike;

  /// Callback invoked when the heart button is tapped.
  final VoidCallback onToggleLike;

  /// Optional override for opening a media details page.
  final ValueChanged<int>? onOpenMedia;

  /// Optional override for opening a user profile page.
  final ActivityUserTapCallback? onOpenUser;

  /// Optional callback invoked when the comment button is tapped.
  final VoidCallback? onOpenComments;

  /// Optional callback invoked when opening the full post page.
  final VoidCallback? onOpenPost;

  /// Optional callback invoked when long-pressing the activity card.
  final VoidCallback? onLongPress;

  /// Whether this card is rendered in a feed (enabling content clamping).
  final bool isFeedMode;

  /// Maximum allowed vertical height before content clamping.
  final double maxContentHeight;

  /// Whether to display footer actions (Show more, comments, likes).
  final bool showFooterActions;

  /// Whether to use the expanded home-feed card layout with author header and larger cover.
  final bool isLargeFeedCard;

  /// Creates a user activity card.
  const UserActivityCard({
    super.key,
    required this.activity,
    required this.onToggleLike,
    this.isTogglingLike = false,
    this.onOpenMedia,
    this.onOpenUser,
    this.onOpenComments,
    this.onOpenPost,
    this.onLongPress,
    this.isFeedMode = true,
    this.maxContentHeight = 240.0,
    this.showFooterActions = true,
    this.isLargeFeedCard = false,
  });

  @override
  State<UserActivityCard> createState() => _UserActivityCardState();
}

class _UserActivityCardState extends State<UserActivityCard> {
  bool _isOverflowing = false;

  String _formatRelativeTime(int timestampSeconds) {
    if (timestampSeconds <= 0) return '';
    return timeago.format(
      DateTime.fromMillisecondsSinceEpoch(timestampSeconds * 1000),
    );
  }

  void _openMedia(BuildContext context, int mediaId) {
    if (mediaId <= 0) return;
    if (widget.onOpenMedia != null) {
      widget.onOpenMedia!(mediaId);
      return;
    }
    AppNavigation.toMedia(context, mediaId);
  }

  void _openUser(BuildContext context, UserActivityAuthor author) {
    if (author.id <= 0 && author.name.isEmpty) return;
    if (widget.onOpenUser != null) {
      widget.onOpenUser!(author.id, author.name);
      return;
    }
    AppNavigation.toProfile(
      context,
      userId: author.id > 0 ? author.id : null,
      username: author.name.isNotEmpty ? author.name : null,
    );
  }

  void _openPost(BuildContext context) {
    if (widget.onOpenPost != null) {
      widget.onOpenPost!();
      return;
    }
    AppNavigation.toActivity(context, initialActivity: widget.activity);
  }

  void _openComments(BuildContext context) {
    if (widget.onOpenComments != null) {
      widget.onOpenComments!();
      return;
    }
    ActivityCommentsSheet.show(
      context,
      activityId: widget.activity.id,
      initialReplyCount: widget.activity.replyCount,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLargeListCard =
        widget.isLargeFeedCard && widget.activity.kind == UserActivityKind.list;
    final mediaColor = isLargeListCard
        ? ColorUtils.fromHex(
            widget.activity.media?.coverImage.color,
            fallback: borderColor,
          )
        : null;

    final card = Container(
      decoration: isLargeListCard
          ? BoxDecoration(
              gradient: LinearGradient(
                colors: <Color>[
                  Color.lerp(hoverBgColor, mediaColor!, 0.12)!,
                  Color.lerp(hoverBgColor, mediaColor, 0.04)!,
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Color.lerp(cardBorderColor, mediaColor, 0.25)!,
              ),
            )
          : BoxDecoration(
              color: hoverBgColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: cardBorderColor),
            ),
      child: switch (widget.activity.kind) {
        UserActivityKind.list =>
          isLargeListCard
              ? _buildLargeListCard(context, mediaColor!)
              : _buildListCard(context),
        UserActivityKind.text => _buildTextCard(context),
        UserActivityKind.message => _buildMessageCard(context),
      },
    );

    if (widget.isFeedMode || widget.onLongPress != null) {
      return GestureDetector(
        onTap: widget.isFeedMode ? () => _openPost(context) : null,
        onLongPress: widget.onLongPress,
        behavior: HitTestBehavior.opaque,
        child: card,
      );
    }

    return card;
  }

  Widget _buildLargeListCard(BuildContext context, Color mediaColor) {
    final media = widget.activity.media;
    final author = widget.activity.user;
    final coverUrl = media == null
        ? ''
        : (media.coverImage.large.isNotEmpty
              ? media.coverImage.large
              : media.coverImage.medium);
    final formatLabel = media?.format.replaceAll('_', ' ') ?? '';
    final timeStr = _formatRelativeTime(widget.activity.createdAt);

    return ClipRRect(
      borderRadius: BorderRadius.circular(11),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 138),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 88.0,
                child: GestureDetector(
                  onTap: media != null
                      ? () => _openMedia(context, media.id)
                      : null,
                  onLongPress: media != null
                      ? () =>
                            unawaited(showMediaOptionsForMedia(context, media))
                      : null,
                  behavior: HitTestBehavior.opaque,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Positioned.fill(
                        child: Container(
                          color: mediaColor.withValues(alpha: 0.16),
                        ),
                      ),
                      Positioned.fill(
                        child: AppNetworkImage(
                          imageUrl: coverUrl,
                          width: 88.0,
                          height: double.infinity,
                          borderRadius: BorderRadius.zero,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              if (author != null) ...[
                                GestureDetector(
                                  onTap: () => _openUser(context, author),
                                  behavior: HitTestBehavior.opaque,
                                  child: AppNetworkImage(
                                    imageUrl: author.avatarUrl,
                                    width: 28,
                                    height: 28,
                                    borderRadius: BorderRadius.circular(14),
                                    fallbackIcon: LucideIcons.user,
                                    checkDefault: true,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => _openUser(context, author),
                                    behavior: HitTestBehavior.opaque,
                                    child: Text(
                                      author.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: textPrimary,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ] else
                                const Spacer(),
                              if (timeStr.isNotEmpty) ...[
                                const SizedBox(width: 8),
                                Text(
                                  timeStr,
                                  style: const TextStyle(
                                    color: textMuted,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 8),
                          _buildListSummaryText(
                            context,
                            titleSize: 14.5,
                            titleWeight: FontWeight.w700,
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Row(
                          children: [
                            if (formatLabel.isNotEmpty)
                              _buildFormatBadge(
                                formatLabel,
                                color: mediaColor.withValues(alpha: 0.16),
                                fontSize: 10.5,
                              ),
                            const Spacer(),
                            if (widget.showFooterActions)
                              _buildActionButtons(context),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildListCard(BuildContext context) {
    final media = widget.activity.media;
    final coverUrl = media == null
        ? ''
        : (media.coverImage.large.isNotEmpty
              ? media.coverImage.large
              : media.coverImage.medium);
    final accentColor = ColorUtils.fromHex(media?.coverImage.color);
    final formatLabel = media?.format.replaceAll('_', ' ') ?? '';
    final timeStr = _formatRelativeTime(widget.activity.createdAt);

    const posterWidth = 56.0;
    const posterHeight = 80.0;

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: media != null ? () => _openMedia(context, media.id) : null,
            onLongPress: media != null
                ? () => unawaited(showMediaOptionsForMedia(context, media))
                : null,
            child: Container(
              width: posterWidth,
              height: posterHeight,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: accentColor.withValues(alpha: 0.45)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: AppNetworkImage(
                  imageUrl: coverUrl,
                  width: posterWidth,
                  height: posterHeight,
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: posterHeight),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (formatLabel.isNotEmpty) ...[
                            _buildFormatBadge(
                              formatLabel,
                              color: paletteBlue.withValues(alpha: 0.15),
                              fontSize: 10,
                            ),
                            const SizedBox(width: 8),
                          ],
                          if (timeStr.isNotEmpty)
                            Expanded(
                              child: Text(
                                timeStr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: textMuted,
                                  fontSize: 11.5,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      _buildListSummaryText(
                        context,
                        titleSize: 13.5,
                        titleWeight: FontWeight.w600,
                      ),
                    ],
                  ),
                  if (widget.showFooterActions) ...[
                    const SizedBox(height: 8),
                    _buildFooterRow(context),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormatBadge(
    String label, {
    required Color color,
    required double fontSize,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textSecondary,
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildListSummaryText(
    BuildContext context, {
    required double titleSize,
    required FontWeight titleWeight,
  }) {
    final media = widget.activity.media;
    return GestureDetector(
      onTap: widget.isFeedMode
          ? () => _openPost(context)
          : (media != null ? () => _openMedia(context, media.id) : null),
      onLongPress: !widget.isFeedMode && media != null
          ? () => unawaited(showMediaOptionsForMedia(context, media))
          : null,
      behavior: HitTestBehavior.opaque,
      child: Text.rich(
        TextSpan(
          style: const TextStyle(
            fontSize: 13.5,
            height: 1.35,
            color: textSecondary,
          ),
          children: [
            TextSpan(text: widget.activity.formattedListPrefix),
            if (widget.activity.mediaDisplayTitle.isNotEmpty) ...[
              const TextSpan(text: ' '),
              TextSpan(
                text: widget.activity.mediaDisplayTitle,
                style: TextStyle(
                  color: textPrimary,
                  fontSize: titleSize,
                  fontWeight: titleWeight,
                ),
              ),
            ],
          ],
        ),
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildTextCard(BuildContext context) {
    final author = widget.activity.user;
    final timeStr = _formatRelativeTime(widget.activity.createdAt);

    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (author != null) ...[
                GestureDetector(
                  onTap: () => _openUser(context, author),
                  child: AppNetworkImage(
                    imageUrl: author.avatarUrl,
                    width: 34,
                    height: 34,
                    borderRadius: BorderRadius.circular(17),
                    fallbackIcon: LucideIcons.user,
                    checkDefault: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _openUser(context, author),
                    child: Text(
                      author.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ] else
                const Spacer(),
              if (timeStr.isNotEmpty)
                Text(
                  timeStr,
                  style: const TextStyle(color: textMuted, fontSize: 11.5),
                ),
            ],
          ),
          if (widget.activity.textHtml.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            GestureDetector(
              onTap: widget.isFeedMode ? () => _openPost(context) : null,
              behavior: HitTestBehavior.opaque,
              child: ClampedFeedContent(
                maxHeight: widget.maxContentHeight,
                enabled: widget.isFeedMode,
                onOverflowChanged: (val) {
                  if (_isOverflowing != val) {
                    setState(() => _isOverflowing = val);
                  }
                },
                child: HtmlDescription(html: widget.activity.textHtml),
              ),
            ),
          ],
          if (widget.showFooterActions) ...[
            const SizedBox(height: 10),
            _buildFooterRow(context),
          ],
        ],
      ),
    );
  }

  Widget _buildMessageCard(BuildContext context) {
    final messenger = widget.activity.user;
    final recipient = widget.activity.recipient;
    final timeStr = _formatRelativeTime(widget.activity.createdAt);

    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (messenger != null) ...[
                GestureDetector(
                  onTap: () => _openUser(context, messenger),
                  child: AppNetworkImage(
                    imageUrl: messenger.avatarUrl,
                    width: 34,
                    height: 34,
                    borderRadius: BorderRadius.circular(17),
                    fallbackIcon: LucideIcons.user,
                    checkDefault: true,
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 2,
                  children: [
                    if (messenger != null)
                      GestureDetector(
                        onTap: () => _openUser(context, messenger),
                        child: Text(
                          messenger.name,
                          style: const TextStyle(
                            color: textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                    if (recipient != null && recipient.name.isNotEmpty) ...[
                      const Icon(
                        LucideIcons.arrowRight,
                        size: 13,
                        color: textMuted,
                      ),
                      GestureDetector(
                        onTap: () => _openUser(context, recipient),
                        child: Text(
                          recipient.name,
                          style: const TextStyle(
                            color: textSecondary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                    ],
                    if (widget.activity.isPrivate)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: palettePurple.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: palettePurple.withValues(alpha: 0.45),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              LucideIcons.lock,
                              size: 10,
                              color: textSecondary,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Private',
                              style: TextStyle(
                                color: textSecondary,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              if (timeStr.isNotEmpty) ...[
                const SizedBox(width: 8),
                Text(
                  timeStr,
                  style: const TextStyle(color: textMuted, fontSize: 11.5),
                ),
              ],
            ],
          ),
          if (widget.activity.textHtml.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            GestureDetector(
              onTap: widget.isFeedMode ? () => _openPost(context) : null,
              behavior: HitTestBehavior.opaque,
              child: ClampedFeedContent(
                maxHeight: widget.maxContentHeight,
                enabled: widget.isFeedMode,
                onOverflowChanged: (val) {
                  if (_isOverflowing != val) {
                    setState(() => _isOverflowing = val);
                  }
                },
                child: HtmlDescription(html: widget.activity.textHtml),
              ),
            ),
          ],
          if (widget.showFooterActions) ...[
            const SizedBox(height: 10),
            _buildFooterRow(context),
          ],
        ],
      ),
    );
  }

  Widget _buildFooterRow(BuildContext context) {
    return Row(
      children: [
        if (_isOverflowing)
          GestureDetector(
            onTap: () => _openPost(context),
            behavior: HitTestBehavior.opaque,
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: Text(
                'Show more',
                style: TextStyle(
                  color: paletteBlue,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        const Spacer(),
        _buildActionButtons(context),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          key: ValueKey('activity-comment-${widget.activity.id}'),
          onTap: widget.onOpenComments ?? () => _openComments(context),
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  LucideIcons.messageSquare,
                  size: 18,
                  color: textMuted,
                ),
                const SizedBox(width: 6),
                Text(
                  StringUtils.formatCompactNumber(widget.activity.replyCount),
                  style: const TextStyle(
                    color: textMuted,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        GestureDetector(
          key: ValueKey('activity-like-${widget.activity.id}'),
          onTap: widget.isTogglingLike ? null : widget.onToggleLike,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                LucideHeartIcon(
                  isFilled: widget.activity.isLiked,
                  color: widget.activity.isLiked ? paletteRed : textMuted,
                  size: 18,
                ),
                const SizedBox(width: 6),
                Text(
                  StringUtils.formatCompactNumber(widget.activity.likeCount),
                  style: TextStyle(
                    color: widget.activity.isLiked ? paletteRed : textMuted,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/theme.dart';
import 'activity_reply_tile.dart';

/// Draggable header for the activity comments modal bottom sheet.
class ActivityCommentsSheetHeader extends StatelessWidget {
  /// Sheet controller used for drag-to-resize behavior.
  final DraggableScrollableController controller;

  /// Optional total reply count shown beside the title.
  final int? totalCount;

  /// Creates an activity comments sheet header.
  const ActivityCommentsSheetHeader({
    super.key,
    required this.controller,
    required this.totalCount,
  });

  /// Builds the drag handle, title row, and divider.
  @override
  Widget build(BuildContext context) {
    return BottomSheetDragHeader(
      controller: controller,
      minChildSize: 0.35,
      maxChildSize: 0.95,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              width: 38,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: textPrimary.withValues(alpha: 0.28),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
            child: Row(
              children: [
                Text(
                  totalCount != null ? 'Comments ($totalCount)' : 'Comments',
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: fontLarge(context),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Divider(
            color: cardBorderColor.withValues(alpha: 0.8),
            height: 1,
            thickness: 1,
          ),
        ],
      ),
    );
  }
}

/// Scrollable body displaying loading, error, empty, or reply list states.
class ActivityCommentsSheetBody extends StatelessWidget {
  /// Scroll controller owned by the enclosing draggable sheet.
  final ScrollController scrollController;

  /// Whether the initial page of replies is loading.
  final bool isLoading;

  /// Whether a subsequent page of replies is loading.
  final bool isFetchingMore;

  /// Whether additional reply pages are available.
  final bool hasNextPage;

  /// Optional error message from the latest fetch.
  final String? error;

  /// Loaded replies to render.
  final List<ActivityReply> replies;

  /// Authenticated viewer ID used to determine reply management permissions.
  final int? viewerId;

  /// Callback invoked to retry loading replies after an error.
  final VoidCallback onRetry;

  /// Callback invoked when scrolling near the bottom to fetch more replies.
  final VoidCallback onLoadMore;

  /// Callback invoked when tapping a reply author.
  final ValueChanged<UserActivityAuthor?> onTapAuthor;

  /// Callback invoked when tapping reply on an item.
  final ValueChanged<ActivityReply> onReply;

  /// Callback invoked when toggling like on a reply.
  final ValueChanged<ActivityReply> onToggleLike;

  /// Callback invoked when long-pressing a manageable reply.
  final ValueChanged<ActivityReply> onLongPress;

  /// Creates the body content for the activity comments sheet.
  const ActivityCommentsSheetBody({
    super.key,
    required this.scrollController,
    required this.isLoading,
    required this.isFetchingMore,
    required this.hasNextPage,
    required this.error,
    required this.replies,
    required this.viewerId,
    required this.onRetry,
    required this.onLoadMore,
    required this.onTapAuthor,
    required this.onReply,
    required this.onToggleLike,
    required this.onLongPress,
  });

  /// Builds the appropriate sheet body state.
  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return _buildScrollablePlaceholder(
        const AppLoadingIndicator(topPadding: 0),
      );
    }

    if (error != null) {
      return _buildScrollablePlaceholder(
        Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Failed to load comments',
                style: TextStyle(
                  color: textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                error!,
                style: TextStyle(
                  color: textMuted,
                  fontSize: fontSmall(context),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    if (replies.isEmpty) {
      return _buildScrollablePlaceholder(
        Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                LucideIcons.messageSquareDashed,
                size: 40,
                color: textMuted.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 12),
              Text(
                'No comments yet',
                style: TextStyle(
                  color: textPrimary,
                  fontSize: fontMedium(context),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Be the first to share your thoughts!',
                style: TextStyle(
                  color: textMuted,
                  fontSize: fontCaption(context),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return PagedScrollListener(
      threshold: 200,
      hasMore: hasNextPage && !isLoading,
      isLoading: isFetchingMore,
      onLoadMore: onLoadMore,
      child: ListView.separated(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        itemCount: replies.length + (isFetchingMore ? 1 : 0),
        separatorBuilder: (context, index) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          if (index >= replies.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(child: AppLoadingIndicator(topPadding: 0)),
            );
          }
          final reply = replies[index];
          final canManage =
              reply.canEdit(viewerId) || reply.canDelete(viewerId);
          return ActivityReplyTile(
            reply: reply,
            onTapAuthor: () => onTapAuthor(reply.user),
            onReply: () => onReply(reply),
            onToggleLike: () => onToggleLike(reply),
            onLongPress: canManage ? () => onLongPress(reply) : null,
          );
        },
      ),
    );
  }

  Widget _buildScrollablePlaceholder(Widget child) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          controller: scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(child: child),
          ),
        );
      },
    );
  }
}

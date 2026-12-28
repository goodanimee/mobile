import 'dart:async';

import 'package:goodanime/components/cards/cards.dart';
import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/detail/detail.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../services/floating_notification_service.dart';
import '../../../services/media_service.dart';
import '../../../theme/theme.dart';
import '../../../utils/app_navigation.dart';
import '../../../utils/paged_list_controller.dart';
import '../../../utils/utils.dart';
import '../../activity/widgets/activity_comments_sheet.dart';
import '../widgets/review_sheet.dart';

/// Tab displaying paginated reviews for a media item
class MediaReviewsTab extends StatefulWidget {
  /// The ID of the media
  final int mediaId;

  /// Initial reviews data
  final ReviewConnection? initialData;

  /// The media title name
  final String mediaName;

  /// The media type - ANIME or MANGA.
  final String mediaType;

  /// Trigger for refreshing tab content
  final int refreshTrigger;

  /// Callback when user profile is tapped
  final void Function(int userId, String username)? onUserTap;

  /// Optional callback to fetch activities
  final Future<ListActivityConnection> Function(int mediaId, int page)?
  fetchActivities;

  /// Optional callback to toggle activity like
  final Future<bool> Function(int activityId)? toggleActivityLike;

  /// Optional callback when comments are opened for an activity
  final void Function(int activityId)? onOpenComments;

  /// Creates a reviews tab
  const MediaReviewsTab({
    super.key,
    required this.mediaId,
    this.initialData,
    required this.mediaName,
    required this.mediaType,
    this.refreshTrigger = 0,
    this.onUserTap,
    this.fetchActivities,
    this.toggleActivityLike,
    this.onOpenComments,
  });

  /// Returns the scaled row height for recent activity cards in [MediaReviewsTab].
  static double activityRowHeight(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return (scaler.scale(fontParagraph(context)) * 1.25 +
            scaler.scale(fontBody(context)) * 1.3 * 2 +
            27.0)
        .clamp(72.0, 140.0);
  }

  /// Creates the mutable state for [MediaReviewsTab].
  @override
  State<MediaReviewsTab> createState() => _MediaReviewsTabState();
}

class _MediaReviewsTabState extends State<MediaReviewsTab> {
  late final PagedListController<ReviewNode> _reviewsController;
  late final PagedListController<ListActivity> _activitiesController;
  final Set<int> _togglingActivities = {};

  @override
  void initState() {
    super.initState();
    _reviewsController = PagedListController<ReviewNode>(
      initialItems: widget.initialData?.nodes ?? const [],
      initialHasNextPage: widget.initialData?.pageInfo.hasNextPage ?? false,
      initialIsLoading: false,
    )..addListener(_onControllerChanged);

    _activitiesController = PagedListController<ListActivity>()
      ..addListener(_onControllerChanged);

    unawaited(_fetchActivities());
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _reviewsController.removeListener(_onControllerChanged);
    _activitiesController.removeListener(_onControllerChanged);
    _reviewsController.dispose();
    _activitiesController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(MediaReviewsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refreshTrigger != oldWidget.refreshTrigger) {
      unawaited(_fetchActivities(forceRefresh: true));
    }
  }

  Future<void> _handleToggleLike(ListActivity activity) async {
    if (_togglingActivities.contains(activity.id)) return;

    setState(() {
      _togglingActivities.add(activity.id);
    });

    try {
      if (widget.toggleActivityLike != null) {
        await widget.toggleActivityLike!(activity.id);
      } else {
        await MediaService.toggleActivityLike(activity.id);
      }
      if (mounted) {
        _activitiesController.mutateItems((items) {
          final index = items.indexWhere(
            (element) => element.id == activity.id,
          );
          if (index != -1) {
            final nextLiked = !activity.isLiked;
            final nextLikeCount = nextLiked
                ? activity.likeCount + 1
                : activity.likeCount - 1;
            items[index] = activity.copyWith(
              isLiked: nextLiked,
              likeCount: nextLikeCount,
            );
          }
        });
      }
    } catch (e) {
      if (mounted) {
        AppNavigation.showToast(
          'Failed to toggle like: $e',
          tone: FloatingToastTone.error,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _togglingActivities.remove(activity.id);
        });
      }
    }
  }

  Future<void> _fetchActivities({bool forceRefresh = false}) {
    return _activitiesController.loadFirstPage(
      retryOnRateLimit: false,
      errorFormatter: (e) => 'Failed to load activities: $e',
      fetch: (_) async {
        final connection = widget.fetchActivities != null
            ? await widget.fetchActivities!(widget.mediaId, 1)
            : await MediaService.getActivities(
                widget.mediaId,
                1,
                forceRefresh: forceRefresh,
              );
        return PagedResult(
          items: connection.nodes,
          currentPage: 1,
          hasNextPage: connection.pageInfo.hasNextPage,
        );
      },
    );
  }

  Future<void> _loadMore() {
    return _reviewsController.loadMore(
      fetch: (nextPage, _) async {
        final connection = await MediaService.getReviews(
          widget.mediaId,
          nextPage,
        );
        return PagedResult(
          items: connection.nodes,
          currentPage: connection.pageInfo.currentPage > 0
              ? connection.pageInfo.currentPage
              : nextPage,
          hasNextPage: connection.pageInfo.hasNextPage,
        );
      },
    );
  }

  Future<void> _loadMoreActivities() {
    return _activitiesController.loadMore(
      fetch: (nextPage, _) async {
        final connection = widget.fetchActivities != null
            ? await widget.fetchActivities!(widget.mediaId, nextPage)
            : await MediaService.getActivities(widget.mediaId, nextPage);
        return PagedResult(
          items: connection.nodes,
          currentPage: connection.pageInfo.currentPage > 0
              ? connection.pageInfo.currentPage
              : nextPage,
          hasNextPage: connection.pageInfo.hasNextPage,
        );
      },
    );
  }

  /// Builds the reviews and recent activity tab.
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = (screenWidth * 0.84).clamp(280.0, 420.0);
    final reviewRowHeight = ReviewCard.preferredHeight(context);
    final reviewsCarouselHeight = reviewRowHeight * 2 + 12.0;
    final activityRowHeight = MediaReviewsTab.activityRowHeight(context);
    final activitiesCarouselHeight = activityRowHeight * 2 + 12.0;
    final reviews = _reviewsController.items;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (reviews.isNotEmpty) ...[
          Section(
            title: 'Reviews',
            topSpacing: 0,
            children: [
              TwoRowHorizontalCarousel<ReviewNode>(
                items: reviews,
                height: reviewsCarouselHeight,
                cardWidth: cardWidth,
                hasMore: _reviewsController.hasNextPage,
                isLoadingMore: _reviewsController.isLoadingMore,
                onLoadMore: _loadMore,
                itemBuilder: (context, review, index) =>
                    _buildReviewCard(review, index),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
        Section(
          title: 'Recent Activity',
          topSpacing: reviews.isEmpty ? 0 : 8,
          children: [
            _buildActivitiesSection(cardWidth, activitiesCarouselHeight),
          ],
        ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: kPageHorizontalPadding),
      child: content,
    );
  }

  Widget _buildActivitiesSection(double cardWidth, double carouselHeight) {
    if (_activitiesController.isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(child: AppLoadingIndicator(topPadding: 0)),
      );
    }

    if (_activitiesController.error != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: Text(
            _activitiesController.error!,
            style: TextStyle(
              color: dangerColor,
              fontSize: fontParagraph(context),
            ),
          ),
        ),
      );
    }

    return TwoRowHorizontalCarousel<ListActivity>(
      items: _activitiesController.items,
      height: carouselHeight,
      cardWidth: cardWidth,
      hasMore: _activitiesController.hasNextPage,
      isLoadingMore: _activitiesController.isLoadingMore,
      onLoadMore: _loadMoreActivities,
      emptyMessage: 'No recent activities found',
      emptyIcon: LucideIcons.history,
      itemBuilder: (context, activity, index) => _buildActivityCard(activity),
    );
  }

  String _getActivityActionText(String status, String progress) {
    final s = status.toLowerCase();
    final animeName = widget.mediaName;

    if (s == 'completed') {
      return 'Completed ${widget.mediaType == 'ANIME' ? 'watching' : 'reading'} $animeName';
    } else {
      final capitalizedStatus = status.isNotEmpty
          ? '${status[0].toUpperCase()}${status.substring(1)}'
          : status;
      if (progress.isNotEmpty) {
        return '$capitalizedStatus $progress of $animeName';
      }
      return '$capitalizedStatus $animeName';
    }
  }

  String _formatTimeAgo(int timestampSeconds) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestampSeconds * 1000);
    return timeago.format(date);
  }

  void _handleUserTap(BuildContext context, Viewer? user) {
    if (user == null) return;
    if (widget.onUserTap != null) {
      widget.onUserTap!(user.id, user.name);
    } else {
      AppNavigation.toProfile(context, userId: user.id, username: user.name);
    }
  }

  Future<void> _openActivity(ListActivity activity) async {
    final updated = await AppNavigation.toActivity(
      context,
      activityId: activity.id,
    );
    if (updated != null && mounted) {
      _activitiesController.mutateItems((items) {
        final index = items.indexWhere((a) => a.id == updated.id);
        if (index != -1) {
          items[index] = items[index].copyWith(
            isLiked: updated.isLiked,
            likeCount: updated.likeCount,
            replyCount: updated.replyCount,
          );
        }
      });
    }
  }

  void _handleCommentTap(ListActivity activity) {
    if (widget.onOpenComments != null) {
      widget.onOpenComments!(activity.id);
      return;
    }
    ActivityCommentsSheet.show(
      context,
      activityId: activity.id,
      initialReplyCount: activity.replyCount,
      onReplyCountChanged: (newCount) {
        _activitiesController.mutateItems((items) {
          final index = items.indexWhere((a) => a.id == activity.id);
          if (index != -1) {
            items[index] = items[index].copyWith(replyCount: newCount);
          }
        });
      },
    );
  }

  Widget _buildStatActionColumn({
    required Widget icon,
    required int count,
    required VoidCallback onTap,
    Color? countColor,
  }) {
    final double colWidth = getResponsiveSize(context, 36.0);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: colWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            icon,
            const SizedBox(height: 4),
            Text(
              StringUtils.formatCompactNumber(count),
              style: TextStyle(
                color: countColor ?? textMuted,
                fontSize: fontSmall(context),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityCard(ListActivity activity) {
    final avatarUrl = activity.user?.avatarMedium ?? '';
    final username = activity.user?.name ?? 'Anonymous';
    final actionText = _getActivityActionText(
      activity.status,
      activity.progress,
    );
    final timeStr = _formatTimeAgo(activity.createdAt);

    final double hPadding = getResponsiveSize(context, 12.0);
    final double vPadding = getResponsiveSize(context, 8.0);
    final double avatarSize = getResponsiveSize(context, 38.0);
    final double gap = getResponsiveSize(context, 12.0);
    final double iconSize = getResponsiveSize(context, 18.0);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _openActivity(activity),
        child: Container(
          key: ValueKey('activity_card_${activity.id}'),
          padding: EdgeInsets.symmetric(
            horizontal: hPadding,
            vertical: vPadding,
          ),
          decoration: BoxDecoration(
            color: cardGlassFill,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: cardBorderColor),
          ),
          child: Row(
            children: [
              MouseRegion(
                cursor: activity.user != null
                    ? SystemMouseCursors.click
                    : SystemMouseCursors.basic,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: activity.user != null
                      ? () => _handleUserTap(context, activity.user)
                      : null,
                  child: AppNetworkImage(
                    imageUrl: avatarUrl,
                    width: avatarSize,
                    height: avatarSize,
                    borderRadius: BorderRadius.circular(avatarSize / 2),
                    fallbackIcon: LucideIcons.user,
                    checkDefault: true,
                  ),
                ),
              ),
              SizedBox(width: gap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Flexible(
                          child: MouseRegion(
                            cursor: activity.user != null
                                ? SystemMouseCursors.click
                                : SystemMouseCursors.basic,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: activity.user != null
                                  ? () => _handleUserTap(context, activity.user)
                                  : null,
                              child: Text(
                                username,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: textSecondary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: fontParagraph(context),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            timeStr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: textHint,
                              fontSize: fontCompact(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      actionText,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: textMuted,
                        fontSize: fontBody(context),
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: gap),
              _buildStatActionColumn(
                icon: Icon(
                  LucideIcons.messageSquare,
                  color: textMuted,
                  size: iconSize,
                ),
                count: activity.replyCount,
                onTap: () => _handleCommentTap(activity),
              ),
              const SizedBox(width: 6),
              _buildStatActionColumn(
                icon: _togglingActivities.contains(activity.id)
                    ? SizedBox(
                        width: iconSize,
                        height: iconSize,
                        child: const Padding(
                          padding: EdgeInsets.all(2.0),
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: textSecondary,
                          ),
                        ),
                      )
                    : LucideHeartIcon(
                        isFilled: activity.isLiked,
                        color: activity.isLiked ? paletteRed : textMuted,
                        size: iconSize,
                      ),
                count: activity.likeCount,
                countColor: activity.isLiked ? paletteRed : textMuted,
                onTap: () => _handleToggleLike(activity),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReviewCard(ReviewNode review, int index) {
    return ReviewCard(
      review: review,
      onUserTap: widget.onUserTap,
      onTap: () {
        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: transparentColor,
          builder: (context) => ReviewSheet(
            review: review,
            mediaId: widget.mediaId,
            mediaTitle: widget.mediaName,
            onUserTap: widget.onUserTap,
            onReviewUpdated: (updatedReview) {
              _reviewsController.mutateItems((items) {
                items[index] = updatedReview;
              });
            },
          ),
        );
      },
    );
  }
}

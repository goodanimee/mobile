import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../api/ffi_core.dart';
import '../../../components/app_network_image.dart';
import '../../../components/loading_indicator.dart';
import '../../../components/lucide_icons_helper.dart';
import '../../../components/paged_scroll_listener.dart';
import '../../../components/review_card.dart';
import '../../../components/section.dart';
import '../../../services/media_service.dart';
import '../../../theme/theme.dart';
import '../../../utils/app_navigation.dart';
import '../../../utils/utils.dart';
import '../../activity/widgets/activity_comments_sheet.dart';
import '../widgets/social/review_sheet.dart';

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

  /// Whether this tab is nested
  final bool isNested;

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
    this.isNested = false,
    this.refreshTrigger = 0,
    this.onUserTap,
    this.fetchActivities,
    this.toggleActivityLike,
    this.onOpenComments,
  });

  @override
  State<MediaReviewsTab> createState() => _MediaReviewsTabState();
}

class _MediaReviewsTabState extends State<MediaReviewsTab> {
  final List<ReviewNode> _reviews = [];
  int _currentPage = 1;
  bool _hasNextPage = false;
  bool _isFetchingMore = false;

  final List<ListActivity> _activities = [];
  bool _isLoadingActivities = true;
  String? _activitiesError;
  int _activitiesCurrentPage = 1;
  bool _activitiesHasNextPage = false;
  bool _isFetchingMoreActivities = false;
  final Set<int> _togglingActivities = {};

  @override
  void initState() {
    super.initState();
    if (widget.initialData != null) {
      _reviews.addAll(widget.initialData!.nodes);
      _hasNextPage = widget.initialData!.pageInfo.hasNextPage;
    }
    _fetchActivities();
  }

  @override
  void didUpdateWidget(MediaReviewsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refreshTrigger != oldWidget.refreshTrigger) {
      _fetchActivities(forceRefresh: true);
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
        setState(() {
          final index = _activities.indexWhere(
            (element) => element.id == activity.id,
          );
          if (index != -1) {
            final nextLiked = !activity.isLiked;
            final nextLikeCount = nextLiked
                ? activity.likeCount + 1
                : activity.likeCount - 1;
            _activities[index] = activity.copyWith(
              isLiked: nextLiked,
              likeCount: nextLikeCount,
            );
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to toggle like: $e'),
            backgroundColor: Colors.redAccent.shade700,
          ),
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

  Future<void> _fetchActivities({bool forceRefresh = false}) async {
    try {
      final connection = widget.fetchActivities != null
          ? await widget.fetchActivities!(widget.mediaId, 1)
          : await MediaService.getActivities(
              widget.mediaId,
              1,
              forceRefresh: forceRefresh,
            );
      if (mounted) {
        setState(() {
          _activities.clear();
          _activities.addAll(connection.nodes);
          _activitiesCurrentPage = 1;
          _activitiesHasNextPage = connection.pageInfo.hasNextPage;
          _isLoadingActivities = false;
          _activitiesError = null;
        });
      }
    } on RateLimitException {
      if (mounted) {
        setState(() {
          _isLoadingActivities = false;
          _activitiesError = null;
        });
        AppNavigation.showRateLimitToast();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingActivities = false;
          _activitiesError = 'Failed to load activities: $e';
        });
      }
    }
  }

  Future<void> _loadMore() async {
    if (_isFetchingMore || !_hasNextPage) return;

    setState(() => _isFetchingMore = true);

    try {
      final connection = await MediaService.getReviews(
        widget.mediaId,
        _currentPage + 1,
      );

      if (mounted) {
        setState(() {
          _reviews.addAll(connection.nodes);
          _currentPage++;
          _hasNextPage = connection.pageInfo.hasNextPage;
          _isFetchingMore = false;
        });
      }
    } on RateLimitException {
      if (mounted) {
        setState(() => _isFetchingMore = false);
        AppNavigation.showRateLimitToast();
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isFetchingMore = false);
      }
    }
  }

  Future<void> _loadMoreActivities() async {
    if (_isFetchingMoreActivities || !_activitiesHasNextPage) return;

    setState(() => _isFetchingMoreActivities = true);

    try {
      final connection = widget.fetchActivities != null
          ? await widget.fetchActivities!(
              widget.mediaId,
              _activitiesCurrentPage + 1,
            )
          : await MediaService.getActivities(
              widget.mediaId,
              _activitiesCurrentPage + 1,
            );

      if (mounted) {
        setState(() {
          _activities.addAll(connection.nodes);
          _activitiesCurrentPage++;
          _activitiesHasNextPage = connection.pageInfo.hasNextPage;
          _isFetchingMoreActivities = false;
        });
      }
    } on RateLimitException {
      if (mounted) {
        setState(() => _isFetchingMoreActivities = false);
        AppNavigation.showRateLimitToast();
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isFetchingMoreActivities = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = (screenWidth * 0.84).clamp(280.0, 420.0);
    const carouselHeight = 270.0;
    const spacing = 12.0;
    final rowHeight = (carouselHeight - spacing) / 2;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_reviews.isNotEmpty) ...[
          Section(
            title: 'Reviews',
            topSpacing: 0,
            children: [
              SizedBox(
                height: carouselHeight,
                child: PagedScrollListener(
                  onLoadMore: _loadMore,
                  hasMore: _hasNextPage,
                  isLoading: _isFetchingMore,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.zero,
                    itemCount:
                        ((_reviews.length / 2).ceil()) +
                        (_isFetchingMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == (_reviews.length / 2).ceil()) {
                        return const Padding(
                          padding: EdgeInsets.only(left: 16, right: 16),
                          child: Center(
                            child: AppLoadingIndicator(topPadding: 0),
                          ),
                        );
                      }

                      final firstIdx = index * 2;
                      final secondIdx = firstIdx + 1;

                      return Padding(
                        padding: EdgeInsets.only(
                          right: index == ((_reviews.length / 2).ceil()) - 1
                              ? 0
                              : spacing,
                        ),
                        child: SizedBox(
                          width: cardWidth,
                          child: Column(
                            children: [
                              SizedBox(
                                height: rowHeight,
                                child: _buildReviewCard(firstIdx),
                              ),
                              if (secondIdx < _reviews.length) ...[
                                const SizedBox(height: spacing),
                                SizedBox(
                                  height: rowHeight,
                                  child: _buildReviewCard(secondIdx),
                                ),
                              ] else ...[
                                const Spacer(),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
        Section(
          title: 'Recent Activity',
          topSpacing: _reviews.isEmpty ? 0 : 8,
          children: [_buildActivitiesSection()],
        ),
      ],
    );

    if (widget.isNested) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: content,
      );
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: content,
    );
  }

  Widget _buildActivitiesSection() {
    if (_isLoadingActivities) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(child: AppLoadingIndicator(topPadding: 0)),
      );
    }

    if (_activitiesError != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: Text(
            _activitiesError!,
            style: const TextStyle(color: Colors.redAccent, fontSize: 14),
          ),
        ),
      );
    }

    if (_activities.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                LucideIcons.history,
                size: 40,
                color: textHint.withValues(alpha: 0.33),
              ),
              const SizedBox(height: 12),
              const Text(
                'No recent activities found',
                style: TextStyle(color: textMuted, fontSize: 14),
              ),
            ],
          ),
        ),
      );
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = (screenWidth * 0.84).clamp(280.0, 420.0);
    const carouselHeight = 172.0;
    const spacing = 12.0;
    final rowHeight = (carouselHeight - spacing) / 2;

    return SizedBox(
      height: carouselHeight,
      child: PagedScrollListener(
        onLoadMore: _loadMoreActivities,
        hasMore: _activitiesHasNextPage,
        isLoading: _isFetchingMoreActivities,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.zero,
          itemCount:
              ((_activities.length / 2).ceil()) +
              (_isFetchingMoreActivities ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == (_activities.length / 2).ceil()) {
              return const Padding(
                padding: EdgeInsets.only(left: 16, right: 16),
                child: Center(child: AppLoadingIndicator(topPadding: 0)),
              );
            }

            final firstIdx = index * 2;
            final secondIdx = firstIdx + 1;

            return Padding(
              padding: EdgeInsets.only(
                right: index == ((_activities.length / 2).ceil()) - 1
                    ? 0
                    : spacing,
              ),
              child: SizedBox(
                width: cardWidth,
                child: Column(
                  children: [
                    SizedBox(
                      height: rowHeight,
                      width: double.infinity,
                      child: _buildActivityCard(_activities[firstIdx]),
                    ),
                    if (secondIdx < _activities.length) ...[
                      const SizedBox(height: spacing),
                      SizedBox(
                        height: rowHeight,
                        width: double.infinity,
                        child: _buildActivityCard(_activities[secondIdx]),
                      ),
                    ] else ...[
                      const Spacer(),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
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
      setState(() {
        final index = _activities.indexWhere((a) => a.id == updated.id);
        if (index != -1) {
          _activities[index] = _activities[index].copyWith(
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
        setState(() {
          final index = _activities.indexWhere((a) => a.id == activity.id);
          if (index != -1) {
            _activities[index] = _activities[index].copyWith(
              replyCount: newCount,
            );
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
                fontSize: getResponsiveFontSize(context, 12.0),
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
            color: Colors.white.withValues(alpha: 0.03),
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
                                  fontSize: getResponsiveFontSize(
                                    context,
                                    14.0,
                                  ),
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
                              fontSize: getResponsiveFontSize(context, 11.5),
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
                        fontSize: getResponsiveFontSize(context, 13.5),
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

  Widget _buildReviewCard(int index) {
    if (index >= _reviews.length) return const SizedBox.shrink();

    final review = _reviews[index];
    return ReviewCard(
      review: review,
      onUserTap: widget.onUserTap,
      onTap: () {
        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => ReviewSheet(
            review: review,
            mediaTitle: widget.mediaName,
            onUserTap: widget.onUserTap,
            onReviewUpdated: (updatedReview) {
              setState(() {
                _reviews[index] = updatedReview;
              });
            },
          ),
        );
      },
    );
  }
}

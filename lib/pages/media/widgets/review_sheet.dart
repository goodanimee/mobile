import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/html/html.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../services/media_service.dart';
import '../../../theme/theme.dart';
import '../../../utils/app_navigation.dart';

/// A bottom sheet displaying details about a review
class ReviewSheet extends StatefulWidget {
  /// The review data to display
  final ReviewNode review;

  /// The ID of the media that owns [review].
  final int mediaId;

  /// The media/anime title
  final String mediaTitle;

  /// Callback when the review is updated
  final ValueChanged<ReviewNode>? onReviewUpdated;

  /// Callback when user profile is tapped
  final void Function(int userId, String username)? onUserTap;

  /// Creates a review sheet
  const ReviewSheet({
    super.key,
    required this.review,
    required this.mediaId,
    required this.mediaTitle,
    this.onReviewUpdated,
    this.onUserTap,
  });

  @override
  State<ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<ReviewSheet> {
  late final DraggableScrollableController _sheetController;
  late ReviewUserRating _userRating;
  late int _rating;
  late int _ratingAmount;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _sheetController = DraggableScrollableController();
    _userRating = widget.review.userRating;
    _rating = widget.review.rating;
    _ratingAmount = widget.review.ratingAmount;
  }

  @override
  void dispose() {
    _sheetController.dispose();
    super.dispose();
  }

  Future<void> _onVoteTapped(ReviewUserRating targetVote) async {
    if (_isLoading) return;
    ReviewUserRating finalVote;
    if (targetVote == ReviewUserRating.upVote) {
      finalVote = _userRating == ReviewUserRating.upVote
          ? ReviewUserRating.noVote
          : ReviewUserRating.upVote;
    } else {
      finalVote = _userRating == ReviewUserRating.downVote
          ? ReviewUserRating.noVote
          : ReviewUserRating.downVote;
    }
    setState(() {
      _isLoading = true;
    });
    try {
      final responseReview = await MediaService.rateReview(
        widget.review.id,
        finalVote,
        mediaId: widget.mediaId,
      );
      if (mounted) {
        setState(() {
          _userRating = responseReview.userRating;
          _rating = responseReview.rating;
          _ratingAmount = responseReview.ratingAmount;
        });
        final updatedReview = widget.review.copyWith(
          rating: responseReview.rating,
          ratingAmount: responseReview.ratingAmount,
          userRating: responseReview.userRating,
        );
        widget.onReviewUpdated?.call(updatedReview);
      }
    } catch (_) {
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _handleUserTap(BuildContext context) {
    final user = widget.review.user;
    if (user == null) return;
    if (widget.onUserTap != null) {
      widget.onUserTap!(user.id, user.name);
    } else {
      AppNavigation.toProfile(context, userId: user.id, username: user.name);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      controller: _sheetController,
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: surfaceElevated,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: cardBorderColor),
          ),
          child: Column(
            children: [
              BottomSheetDragHeader(
                controller: _sheetController,
                minChildSize: 0.4,
                maxChildSize: 0.95,
                child: Container(
                  height: 32,
                  width: double.infinity,
                  alignment: Alignment.center,
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: textPrimary.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${widget.mediaTitle} review',
                        style: TextStyle(
                          color: textPrimary,
                          fontSize: getResponsiveSize(context, 28),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: MouseRegion(
                              cursor: widget.review.user != null
                                  ? SystemMouseCursors.click
                                  : SystemMouseCursors.basic,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: widget.review.user != null
                                    ? () => _handleUserTap(context)
                                    : null,
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(15),
                                      child: AppNetworkImage(
                                        imageUrl:
                                            widget.review.user?.avatarMedium ??
                                            '',
                                        width: 30,
                                        height: 30,
                                        fallbackIcon: LucideIcons.user,
                                        checkDefault: true,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        widget.review.user?.name ?? 'Anonymous',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: textSecondary,
                                          fontSize: fontHeading(context),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          ScoreBadge(
                            label: (widget.review.score / 10.0).toStringAsFixed(
                              1,
                            ),
                            boxed: true,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            iconSize: 18,
                            fontSize: fontLarge(context),
                            spacing: 2,
                            textColor: textPrimary,
                          ),
                          const SizedBox(width: 16),
                          _isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: textPrimary,
                                  ),
                                )
                              : Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    GestureDetector(
                                      onTap: () => _onVoteTapped(
                                        ReviewUserRating.upVote,
                                      ),
                                      behavior: HitTestBehavior.opaque,
                                      child: Icon(
                                        LucideIcons.thumbsUp,
                                        color:
                                            _userRating ==
                                                ReviewUserRating.upVote
                                            ? textPrimary
                                            : textHint,
                                        size: 26,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    GestureDetector(
                                      onTap: () => _onVoteTapped(
                                        ReviewUserRating.downVote,
                                      ),
                                      behavior: HitTestBehavior.opaque,
                                      child: Icon(
                                        LucideIcons.thumbsDown,
                                        color:
                                            _userRating ==
                                                ReviewUserRating.downVote
                                            ? textPrimary
                                            : textHint,
                                        size: 26,
                                      ),
                                    ),
                                  ],
                                ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(
                            LucideIcons.thumbsUp,
                            color: textHint.withValues(alpha: 0.6),
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '$_rating of $_ratingAmount people upvoted this review',
                              style: TextStyle(
                                color: textHint,
                                fontSize: fontLarge(context),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      HtmlDescription(markdown: widget.review.body),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

import 'dart:async';

import 'package:goodanime/models/activity/activity.dart';
import 'package:material_ui/material_ui.dart';

import '../../../api/ffi_core.dart';
import '../../../proto/api.pb.dart';
import '../../../services/activity_service.dart';
import '../../../services/auth_service.dart';
import '../../../services/floating_notification_service.dart';
import '../../../theme/theme.dart';
import '../../../utils/app_navigation.dart';
import 'activity_action_dialogs.dart';
import 'activity_comments_sheet_content.dart';
import 'activity_reply_composer_bar.dart';

/// Modal bottom sheet displaying paginated comments and reply composer for an activity.
class ActivityCommentsSheet extends StatefulWidget {
  /// Target activity ID.
  final int activityId;

  /// Initial total reply count for immediate display.
  final int? initialReplyCount;

  /// Optional callback invoked when the total reply count changes.
  final void Function(int newReplyCount)? onReplyCountChanged;

  /// Optional test override for fetching replies.
  final Future<ActivityRepliesPage> Function(int activityId, int page)?
  fetchReplies;

  /// Optional test override for posting a reply.
  final Future<ActivityReply> Function(int activityId, String text)? saveReply;

  /// Optional test override for toggling reply like.
  final Future<ToggleActivityReplyLikeResponse> Function(int replyId)?
  toggleLike;

  /// Optional scrollable sheet controller.
  final DraggableScrollableController? sheetController;

  /// Creates an activity comments bottom sheet.
  const ActivityCommentsSheet({
    super.key,
    required this.activityId,
    this.initialReplyCount,
    this.onReplyCountChanged,
    this.fetchReplies,
    this.saveReply,
    this.toggleLike,
    this.sheetController,
  });

  /// Displays the activity comments modal bottom sheet.
  static Future<void> show(
    BuildContext context, {
    required int activityId,
    int? initialReplyCount,
    void Function(int newReplyCount)? onReplyCountChanged,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: transparentColor,
      builder: (context) => ActivityCommentsSheet(
        activityId: activityId,
        initialReplyCount: initialReplyCount,
        onReplyCountChanged: onReplyCountChanged,
      ),
    );
  }

  /// Creates the state for [ActivityCommentsSheet].
  @override
  State<ActivityCommentsSheet> createState() => _ActivityCommentsSheetState();
}

class _ActivityCommentsSheetState extends State<ActivityCommentsSheet> {
  late final DraggableScrollableController _sheetController;
  final List<ActivityReply> _replies = [];
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  ScrollController? _sheetScrollController;

  bool _isLoading = true;
  bool _isFetchingMore = false;
  bool _hasNextPage = false;
  int _currentPage = 1;
  int? _totalCount;
  String? _error;
  bool _isSubmitting = false;

  int? _viewerId;
  int _loadGeneration = 0;
  final Set<int> _togglingReplyIds = <int>{};
  String? _replyingToAuthor;
  ActivityReply? _editingReply;

  /// Initializes sheet controllers, listeners, and loads the first reply page.
  @override
  void initState() {
    super.initState();
    _sheetController =
        widget.sheetController ?? DraggableScrollableController();
    _totalCount = widget.initialReplyCount;
    _textController.addListener(_onTextChanged);
    _focusNode.addListener(_onFocusChanged);
    unawaited(_loadViewerId());
    _loadReplies();
  }

  Future<void> _loadViewerId() async {
    final id = await resolveViewerIdSafely();
    if (mounted && id != null) {
      setState(() => _viewerId = id);
    }
  }

  void _onFocusChanged() {
    if (_focusNode.hasFocus && _sheetController.isAttached) {
      if (_sheetController.size < 0.85) {
        _sheetController.animateTo(
          0.95,
          duration: kAnimStandard,
          curve: kCurveEnter,
        );
      }
    }
  }

  /// Disposes text, focus, and owned sheet controllers.
  @override
  void dispose() {
    _textController.removeListener(_onTextChanged);
    _focusNode.removeListener(_onFocusChanged);
    _textController.dispose();
    _focusNode.dispose();
    if (widget.sheetController == null) {
      _sheetController.dispose();
    }
    super.dispose();
  }

  void _onTextChanged() {
    setState(() {});
  }

  Future<void> _loadReplies() async {
    final gen = ++_loadGeneration;
    setState(() {
      _isLoading = _replies.isEmpty;
      _isFetchingMore = false;
      _error = null;
    });

    try {
      final page = widget.fetchReplies != null
          ? await widget.fetchReplies!(widget.activityId, 1)
          : await ActivityService.getActivityReplies(
              widget.activityId,
              onBackgroundUpdated: (fresh) {
                if (!mounted || gen != _loadGeneration) return;
                if (_currentPage > 1) {
                  setState(() {
                    _totalCount = fresh.total;
                  });
                  widget.onReplyCountChanged?.call(fresh.total);
                  return;
                }
                setState(() {
                  _replies
                    ..clear()
                    ..addAll(fresh.replies);
                  _hasNextPage = fresh.pageInfo.hasNextPage;
                  _currentPage = 1;
                  _totalCount = fresh.total;
                  _isLoading = false;
                  _error = null;
                });
                widget.onReplyCountChanged?.call(fresh.total);
              },
              onBackgroundError: (error) {
                if (!mounted || gen != _loadGeneration) return;
                if (error is RateLimitException) {
                  AppNavigation.showRateLimitToast();
                }
              },
            );

      if (!mounted || gen != _loadGeneration) return;
      setState(() {
        _replies
          ..clear()
          ..addAll(page.replies);
        _hasNextPage = page.pageInfo.hasNextPage;
        _currentPage = 1;
        _totalCount = page.total;
        _isLoading = false;
      });
      widget.onReplyCountChanged?.call(page.total);
    } on RateLimitException {
      if (!mounted || gen != _loadGeneration) return;
      if (_replies.isNotEmpty) {
        setState(() {
          _isLoading = false;
          _error = null;
        });
        AppNavigation.showRateLimitToast();
        return;
      }
      setState(() {
        _isLoading = true;
        _error = null;
      });
      AppNavigation.handleColdRateLimit(context);
    } catch (e) {
      if (!mounted || gen != _loadGeneration) return;
      if (_replies.isNotEmpty) {
        setState(() => _isLoading = false);
        return;
      }
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMoreReplies() async {
    if (_isFetchingMore) return;
    final gen = _loadGeneration;
    setState(() {
      _isFetchingMore = true;
    });

    try {
      final nextPage = _currentPage + 1;
      final page = widget.fetchReplies != null
          ? await widget.fetchReplies!(widget.activityId, nextPage)
          : await ActivityService.getActivityReplies(
              widget.activityId,
              page: nextPage,
            );

      if (!mounted || gen != _loadGeneration) return;
      setState(() {
        _replies.addAll(page.replies);
        _hasNextPage = page.pageInfo.hasNextPage;
        _currentPage = nextPage;
        _totalCount = page.total;
        _isFetchingMore = false;
      });
    } on RateLimitException {
      if (!mounted || gen != _loadGeneration) return;
      setState(() {
        _isFetchingMore = false;
      });
      AppNavigation.showRateLimitToast();
    } catch (_) {
      if (!mounted || gen != _loadGeneration) return;
      setState(() {
        _isFetchingMore = false;
      });
    }
  }

  void _startReplying(ActivityReply reply) {
    final authorName = reply.user?.name ?? '';
    setState(() {
      _editingReply = null;
      _replyingToAuthor = authorName.isNotEmpty ? authorName : null;
    });
    if (authorName.isNotEmpty) {
      final prefix = '@$authorName ';
      if (!_textController.text.startsWith(prefix)) {
        _textController.text = '$prefix${_textController.text}';
        _textController.selection = TextSelection.fromPosition(
          TextPosition(offset: _textController.text.length),
        );
      }
    }
    _focusNode.requestFocus();
  }

  void _cancelReplying() {
    setState(() {
      _replyingToAuthor = null;
    });
  }

  void _startEditing(ActivityReply reply) {
    final initialText = reply.editableText;
    setState(() {
      _editingReply = reply;
      _replyingToAuthor = null;
      _textController.value = TextEditingValue(
        text: initialText,
        selection: TextSelection.collapsed(offset: initialText.length),
      );
    });
    _focusNode.requestFocus();
  }

  void _cancelEditing() {
    setState(() {
      _editingReply = null;
      _textController.clear();
    });
  }

  Future<void> _handleReplyLongPress(ActivityReply reply) async {
    final canEdit = reply.canEdit(_viewerId);
    final canDelete = reply.canDelete(_viewerId);
    if (!canEdit && !canDelete) return;

    final choice = await showActivityActionSheet(
      context,
      canEdit: canEdit,
      canDelete: canDelete,
    );
    if (!mounted || choice == null) return;

    if (choice == ActivityActionChoice.edit) {
      _startEditing(reply);
      return;
    }

    final confirmed = await showDeleteConfirmationDialog(
      context,
      title: 'Delete Reply',
      message: 'Are you sure you want to delete this reply?',
    );
    if (!mounted || !confirmed) return;

    try {
      final deleted = await ActivityService.deleteActivityReply(
        activityId: widget.activityId,
        replyId: reply.id,
      );
      if (!mounted || !deleted) return;
      final nextTotal = ((_totalCount ?? _replies.length) - 1).clamp(
        0,
        1 << 30,
      );
      setState(() {
        _replies.removeWhere((r) => r.id == reply.id);
        _totalCount = nextTotal;
        if (_editingReply?.id == reply.id) {
          _editingReply = null;
          _textController.clear();
        }
      });
      widget.onReplyCountChanged?.call(nextTotal);
    } on RateLimitException {
      AppNavigation.showRateLimitToast();
    } catch (e) {
      if (mounted) {
        AppNavigation.showToast(
          'Failed to delete reply: $e',
          tone: FloatingToastTone.error,
        );
      }
    }
  }

  Future<void> _toggleReplyLike(ActivityReply reply) async {
    if (_togglingReplyIds.contains(reply.id)) return;
    final index = _replies.indexWhere((r) => r.id == reply.id);
    if (index == -1) return;

    _togglingReplyIds.add(reply.id);
    final original = _replies[index];
    final optimistic = original.toggleLikeOptimistic();

    setState(() {
      _replies[index] = optimistic;
    });

    try {
      final res = widget.toggleLike != null
          ? await widget.toggleLike!(reply.id)
          : await ActivityService.toggleActivityReplyLike(reply.id);

      if (!mounted) return;
      setState(() {
        final curIndex = _replies.indexWhere((r) => r.id == reply.id);
        if (curIndex != -1) {
          final count = res.likedUserIds.isNotEmpty
              ? res.likedUserIds.length
              : (optimistic.isLiked ? optimistic.likeCount : 0);
          _replies[curIndex] = _replies[curIndex].copyWith(
            isLiked: optimistic.isLiked,
            likeCount: count,
          );
        }
      });
    } on RateLimitException {
      if (!mounted) return;
      setState(() {
        final curIndex = _replies.indexWhere((r) => r.id == reply.id);
        if (curIndex != -1) {
          _replies[curIndex] = original;
        }
      });
      AppNavigation.showRateLimitToast();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        final curIndex = _replies.indexWhere((r) => r.id == reply.id);
        if (curIndex != -1) {
          _replies[curIndex] = original;
        }
      });
    } finally {
      _togglingReplyIds.remove(reply.id);
    }
  }

  Future<void> _submitReply() async {
    final text = _textController.text.trim();
    if (text.isEmpty || _isSubmitting) return;

    final editingTarget = _editingReply;
    setState(() {
      _isSubmitting = true;
    });

    if (widget.saveReply == null) {
      final token = await AuthService.getRawToken();
      if (!mounted) return;
      if (token == null || token.isEmpty) {
        setState(() {
          _isSubmitting = false;
        });
        AppNavigation.showToast(
          'Please log in to leave a comment.',
          tone: FloatingToastTone.warning,
        );
        return;
      }
    }

    try {
      final savedReply = widget.saveReply != null
          ? await widget.saveReply!(widget.activityId, text)
          : await ActivityService.saveActivityReply(
              activityId: widget.activityId,
              text: text,
              replyId: editingTarget?.id,
            );

      if (!mounted) return;

      if (editingTarget != null) {
        setState(() {
          final idx = _replies.indexWhere(
            (r) => r.id == editingTarget.id || r.id == savedReply.id,
          );
          if (idx != -1) {
            _replies[idx] = savedReply;
          }
          _editingReply = null;
          _textController.clear();
          _isSubmitting = false;
        });
        return;
      }

      setState(() {
        _replies.add(savedReply);
        _totalCount = (_totalCount ?? 0) + 1;
        _textController.clear();
        _replyingToAuthor = null;
        _isSubmitting = false;
      });

      widget.onReplyCountChanged?.call(_totalCount ?? _replies.length);

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_sheetScrollController?.hasClients ?? false) {
          _sheetScrollController!.animateTo(
            _sheetScrollController!.position.maxScrollExtent,
            duration: kAnimStandard,
            curve: kCurveEnter,
          );
        }
      });
    } on RateLimitException {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
      });
      AppNavigation.showRateLimitToast();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
      });
      AppNavigation.showToast(
        'Failed to post comment: $e',
        tone: FloatingToastTone.error,
      );
    }
  }

  void _openAuthor(UserActivityAuthor? author) {
    if (author == null) return;
    AppNavigation.toProfile(context, userId: author.id, username: author.name);
  }

  Widget _buildComposerBar() {
    final String? statusLabel;
    final VoidCallback? onCancelStatus;
    if (_editingReply != null) {
      statusLabel = 'Editing reply';
      onCancelStatus = _cancelEditing;
    } else if (_replyingToAuthor != null) {
      statusLabel = 'Replying to @$_replyingToAuthor';
      onCancelStatus = _cancelReplying;
    } else {
      statusLabel = null;
      onCancelStatus = null;
    }

    return ActivityReplyComposerBar(
      controller: _textController,
      focusNode: _focusNode,
      isSubmitting: _isSubmitting,
      onSubmit: _submitReply,
      statusLabel: statusLabel,
      onCancelStatus: onCancelStatus,
    );
  }

  /// Builds the modal bottom sheet for viewing and posting activity comments.
  @override
  Widget build(BuildContext context) {
    final keyboardBottom = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardBottom),
      child: DraggableScrollableSheet(
        controller: _sheetController,
        initialChildSize: 0.6,
        minChildSize: 0.35,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, sheetScrollController) {
          _sheetScrollController = sheetScrollController;
          return ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: Container(
              decoration: BoxDecoration(
                color: surfaceElevated,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
                border: Border.all(color: cardBorderColor),
              ),
              child: Column(
                children: [
                  ActivityCommentsSheetHeader(
                    controller: _sheetController,
                    totalCount: _totalCount,
                  ),
                  Expanded(
                    child: ActivityCommentsSheetBody(
                      scrollController: sheetScrollController,
                      isLoading: _isLoading,
                      isFetchingMore: _isFetchingMore,
                      hasNextPage: _hasNextPage,
                      error: _error,
                      replies: _replies,
                      viewerId: _viewerId,
                      onRetry: _loadReplies,
                      onLoadMore: _loadMoreReplies,
                      onTapAuthor: _openAuthor,
                      onReply: _startReplying,
                      onToggleLike: _toggleReplyLike,
                      onLongPress: (reply) =>
                          unawaited(_handleReplyLongPress(reply)),
                    ),
                  ),
                  _buildComposerBar(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

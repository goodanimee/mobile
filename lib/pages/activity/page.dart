import 'dart:async';

import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/components/navigation/navigation.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../api/ffi_core.dart';
import '../../services/activity_service.dart';
import '../../services/app_settings_service.dart';
import '../../services/media_service.dart';
import '../../theme/theme.dart';
import '../../utils/app_navigation.dart';
import 'widgets/activity_action_dialogs.dart';
import 'widgets/activity_comments_sheet.dart';
import 'widgets/user_activity_card.dart';

/// Full screen view for displaying a single activity post and its interactions.
class ActivityPage extends StatefulWidget {
  /// Optional activity ID to load.
  final int? activityId;

  /// Optional preloaded activity data.
  final UserActivity? initialActivity;

  /// Optional test override for fetching an activity by ID.
  final Future<UserActivity> Function(int activityId)? fetchActivity;

  /// Optional test override for toggling activity like.
  final Future<void> Function(int activityId)? toggleLike;

  /// Optional callback invoked when the activity is deleted from this page.
  final VoidCallback? onDeleted;

  /// Creates an activity details page.
  const ActivityPage({
    super.key,
    this.activityId,
    this.initialActivity,
    this.fetchActivity,
    this.toggleLike,
    this.onDeleted,
  }) : assert(
         activityId != null || initialActivity != null,
         'Must provide either activityId or initialActivity',
       );

  /// Creates the mutable state for [ActivityPage].
  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage> {
  UserActivity? _activity;
  int? _viewerId;
  bool _isLoading = false;
  String? _error;
  bool _isTogglingLike = false;

  @override
  void initState() {
    super.initState();
    _activity = widget.initialActivity;
    AppSettingsService.displayLanguageListenable.addListener(
      _onDisplayLanguageChanged,
    );
    unawaited(_loadViewerId());
    if (_activity == null && widget.activityId != null) {
      _loadActivity();
    }
  }

  void _onDisplayLanguageChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    AppSettingsService.displayLanguageListenable.removeListener(
      _onDisplayLanguageChanged,
    );
    super.dispose();
  }

  Future<void> _loadViewerId() async {
    final id = await resolveViewerIdSafely();
    if (mounted && id != null) {
      setState(() => _viewerId = id);
    }
  }

  Future<void> _loadActivity() async {
    final id = widget.activityId;
    if (id == null) return;
    setState(() {
      _isLoading = _activity == null;
      _error = null;
    });

    try {
      final act = widget.fetchActivity != null
          ? await widget.fetchActivity!(id)
          : await ActivityService.getActivityById(
              id,
              onBackgroundUpdated: (fresh) {
                if (!mounted) return;
                setState(() {
                  _activity = fresh;
                  _isLoading = false;
                  _error = null;
                });
              },
              onBackgroundError: (error) {
                if (!mounted) return;
                if (error is RateLimitException) {
                  AppNavigation.showRateLimitToast();
                }
              },
            );
      if (!mounted) return;
      setState(() {
        _activity = act;
        _isLoading = false;
      });
    } on RateLimitException {
      if (!mounted) return;
      if (_activity != null) {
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
      if (!mounted) return;
      if (_activity != null) {
        setState(() => _isLoading = false);
        return;
      }
      setState(() {
        _error = 'Failed to load post: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _handleToggleLike() async {
    final act = _activity;
    if (act == null || _isTogglingLike) return;

    final optimistic = act.toggleLikeOptimistic();
    setState(() {
      _isTogglingLike = true;
      _activity = optimistic;
    });

    try {
      if (widget.toggleLike != null) {
        await widget.toggleLike!(act.id);
      } else {
        await MediaService.toggleActivityLike(act.id);
      }
      if (mounted) {
        setState(() => _isTogglingLike = false);
      }
    } on RateLimitException {
      if (!mounted) return;
      setState(() {
        _activity = act;
        _isTogglingLike = false;
      });
      AppNavigation.showRateLimitToast();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _activity = act;
        _isTogglingLike = false;
      });
    }
  }

  /// Builds the activity details page.
  @override
  Widget build(BuildContext context) {
    return PopScope<UserActivity>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        Navigator.of(context).pop(_activity);
      },
      child: Scaffold(
        backgroundColor: bgColor,
        body: SafeArea(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Column(
                children: [
                  _buildAppBar(context),
                  Expanded(child: _buildContent(context)),
                ],
              ),
              Positioned.fill(
                child: FloatingControlsDock(
                  children: _buildFabChildren(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: kTopBarMinHeight),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      decoration: const BoxDecoration(
        color: bgColor,
        border: Border(bottom: BorderSide(color: cardBorderColor)),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            icon: Icon(
              LucideIcons.arrowLeft,
              color: textPrimary,
              size: scaledIconSize(context, 24),
            ),
            onPressed: () => Navigator.of(context).pop(_activity),
          ),
          const SizedBox(width: 8),
          Text(
            'Activity',
            style: TextStyle(
              color: textPrimary,
              fontSize: fontTitle(context),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    if (_isLoading) {
      return const Center(child: AppLoadingIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, style: const TextStyle(color: textMuted)),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _loadActivity,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final act = _activity;
    if (act == null) {
      return const Center(
        child: Text('Post not found.', style: TextStyle(color: textMuted)),
      );
    }

    final canManage = act.canEdit(_viewerId) || act.canDelete(_viewerId);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
      child: UserActivityCard(
        activity: act,
        isFeedMode: false,
        isTogglingLike: _isTogglingLike,
        onToggleLike: _handleToggleLike,
        showFooterActions: false,
        onLongPress: canManage
            ? () => unawaited(
                handleActivityLongPress(
                  context,
                  activity: act,
                  viewerId: _viewerId,
                  onUpdated: (edited) {
                    if (mounted) {
                      setState(() => _activity = edited);
                    }
                  },
                  onDeleted: (_) {
                    widget.onDeleted?.call();
                    if (mounted && Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    }
                  },
                ),
              )
            : null,
      ),
    );
  }

  List<Widget> _buildFabChildren(BuildContext context) {
    final act = _activity;
    final isLiked = act?.isLiked ?? false;
    final likeCount = act?.likeCount ?? 0;
    final replyCount = act?.replyCount ?? 0;
    final double iconSize = scaledIconSize(context, 18.0);
    final double navGap = scaledNavGap(context);

    return [
      AppFab.stat(
        onTap: _isTogglingLike ? null : _handleToggleLike,
        tooltip: isLiked ? 'Unlike' : 'Like',
        icon: LucideHeartIcon(
          isFilled: isLiked,
          color: isLiked ? paletteRed : textPrimary,
          size: iconSize,
        ),
        count: likeCount,
        countColor: isLiked ? paletteRed : null,
      ),
      SizedBox(height: navGap),
      AppFab.stat(
        onTap: act != null
            ? () => ActivityCommentsSheet.show(
                context,
                activityId: act.id,
                initialReplyCount: act.replyCount,
                onReplyCountChanged: (newCount) {
                  if (!mounted) return;
                  setState(() {
                    _activity = _activity?.copyWith(replyCount: newCount);
                  });
                },
              )
            : null,
        tooltip: 'Comments',
        icon: Icon(
          LucideIcons.messageSquare,
          size: iconSize,
          color: textPrimary,
        ),
        count: replyCount,
      ),
      SizedBox(height: navGap),
      FloatingNav(
        selectedIndex: -1,
        onTap: (index) => AppNavigation.handleNavTap(context, index),
      ),
    ];
  }
}

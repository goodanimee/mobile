import 'dart:async';

import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/components/navigation/navigation.dart';
import 'package:goodanime/models/notification/app_notification.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../api/ffi_core.dart';
import '../../services/app_settings_service.dart';
import '../../services/floating_notification_service.dart';
import '../../services/notification_poll_service.dart';
import '../../services/notification_service.dart';
import '../../theme/theme.dart';
import '../../utils/app_navigation.dart';
import '../../utils/paged_list_controller.dart';
import 'widgets/notification_card.dart';

/// Full-screen page displaying categorized user notifications.
class NotificationsPage extends StatefulWidget {
  /// Creates the notifications page.
  const NotificationsPage({super.key});

  /// Creates state for [NotificationsPage].
  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  late final PagedListController<AppNotification> _controller;
  final Set<int> _respondingFollowUserIds = <int>{};
  NotificationCategory _category = NotificationCategory.all;
  int _sessionUnreadCount = 0;

  /// Initializes pagination controller, listeners, and initial page load.
  @override
  void initState() {
    super.initState();
    _sessionUnreadCount = NotificationService.unreadCount.value;
    _controller = PagedListController<AppNotification>(itemKey: (n) => n.id)
      ..addListener(_onControllerChanged);
    AppSettingsService.displayLanguageListenable.addListener(
      _onDisplayLanguageChanged,
    );
    unawaited(_loadFirstPage());
  }

  void _onDisplayLanguageChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _onControllerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  /// Removes listeners and disposes the pagination controller.
  @override
  void dispose() {
    AppSettingsService.displayLanguageListenable.removeListener(
      _onDisplayLanguageChanged,
    );
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    super.dispose();
  }

  PagedResult<AppNotification> _toPagedResult(NotificationPage page) {
    return PagedResult<AppNotification>(
      items: page.items,
      currentPage: page.pageInfo.currentPage,
      hasNextPage: page.pageInfo.hasNextPage,
    );
  }

  void _markPageOneSeen(List<AppNotification> items) {
    var maxId = 0;
    for (final item in items) {
      if (item.id > maxId) {
        maxId = item.id;
      }
    }
    if (maxId > 0) {
      unawaited(NotificationPollService.markSeenThrough(maxId));
    }
  }

  Future<PagedResult<AppNotification>> _fetchPage(
    int page, {
    required bool forceRefresh,
    required int requestToken,
  }) async {
    final activeCategory = _category;
    final response = await NotificationService.getNotifications(
      category: activeCategory,
      page: page,
      resetUnread: activeCategory == NotificationCategory.all && page == 1,
      forceRefresh: forceRefresh,
      onBackgroundUpdated: page == 1
          ? (fresh) {
              if (!mounted || _category != activeCategory) return;
              if (activeCategory == NotificationCategory.all) {
                _markPageOneSeen(fresh.items);
              }
              _controller.applyBackgroundUpdate(
                _toPagedResult(fresh),
                requestToken: requestToken,
              );
            }
          : null,
      onBackgroundError: (error) {
        if (!mounted || !_controller.isCurrentToken(requestToken)) return;
        if (error is RateLimitException) {
          AppNavigation.showRateLimitToast();
        }
      },
    );
    if (mounted &&
        _controller.isCurrentToken(requestToken) &&
        activeCategory == NotificationCategory.all &&
        page == 1) {
      _markPageOneSeen(response.items);
    }
    return _toPagedResult(response);
  }

  Future<void> _loadFirstPage({
    bool forceRefresh = false,
    bool clearBeforeLoad = false,
  }) {
    return _controller.loadFirstPage(
      clearBeforeLoad: clearBeforeLoad,
      fetch: (token) =>
          _fetchPage(1, forceRefresh: forceRefresh, requestToken: token),
    );
  }

  Future<void> _loadNextPage() {
    return _controller.loadMore(
      fetch: (nextPage, token) =>
          _fetchPage(nextPage, forceRefresh: false, requestToken: token),
    );
  }

  void _selectCategory(NotificationCategory category) {
    if (_category == category) return;
    setState(() => _category = category);
    unawaited(_loadFirstPage(clearBeforeLoad: true));
  }

  Future<void> _handleRespondFollowRequest(
    AppNotification notification,
    bool approve,
  ) async {
    final userId = notification.userId;
    if (userId <= 0 || _respondingFollowUserIds.contains(userId)) return;

    setState(() => _respondingFollowUserIds.add(userId));
    try {
      await NotificationService.respondFollowRequest(
        userId: userId,
        notificationId: notification.id,
        approve: approve,
      );
      if (!mounted) return;
      _controller.mutateItems((items) {
        for (var i = 0; i < items.length; i++) {
          final item = items[i];
          if (item.pending &&
              (item.id == notification.id ||
                  (item.type == 'FOLLOW_REQUEST' && item.userId == userId))) {
            items[i] = item.copyWith(pending: false);
          }
        }
      });
    } on RateLimitException {
      if (mounted) {
        AppNavigation.showRateLimitToast();
      }
    } catch (e) {
      if (mounted) {
        AppNavigation.showToast(
          'Failed to ${approve ? 'approve' : 'decline'} follow request: $e',
          tone: FloatingToastTone.error,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _respondingFollowUserIds.remove(userId));
      }
    }
  }

  void _openTarget(NotificationRouteTarget target) {
    switch (target.kind) {
      case NotificationRouteKind.media:
        if (target.id != null) {
          unawaited(AppNavigation.toMedia(context, target.id!));
        }
      case NotificationRouteKind.profile:
        unawaited(
          AppNavigation.toProfile(
            context,
            userId: target.id,
            username: target.username,
          ),
        );
      case NotificationRouteKind.activity:
        if (target.id != null) {
          unawaited(AppNavigation.toActivity(context, activityId: target.id!));
        }
      case NotificationRouteKind.staff:
        if (target.staff != null) {
          unawaited(AppNavigation.toStaff(context, target.staff!));
        }
      case NotificationRouteKind.character:
        if (target.character != null) {
          unawaited(
            AppNavigation.toCharacter(context, character: target.character),
          );
        }
      case NotificationRouteKind.externalUrl:
        if (target.url != null) {
          unawaited(AppNavigation.handleLinkTap(context, target.url!));
        }
      case NotificationRouteKind.none:
        break;
    }
  }

  /// Builds the notifications page layout.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context),
                const SizedBox(height: 12),
                _buildCategoryBar(),
                const SizedBox(height: 12),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: kAnimFast,
                    switchInCurve: kCurveEnter,
                    switchOutCurve: kCurveExit,
                    child: _buildBody(),
                  ),
                ),
              ],
            ),
            Positioned.fill(
              child: FloatingControlsDock(
                children: [
                  FloatingNav(
                    selectedIndex: -1,
                    onTap: (i) => AppNavigation.handleNavTap(context, i),
                    showNotificationsFab: false,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: const BoxDecoration(
        color: bgColor,
        border: Border(bottom: BorderSide(color: cardBorderColor)),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(LucideIcons.arrowLeft, color: textPrimary),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 8),
          Text(
            'Notifications',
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

  Widget _buildCategoryBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (var i = 0; i < NotificationCategory.values.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            AppFilterChip(
              label: NotificationCategory.values[i].label,
              selected: _category == NotificationCategory.values[i],
              onTap: () => _selectCategory(NotificationCategory.values[i]),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBody() {
    final items = _controller.items;

    if (_controller.isLoading && items.isEmpty) {
      return KeyedSubtree(
        key: const ValueKey('loading'),
        child: Skeleton.list(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
        ),
      );
    }

    if (_controller.error != null && items.isEmpty) {
      return RefreshIndicator(
        key: const ValueKey('error'),
        onRefresh: () => _loadFirstPage(forceRefresh: true),
        color: paletteBlue,
        backgroundColor: hoverBgColor,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            AppErrorView(
              message: _controller.error!,
              topPadding: 64,
              onRetry: () => unawaited(_loadFirstPage(forceRefresh: true)),
            ),
          ],
        ),
      );
    }

    if (items.isEmpty) {
      return RefreshIndicator(
        key: const ValueKey('empty'),
        onRefresh: () => _loadFirstPage(forceRefresh: true),
        color: paletteBlue,
        backgroundColor: hoverBgColor,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 48, 16, 120),
          children: const [
            AppEmptyState(
              icon: LucideIcons.bellOff,
              message: 'No notifications',
            ),
          ],
        ),
      );
    }

    final totalCount = items.length + (_controller.isLoadingMore ? 1 : 0);

    return RefreshIndicator(
      key: const ValueKey('content'),
      onRefresh: () => _loadFirstPage(forceRefresh: true),
      color: paletteBlue,
      backgroundColor: hoverBgColor,
      child: PagedScrollListener(
        hasMore: _controller.hasNextPage && !_controller.isLoading,
        isLoading: _controller.isLoadingMore,
        onLoadMore: () => unawaited(_loadNextPage()),
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
          itemCount: totalCount,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            if (index >= items.length) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: AppLoadingIndicator(topPadding: 0),
              );
            }
            final notification = items[index];
            final routeTarget = notification.routeTarget;
            final avatarTarget = notification.avatarRouteTarget;
            final isUnread =
                _category == NotificationCategory.all &&
                index < _sessionUnreadCount;
            return NotificationCard(
              notification: notification,
              isUnread: isUnread,
              isRespondingFollowRequest:
                  notification.userId > 0 &&
                  _respondingFollowUserIds.contains(notification.userId),
              onTap: routeTarget.kind != NotificationRouteKind.none
                  ? () => _openTarget(routeTarget)
                  : null,
              onTapAvatar: avatarTarget != null
                  ? () => _openTarget(avatarTarget)
                  : null,
              onRespondFollowRequest: notification.canRespondFollowRequest
                  ? (approve) => unawaited(
                      _handleRespondFollowRequest(notification, approve),
                    )
                  : null,
            );
          },
        ),
      ),
    );
  }
}

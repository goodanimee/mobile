import 'package:flutter/foundation.dart';
import 'package:goodanime/models/notification/app_notification.dart';

import '../api/notification_api.dart';
import '../proto/api.pb.dart' as pb_api;
import '../proto/viewer.pb.dart' as pb_viewer;
import 'auth_service.dart';
import 'cache/cache.dart';

/// Service managing notification feeds, follow-request actions, and unread count.
class NotificationService {
  static const int _defaultPerPage = 25;
  static const String _viewerCacheKey = 'v1:viewer';

  /// Minimum interval between automatic unread notification count refreshes.
  static const Duration unreadRefreshCooldown = Duration(minutes: 5);

  /// Reactive unread notification count displayed on notification badges.
  static final ValueNotifier<int> unreadCount = ValueNotifier<int>(0);

  static final Set<String> _notificationCacheKeys = <String>{};
  static DateTime? _lastUnreadSyncAt;

  /// Clock source used for cooldown checks and sync timestamps.
  @visibleForTesting
  static DateTime Function() clock = DateTime.now;

  /// Optional test override for fetching paginated notifications.
  @visibleForTesting
  static Future<NotificationPage> Function({
    required int page,
    required int perPage,
    required List<String> typeIn,
    required bool resetNotificationCount,
    required String token,
  })?
  fetchNotificationsOverride;

  /// Optional test override for fetching the unread notification count.
  @visibleForTesting
  static Future<int> Function({required String token})?
  fetchUnreadCountOverride;

  /// Optional test override for responding to a follow request.
  @visibleForTesting
  static Future<pb_api.RespondFollowRequestResponse> Function({
    required int userId,
    required bool approve,
    required String token,
  })?
  respondFollowRequestOverride;

  static void _clearMemoryCache() {
    _notificationCacheKeys.clear();
  }

  /// Restores in-memory state, clock, and test overrides to defaults.
  @visibleForTesting
  static void resetForTesting() {
    _clearMemoryCache();
    unreadCount.value = 0;
    _lastUnreadSyncAt = null;
    clock = DateTime.now;
    fetchNotificationsOverride = null;
    fetchUnreadCountOverride = null;
    respondFollowRequestOverride = null;
  }

  /// Seeds [unreadCount] from viewer data without resurrecting cleared counts.
  static void seedUnreadCount(int count, {bool fromFreshNetwork = false}) {
    final clamped = count < 0 ? 0 : count;
    if (fromFreshNetwork) {
      unreadCount.value = clamped;
      _lastUnreadSyncAt = clock();
      return;
    }
    if (_lastUnreadSyncAt == null) {
      unreadCount.value = clamped;
    }
  }

  /// Whether unread notification count was synced within [unreadRefreshCooldown].
  static bool get hasRecentUnreadSync =>
      _lastUnreadSyncAt != null &&
      clock().difference(_lastUnreadSyncAt!) < unreadRefreshCooldown;

  /// Refreshes [unreadCount] from the backend, honoring [unreadRefreshCooldown].
  static Future<int> refreshUnreadCount({bool force = false}) async {
    if (!force) {
      if (hasRecentUnreadSync) {
        return unreadCount.value;
      }
      if (!RateLimitGuard.canRunBackgroundRefresh()) {
        return unreadCount.value;
      }
    }

    try {
      return await CacheStore.instance.singleflight(
        'notifications:unread',
        () async {
          final int fresh;
          if (fetchUnreadCountOverride != null) {
            final token = await AuthService.getRawToken() ?? '';
            fresh = await fetchUnreadCountOverride!(token: token);
          } else {
            final token = await AuthService.getValidToken();
            fresh = await NotificationApi.getUnreadNotificationCount(
              token: token,
            );
          }
          unreadCount.value = fresh < 0 ? 0 : fresh;
          _lastUnreadSyncAt = clock();
          return unreadCount.value;
        },
      );
    } catch (_) {
      if (!force) {
        return unreadCount.value;
      }
      rethrow;
    }
  }

  /// Fetches notifications for [category] with SWR caching on page 1.
  static Future<NotificationPage> getNotifications({
    required NotificationCategory category,
    int page = 1,
    int perPage = _defaultPerPage,
    bool resetUnread = false,
    bool forceRefresh = false,
    void Function(NotificationPage fresh)? onBackgroundUpdated,
    void Function(Object error)? onBackgroundError,
  }) async {
    CacheStore.instance.registerClearHook(_clearMemoryCache);
    final key = perPage == _defaultPerPage
        ? 'v1:${category.name}:p$page'
        : 'v1:${category.name}:p$page:$perPage';
    final singleflightKey = 'notifications:$key';
    final shouldResetOnNetwork = resetUnread && page == 1;
    final mustBypassCache =
        forceRefresh || (shouldResetOnNetwork && unreadCount.value > 0);

    _notificationCacheKeys.add(key);

    Future<NotificationPage> fetchFromNetwork(
      String token, {
      required bool resetCount,
    }) {
      if (fetchNotificationsOverride != null) {
        return fetchNotificationsOverride!(
          page: page,
          perPage: perPage,
          typeIn: category.apiTypes,
          resetNotificationCount: resetCount,
          token: token,
        );
      }
      return NotificationApi.getNotifications(
        page: page,
        perPage: perPage,
        typeIn: category.apiTypes,
        resetNotificationCount: resetCount,
        token: token,
      );
    }

    if (!mustBypassCache) {
      return SwrCache.getOrFetchModel<
        pb_api.GetNotificationsResponse,
        NotificationPage
      >(
        namespace: CacheNamespace.notifications,
        key: key,
        singleflightKey: singleflightKey,
        decoder: pb_api.GetNotificationsResponse.fromBuffer,
        fromProto: NotificationPage.fromProto,
        toProto: (notificationPage) => notificationPage.toProto(),
        fetcher: (token) => fetchFromNetwork(token, resetCount: false),
        clearHook: _clearMemoryCache,
        onBackgroundUpdated: onBackgroundUpdated,
        onBackgroundError: onBackgroundError,
      );
    }

    return CacheStore.instance.singleflight(singleflightKey, () async {
      final epoch = CacheStore.instance.clearEpoch;
      final token = fetchNotificationsOverride != null
          ? (await AuthService.getRawToken() ?? '')
          : await AuthService.getValidToken();
      final result = await fetchFromNetwork(
        token,
        resetCount: shouldResetOnNetwork,
      );
      await CacheStore.instance.writeProto(
        CacheNamespace.notifications,
        key,
        result.toProto(),
        expectedEpoch: epoch,
      );
      if (shouldResetOnNetwork) {
        await _markUnreadCleared();
      }
      return result;
    });
  }

  /// Responds to a follow request from [userId] and updates cached pages.
  static Future<pb_api.RespondFollowRequestResponse> respondFollowRequest({
    required int userId,
    required int notificationId,
    required bool approve,
  }) async {
    final pb_api.RespondFollowRequestResponse response;
    if (respondFollowRequestOverride != null) {
      final token = await AuthService.getRawToken() ?? '';
      response = await respondFollowRequestOverride!(
        userId: userId,
        approve: approve,
        token: token,
      );
    } else {
      final token = await AuthService.getValidToken();
      response = await NotificationApi.respondFollowRequest(
        userId: userId,
        approve: approve,
        token: token,
      );
    }

    final keys = <String>{
      ..._notificationCacheKeys,
      'v1:all:p1',
      'v1:follows:p1',
    };
    for (final key in keys) {
      await CacheStore.instance.patchProto(
        CacheNamespace.notifications,
        key,
        pb_api.GetNotificationsResponse.fromBuffer,
        (current) {
          var changed = false;
          final next = current.deepCopy();
          for (final item in next.notifications) {
            if (item.pending &&
                (item.id == notificationId ||
                    (item.type == 'FOLLOW_REQUEST' && item.userId == userId))) {
              item.pending = false;
              changed = true;
            }
          }
          return changed ? next : null;
        },
      );
    }

    return response;
  }

  /// Clears tracked notification cache keys, [unreadCount], and sync cooldown.
  static void clear() {
    _clearMemoryCache();
    unreadCount.value = 0;
    _lastUnreadSyncAt = null;
  }

  static Future<void> _markUnreadCleared() async {
    unreadCount.value = 0;
    _lastUnreadSyncAt = clock();
    await CacheStore.instance.patchProto(
      CacheNamespace.viewer,
      _viewerCacheKey,
      pb_viewer.Viewer.fromBuffer,
      (v) => v.unreadNotificationCount == 0
          ? null
          : (v.deepCopy()..unreadNotificationCount = 0),
    );
  }
}

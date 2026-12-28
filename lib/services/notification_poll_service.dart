import 'dart:async';
import 'dart:math' as math;

import 'package:goodanime/models/notification/app_notification.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/notification_api.dart';
import '../theme/theme.dart';
import '../utils/app_navigation.dart';
import 'app_settings_service.dart';
import 'auth_service.dart';
import 'cache/rate_limit.dart';
import 'diagnostics/diagnostics.dart';
import 'floating_notification_service.dart';
import 'notification_platform.dart';
import 'notification_service.dart';

/// Coordinates periodic foreground and background notification checks and alerts.
class NotificationPollService {
  NotificationPollService._();

  /// SharedPreferences key storing the highest notification ID already seen.
  static const String lastSeenNotificationIdPrefKey =
      'app_last_seen_notification_id';

  /// SharedPreferences key storing the epoch milliseconds of the last poll.
  static const String lastNotificationPollMsPrefKey =
      'app_last_notification_poll_ms';

  /// Maximum number of new notifications alerted in a single poll cycle.
  static const int maxAlertNotifications = 5;

  /// Number of latest notifications requested per poll cycle.
  static const int pollPerPage = 10;

  static Timer? _foregroundTimer;
  static bool _isChecking = false;
  static bool _isUpdatingPushSetting = false;
  static bool _pendingEnableAfterOsSettings = false;
  static int _sessionGeneration = 0;

  /// Clock source used for poll intervals and timestamps.
  @visibleForTesting
  static DateTime Function() clock = DateTime.now;

  /// Optional test override for fetching the latest notifications page.
  @visibleForTesting
  static Future<NotificationPage> Function({
    required int page,
    required int perPage,
    required List<String> typeIn,
    required bool resetNotificationCount,
    required String token,
  })?
  fetchLatestOverride;

  /// Optional test override invoked when opening the notifications center.
  @visibleForTesting
  static VoidCallback? openNotificationsOverride;

  /// Runs a foreground notification check if due or when [force] is true.
  static Future<List<AppNotification>> checkNowForeground({
    bool force = false,
  }) async {
    if (_isChecking) return const <AppNotification>[];
    _isChecking = true;
    final generation = _sessionGeneration;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!force &&
          NotificationService.hasRecentUnreadSync &&
          NotificationService.unreadCount.value == 0) {
        final lastSeenId = prefs.getInt(lastSeenNotificationIdPrefKey);
        if (lastSeenId != null && lastSeenId > 0) {
          return const <AppNotification>[];
        }
      }
      final nowMs = clock().millisecondsSinceEpoch;
      final outcome = await _fetchNewNotifications(
        prefs: prefs,
        nowMs: nowMs,
        force: force,
        generation: generation,
      );
      final newItems = outcome.items;
      if (_sessionGeneration != generation || newItems.isEmpty) {
        return const <AppNotification>[];
      }

      NotificationService.unreadCount.value = math.max(
        NotificationService.unreadCount.value,
        newItems.length,
      );

      for (final item in newItems.reversed) {
        final category = NotificationCategory.fromApiType(item.type);
        final visual = _bannerVisualFor(category);
        final content = _formatNotificationContent(item);
        AppNavigation.showNotificationBanner(
          title: content.title,
          body: content.body,
          timestamp: _relativeTimestamp(item.createdAt),
          icon: visual.icon,
          accentColor: visual.accentColor,
          imageUrl: content.imageUrl,
          isCircularImage: content.isCircularImage,
          onTap: openNotificationsCenter,
        );
      }

      return newItems;
    } catch (err, stack) {
      LogService.log(
        level: LogLevel.error,
        category: LogCategory.error,
        event: 'foreground_poll_error',
        error: err.toString(),
        data: {'stack': stack.toString()},
      );
      return const <AppNotification>[];
    } finally {
      if (_sessionGeneration == generation) {
        _isChecking = false;
      }
    }
  }

  /// Executes a single background poll inside the headless Android isolate.
  static Future<void> runBackgroundPoll() async {
    final generation = _sessionGeneration;
    final sw = Stopwatch()..start();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final enabled =
          prefs.getBool(AppSettingsService.pushNotificationsEnabledPrefKey) ??
          false;
      if (!enabled) {
        sw.stop();
        LogService.log(
          level: LogLevel.info,
          category: LogCategory.lifecycle,
          event: 'background_poll',
          durationMs: sw.elapsedMilliseconds,
          data: const {'outcome': 'disabled'},
        );
        return;
      }

      final nowMs = clock().millisecondsSinceEpoch;
      final outcome = await _fetchNewNotifications(
        prefs: prefs,
        nowMs: nowMs,
        force: false,
        generation: generation,
      );
      final newItems = outcome.items;
      if (_sessionGeneration != generation || newItems.isEmpty) {
        sw.stop();
        final reason = _sessionGeneration != generation
            ? 'generation_changed'
            : outcome.skipReason;
        LogService.log(
          level: reason == 'expired_token' || reason == 'rate_limit_blocked'
              ? LogLevel.warn
              : LogLevel.info,
          category: LogCategory.lifecycle,
          event: 'background_poll',
          durationMs: sw.elapsedMilliseconds,
          data: {
            'outcome': reason != null ? 'skipped' : 'ok',
            'reason': ?reason,
            'newCount': 0,
          },
        );
        return;
      }

      final payload = newItems
          .map((item) {
            final content = _formatNotificationContent(item);
            return <String, Object?>{
              'id': item.id,
              'title': content.title,
              'body': content.body,
              'imageUrl': content.imageUrl,
              'isCircularImage': content.isCircularImage,
              'createdAtMs': item.createdAt > 0 ? item.createdAt * 1000 : null,
            };
          })
          .toList(growable: false);
      await NotificationPlatform.showBackgroundNotifications(payload);
      sw.stop();
      LogService.log(
        level: LogLevel.info,
        category: LogCategory.lifecycle,
        event: 'background_poll',
        durationMs: sw.elapsedMilliseconds,
        data: {'outcome': 'ok', 'newCount': newItems.length},
      );
    } catch (error, stack) {
      sw.stop();
      LogService.log(
        level: LogLevel.error,
        category: LogCategory.lifecycle,
        event: 'background_poll_error',
        durationMs: sw.elapsedMilliseconds,
        data: {'stack': stack.toString()},
        error: error.toString(),
      );
      return;
    } finally {
      await LogService.flush();
      await NotificationPlatform.completeBackgroundCheck();
    }
  }

  /// Requests OS notification permission on first launch or reconciles silently afterward.
  static Future<void> handleFirstLaunchPermissionIfNeeded({
    required bool isAuthenticated,
  }) async {
    final generation = _sessionGeneration;
    final prefs = await SharedPreferences.getInstance();
    final requested =
        prefs.getBool(
          AppSettingsService.notificationPermissionRequestedPrefKey,
        ) ??
        false;
    if (!requested) {
      await prefs.setBool(
        AppSettingsService.notificationPermissionRequestedPrefKey,
        true,
      );
      final permission = await NotificationPlatform.requestPermission();
      if (_sessionGeneration != generation) return;
      if (permission.granted) {
        await AppSettingsService.setPushNotificationsEnabled(true);
        if (_sessionGeneration == generation && isAuthenticated) {
          await NotificationPlatform.schedulePeriodicCheck();
        }
      } else {
        await AppSettingsService.setPushNotificationsEnabled(false);
        await NotificationPlatform.cancelPeriodicCheck();
      }
      return;
    }

    final permission = await NotificationPlatform.checkPermission();
    if (_sessionGeneration != generation) return;
    if (AppSettingsService.pushNotificationsEnabled.value &&
        !permission.granted) {
      await AppSettingsService.setPushNotificationsEnabled(false);
      await NotificationPlatform.cancelPeriodicCheck();
    } else if (AppSettingsService.pushNotificationsEnabled.value &&
        permission.granted &&
        isAuthenticated) {
      await NotificationPlatform.schedulePeriodicCheck();
    }
  }

  /// Enables or disables background push notifications while keeping foreground polling active.
  static Future<void> setPushNotificationsEnabled(
    bool enable, {
    required bool isAuthenticated,
  }) async {
    if (_isUpdatingPushSetting) return;
    _isUpdatingPushSetting = true;
    final generation = _sessionGeneration;
    try {
      if (!enable) {
        _pendingEnableAfterOsSettings = false;
        await AppSettingsService.setPushNotificationsEnabled(false);
        await NotificationPlatform.cancelPeriodicCheck();
        return;
      }

      var permission = await NotificationPlatform.checkPermission();
      if (_sessionGeneration != generation) return;
      if (!permission.granted && !permission.permanentlyDenied) {
        permission = await NotificationPlatform.requestPermission();
        if (_sessionGeneration != generation) return;
      }

      if (permission.granted) {
        _pendingEnableAfterOsSettings = false;
        await AppSettingsService.setPushNotificationsEnabled(true);
        if (_sessionGeneration == generation && isAuthenticated) {
          await NotificationPlatform.schedulePeriodicCheck();
        }
        return;
      }

      await AppSettingsService.setPushNotificationsEnabled(false);
      await NotificationPlatform.cancelPeriodicCheck();

      if (_sessionGeneration != generation) return;
      if (permission.permanentlyDenied) {
        _pendingEnableAfterOsSettings = true;
        AppNavigation.showToast(
          'Notification permission is denied. Enable it in system settings.',
          tone: FloatingToastTone.warning,
        );
        await NotificationPlatform.openNotificationSettings();
      }
    } finally {
      if (_sessionGeneration == generation) {
        _isUpdatingPushSetting = false;
      }
    }
  }

  /// Starts foreground polling and optionally schedules background work for an authenticated session.
  static void onSignedIn({bool scheduleBackground = true}) {
    NotificationPlatform.setOpenNotificationsHandler(openNotificationsCenter);
    unawaited(_consumePendingOpenIntent());
    _startForegroundTimer();
    unawaited(checkNowForeground());
    if (scheduleBackground &&
        AppSettingsService.pushNotificationsEnabled.value) {
      unawaited(NotificationPlatform.schedulePeriodicCheck());
    }
  }

  /// Stops polling, cancels scheduled background work, and clears persisted poll state.
  static Future<void> onSignedOut() async {
    _sessionGeneration++;
    _stopForegroundTimer();
    _isChecking = false;
    _isUpdatingPushSetting = false;
    _pendingEnableAfterOsSettings = false;
    NotificationPlatform.setOpenNotificationsHandler(null);
    await NotificationPlatform.cancelPeriodicCheck();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(lastSeenNotificationIdPrefKey);
    await prefs.remove(lastNotificationPollMsPrefKey);
  }

  /// Reconciles permission return, pending notification taps, and foreground polling on resume.
  static Future<void> onAppResumed({required bool isAuthenticated}) async {
    final generation = _sessionGeneration;
    if (_pendingEnableAfterOsSettings) {
      _pendingEnableAfterOsSettings = false;
      final permission = await NotificationPlatform.checkPermission();
      if (_sessionGeneration != generation) return;
      if (permission.granted) {
        await AppSettingsService.setPushNotificationsEnabled(true);
        if (_sessionGeneration == generation && isAuthenticated) {
          await NotificationPlatform.schedulePeriodicCheck();
        }
      }
    }

    if (!isAuthenticated) return;

    await _consumePendingOpenIntent();
    if (_sessionGeneration != generation) return;
    _startForegroundTimer();
    await checkNowForeground();
  }

  /// Stops the foreground polling timer when the app leaves the foreground.
  static void onAppPaused() {
    _stopForegroundTimer();
  }

  /// Advances the persisted seen watermark to [maxNotificationId] when higher.
  static Future<void> markSeenThrough(int maxNotificationId) async {
    if (maxNotificationId <= 0) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final current = prefs.getInt(lastSeenNotificationIdPrefKey);
    if (current == null || maxNotificationId > current) {
      await prefs.setInt(lastSeenNotificationIdPrefKey, maxNotificationId);
    }
  }

  /// Opens the notifications center unless it is already open.
  static void openNotificationsCenter() {
    if (openNotificationsOverride != null) {
      openNotificationsOverride!();
      return;
    }
    if (AppNavigation.isNotificationsPageOpen) return;
    final context = AppNavigation.navigatorKey.currentContext;
    if (context == null) return;
    unawaited(AppNavigation.toNotifications(context));
  }

  /// Clears timers, flags, generation counter, and test overrides.
  @visibleForTesting
  static void resetForTesting() {
    _stopForegroundTimer();
    _isChecking = false;
    _isUpdatingPushSetting = false;
    _pendingEnableAfterOsSettings = false;
    _sessionGeneration = 0;
    clock = DateTime.now;
    fetchLatestOverride = null;
    openNotificationsOverride = null;
  }

  static void _startForegroundTimer() {
    _foregroundTimer?.cancel();
    _foregroundTimer = Timer.periodic(kAnimNotificationPollInterval, (_) {
      unawaited(checkNowForeground());
    });
  }

  static void _stopForegroundTimer() {
    _foregroundTimer?.cancel();
    _foregroundTimer = null;
  }

  static Future<void> _consumePendingOpenIntent() async {
    final shouldOpen =
        await NotificationPlatform.consumePendingOpenNotifications();
    if (shouldOpen) {
      openNotificationsCenter();
    }
  }

  static Future<({List<AppNotification> items, String? skipReason})>
  _fetchNewNotifications({
    required SharedPreferences prefs,
    required int nowMs,
    required bool force,
    required int generation,
  }) async {
    await prefs.reload();
    if (_sessionGeneration != generation) {
      return (
        items: const <AppNotification>[],
        skipReason: 'generation_changed',
      );
    }

    final token = await AuthService.getRawToken();
    if (_sessionGeneration != generation) {
      return (
        items: const <AppNotification>[],
        skipReason: 'generation_changed',
      );
    }
    if (token == null || token.trim().isEmpty) {
      return (items: const <AppNotification>[], skipReason: 'missing_token');
    }

    final expiry = await AuthService.getTokenExpiry();
    if (_sessionGeneration != generation) {
      return (
        items: const <AppNotification>[],
        skipReason: 'generation_changed',
      );
    }
    if (expiry != null && nowMs >= expiry.millisecondsSinceEpoch) {
      return (items: const <AppNotification>[], skipReason: 'expired_token');
    }

    if (!RateLimitGuard.canRunNotificationCheck()) {
      return (
        items: const <AppNotification>[],
        skipReason: 'rate_limit_blocked',
      );
    }

    final lastPollMs = prefs.getInt(lastNotificationPollMsPrefKey);
    if (!force &&
        lastPollMs != null &&
        nowMs - lastPollMs < kAnimNotificationPollInterval.inMilliseconds) {
      return (items: const <AppNotification>[], skipReason: 'throttled');
    }

    final NotificationPage page;
    if (fetchLatestOverride != null) {
      page = await fetchLatestOverride!(
        page: 1,
        perPage: pollPerPage,
        typeIn: const <String>[],
        resetNotificationCount: false,
        token: token,
      );
    } else {
      page = await NotificationApi.getNotifications(
        page: 1,
        perPage: pollPerPage,
        token: token,
      );
    }

    if (_sessionGeneration != generation) {
      return (
        items: const <AppNotification>[],
        skipReason: 'generation_changed',
      );
    }

    await prefs.setInt(lastNotificationPollMsPrefKey, nowMs);

    if (page.items.isEmpty) {
      return (items: const <AppNotification>[], skipReason: null);
    }

    var maxId = page.items.first.id;
    for (final item in page.items) {
      if (item.id > maxId) {
        maxId = item.id;
      }
    }

    final lastSeenId = prefs.getInt(lastSeenNotificationIdPrefKey);
    if (lastSeenId == null) {
      await prefs.setInt(lastSeenNotificationIdPrefKey, maxId);
      return (items: const <AppNotification>[], skipReason: 'watermark_seeded');
    }

    final newer = page.items.where((item) => item.id > lastSeenId).toList()
      ..sort((a, b) => b.id.compareTo(a.id));

    if (maxId > lastSeenId) {
      await prefs.setInt(lastSeenNotificationIdPrefKey, maxId);
    }

    if (newer.length > maxAlertNotifications) {
      return (items: newer.sublist(0, maxAlertNotifications), skipReason: null);
    }
    return (items: newer, skipReason: null);
  }

  static ({String title, String body, String? imageUrl, bool isCircularImage})
  _formatNotificationContent(AppNotification item) {
    final trimmedReason = item.reason.trim();
    final coverUrl = item.thumbnailUrl.isNotEmpty ? item.thumbnailUrl : null;
    final mediaTitle = _nonUnknown(item.media?.title.displayTitle);

    switch (item.type) {
      case 'AIRING':
        final episodes = item.media?.episodes;
        final body = episodes != null && episodes > 0
            ? 'Episode ${item.episode} of $episodes aired'
            : 'Episode ${item.episode} aired';
        return (
          title: mediaTitle.isNotEmpty ? mediaTitle : 'New Episode Aired',
          body: body,
          imageUrl: coverUrl,
          isCircularImage: false,
        );
      case 'RELATED_MEDIA_ADDITION':
        return (
          title: mediaTitle.isNotEmpty ? mediaTitle : 'Related Media Added',
          body: 'Recently got added to AniList',
          imageUrl: coverUrl,
          isCircularImage: false,
        );
      case 'MEDIA_DATA_CHANGE':
        return (
          title: mediaTitle.isNotEmpty ? mediaTitle : 'Media Updated',
          body: trimmedReason.isNotEmpty
              ? trimmedReason
              : 'Received site data changes',
          imageUrl: coverUrl,
          isCircularImage: false,
        );
      case 'MEDIA_MERGE':
        final merged = item.deletedMediaTitles
            .map((t) => t.trim())
            .where((t) => t.isNotEmpty)
            .join(', ');
        final baseBody = merged.isNotEmpty
            ? '$merged merged into this entry'
            : 'Merged with another entry';
        return (
          title: mediaTitle.isNotEmpty ? mediaTitle : 'Media Merged',
          body: trimmedReason.isNotEmpty
              ? '$baseBody: $trimmedReason'
              : baseBody,
          imageUrl: coverUrl,
          isCircularImage: false,
        );
      case 'MEDIA_DELETION':
        final deletedTitle = item.deletedMediaTitle.trim();
        return (
          title: deletedTitle.isNotEmpty ? deletedTitle : 'Media Deleted',
          body: trimmedReason.isNotEmpty
              ? 'Deleted from AniList: $trimmedReason'
              : 'Deleted from AniList',
          imageUrl: null,
          isCircularImage: false,
        );
      default:
        switch (item.category) {
          case NotificationCategory.activity:
          case NotificationCategory.follows:
            final actor = item.user?.name.trim() ?? '';
            final contextText = _capitalizeFirst(item.context);
            return (
              title: actor.isNotEmpty ? actor : item.category.label,
              body: contextText.isNotEmpty
                  ? contextText
                  : item.formattedMessage,
              imageUrl: coverUrl,
              isCircularImage: true,
            );
          case NotificationCategory.forum:
            final threadTitle = item.thread?.title.trim() ?? '';
            final actor = item.user?.name.trim() ?? '';
            final ctx = item.context.trim();
            if (threadTitle.isNotEmpty) {
              return (
                title: threadTitle,
                body: actor.isNotEmpty && ctx.isNotEmpty
                    ? '$actor $ctx'
                    : (ctx.isNotEmpty
                          ? _capitalizeFirst(ctx)
                          : item.formattedMessage),
                imageUrl: coverUrl,
                isCircularImage: true,
              );
            }
            return (
              title: actor.isNotEmpty ? actor : 'Forum',
              body: ctx.isNotEmpty
                  ? _capitalizeFirst(ctx)
                  : item.formattedMessage,
              imageUrl: coverUrl,
              isCircularImage: true,
            );
          case NotificationCategory.submissions:
            final entityTitle = _submissionTitle(item);
            final status = item.status.trim().toLowerCase().replaceAll(
              '_',
              ' ',
            );
            final notes = item.notes.trim();
            final body = status.isNotEmpty
                ? (notes.isNotEmpty
                      ? 'Submission $status: $notes'
                      : 'Submission $status')
                : item.formattedMessage;
            return (
              title: entityTitle.isNotEmpty ? entityTitle : 'Submission Update',
              body: body,
              imageUrl: coverUrl,
              isCircularImage: item.isCircularThumbnail,
            );
          default:
            return (
              title: _categoryTitle(item.category),
              body: item.formattedMessage,
              imageUrl: null,
              isCircularImage: false,
            );
        }
    }
  }

  static String _submissionTitle(AppNotification item) {
    switch (item.type) {
      case 'MEDIA_SUBMISSION_UPDATE':
        final title = _nonUnknown(item.media?.title.displayTitle);
        return title.isNotEmpty ? title : item.submittedTitle.trim();
      case 'STAFF_SUBMISSION_UPDATE':
        return _nonUnknown(item.staff?.name?.displayName);
      case 'CHARACTER_SUBMISSION_UPDATE':
        return _nonUnknown(item.character?.name?.displayName);
      default:
        return '';
    }
  }

  static String _nonUnknown(String? raw) {
    final trimmed = raw?.trim() ?? '';
    return trimmed == 'Unknown' ? '' : trimmed;
  }

  static String _capitalizeFirst(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return '';
    return '${trimmed[0].toUpperCase()}${trimmed.substring(1)}';
  }

  static String _categoryTitle(NotificationCategory category) =>
      category == NotificationCategory.all ? 'Notification' : category.label;

  static ({IconData icon, Color accentColor}) _bannerVisualFor(
    NotificationCategory category,
  ) => switch (category) {
    NotificationCategory.airing => (
      icon: LucideIcons.tv,
      accentColor: paletteGreen,
    ),
    NotificationCategory.activity => (
      icon: LucideIcons.messageCircle,
      accentColor: borderColor,
    ),
    NotificationCategory.follows => (
      icon: LucideIcons.userPlus,
      accentColor: palettePurple,
    ),
    NotificationCategory.forum => (
      icon: LucideIcons.messagesSquare,
      accentColor: scoreStar,
    ),
    NotificationCategory.media => (
      icon: LucideIcons.film,
      accentColor: paletteBlue,
    ),
    NotificationCategory.submissions => (
      icon: LucideIcons.bell,
      accentColor: paletteGray,
    ),
    NotificationCategory.all => (
      icon: LucideIcons.bell,
      accentColor: paletteGray,
    ),
  };

  static String _relativeTimestamp(int createdAtSeconds) {
    if (createdAtSeconds <= 0) return 'now';
    final nowSeconds = clock().millisecondsSinceEpoch ~/ 1000;
    final diff = nowSeconds - createdAtSeconds;
    if (diff < 60) return 'now';
    if (diff < 3600) return '${diff ~/ 60}m';
    if (diff < 86400) return '${diff ~/ 3600}h';
    return '${diff ~/ 86400}d';
  }
}

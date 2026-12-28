import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../pages/activity/activity_composer_page.dart';
import '../pages/activity/page.dart';
import '../pages/characters/page.dart';
import '../pages/media/page.dart';
import '../pages/notifications/page.dart';
import '../pages/profile/page.dart';
import '../pages/profile/user_media_list_page.dart';
import '../pages/settings/page.dart';
import '../pages/staff/page.dart';
import '../pages/studio/page.dart';
import '../services/diagnostics/diagnostics.dart';
import '../services/floating_notification_service.dart';
import '../services/media_list_controller.dart';
import '../theme/theme.dart';
import 'anilist_url_parser.dart';

/// Centralized manager for app transitions and navigation
class AppNavigation {
  /// Global navigator key for root-level route dispatch
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  /// Global state for the active tab on the HomePage
  static final ValueNotifier<int> currentTab = ValueNotifier<int>(0);

  /// Whether [NotificationsPage] is currently open on the navigation stack.
  static bool isNotificationsPageOpen = false;

  /// Notifier to track when new search filters are pending.
  static final ValueNotifier<int> pendingFiltersVersion = ValueNotifier<int>(0);

  /// Pending search type filter.
  static String? pendingSearchType;

  /// Pending genre filter.
  static String? pendingGenre;

  /// Pending tag ID filter.
  static int? pendingTagId;

  /// Pending tag name filter.
  static String? pendingTagName;

  static final Map<String, DateTime> _lastToastAt = <String, DateTime>{};

  /// Clock source used for toast throttling.
  @visibleForTesting
  static DateTime Function() clock = DateTime.now;

  static Route<T> _buildPageRoute<T>(
    Widget page, {
    String? routeName,
    Map<String, dynamic>? routeParams,
  }) {
    return PageRouteBuilder<T>(
      settings: routeName != null
          ? RouteSettings(name: routeName, arguments: routeParams)
          : null,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.05, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: animation, curve: kCurveEnter)),
            child: child,
          ),
        );
      },
    );
  }

  /// Displays a floating bottom pill toast notification.
  static void showToast(
    String message, {
    FloatingToastTone tone = FloatingToastTone.info,
    Duration? duration,
  }) {
    FloatingNotificationService.showToast(
      message,
      tone: tone,
      duration: duration,
    );
  }

  /// Displays a floating top notification banner.
  static void showNotificationBanner({
    required String title,
    required String body,
    String? timestamp,
    IconData icon = LucideIcons.bell,
    Color? accentColor,
    String? imageUrl,
    bool isCircularImage = false,
    Duration? duration,
    VoidCallback? onTap,
  }) {
    FloatingNotificationService.showBanner(
      title: title,
      body: body,
      timestamp: timestamp,
      icon: icon,
      accentColor: accentColor,
      imageUrl: imageUrl,
      isCircularImage: isCircularImage,
      duration: duration,
      onTap: onTap,
    );
  }

  static void _showThrottledToast(String message, FloatingToastTone tone) {
    final now = clock();
    final lastShown = _lastToastAt[message];
    if (lastShown != null && now.difference(lastShown) < kAnimToastCooldown) {
      return;
    }
    _lastToastAt[message] = now;
    showToast(message, tone: tone);
  }

  /// Displays a throttled rate-limit toast notification.
  static void showRateLimitToast() {
    _showThrottledToast(
      'Too many requests to AniList',
      FloatingToastTone.warning,
    );
  }

  /// Displays a throttled delayed-load toast notification.
  static void showDelayedLoadToast() {
    _showThrottledToast(
      'This might take longer than expected',
      FloatingToastTone.info,
    );
  }

  /// Shows a delayed-load toast and pops [context] when navigation can pop.
  static void handleColdRateLimit(BuildContext context) {
    showDelayedLoadToast();
    if (context.mounted && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  /// Resets toast throttle timestamps and restores the default clock.
  @visibleForTesting
  static void resetToastThrottles() {
    _lastToastAt.clear();
    clock = DateTime.now;
  }

  /// Navigates to the native page corresponding to [target]
  static Future<void> openAnilistTarget(
    AnilistRouteTarget target, {
    BuildContext? context,
  }) async {
    final navContext = context ?? navigatorKey.currentContext;
    if (navContext == null) return;

    final ref = target.id != null
        ? ':${target.id}'
        : (target.username != null && target.username!.isNotEmpty
              ? ':${target.username}'
              : '');
    DiagnosticsContext.recordBreadcrumb('link:${target.type.name}$ref');

    switch (target.type) {
      case AnilistEntityType.anime:
      case AnilistEntityType.manga:
        if (target.id != null) await toMedia(navContext, target.id!);
      case AnilistEntityType.character:
        if (target.id != null) {
          await toCharacter(navContext, characterId: target.id!);
        }
      case AnilistEntityType.staff:
        if (target.id != null) {
          await toStaff(navContext, StaffMin(id: target.id!));
        }
      case AnilistEntityType.studio:
        if (target.id != null) await toStudio(navContext, target.id!);
      case AnilistEntityType.user:
        await toProfile(
          navContext,
          userId: target.id,
          username: target.username,
        );
      case AnilistEntityType.activity:
        if (target.id != null) {
          await toActivity(navContext, activityId: target.id!);
        }
    }
  }

  /// Intercepts AniList entity links for internal routing or launches external URLs
  static Future<void> handleLinkTap(BuildContext context, String rawUrl) async {
    final target = AnilistUrlParser.parse(rawUrl, allowRelative: true);
    if (target != null) {
      await openAnilistTarget(target, context: context);
      return;
    }

    if (AnilistUrlParser.isAnilistEntityPath(rawUrl, allowRelative: true)) {
      showToast('Invalid AniList link.', tone: FloatingToastTone.error);
      return;
    }

    final uri = Uri.tryParse(rawUrl.trim());
    if (uri != null && (uri.hasScheme || uri.host.isNotEmpty)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  /// Handles bottom navigation tap by updating tab index and popping to root
  static void handleNavTap(BuildContext context, int index) {
    currentTab.value = index;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  /// Navigate to Media details
  static Future<void> toMedia(
    BuildContext context,
    int mediaId, {
    VoidCallback? onRefresh,
  }) async {
    final result = await Navigator.push<dynamic>(
      context,
      _buildPageRoute(
        MediaPage(mediaId: mediaId),
        routeName: '/media',
        routeParams: {'mediaId': mediaId},
      ),
    );

    if (result == true ||
        MediaListController.anime.needsRefresh ||
        MediaListController.manga.needsRefresh) {
      onRefresh?.call();
    }
  }

  /// Navigate to Studio details
  static Future<void> toStudio(BuildContext context, int studioId) async {
    await Navigator.push<dynamic>(
      context,
      _buildPageRoute(
        StudioPage(studioId: studioId),
        routeName: '/studio',
        routeParams: {'studioId': studioId},
      ),
    );
  }

  /// Navigate to Staff details
  static Future<void> toStaff(BuildContext context, StaffMin staff) async {
    await Navigator.push<dynamic>(
      context,
      _buildPageRoute(
        StaffPage(staff: staff),
        routeName: '/staff',
        routeParams: {'staffId': staff.id},
      ),
    );
  }

  /// Navigate to Character details
  static Future<void> toCharacter(
    BuildContext context, {
    CharacterMin? character,
    int? characterId,
  }) async {
    final id = characterId ?? character?.id;
    if (id == null) return;
    await Navigator.push<void>(
      context,
      _buildPageRoute(
        CharacterPage(characterId: id, character: character),
        routeName: '/character',
        routeParams: {'characterId': id},
      ),
    );
  }

  /// Navigate to User Profile
  static Future<void> toProfile(
    BuildContext context, {
    int? userId,
    String? username,
    VoidCallback? onSignOut,
  }) async {
    final params = <String, dynamic>{
      'userId': ?userId,
      if (username != null && username.isNotEmpty) 'username': username,
    };
    await Navigator.push<void>(
      context,
      _buildPageRoute(
        ProfilePage(userId: userId, username: username, onSignOut: onSignOut),
        routeName: '/profile',
        routeParams: params.isEmpty ? null : params,
      ),
    );
  }

  /// Navigates to the user notifications page.
  static Future<void> toNotifications(BuildContext context) async {
    if (isNotificationsPageOpen) return;
    isNotificationsPageOpen = true;
    try {
      await Navigator.push<void>(
        context,
        _buildPageRoute(const NotificationsPage(), routeName: '/notifications'),
      );
    } finally {
      isNotificationsPageOpen = false;
    }
  }

  /// Navigates to the full application settings page.
  static Future<void> toSettings(
    BuildContext context, {
    required VoidCallback onSignOut,
  }) async {
    await Navigator.push<void>(
      context,
      _buildPageRoute(
        SettingsPage(onSignOut: onSignOut),
        routeName: '/settings',
      ),
    );
  }

  /// Navigate to another user's read-only media list.
  static Future<void> toUserMediaList(
    BuildContext context, {
    required int userId,
    required String username,
    required String mediaType,
  }) async {
    await Navigator.push<void>(
      context,
      _buildPageRoute(
        UserMediaListPage(
          userId: userId,
          username: username,
          mediaType: mediaType,
        ),
        routeName: '/profile/list',
        routeParams: {
          'userId': userId,
          'username': username,
          'mediaType': mediaType,
        },
      ),
    );
  }

  /// Navigates to dedicated activity post page.
  static Future<UserActivity?> toActivity(
    BuildContext context, {
    int? activityId,
    UserActivity? initialActivity,
    VoidCallback? onDeleted,
  }) async {
    final resolvedId = activityId ?? initialActivity?.id;
    return Navigator.push<UserActivity>(
      context,
      _buildPageRoute(
        ActivityPage(
          activityId: activityId,
          initialActivity: initialActivity,
          onDeleted: onDeleted,
        ),
        routeName: '/activity',
        routeParams: resolvedId != null ? {'activityId': resolvedId} : null,
      ),
    );
  }

  /// Navigates to full-screen composer for creating or editing a status post or message.
  static Future<UserActivity?> toActivityComposer(
    BuildContext context, {
    required ActivityComposerMode mode,
    int? recipientId,
    String? recipientName,
    UserActivity? initialActivity,
  }) async {
    return Navigator.push<UserActivity>(
      context,
      _buildPageRoute(
        ActivityComposerPage(
          mode: mode,
          recipientId: recipientId,
          recipientName: recipientName,
          initialActivity: initialActivity,
        ),
        routeName: '/activity/compose',
        routeParams: {
          'mode': mode.name,
          'recipientId': ?recipientId,
          if (initialActivity != null) 'activityId': initialActivity.id,
        },
      ),
    );
  }

  /// Navigates to the full-screen editor for the authenticated user's profile bio.
  static Future<String?> toBioEditor(
    BuildContext context, {
    required String initialBio,
    int? userId,
    String? username,
  }) async {
    final params = <String, dynamic>{
      'userId': ?userId,
      if (username != null && username.isNotEmpty) 'username': username,
    };
    return Navigator.push<String>(
      context,
      _buildPageRoute<String>(
        ActivityComposerPage(
          mode: ActivityComposerMode.bio,
          initialBio: initialBio,
          userId: userId,
          username: username,
        ),
        routeName: '/profile/bio',
        routeParams: params.isEmpty ? null : params,
      ),
    );
  }
}

import 'dart:collection';

import 'package:material_ui/material_ui.dart';

import '../../utils/app_navigation.dart';
import 'log_entry.dart';
import 'log_sanitizer.dart';
import 'log_service.dart';

/// Shared active screen and bounded breadcrumb state for diagnostics logging.
class DiagnosticsContext {
  /// Maximum number of recent breadcrumbs retained in memory.
  static const int maxBreadcrumbs = 25;

  static final ListQueue<String> _breadcrumbs = ListQueue<String>();
  static String? _activeRouteName;

  /// Resolves the active home tab index when on the root route.
  @visibleForTesting
  static int Function() homeTabResolver = () => AppNavigation.currentTab.value;

  DiagnosticsContext._();

  /// Returns the canonical home tab name for [index].
  static String homeTabName(int index) {
    switch (index) {
      case 0:
        return 'hub';
      case 1:
        return 'anime';
      case 2:
        return 'manga';
      case 3:
        return 'search';
      case 4:
        return 'profile';
      default:
        return '$index';
    }
  }

  /// Returns the canonical screen route name for home tab [index].
  static String homeTabRoute(int index) => '/home/${homeTabName(index)}';

  /// Active screen route name, resolving root route from [homeTabResolver].
  static String? get currentScreen {
    final routeName = _activeRouteName;
    if (routeName == null || routeName.isEmpty || routeName == '/') {
      return homeTabRoute(homeTabResolver());
    }
    return routeName;
  }

  /// Immutable snapshot of recent breadcrumbs from oldest to newest.
  static List<String> get recentBreadcrumbs =>
      List<String>.unmodifiable(_breadcrumbs);

  /// Appends a sanitized breadcrumb, evicting the oldest if past [maxBreadcrumbs].
  static void recordBreadcrumb(String crumb) {
    final sanitized = LogSanitizer.sanitizeString(crumb);
    if (sanitized.isEmpty) return;
    while (_breadcrumbs.length >= maxBreadcrumbs) {
      _breadcrumbs.removeFirst();
    }
    _breadcrumbs.addLast(sanitized);
  }

  /// Records an action breadcrumb and logs an informational action entry.
  static void recordAction(String action, {Map<String, dynamic>? data}) {
    recordBreadcrumb('action:$action');
    LogService.log(
      level: LogLevel.info,
      category: LogCategory.action,
      event: action,
      data: data,
    );
  }

  static void _setActiveRouteName(String? routeName) {
    _activeRouteName = routeName;
  }

  /// Clears breadcrumbs, active route state, and test overrides.
  @visibleForTesting
  static void resetForTesting() {
    _breadcrumbs.clear();
    _activeRouteName = null;
    homeTabResolver = () => AppNavigation.currentTab.value;
    DiagnosticsNavigatorObserver.instance.resetForTesting();
  }
}

/// Navigator observer recording route transitions and home tab switches.
class DiagnosticsNavigatorObserver extends NavigatorObserver {
  /// Shared singleton observer attached to the root [MaterialApp].
  static final DiagnosticsNavigatorObserver instance =
      DiagnosticsNavigatorObserver();

  final List<Route<dynamic>> _routeStack = <Route<dynamic>>[];
  bool _tabListenerAttached = false;
  int? _lastTabIndex;

  /// Creates a [DiagnosticsNavigatorObserver].
  DiagnosticsNavigatorObserver();

  /// Subscribes to [AppNavigation.currentTab] changes once.
  void attachTabListener() {
    if (_tabListenerAttached) return;
    _tabListenerAttached = true;
    _lastTabIndex = DiagnosticsContext.homeTabResolver();
    AppNavigation.currentTab.addListener(_handleTabChanged);
  }

  /// Detaches the [AppNavigation.currentTab] listener if attached.
  void detachTabListener() {
    if (!_tabListenerAttached) return;
    _tabListenerAttached = false;
    AppNavigation.currentTab.removeListener(_handleTabChanged);
    _lastTabIndex = null;
  }

  /// Records a route push transition for screen routes.
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    if (!_isTrackedRoute(route)) return;
    final fromName = _resolveActiveScreenName();
    _routeStack.add(route);
    DiagnosticsContext._setActiveRouteName(_resolveActiveRawRouteName());
    _logTransition(
      'push',
      fromName,
      _resolveActiveScreenName(),
      params: _extractRouteParams(route),
    );
  }

  /// Records a route pop transition for screen routes.
  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    if (!_isTrackedRoute(route)) return;
    final fromName = _resolveActiveScreenName();
    _routeStack.remove(route);
    final rawName =
        _resolveActiveRawRouteName() ?? _resolveRawRouteName(previousRoute);
    final toName =
        _resolveActiveScreenName() ?? _resolveSingleRouteName(previousRoute);
    DiagnosticsContext._setActiveRouteName(rawName);
    _logTransition('pop', fromName, toName);
  }

  /// Records a route replacement transition for screen routes.
  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    final trackOld = oldRoute != null && _isTrackedRoute(oldRoute);
    final trackNew = newRoute != null && _isTrackedRoute(newRoute);
    if (!trackOld && !trackNew) return;

    final fromName = _resolveActiveScreenName();
    if (trackOld) {
      final index = _routeStack.indexOf(oldRoute);
      if (index != -1) {
        if (trackNew) {
          _routeStack[index] = newRoute;
        } else {
          _routeStack.removeAt(index);
        }
      } else if (trackNew) {
        _routeStack.add(newRoute);
      }
    } else if (trackNew) {
      _routeStack.add(newRoute);
    }

    DiagnosticsContext._setActiveRouteName(_resolveActiveRawRouteName());
    _logTransition(
      'replace',
      fromName,
      _resolveActiveScreenName(),
      params: newRoute != null ? _extractRouteParams(newRoute) : null,
    );
  }

  /// Records a route removal transition for screen routes.
  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didRemove(route, previousRoute);
    if (!_isTrackedRoute(route)) return;
    final fromName = _resolveActiveScreenName();
    _routeStack.remove(route);
    final rawName =
        _resolveActiveRawRouteName() ?? _resolveRawRouteName(previousRoute);
    final toName =
        _resolveActiveScreenName() ?? _resolveSingleRouteName(previousRoute);
    DiagnosticsContext._setActiveRouteName(rawName);
    _logTransition('remove', fromName, toName);
  }

  /// Clears tracked routes and detaches the tab listener for tests.
  @visibleForTesting
  void resetForTesting() {
    _routeStack.clear();
    detachTabListener();
  }

  void _handleTabChanged() {
    final nextIndex = AppNavigation.currentTab.value;
    final prevIndex = _lastTabIndex;
    if (prevIndex == nextIndex) return;
    _lastTabIndex = nextIndex;
    final nextName = DiagnosticsContext.homeTabName(nextIndex);
    final fromRoute = prevIndex == null
        ? null
        : DiagnosticsContext.homeTabRoute(prevIndex);
    final toRoute = DiagnosticsContext.homeTabRoute(nextIndex);
    DiagnosticsContext.recordBreadcrumb('tab:$nextName');
    LogService.log(
      level: LogLevel.info,
      category: LogCategory.route,
      event: 'tab_switch',
      screen: toRoute,
      data: {'from': fromRoute, 'to': toRoute},
    );
  }

  bool _isTrackedRoute(Route<dynamic> route) {
    if (route is PageRoute) return true;
    final name = route.settings.name;
    return name != null && name.isNotEmpty;
  }

  String? _resolveActiveRawRouteName() {
    for (var i = _routeStack.length - 1; i >= 0; i--) {
      final name = _resolveRawRouteName(_routeStack[i]);
      if (name != null) return name;
    }
    return null;
  }

  String? _resolveRawRouteName(Route<dynamic>? route) {
    if (route == null) return null;
    final name = route.settings.name;
    if (name == null || name.isEmpty) return null;
    return name;
  }

  String? _resolveActiveScreenName() {
    for (var i = _routeStack.length - 1; i >= 0; i--) {
      final name = _resolveSingleRouteName(_routeStack[i]);
      if (name != null) return name;
    }
    return null;
  }

  String? _resolveSingleRouteName(Route<dynamic>? route) {
    if (route == null) return null;
    final name = route.settings.name;
    if (name == null || name.isEmpty) return null;
    if (name == '/') {
      return DiagnosticsContext.homeTabRoute(
        DiagnosticsContext.homeTabResolver(),
      );
    }
    return name;
  }

  Map<String, dynamic>? _extractRouteParams(Route<dynamic> route) {
    final args = route.settings.arguments;
    if (args is Map<String, dynamic> && args.isNotEmpty) {
      return args;
    }
    return null;
  }

  void _logTransition(
    String transition,
    String? fromName,
    String? toName, {
    Map<String, dynamic>? params,
  }) {
    if (toName != null && toName.isNotEmpty) {
      final suffix = params != null && params.isNotEmpty
          ? '(${params.entries.map((e) => '${e.key}=${e.value}').join(',')})'
          : '';
      DiagnosticsContext.recordBreadcrumb('route:$toName$suffix');
    }
    final data = <String, dynamic>{
      'from': fromName,
      'to': toName,
      'transition': transition,
    };
    if (params != null && params.isNotEmpty) {
      data['params'] = params;
    }
    LogService.log(
      level: LogLevel.info,
      category: LogCategory.route,
      event: 'route_change',
      screen: toName,
      data: data,
    );
  }
}

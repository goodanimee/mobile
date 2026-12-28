import 'dart:async';

import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/components/navigation/navigation.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/utils/app_navigation.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/app_settings_service.dart';
import '../../services/auth_service.dart';
import '../../services/custom_list_service.dart';
import '../../services/deep_link_service.dart';
import '../../services/launch_tab_resolver.dart' as launch;
import '../../services/media_list_controller.dart';
import '../../services/notification_poll_service.dart';
import '../../services/notification_service.dart';
import '../../services/update_service.dart';
import '../../theme/theme.dart';
import '../login/page.dart';
import '../media_list/page.dart';
import '../profile/page.dart';
import '../profile/widgets/profile_fab.dart';
import '../search/page.dart';
import 'tabs/home_hub_tab.dart';
import 'widgets/feed_scope_fab.dart';

/// The main container page for the application
class HomePage extends StatefulWidget {
  /// SharedPreferences key storing the last active top-level tab index (`0..4`).
  static const String keyLastHomeTab = launch.keyLastHomeTab;

  /// Creates the home page
  const HomePage({super.key, this.tabBuilderOverride});

  /// Optional tab builder override for widget tests.
  @visibleForTesting
  final Widget Function(int index)? tabBuilderOverride;

  /// Creates the mutable state for [HomePage].
  @override
  State<HomePage> createState() => _HomePageState();
}

/// Returns an icon corresponding to a list status
IconData _statusIcon(MediaListStatus status, {bool isManga = false}) =>
    switch (status) {
      MediaListStatus.current =>
        isManga ? LucideIcons.bookOpenText : LucideIcons.playCircle,
      MediaListStatus.planning => LucideIcons.bookmark,
      MediaListStatus.completed => LucideIcons.badgeCheck,
      MediaListStatus.repeating => LucideIcons.rotateCcw,
      MediaListStatus.paused => LucideIcons.circlePause,
      MediaListStatus.dropped => LucideIcons.ban,
    };

/// State for HomePage
class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  final GlobalKey<HomeHubTabState> _homeHubKey = GlobalKey<HomeHubTabState>();
  String? _token;
  bool _isLoading = true;
  int _navIndex = 0;
  int _lastPrimaryTab = 0;
  bool _suppressTabPersist = false;
  launch.LaunchTarget _launchTarget = const launch.LaunchTarget();
  bool _isGridMode = true;
  bool _isFeedSubTabActive = false;
  ActivityFeedScope _feedScope = ActivityFeedScope.following;
  VoidCallback? _onToggleFeedScope;
  final Set<int> _initializedTabs = <int>{};
  List<QuickNavSection> _discoverQuickNavSections = [];
  List<QuickNavSection> _animeQuickNavSections = [];
  List<QuickNavSection> _mangaQuickNavSections = [];
  List<QuickNavSection> _profileQuickNavSections = [];
  Widget? _profileComposeFab;

  static bool _isPrimaryTab(int tabIndex) =>
      tabIndex == 0 || tabIndex == 1 || tabIndex == 2;

  /// Initializes listeners, deep links, and startup state.
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(CustomListService.instance.init());
    DeepLinkService.instance.init(onAuthenticated: _handleAuthenticated);
    _loadTokenAndPreferences();
    AppNavigation.currentTab.addListener(_onTabChanged);
    AppSettingsService.displayLanguageListenable.addListener(
      _onDisplayLanguageChanged,
    );
  }

  void _onDisplayLanguageChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _refreshStaleMediaLists({bool anime = false, bool manga = false}) {
    if (_token == null || widget.tabBuilderOverride != null) return;
    if (anime && MediaListController.anime.hasLoaded) {
      unawaited(MediaListController.anime.fetchLists().catchError((_) {}));
    }
    if (manga && MediaListController.manga.hasLoaded) {
      unawaited(MediaListController.manga.fetchLists().catchError((_) {}));
    }
  }

  void _onTabChanged() {
    final nextTab = AppNavigation.currentTab.value;
    if (mounted && _navIndex != nextTab) {
      if (CustomListService.instance.isPanelOpen) {
        unawaited(CustomListService.instance.setPanelOpen(false));
      }
      if (!_suppressTabPersist && nextTab >= 0 && nextTab < 5) {
        unawaited(_persistIntPref(HomePage.keyLastHomeTab, nextTab));
      }
      if (_isPrimaryTab(nextTab)) {
        _lastPrimaryTab = nextTab;
      }
      setState(() => _navIndex = nextTab);
      if (_isPrimaryTab(nextTab)) {
        _refreshStaleMediaLists(
          anime: nextTab == 0 || nextTab == 1,
          manga: nextTab == 0 || nextTab == 2,
        );
      }
    }
  }

  void _setCurrentTabSilently(int tabIndex) {
    _suppressTabPersist = true;
    try {
      AppNavigation.currentTab.value = tabIndex;
    } finally {
      _suppressTabPersist = false;
    }
  }

  Future<void> _persistIntPref(String key, int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(key, value);
  }

  Future<void> _persistStringPref(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  /// Cancels polling and removes observers and listeners.
  @override
  void dispose() {
    NotificationPollService.onAppPaused();
    WidgetsBinding.instance.removeObserver(this);
    AppNavigation.currentTab.removeListener(_onTabChanged);
    AppSettingsService.displayLanguageListenable.removeListener(
      _onDisplayLanguageChanged,
    );
    super.dispose();
  }

  /// Refreshes notification state when app lifecycle changes.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (widget.tabBuilderOverride != null) return;
    if (state == AppLifecycleState.resumed) {
      if (_token != null) {
        unawaited(NotificationService.refreshUnreadCount());
      }
      _refreshStaleMediaLists(anime: true, manga: true);
      unawaited(
        NotificationPollService.onAppResumed(isAuthenticated: _token != null),
      );
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      NotificationPollService.onAppPaused();
    }
  }

  /// Loads the auth token and user preferences from storage
  Future<void> _loadTokenAndPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final isGridMode = prefs.getBool('cached_is_grid_mode') ?? true;
    final launchTarget = launch.resolveLaunchTarget(
      setting: AppSettingsService.defaultLaunchTab.value,
      lastTabIndex: prefs.getInt(HomePage.keyLastHomeTab),
      lastHomeSubTab: prefs.getInt(launch.keyLastHomeSubTab),
      lastAnimeSubTab: prefs.getString(launch.keyLastAnimeSubTab),
      lastMangaSubTab: prefs.getString(launch.keyLastMangaSubTab),
      lastProfileSubTab: prefs.getInt(launch.keyLastProfileSubTab),
    );
    final initialTab = launchTarget.tabIndex;
    final token = await AuthService.getRawToken();
    if (mounted) {
      _navIndex = initialTab;
      _lastPrimaryTab = initialTab;
      _setCurrentTabSilently(initialTab);
      setState(() {
        _isGridMode = isGridMode;
        _launchTarget = launchTarget;
        _token = token;
        _isLoading = false;
      });
      if (widget.tabBuilderOverride == null) {
        await NotificationPollService.handleFirstLaunchPermissionIfNeeded(
          isAuthenticated: token != null,
        );
      }
      if (!mounted) return;
      if (token != null) {
        DeepLinkService.instance.markReady();
        if (widget.tabBuilderOverride == null) {
          try {
            await NotificationService.refreshUnreadCount();
          } catch (_) {}
          if (!mounted) return;
          NotificationPollService.onSignedIn(scheduleBackground: false);
        }
        await _checkForUpdate();
      }
    }
  }

  Future<void> _checkForUpdate() async {
    final release = await UpdateService.checkForUpdate();
    if (release != null && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) UpdateDialog.show(context, release);
      });
    }
  }

  /// Toggles between grid and list display modes
  Future<void> _toggleGridMode() async {
    final newValue = !_isGridMode;
    setState(() => _isGridMode = newValue);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('cached_is_grid_mode', newValue);
  }

  /// Updates state with a new auth token
  void _handleAuthenticated(String token) {
    if (!mounted) return;
    final setting = AppSettingsService.defaultLaunchTab.value;
    final target = setting != DefaultLaunchTab.resume
        ? launch.LaunchTarget(tabIndex: setting.fixedTabIndex!)
        : const launch.LaunchTarget();
    _navIndex = target.tabIndex;
    _lastPrimaryTab = target.tabIndex;
    _setCurrentTabSilently(target.tabIndex);
    setState(() {
      _launchTarget = target;
      _token = token;
    });
    DeepLinkService.instance.markReady();
    if (widget.tabBuilderOverride == null) {
      NotificationPollService.onSignedIn();
    }
    unawaited(CustomListService.instance.syncFromRemote());
  }

  /// Resets state on sign out
  Future<void> _handleSignOut() async {
    await AppSettingsService.clearSessionForSignOut();
    _navIndex = 0;
    _lastPrimaryTab = 0;
    _setCurrentTabSilently(0);
    if (mounted) {
      setState(() {
        _token = null;
        _launchTarget = const launch.LaunchTarget();
        _isFeedSubTabActive = false;
        _feedScope = ActivityFeedScope.following;
        _onToggleFeedScope = null;
        _initializedTabs.clear();
        _discoverQuickNavSections = [];
        _animeQuickNavSections = [];
        _mangaQuickNavSections = [];
        _profileQuickNavSections = [];
        _profileComposeFab = null;
      });
    }
  }

  /// Updates the quick navigation sections based on visible list categories
  void _handleSectionsChanged(
    String mediaType,
    List<MediaListStatus> statuses,
    MediaListStatus? activeStatus,
    void Function(MediaListStatus) scrollTo,
  ) {
    if (!mounted) return;
    final isManga = mediaType == 'MANGA';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final sections = statuses
          .map(
            (s) => QuickNavSection(
              icon: _statusIcon(s, isManga: isManga),
              label: s.displayName(isManga: isManga),
              onTap: () => scrollTo(s),
              isSelected: s == activeStatus,
            ),
          )
          .toList();
      setState(() {
        if (isManga) {
          _mangaQuickNavSections = sections;
        } else {
          _animeQuickNavSections = sections;
        }
      });
    });
  }

  void _handleDiscoverQuickNavChanged(List<QuickNavSection> sections) {
    if (!mounted) return;
    setState(() => _discoverQuickNavSections = sections);
  }

  void _handleHomeFeedStateChanged(
    bool isFeedActive,
    ActivityFeedScope scope,
    VoidCallback toggleScope,
  ) {
    if (!mounted) return;
    setState(() {
      _isFeedSubTabActive = isFeedActive;
      _feedScope = scope;
      _onToggleFeedScope = toggleScope;
    });
  }

  void _handleProfileQuickNavChanged(List<QuickNavSection> sections) {
    if (!mounted) return;
    setState(() => _profileQuickNavSections = sections);
  }

  void _handleProfileComposeFabChanged(Widget? fab) {
    if (!mounted) return;
    setState(() => _profileComposeFab = fab);
  }

  Widget _buildTab(int index) {
    final override = widget.tabBuilderOverride;
    if (override != null) return override(index);
    return switch (index) {
      0 => HomeHubTab(
        key: _homeHubKey,
        initialSubTab: _launchTarget.homeSubTab,
        onSubTabChanged: (sub) =>
            unawaited(_persistIntPref(launch.keyLastHomeSubTab, sub)),
        onQuickNavChanged: _handleDiscoverQuickNavChanged,
        onFeedStateChanged: _handleHomeFeedStateChanged,
      ),
      1 => MediaListTab(
        key: const ValueKey('anime_tab'),
        mediaType: 'ANIME',
        isGridMode: _isGridMode,
        initialSubTab: _launchTarget.animeSubTab,
        onSubTabChanged: (sub) =>
            unawaited(_persistStringPref(launch.keyLastAnimeSubTab, sub)),
        onSectionsChanged: (statuses, activeStatus, scrollTo) =>
            _handleSectionsChanged('ANIME', statuses, activeStatus, scrollTo),
      ),
      2 => MediaListTab(
        key: const ValueKey('manga_tab'),
        mediaType: 'MANGA',
        isGridMode: _isGridMode,
        initialSubTab: _launchTarget.mangaSubTab,
        onSubTabChanged: (sub) =>
            unawaited(_persistStringPref(launch.keyLastMangaSubTab, sub)),
        onSectionsChanged: (statuses, activeStatus, scrollTo) =>
            _handleSectionsChanged('MANGA', statuses, activeStatus, scrollTo),
      ),
      3 => const SearchPage(),
      4 => ProfilePage(
        showFloatingNav: false,
        initialTabIndex: _launchTarget.profileSubTab,
        onSubTabChanged: (sub) =>
            unawaited(_persistIntPref(launch.keyLastProfileSubTab, sub)),
        onSignOut: _handleSignOut,
        onQuickNavChanged: _handleProfileQuickNavChanged,
        onComposeFabChanged: _handleProfileComposeFabChanged,
      ),
      _ => Center(
        child: Text('Tab $index', style: const TextStyle(color: textPrimary)),
      ),
    };
  }

  /// Builds the body content based on the selected navigation index
  Widget _buildBody() {
    final activeIndex = (_navIndex >= 0 && _navIndex < 5) ? _navIndex : 0;
    _initializedTabs.add(activeIndex);
    return IndexedStack(
      index: activeIndex,
      children: List.generate(
        5,
        (i) => _initializedTabs.contains(i)
            ? _buildTab(i)
            : const SizedBox.shrink(),
      ),
    );
  }

  /// Builds the root home page shell.
  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: AppLoadingIndicator());
    }

    if (_token == null) {
      return const LoginPage();
    }

    final canHandleFeedBack = _navIndex == 0 && _isFeedSubTabActive;
    final double navGap = scaledNavGap(context);

    return PopScope(
      canPop: _navIndex == _lastPrimaryTab && !canHandleFeedBack,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_navIndex == 0 &&
            (_homeHubKey.currentState?.handleBack() ?? false)) {
          return;
        }
        AppNavigation.currentTab.value = _lastPrimaryTab;
      },
      child: Scaffold(
        body: SafeArea(
          child: Stack(
            fit: StackFit.expand,
            children: [
              _buildBody(),
              Positioned.fill(
                child: FloatingControlsDock(
                  children: [
                    if (_navIndex == 0 && _isFeedSubTabActive) ...[
                      AppFab(
                        onTap: () => unawaited(
                          _homeHubKey.currentState?.openStatusComposer(),
                        ),
                        tooltip: 'Create Status Post',
                        child: Icon(
                          LucideIcons.squarePen,
                          color: textPrimary,
                          size: scaledIconSize(context, 20.0),
                        ),
                      ),
                      SizedBox(height: navGap),
                      if (_onToggleFeedScope != null) ...[
                        FeedScopeFab(
                          scope: _feedScope,
                          onToggle: _onToggleFeedScope!,
                        ),
                        SizedBox(height: navGap),
                      ],
                    ],
                    if (_navIndex == 4) ...[
                      if (_profileComposeFab != null) ...[
                        _profileComposeFab!,
                        SizedBox(height: navGap),
                      ],
                      ProfileFab(isSelf: true, onSignOut: _handleSignOut),
                      SizedBox(height: navGap),
                    ],
                    FloatingNav(
                      selectedIndex: _navIndex,
                      onTap: (i) => AppNavigation.currentTab.value = i,
                      quickNavSections: switch (_navIndex) {
                        0 => _discoverQuickNavSections,
                        1 => _animeQuickNavSections,
                        2 => _mangaQuickNavSections,
                        4 => _profileQuickNavSections,
                        _ => null,
                      },
                      isGridMode: (_navIndex == 1 || _navIndex == 2)
                          ? _isGridMode
                          : null,
                      onToggleGridMode: (_navIndex == 1 || _navIndex == 2)
                          ? _toggleGridMode
                          : null,
                      mediaType: _navIndex == 1
                          ? 'ANIME'
                          : (_navIndex == 2 ? 'MANGA' : null),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

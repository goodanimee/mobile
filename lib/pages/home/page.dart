import 'dart:async';

import 'package:goodanime/utils/app_navigation.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../components/floating_nav.dart';
import '../../components/loading_indicator.dart';
import '../../components/update_dialog.dart';
import '../../models/common.dart';
import '../../services/auth_service.dart';
import '../../services/custom_list_service.dart';
import '../../services/deep_link_service.dart';
import '../../services/discovery_service.dart';
import '../../services/media_list_controller.dart';
import '../../services/update_service.dart';
import '../../services/user_service.dart';
import '../../theme/theme.dart';
import '../login/page.dart';
import '../media_list/page.dart';
import '../profile/page.dart';
import '../profile/widgets/profile_fab.dart';
import '../search/page.dart';
import 'tabs/discover_tab.dart';

/// The main container page for the application
class HomePage extends StatefulWidget {
  /// SharedPreferences key storing the last active primary home tab (`0`, `1`, or `2`).
  static const String keyLastHomeTab = 'cached_last_home_tab_index';

  /// Creates the home page
  const HomePage({super.key});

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
class _HomePageState extends State<HomePage> {
  String? _token;
  bool _isLoading = true;
  int _navIndex = 0;
  int _lastPrimaryTab = 0;
  bool _isGridMode = true;
  List<QuickNavSection> _discoverQuickNavSections = [];
  List<QuickNavSection> _quickNavSections = [];
  List<QuickNavSection> _profileQuickNavSections = [];

  static bool _isPrimaryTab(int tabIndex) =>
      tabIndex == 0 || tabIndex == 1 || tabIndex == 2;

  @override
  void initState() {
    super.initState();
    unawaited(CustomListService.instance.init());
    DeepLinkService.instance.init(onAuthenticated: _handleAuthenticated);
    _loadTokenAndPreferences();
    AppNavigation.currentTab.addListener(_onTabChanged);
  }

  void _onTabChanged() {
    final nextTab = AppNavigation.currentTab.value;
    if (mounted && _navIndex != nextTab) {
      if (CustomListService.instance.isPanelOpen) {
        unawaited(CustomListService.instance.setPanelOpen(false));
      }
      if (_isPrimaryTab(nextTab)) {
        _lastPrimaryTab = nextTab;
        unawaited(_persistLastPrimaryTab(nextTab));
      }
      setState(() => _navIndex = nextTab);
    }
  }

  Future<void> _persistLastPrimaryTab(int tabIndex) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(HomePage.keyLastHomeTab, tabIndex);
  }

  @override
  void dispose() {
    AppNavigation.currentTab.removeListener(_onTabChanged);
    super.dispose();
  }

  /// Loads the auth token and user preferences from storage
  Future<void> _loadTokenAndPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final isGridMode = prefs.getBool('cached_is_grid_mode') ?? true;
    final savedTab = prefs.getInt(HomePage.keyLastHomeTab);
    final initialTab = (savedTab != null && _isPrimaryTab(savedTab))
        ? savedTab
        : 0;
    final token = await AuthService.getRawToken();
    if (mounted) {
      AppNavigation.currentTab.value = initialTab;
      setState(() {
        _isGridMode = isGridMode;
        _navIndex = initialTab;
        _lastPrimaryTab = initialTab;
        _token = token;
        _isLoading = false;
      });
      if (token != null) {
        DeepLinkService.instance.markReady();
        unawaited(CustomListService.instance.syncFromRemote());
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
    setState(() => _token = token);
    DeepLinkService.instance.markReady();
    unawaited(CustomListService.instance.syncFromRemote());
  }

  /// Resets state on sign out
  Future<void> _handleSignOut() async {
    await AuthService.clearToken();
    await UserService.clearCache();
    await DiscoveryService.clearSeenStoryActivityIds();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(HomePage.keyLastHomeTab);
    DeepLinkService.instance.markUnauthenticated();
    MediaListController.resetAll();
    CustomListService.instance.reset();
    AppNavigation.currentTab.value = 0;
    if (mounted) {
      setState(() {
        _token = null;
        _navIndex = 0;
        _lastPrimaryTab = 0;
      });
    }
  }

  /// Updates the quick navigation sections based on visible list categories
  void _handleSectionsChanged(
    List<MediaListStatus> statuses,
    MediaListStatus? activeStatus,
    void Function(MediaListStatus) scrollTo,
  ) {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _quickNavSections = statuses
            .map(
              (s) => QuickNavSection(
                icon: _statusIcon(s, isManga: _navIndex == 2),
                label: s.displayName(isManga: _navIndex == 2),
                onTap: () => scrollTo(s),
                isSelected: s == activeStatus,
              ),
            )
            .toList();
      });
    });
  }

  void _handleDiscoverQuickNavChanged(List<QuickNavSection> sections) {
    if (!mounted) return;
    setState(() => _discoverQuickNavSections = sections);
  }

  void _handleProfileQuickNavChanged(List<QuickNavSection> sections) {
    if (!mounted) return;
    setState(() => _profileQuickNavSections = sections);
  }

  /// Builds the body content based on the selected navigation index
  Widget _buildBody() {
    switch (_navIndex) {
      case 0:
        return DiscoverTab(onQuickNavChanged: _handleDiscoverQuickNavChanged);
      case 1:
        return MediaListTab(
          key: const ValueKey('anime_tab'),
          mediaType: 'ANIME',
          isGridMode: _isGridMode,
          onSignOut: _handleSignOut,
          onSectionsChanged: _handleSectionsChanged,
        );
      case 2:
        return MediaListTab(
          key: const ValueKey('manga_tab'),
          mediaType: 'MANGA',
          isGridMode: _isGridMode,
          onSignOut: _handleSignOut,
          onSectionsChanged: _handleSectionsChanged,
        );
      case 3:
        return const SearchPage();
      case 4:
        return ProfilePage(
          onSignOut: _handleSignOut,
          onQuickNavChanged: _handleProfileQuickNavChanged,
        );
      default:
        return Center(
          child: Text(
            'Tab $_navIndex',
            style: const TextStyle(color: textColor),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: AppLoadingIndicator());
    }

    if (_token == null) {
      return LoginPage(onAuthenticated: _handleAuthenticated);
    }

    return PopScope(
      canPop: _navIndex == _lastPrimaryTab,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          AppNavigation.currentTab.value = _lastPrimaryTab;
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Stack(
            children: [
              _buildBody(),
              Positioned(
                bottom: 24,
                right: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_navIndex == 4) ...[
                      ProfileFab(isSelf: true, onSignOut: _handleSignOut),
                      const SizedBox(height: 8),
                    ],
                    FloatingNav(
                      selectedIndex: _navIndex,
                      onTap: (i) => AppNavigation.currentTab.value = i,
                      quickNavSections: switch (_navIndex) {
                        0 => _discoverQuickNavSections,
                        1 || 2 => _quickNavSections,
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

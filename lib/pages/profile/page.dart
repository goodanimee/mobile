import 'dart:async';

import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/components/navigation/navigation.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../api/ffi_core.dart';
import '../../services/app_settings_service.dart';
import '../../services/auth_service.dart';
import '../../services/floating_notification_service.dart';
import '../../services/user_service.dart';
import '../../theme/theme.dart';
import '../../utils/app_navigation.dart';
import '../../utils/paged_list_controller.dart';
import 'tabs/activity_tab.dart';
import 'tabs/favourites_tab.dart';
import 'tabs/info_tab.dart';
import 'tabs/social_tab.dart';
import 'tabs/statistics_tab.dart';
import 'widgets/profile_fab.dart';
import 'widgets/profile_header.dart';
import 'widgets/profile_page_helpers.dart';
import 'widgets/profile_sticky_header.dart';

/// A page displaying a user profile, social stats, and activity.
class ProfilePage extends StatefulWidget {
  /// The user ID of the profile to display (optional, defaults to authenticated user).
  final int? userId;

  /// The username of the profile to display (optional).
  final String? username;

  /// Callback for signing out (optional when viewed as a subroute).
  final VoidCallback? onSignOut;

  /// Initial profile sub-tab index (`0..4`).
  final int initialTabIndex;

  /// Callback invoked when the active profile sub-tab changes.
  final ValueChanged<int>? onSubTabChanged;

  /// Explicit flag to control floating nav bar visibility.
  final bool? showFloatingNav;

  /// Callback notifying parent navigation of profile quick-nav tab sections.
  final ValueChanged<List<QuickNavSection>>? onQuickNavChanged;

  /// Callback notifying parent shell of the contextual compose FAB widget.
  final ValueChanged<Widget?>? onComposeFabChanged;

  /// Optional test override for resolving the authenticated viewer ID.
  @visibleForTesting
  final Future<int?> Function()? fetchViewerIdOverride;

  /// Optional test override for loading a user profile.
  @visibleForTesting
  final Future<UserProfile?> Function({
    int? userId,
    String? username,
    bool forceRefresh,
  })?
  fetchProfileOverride;

  /// Creates a profile page.
  const ProfilePage({
    super.key,
    this.userId,
    this.username,
    this.onSignOut,
    this.initialTabIndex = 0,
    this.onSubTabChanged,
    this.showFloatingNav,
    this.onQuickNavChanged,
    this.onComposeFabChanged,
    this.fetchViewerIdOverride,
    this.fetchProfileOverride,
  });

  /// Creates the mutable state for [ProfilePage].
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with SingleTickerProviderStateMixin {
  final _scrollController = ScrollController();
  final GlobalKey<ProfileActivityTabState> _activityTabKey =
      GlobalKey<ProfileActivityTabState>();
  final RateLimitRetryRunner _retryRunner = RateLimitRetryRunner();
  final ProfileTabCache _tabCache = ProfileTabCache();
  late final AnimationController _contentFadeController;
  late final CurvedAnimation _contentFade;
  bool _wasShowingContent = false;

  UserProfile? _profile;
  int? _viewerId;
  SocialSegment _socialSegment = SocialSegment.following;
  bool _isLoading = true;
  bool _isSelf = false;
  bool _isFollowLoading = false;
  bool _showStickyBar = false;
  int _selectedTabIndex = 0;
  int _previousTabIndex = 0;
  int _refreshTrigger = 0;
  int _profileLoadGeneration = 0;
  String? _error;

  /// Initializes tab state, listeners, and triggers the initial profile load.
  @override
  void initState() {
    super.initState();
    _contentFadeController = AnimationController(
      vsync: this,
      duration: kAnimFast,
    );
    _contentFade = CurvedAnimation(
      parent: _contentFadeController,
      curve: kCurveEnter,
      reverseCurve: kCurveExit,
    );
    _selectedTabIndex = widget.initialTabIndex.clamp(0, 4);
    _previousTabIndex = _selectedTabIndex == 3 ? 0 : _selectedTabIndex;
    AppSettingsService.displayLanguageListenable.addListener(
      _onDisplayLanguageChanged,
    );
    _scrollController.addListener(_onScroll);
    _loadProfile();
  }

  void _onDisplayLanguageChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _showContentFade() {
    if (_wasShowingContent) return;
    _wasShowingContent = true;
    unawaited(_contentFadeController.forward(from: 0.0));
  }

  void _resetContentFade() {
    _wasShowingContent = false;
    _contentFadeController.value = 0.0;
  }

  /// Releases listeners, retry timers, and the scroll controller.
  @override
  void dispose() {
    _profileLoadGeneration++;
    AppSettingsService.displayLanguageListenable.removeListener(
      _onDisplayLanguageChanged,
    );
    _retryRunner.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _contentFade.dispose();
    _contentFadeController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final shouldShow = _scrollController.offset > 180;
    if (shouldShow != _showStickyBar) {
      setState(() => _showStickyBar = shouldShow);
    }
  }

  /// Reloads the profile when the target user or initial tab changes.
  @override
  void didUpdateWidget(ProfilePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userId != widget.userId ||
        oldWidget.username != widget.username) {
      _profileLoadGeneration++;
      _retryRunner.cancel();
      _profile = null;
      _resetContentFade();
      _tabCache.clear();
      _socialSegment = SocialSegment.following;
      _selectedTabIndex = widget.initialTabIndex.clamp(0, 4);
      _previousTabIndex = _selectedTabIndex == 3 ? 0 : _selectedTabIndex;
      _notifyComposeFab();
      _loadProfile();
    } else if (oldWidget.initialTabIndex != widget.initialTabIndex) {
      _selectedTabIndex = widget.initialTabIndex.clamp(0, 4);
      _previousTabIndex = _selectedTabIndex == 3 ? 0 : _selectedTabIndex;
      _notifyQuickNav();
    }
  }

  Future<UserProfile?> _fetchProfile({
    int? userId,
    String? username,
    bool forceRefresh = false,
    required int loadGeneration,
  }) {
    if (widget.fetchProfileOverride != null) {
      return widget.fetchProfileOverride!(
        userId: userId,
        username: username,
        forceRefresh: forceRefresh,
      );
    }
    return UserService.getUserProfile(
      userId: userId,
      username: username,
      forceRefresh: forceRefresh,
      onBackgroundUpdated: (fresh) {
        if (!mounted || loadGeneration != _profileLoadGeneration) return;
        setState(() {
          _profile = fresh;
          _isLoading = false;
          _error = null;
        });
        _showContentFade();
        _notifyQuickNav();
      },
      onBackgroundError: (error) {
        if (!mounted || loadGeneration != _profileLoadGeneration) return;
        if (error is RateLimitException) {
          AppNavigation.showRateLimitToast();
        }
      },
    );
  }

  Future<void> _loadProfile({bool forceRefresh = false}) async {
    final loadGeneration = ++_profileLoadGeneration;
    _retryRunner.cancel();

    if (_profile == null) {
      _resetContentFade();
      setState(() {
        _isLoading = true;
        _error = null;
      });
    } else {
      setState(() {
        _error = null;
      });
    }

    try {
      int? viewerId;
      UserProfile? profile;

      if (widget.userId == null && widget.username == null) {
        viewerId = widget.fetchViewerIdOverride != null
            ? await widget.fetchViewerIdOverride!()
            : (forceRefresh
                  ? (_profile?.id ??
                        await UserService.getCachedUserId() ??
                        await UserService.getUserId())
                  : await UserService.getUserId());
        if (!mounted || loadGeneration != _profileLoadGeneration) return;
        if (viewerId == null) throw Exception('Failed to load profile');
        profile = await _fetchProfile(
          userId: viewerId,
          forceRefresh: forceRefresh,
          loadGeneration: loadGeneration,
        );
        if (!mounted || loadGeneration != _profileLoadGeneration) return;
        _isSelf = true;
      } else {
        try {
          viewerId = await (widget.fetchViewerIdOverride != null
              ? widget.fetchViewerIdOverride!()
              : UserService.getUserId());
        } catch (_) {
          viewerId = await UserService.getCachedUserId();
        }
        if (!mounted || loadGeneration != _profileLoadGeneration) return;
        profile = await _fetchProfile(
          userId: widget.userId,
          username: widget.username,
          forceRefresh: forceRefresh,
          loadGeneration: loadGeneration,
        );
        if (!mounted || loadGeneration != _profileLoadGeneration) return;
        _isSelf = viewerId != null && profile != null && profile.id == viewerId;
      }

      if (profile == null) {
        throw Exception('Failed to load profile');
      }

      if (!mounted || loadGeneration != _profileLoadGeneration) return;
      setState(() {
        _profile = profile;
        _viewerId = viewerId;
        _isLoading = false;
        _error = null;
        if (forceRefresh) {
          _tabCache.clear();
          _refreshTrigger++;
        }
      });
      _showContentFade();
      _notifyQuickNav();
    } on AuthExpiredException {
      if (!mounted || loadGeneration != _profileLoadGeneration) return;
      AppNavigation.showToast(
        'Session expired. Please sign in again.',
        tone: FloatingToastTone.error,
      );
      await _handleSignOut();
    } on RateLimitException catch (e) {
      if (!mounted || loadGeneration != _profileLoadGeneration) return;
      if (_profile != null) {
        setState(() {
          _isLoading = false;
          _error = null;
        });
        _showContentFade();
        AppNavigation.showRateLimitToast();
        return;
      }
      _resetContentFade();
      setState(() {
        _isLoading = true;
        _error = null;
      });
      if (Navigator.of(context).canPop()) {
        AppNavigation.handleColdRateLimit(context);
      } else {
        AppNavigation.showDelayedLoadToast();
        _retryRunner.schedule(
          e.retryAfterSeconds,
          () => unawaited(_loadProfile(forceRefresh: forceRefresh)),
        );
      }
    } catch (_) {
      if (!mounted || loadGeneration != _profileLoadGeneration) return;
      if (_profile != null) {
        setState(() => _isLoading = false);
        _showContentFade();
        return;
      }
      _resetContentFade();
      setState(() {
        _error = 'Failed to load profile.';
        _isLoading = false;
      });
    }
  }

  Future<void> _handleToggleFollow() async {
    if (_profile == null || _isFollowLoading) return;

    final loadGeneration = _profileLoadGeneration;
    final previousProfile = _profile!;
    final targetFollowing = !previousProfile.isFollowing;
    final targetFollowersCount = targetFollowing
        ? previousProfile.followersCount + 1
        : (previousProfile.followersCount > 0
              ? previousProfile.followersCount - 1
              : 0);

    setState(() {
      _isFollowLoading = true;
      _profile = previousProfile.copyWith(
        isFollowing: targetFollowing,
        followersCount: targetFollowersCount,
      );
    });

    try {
      final serverFollowing = await UserService.toggleFollow(
        previousProfile.id,
      );
      if (!mounted || loadGeneration != _profileLoadGeneration) return;
      setState(() {
        _profile = _profile?.copyWith(isFollowing: serverFollowing);
        _isFollowLoading = false;
      });
    } on RateLimitException {
      if (!mounted || loadGeneration != _profileLoadGeneration) return;
      setState(() {
        _profile = previousProfile;
        _isFollowLoading = false;
      });
      AppNavigation.showRateLimitToast();
    } catch (e) {
      if (!mounted || loadGeneration != _profileLoadGeneration) return;
      setState(() {
        _profile = previousProfile;
        _isFollowLoading = false;
      });
      AppNavigation.showToast(
        'Failed to update follow status: $e',
        tone: FloatingToastTone.error,
      );
    }
  }

  Future<void> _handleSignOut() async {
    if (widget.onSignOut != null) {
      widget.onSignOut!();
      return;
    }
    await AppSettingsService.clearSessionForSignOut();
    if (mounted && Navigator.of(context).canPop()) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  List<QuickNavSection> _buildQuickNavSections() {
    return QuickNavSection.fromTabs(
      tabs: const [
        (icon: LucideIcons.info, label: 'Info'),
        (icon: LucideIcons.activity, label: 'Activity'),
        (icon: LucideIcons.heart, label: 'Favourites'),
        (icon: LucideIcons.users, label: 'Social'),
        (icon: LucideIcons.barChart2, label: 'Stats'),
      ],
      selectedIndex: _selectedTabIndex,
      onSelect: (index) {
        if (_selectedTabIndex != index) {
          if (_selectedTabIndex != 3) {
            _previousTabIndex = _selectedTabIndex;
          }
          setState(() => _selectedTabIndex = index);
          widget.onSubTabChanged?.call(_selectedTabIndex);
          _notifyQuickNav();
        }
      },
      scrollController: _scrollController,
    );
  }

  void _notifyQuickNav() {
    _notifyComposeFab();
    if (widget.onQuickNavChanged == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.onQuickNavChanged?.call(_buildQuickNavSections());
    });
  }

  Widget? _buildComposeFab(BuildContext context) {
    if (_selectedTabIndex != 1 ||
        _profile == null ||
        _viewerId == null ||
        (!_isSelf && !_profile!.canReceiveMessagesFromViewer)) {
      return null;
    }
    return AppFab(
      onTap: () => unawaited(_activityTabKey.currentState?.openComposer()),
      tooltip: _isSelf ? 'Create Status Post' : 'Send Message',
      child: Builder(
        builder: (context) => Icon(
          _isSelf ? LucideIcons.squarePen : LucideIcons.messageSquarePlus,
          color: textPrimary,
          size: scaledIconSize(context, 20.0),
        ),
      ),
    );
  }

  void _notifyComposeFab() {
    if (widget.onComposeFabChanged == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.onComposeFabChanged?.call(_buildComposeFab(context));
    });
  }

  void _toggleSocialSegment(SocialSegment segment) {
    if (_selectedTabIndex == 3 && _socialSegment == segment) {
      setState(() {
        _selectedTabIndex = _previousTabIndex;
      });
    } else {
      if (_selectedTabIndex != 3) {
        _previousTabIndex = _selectedTabIndex;
      }
      setState(() {
        _socialSegment = segment;
        _selectedTabIndex = 3;
      });
    }
    widget.onSubTabChanged?.call(_selectedTabIndex);
    _notifyQuickNav();
  }

  void _openMediaList(String mediaType) {
    final profile = _profile;
    if (profile == null) return;
    if (_isSelf) {
      AppNavigation.handleNavTap(context, mediaType == 'MANGA' ? 2 : 1);
      return;
    }
    AppNavigation.toUserMediaList(
      context,
      userId: profile.id,
      username: profile.name,
      mediaType: mediaType,
    );
  }

  Widget _buildActiveTabSliver(UserProfile profile) {
    return switch (_selectedTabIndex) {
      1 => ProfileActivityTab(
        key: _activityTabKey,
        userId: profile.id,
        scrollController: _scrollController,
        refreshTrigger: _refreshTrigger,
        initialPage: _tabCache.activitiesPage,
        onInitialPageLoaded: (page) => _tabCache.activitiesPage = page,
        isSelf: _isSelf,
        canCompose: _isSelf || profile.canReceiveMessagesFromViewer,
        viewerId: _viewerId,
        profileUsername: profile.name,
        onActivityUpserted: (act) {
          _tabCache.activitiesPage = _tabCache.activitiesPage?.upsertTop(act);
        },
        onActivityDeleted: (id) {
          _tabCache.activitiesPage = _tabCache.activitiesPage?.removeById(id);
        },
      ),
      2 => SliverToBoxAdapter(
        child: ProfileFavouritesTab(
          userId: profile.id,
          refreshTrigger: _refreshTrigger,
          initialFavourites: _tabCache.favourites,
          onFavouritesChanged: (favs) => _tabCache.favourites = favs,
        ),
      ),
      3 => ProfileSocialTab(
        userId: profile.id,
        viewerId: _viewerId,
        scrollController: _scrollController,
        refreshTrigger: _refreshTrigger,
        initialSegment: _socialSegment,
        initialFollowingPage: _tabCache.followingPage,
        initialFollowersPage: _tabCache.followersPage,
        onSegmentChanged: (segment) => _socialSegment = segment,
        onFollowingPageChanged: (page) => _tabCache.followingPage = page,
        onFollowersPageChanged: (page) => _tabCache.followersPage = page,
        onFollowToggle: (userId, isFollowing) {
          if (_isSelf && _profile != null) {
            final counts = SocialMathUtils.computeUpdatedFollowCounts(
              currentFollowers: _profile!.followersCount,
              currentFollowing: _profile!.followingCount,
              nowFollowing: isFollowing,
              isViewingOwnProfile: true,
            );
            setState(() {
              _profile = _profile!.copyWith(
                followingCount: counts.followingCount,
              );
            });
          }
        },
      ),
      4 => SliverToBoxAdapter(
        child: ProfileStatisticsTab(
          userId: profile.id,
          refreshTrigger: _refreshTrigger,
          initialStats: _tabCache.statistics,
          onStatsChanged: (stats) => _tabCache.statistics = stats,
        ),
      ),
      _ => SliverToBoxAdapter(
        child: ProfileInfoTab(
          profile: profile,
          onOpenAnimeList: () => _openMediaList('ANIME'),
          onOpenMangaList: () => _openMediaList('MANGA'),
          onBioUpdated: _isSelf
              ? (bio) {
                  if (!mounted || _profile == null) return;
                  _profileLoadGeneration++;
                  setState(() => _profile = _profile!.copyWith(about: bio));
                }
              : null,
        ),
      ),
    };
  }

  /// Builds the user profile page.
  @override
  Widget build(BuildContext context) {
    final canPop =
        widget.showFloatingNav ?? (ModalRoute.of(context)?.canPop ?? false);
    final profile = (!_isLoading && _error == null) ? _profile : null;
    final fallbackChild = _isLoading
        ? KeyedSubtree(
            key: const ValueKey('loading'),
            child: Skeleton.profile(),
          )
        : KeyedSubtree(
            key: const ValueKey('error'),
            child: Center(
              child: AppErrorView(
                message: _error ?? 'Failed to load profile.',
                onRetry: _loadProfile,
              ),
            ),
          );

    final showFab =
        profile != null &&
        ((!_isSelf) || (_isSelf && widget.onSignOut != null));
    final composeFab = (profile != null && canPop)
        ? _buildComposeFab(context)
        : null;
    final double navGap = scaledNavGap(context);

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (profile == null)
            AnimatedSwitcher(
              duration: kAnimFast,
              switchInCurve: kCurveEnter,
              switchOutCurve: kCurveExit,
              child: fallbackChild,
            ),
          if (profile != null)
            FadeTransition(
              opacity: _contentFade,
              child: RefreshIndicator(
                color: borderColor,
                backgroundColor: hoverBgColor,
                onRefresh: () => _loadProfile(forceRefresh: true),
                child: CustomScrollView(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: ProfileHeader(
                        profile: profile,
                        activeSocialSegment: _selectedTabIndex == 3
                            ? _socialSegment
                            : null,
                        onTapFollowing: () =>
                            _toggleSocialSegment(SocialSegment.following),
                        onTapFollowers: () =>
                            _toggleSocialSegment(SocialSegment.followers),
                      ),
                    ),
                    _buildActiveTabSliver(profile),
                    const SliverToBoxAdapter(child: SizedBox(height: 128)),
                  ],
                ),
              ),
            ),
          if (profile != null)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: ProfileStickyHeader(
                profile: profile,
                showStickyBar: _showStickyBar,
                onBack: (!_isSelf && canPop)
                    ? () => Navigator.of(context).pop()
                    : null,
              ),
            ),
          if (canPop)
            Positioned.fill(
              child: FloatingControlsDock(
                children: [
                  if (composeFab != null) ...[
                    composeFab,
                    SizedBox(height: navGap),
                  ],
                  if (showFab) ...[
                    ProfileFab(
                      isSelf: _isSelf,
                      isFollowing: profile.isFollowing,
                      isFollowLoading: _isFollowLoading,
                      onToggleFollow: _handleToggleFollow,
                      onSignOut: widget.onSignOut != null
                          ? _handleSignOut
                          : null,
                    ),
                    SizedBox(height: navGap),
                  ],
                  FloatingNav(
                    selectedIndex: -1,
                    onTap: (index) =>
                        AppNavigation.handleNavTap(context, index),
                    quickNavSections: profile != null
                        ? _buildQuickNavSections()
                        : null,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

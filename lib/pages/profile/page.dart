import 'dart:async';

import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/navigation/navigation.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../api/ffi_core.dart';
import '../../services/auth_service.dart';
import '../../services/cache/cache.dart';
import '../../services/user_service.dart';
import '../../theme/theme.dart';
import '../../utils/app_navigation.dart';
import 'tabs/activity_tab.dart';
import 'tabs/favourites_tab.dart';
import 'tabs/info_tab.dart';
import 'tabs/social_tab.dart';
import 'tabs/statistics_tab.dart';
import 'widgets/profile_fab.dart';
import 'widgets/profile_header.dart';
import 'widgets/profile_sticky_header.dart';

/// A page displaying a user profile, social stats, and activity.
class ProfilePage extends StatefulWidget {
  /// The user ID of the profile to display (optional, defaults to authenticated user).
  final int? userId;

  /// The username of the profile to display (optional).
  final String? username;

  /// Callback for signing out (optional when viewed as a subroute).
  final VoidCallback? onSignOut;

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
    this.showFloatingNav,
    this.onQuickNavChanged,
    this.onComposeFabChanged,
    this.fetchViewerIdOverride,
    this.fetchProfileOverride,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _scrollController = ScrollController();
  final GlobalKey<ProfileActivityTabState> _activityTabKey =
      GlobalKey<ProfileActivityTabState>();

  Timer? _rateLimitRetryTimer;
  UserProfile? _profile;
  UserActivityPage? _cachedActivitiesPage;
  UserFavourites? _cachedFavourites;
  SocialUserPage? _cachedFollowingPage;
  SocialUserPage? _cachedFollowersPage;
  UserStatistics? _cachedStatistics;
  int? _viewerId;
  SocialSegment _socialSegment = SocialSegment.following;
  bool _isLoading = true;
  bool _isSelf = false;
  bool _isFollowLoading = false;
  bool _showStickyBar = false;
  int _selectedTabIndex = 0;
  int _previousTabIndex = 0;
  int _refreshTrigger = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadProfile();
  }

  @override
  void dispose() {
    _rateLimitRetryTimer?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final shouldShow = _scrollController.offset > 180;
    if (shouldShow != _showStickyBar) {
      setState(() => _showStickyBar = shouldShow);
    }
  }

  @override
  void didUpdateWidget(ProfilePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userId != widget.userId ||
        oldWidget.username != widget.username) {
      _rateLimitRetryTimer?.cancel();
      _profile = null;
      _cachedActivitiesPage = null;
      _cachedFavourites = null;
      _cachedFollowingPage = null;
      _cachedFollowersPage = null;
      _cachedStatistics = null;
      _socialSegment = SocialSegment.following;
      _selectedTabIndex = 0;
      _previousTabIndex = 0;
      _notifyComposeFab();
      _loadProfile();
    }
  }

  Future<UserProfile?> _fetchProfile({
    int? userId,
    String? username,
    bool forceRefresh = false,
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
        if (!mounted) return;
        setState(() {
          _profile = fresh;
          _isLoading = false;
          _error = null;
        });
        _notifyQuickNav();
      },
      onBackgroundError: (error) {
        if (!mounted) return;
        if (error is RateLimitException) {
          AppNavigation.showRateLimitToast();
        }
      },
    );
  }

  Future<void> _loadProfile({bool forceRefresh = false}) async {
    _rateLimitRetryTimer?.cancel();
    _rateLimitRetryTimer = null;

    if (_profile == null) {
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
        viewerId = await (widget.fetchViewerIdOverride != null
            ? widget.fetchViewerIdOverride!()
            : UserService.getUserId());
        if (viewerId == null) {
          throw AuthExpiredException();
        }
        profile = await _fetchProfile(
          userId: viewerId,
          forceRefresh: forceRefresh,
        );
        _isSelf = true;
      } else {
        try {
          viewerId = await (widget.fetchViewerIdOverride != null
              ? widget.fetchViewerIdOverride!()
              : UserService.getUserId());
        } catch (_) {
          viewerId = await UserService.getCachedUserId();
        }
        profile = await _fetchProfile(
          userId: widget.userId,
          username: widget.username,
          forceRefresh: forceRefresh,
        );
        _isSelf = viewerId != null && profile != null && profile.id == viewerId;
      }

      if (profile == null) {
        throw Exception('Failed to load profile');
      }

      if (mounted) {
        setState(() {
          _profile = profile;
          _viewerId = viewerId;
          _isLoading = false;
          _error = null;
          if (forceRefresh) {
            _cachedActivitiesPage = null;
            _cachedFavourites = null;
            _cachedFollowingPage = null;
            _cachedFollowersPage = null;
            _cachedStatistics = null;
            _refreshTrigger++;
          }
        });
        _notifyQuickNav();
      }
    } on AuthExpiredException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Session expired. Please sign in again.'),
          ),
        );
        await _handleSignOut();
      }
    } on RateLimitException catch (e) {
      if (!mounted) return;
      if (_profile != null) {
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
      if (Navigator.of(context).canPop()) {
        AppNavigation.handleColdRateLimit(context);
      } else {
        AppNavigation.showDelayedLoadToast();
        final retrySeconds = e.retryAfterSeconds > 0 ? e.retryAfterSeconds : 60;
        _rateLimitRetryTimer?.cancel();
        _rateLimitRetryTimer = Timer(
          Duration(seconds: retrySeconds),
          () => _loadProfile(forceRefresh: forceRefresh),
        );
      }
    } catch (_) {
      if (!mounted) return;
      if (_profile != null) {
        setState(() => _isLoading = false);
        return;
      }
      setState(() {
        _error = 'Failed to load profile.';
        _isLoading = false;
      });
    }
  }

  Future<void> _handleToggleFollow() async {
    if (_profile == null || _isFollowLoading) return;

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
      if (mounted) {
        setState(() {
          _profile = _profile?.copyWith(isFollowing: serverFollowing);
          _isFollowLoading = false;
        });
      }
    } on RateLimitException {
      if (mounted) {
        setState(() {
          _profile = previousProfile;
          _isFollowLoading = false;
        });
        AppNavigation.showRateLimitToast();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _profile = previousProfile;
          _isFollowLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update follow status: $e')),
        );
      }
    }
  }

  Future<void> _handleSignOut() async {
    if (widget.onSignOut != null) {
      widget.onSignOut!();
      return;
    }
    await AuthService.clearToken();
    await UserService.clearCache();
    await CacheStore.instance.clearAll();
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
    if (_selectedTabIndex != 1 || _profile == null || _viewerId == null) {
      return null;
    }
    return AppFab(
      onTap: () => unawaited(_activityTabKey.currentState?.openComposer()),
      tooltip: _isSelf ? 'Create Status Post' : 'Send Message',
      child: Icon(
        _isSelf ? LucideIcons.squarePen : LucideIcons.messageSquarePlus,
        color: textPrimary,
        size: getResponsiveSize(context, 20.0),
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

  void _handleToggleFollowing() {
    if (_selectedTabIndex == 3 && _socialSegment == SocialSegment.following) {
      setState(() {
        _selectedTabIndex = _previousTabIndex;
      });
    } else {
      if (_selectedTabIndex != 3) {
        _previousTabIndex = _selectedTabIndex;
      }
      setState(() {
        _socialSegment = SocialSegment.following;
        _selectedTabIndex = 3;
      });
    }
    _notifyQuickNav();
  }

  void _handleToggleFollowers() {
    if (_selectedTabIndex == 3 && _socialSegment == SocialSegment.followers) {
      setState(() {
        _selectedTabIndex = _previousTabIndex;
      });
    } else {
      if (_selectedTabIndex != 3) {
        _previousTabIndex = _selectedTabIndex;
      }
      setState(() {
        _socialSegment = SocialSegment.followers;
        _selectedTabIndex = 3;
      });
    }
    _notifyQuickNav();
  }

  void _openAnimeList() => _openMediaList('ANIME');

  void _openMangaList() => _openMediaList('MANGA');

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
        initialPage: _cachedActivitiesPage,
        onInitialPageLoaded: (page) => _cachedActivitiesPage = page,
        isSelf: _isSelf,
        viewerId: _viewerId,
        profileUsername: profile.name,
        onActivityUpserted: (act) {
          _cachedActivitiesPage = _cachedActivitiesPage?.upsertTop(act);
        },
        onActivityDeleted: (id) {
          _cachedActivitiesPage = _cachedActivitiesPage?.removeById(id);
        },
      ),
      2 => SliverToBoxAdapter(
        child: ProfileFavouritesTab(
          userId: profile.id,
          refreshTrigger: _refreshTrigger,
          initialFavourites: _cachedFavourites,
          onFavouritesChanged: (favs) => _cachedFavourites = favs,
        ),
      ),
      3 => SliverToBoxAdapter(
        child: ProfileSocialTab(
          userId: profile.id,
          viewerId: _viewerId,
          scrollController: _scrollController,
          refreshTrigger: _refreshTrigger,
          initialSegment: _socialSegment,
          initialFollowingPage: _cachedFollowingPage,
          initialFollowersPage: _cachedFollowersPage,
          onSegmentChanged: (segment) => _socialSegment = segment,
          onFollowingPageChanged: (page) => _cachedFollowingPage = page,
          onFollowersPageChanged: (page) => _cachedFollowersPage = page,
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
      ),
      4 => SliverToBoxAdapter(
        child: ProfileStatisticsTab(
          userId: profile.id,
          refreshTrigger: _refreshTrigger,
          initialStats: _cachedStatistics,
          onStatsChanged: (stats) => _cachedStatistics = stats,
        ),
      ),
      _ => SliverToBoxAdapter(
        child: ProfileInfoTab(
          profile: profile,
          onOpenAnimeList: _openAnimeList,
          onOpenMangaList: _openMangaList,
        ),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(backgroundColor: bgColor, body: Skeleton.profile());
    }

    if (_error != null || _profile == null) {
      return Scaffold(
        backgroundColor: bgColor,
        body: Center(
          child: AppErrorView(
            message: _error ?? 'Failed to load profile.',
            onRetry: _loadProfile,
          ),
        ),
      );
    }

    final profile = _profile!;
    final canPop = widget.showFloatingNav ?? Navigator.of(context).canPop();
    final showFab = (!_isSelf) || (_isSelf && widget.onSignOut != null);
    final composeFab = canPop ? _buildComposeFab(context) : null;

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          RefreshIndicator(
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
                    onTapFollowing: _handleToggleFollowing,
                    onTapFollowers: _handleToggleFollowers,
                  ),
                ),
                _buildActiveTabSliver(profile),
                const SliverToBoxAdapter(child: SizedBox(height: 128)),
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ProfileStickyHeader(
              profile: profile,
              showStickyBar: _showStickyBar,
              onBack: canPop ? () => Navigator.of(context).pop() : null,
            ),
          ),
          if (canPop)
            Positioned(
              bottom: 24 + MediaQuery.of(context).padding.bottom,
              right: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (composeFab != null) ...[
                    composeFab,
                    const SizedBox(height: 8),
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
                    const SizedBox(height: 8),
                  ],
                  FloatingNav(
                    selectedIndex: -1,
                    onTap: (index) =>
                        AppNavigation.handleNavTap(context, index),
                    quickNavSections: _buildQuickNavSections(),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

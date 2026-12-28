import 'dart:async';

import 'package:goodanime/components/cards/cards.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../api/ffi_core.dart';
import '../../../services/floating_notification_service.dart';
import '../../../services/user_service.dart';
import '../../../theme/theme.dart';
import '../../../utils/app_navigation.dart';
import '../../../utils/paged_list_controller.dart';

/// Signature for fetching a page of social users.
typedef FetchUserSocialCallback =
    Future<SocialUserPage> Function({
      required int userId,
      required bool isFollowers,
      int page,
    });

/// Signature for toggling a user follow status.
typedef ToggleUserFollowCallback = Future<bool> Function(int userId);

/// Signature for navigating to a user profile.
typedef SocialUserTapCallback = void Function(int userId, String username);

/// Profile tab displaying a user's following and followers lists.
class ProfileSocialTab extends StatefulWidget {
  /// Target profile user ID.
  final int userId;

  /// Optional viewer user ID to hide follow actions on self.
  final int? viewerId;

  /// Optional parent scroll controller driving infinite pagination.
  final ScrollController? scrollController;

  /// Monotonic counter incremented when the parent profile refreshes.
  final int refreshTrigger;

  /// Initial active segment (defaults to following).
  final SocialSegment initialSegment;

  /// Optional cached initial following page.
  final SocialUserPage? initialFollowingPage;

  /// Optional cached initial followers page.
  final SocialUserPage? initialFollowersPage;

  /// Callback when the active segment changes.
  final ValueChanged<SocialSegment>? onSegmentChanged;

  /// Callback when the following page updates.
  final ValueChanged<SocialUserPage>? onFollowingPageChanged;

  /// Callback when the followers page updates.
  final ValueChanged<SocialUserPage>? onFollowersPageChanged;

  /// Callback when following status changes locally.
  final void Function(int userId, bool isFollowing)? onFollowToggle;

  /// Optional override for fetching social users (used in tests).
  final FetchUserSocialCallback? fetchSocial;

  /// Optional override for toggling follow status (used in tests).
  final ToggleUserFollowCallback? toggleFollow;

  /// Optional override for profile navigation.
  final SocialUserTapCallback? onOpenProfile;

  /// Creates a profile social tab.
  const ProfileSocialTab({
    super.key,
    required this.userId,
    this.viewerId,
    this.scrollController,
    this.refreshTrigger = 0,
    this.initialSegment = SocialSegment.following,
    this.initialFollowingPage,
    this.initialFollowersPage,
    this.onSegmentChanged,
    this.onFollowingPageChanged,
    this.onFollowersPageChanged,
    this.onFollowToggle,
    this.fetchSocial,
    this.toggleFollow,
    this.onOpenProfile,
  });

  /// Creates the state for [ProfileSocialTab].
  @override
  State<ProfileSocialTab> createState() => _ProfileSocialTabState();
}

class _ProfileSocialTabState extends State<ProfileSocialTab> {
  final TextEditingController _searchController = TextEditingController();
  final Map<SocialSegment, PagedListController<SocialUser>>
  _controllersBySegment = {};
  final Set<SocialSegment> _loadedSegments = {};
  final Map<SocialSegment, int> _totalBySegment = {};
  final Set<int> _togglingUserIds = {};

  late SocialSegment _selectedSegment;
  String _searchQuery = '';

  PagedListController<SocialUser> get _activeController =>
      _controllersBySegment[_selectedSegment]!;

  /// Initializes segment controllers and loads the active segment if needed.
  @override
  void initState() {
    super.initState();
    _selectedSegment = widget.initialSegment;
    widget.scrollController?.addListener(_onScroll);

    for (final segment in SocialSegment.values) {
      final initialPage = segment == SocialSegment.following
          ? widget.initialFollowingPage
          : widget.initialFollowersPage;
      final controller = PagedListController<SocialUser>(
        initialItems: initialPage?.users ?? const [],
        initialPage: initialPage?.pageInfo.currentPage ?? 1,
        initialHasNextPage: initialPage?.pageInfo.hasNextPage ?? false,
        initialIsLoading: false,
        itemKey: (u) => u.id,
      )..addListener(_onControllerChanged);
      _controllersBySegment[segment] = controller;
      if (initialPage != null) {
        _loadedSegments.add(segment);
        _totalBySegment[segment] = initialPage.total;
      }
    }

    if (!_loadedSegments.contains(_selectedSegment)) {
      _loadSegment(_selectedSegment);
    }
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  /// Updates scroll listeners and reloads data when user or refresh changes.
  @override
  void didUpdateWidget(ProfileSocialTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController != widget.scrollController) {
      oldWidget.scrollController?.removeListener(_onScroll);
      widget.scrollController?.addListener(_onScroll);
    }
    if (oldWidget.userId != widget.userId) {
      _loadedSegments.clear();
      _totalBySegment.clear();
      for (final controller in _controllersBySegment.values) {
        controller.reset();
      }
      _loadSegment(_selectedSegment);
    } else if (oldWidget.refreshTrigger != widget.refreshTrigger) {
      _loadedSegments.clear();
      _loadSegment(_selectedSegment, forceRefresh: true);
    } else if (oldWidget.initialSegment != widget.initialSegment &&
        widget.initialSegment != _selectedSegment) {
      _selectSegment(widget.initialSegment);
    }
  }

  /// Disposes segment controllers, scroll listeners, and the search controller.
  @override
  void dispose() {
    for (final controller in _controllersBySegment.values) {
      controller.removeListener(_onControllerChanged);
      controller.dispose();
    }
    widget.scrollController?.removeListener(_onScroll);
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final controller = widget.scrollController;
    if (controller == null || !controller.hasClients) return;
    if (controller.position.extentAfter < 300) {
      _loadMore();
    }
  }

  void _notifySegmentPageChanged(SocialSegment segment, SocialUserPage page) {
    if (segment == SocialSegment.following) {
      widget.onFollowingPageChanged?.call(page);
    } else {
      widget.onFollowersPageChanged?.call(page);
    }
  }

  Future<SocialUserPage> _performFetch({
    required SocialSegment segment,
    required int page,
    bool forceRefresh = false,
    int? requestToken,
  }) {
    final fetcher = widget.fetchSocial;
    if (fetcher != null) {
      return fetcher(
        userId: widget.userId,
        isFollowers: segment.isFollowers,
        page: page,
      );
    }
    final controller = _controllersBySegment[segment]!;
    return UserService.getUserSocial(
      userId: widget.userId,
      isFollowers: segment.isFollowers,
      page: page,
      forceRefresh: forceRefresh,
      onBackgroundUpdated: page == 1 && requestToken != null
          ? (fresh) {
              if (!mounted) return;
              final applied = controller.applyBackgroundUpdate(
                PagedResult(
                  items: fresh.users,
                  currentPage: fresh.pageInfo.currentPage,
                  hasNextPage: fresh.pageInfo.hasNextPage,
                ),
                requestToken: requestToken,
              );
              if (applied) {
                _loadedSegments.add(segment);
                _totalBySegment[segment] = fresh.total;
                _notifySegmentPageChanged(segment, fresh);
              }
            }
          : null,
      onBackgroundError: (error) {
        if (!mounted ||
            requestToken == null ||
            !controller.isCurrentToken(requestToken)) {
          return;
        }
        if (error is RateLimitException) {
          AppNavigation.showRateLimitToast();
        }
      },
    );
  }

  Future<bool> _performToggleFollow(int userId) {
    final toggler = widget.toggleFollow;
    if (toggler != null) {
      return toggler(userId);
    }
    return UserService.toggleFollow(userId);
  }

  void _selectSegment(SocialSegment segment) {
    if (_selectedSegment == segment) return;
    setState(() {
      _selectedSegment = segment;
    });
    widget.onSegmentChanged?.call(segment);
    if (!_loadedSegments.contains(segment)) {
      _loadSegment(segment);
    }
  }

  Future<void> _loadSegment(
    SocialSegment segment, {
    bool forceRefresh = false,
  }) {
    final controller = _controllersBySegment[segment]!;
    SocialUserPage? fetchedPage;
    return controller.loadFirstPage(
      errorFormatter: (_) => 'Failed to load ${segment.label.toLowerCase()}.',
      fetch: (token) async {
        final page = await _performFetch(
          segment: segment,
          page: 1,
          forceRefresh: forceRefresh,
          requestToken: token,
        );
        fetchedPage = page;
        return PagedResult(
          items: page.users,
          currentPage: page.pageInfo.currentPage,
          hasNextPage: page.pageInfo.hasNextPage,
        );
      },
      onSuccess: (_) {
        final page = fetchedPage;
        if (page == null) return;
        _loadedSegments.add(segment);
        _totalBySegment[segment] = page.total;
        _notifySegmentPageChanged(segment, page);
      },
    );
  }

  Future<void> _loadMore() {
    final segment = _selectedSegment;
    final controller = _controllersBySegment[segment]!;
    SocialUserPage? fetchedPage;
    return controller.loadMore(
      fetch: (nextPage, token) async {
        final page = await _performFetch(
          segment: segment,
          page: nextPage,
          requestToken: token,
        );
        fetchedPage = page;
        return PagedResult(
          items: page.users,
          currentPage: page.pageInfo.currentPage,
          hasNextPage: page.pageInfo.hasNextPage,
        );
      },
      onSuccess: (_) {
        final page = fetchedPage;
        if (page == null) return;
        _totalBySegment[segment] = page.total;
        _notifySegmentPageChanged(
          segment,
          SocialUserPage(
            pageInfo: page.pageInfo,
            total: page.total,
            users: List<SocialUser>.of(controller.items),
          ),
        );
      },
    );
  }

  Future<void> _handleToggleFollow(SocialUser user) async {
    if (_togglingUserIds.contains(user.id)) return;

    final previous = user;
    final optimistic = SocialMathUtils.applyOptimisticFollowToggle(user);

    setState(() {
      _togglingUserIds.add(user.id);
      _updateUserAcrossSegments(optimistic);
    });
    widget.onFollowToggle?.call(user.id, optimistic.isFollowing);

    try {
      final serverFollowing = await _performToggleFollow(user.id);
      if (!mounted) return;
      setState(() {
        _togglingUserIds.remove(user.id);
        _updateUserAcrossSegments(user.copyWith(isFollowing: serverFollowing));
      });
      if (serverFollowing != optimistic.isFollowing) {
        widget.onFollowToggle?.call(user.id, serverFollowing);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _togglingUserIds.remove(user.id);
        _updateUserAcrossSegments(previous);
      });
      widget.onFollowToggle?.call(user.id, previous.isFollowing);
      AppNavigation.showToast(
        'Failed to update follow status: $e',
        tone: FloatingToastTone.error,
      );
    }
  }

  void _updateUserAcrossSegments(SocialUser updated) {
    for (final seg in SocialSegment.values) {
      final controller = _controllersBySegment[seg];
      if (controller != null &&
          controller.items.any((u) => u.id == updated.id)) {
        controller.mutateItems((list) {
          final idx = list.indexWhere((u) => u.id == updated.id);
          if (idx != -1) {
            list[idx] = updated;
          }
        });
      }
    }
  }

  void _handleOpenProfile(SocialUser user) {
    if (widget.onOpenProfile != null) {
      widget.onOpenProfile!(user.id, user.name);
      return;
    }
    AppNavigation.toProfile(context, userId: user.id, username: user.name);
  }

  /// Builds the profile social tab as a sliver group.
  @override
  Widget build(BuildContext context) {
    final controller = _activeController;
    final hasNext =
        !controller.isLoading &&
        controller.error == null &&
        controller.items.isNotEmpty &&
        controller.hasNextPage &&
        _searchQuery.trim().isEmpty;

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: kPageHorizontalPadding),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                _buildSearchBar(),
                const SizedBox(height: 16),
              ],
            ),
          ),
          _buildBodySliver(),
          if (controller.isLoadingMore)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: AppLoadingIndicator(topPadding: 0),
              ),
            )
          else if (hasNext)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: OutlinedButton(
                    onPressed: _loadMore,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: textSecondary,
                      side: const BorderSide(color: cardBorderColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                    ),
                    child: Text(
                      'Load more',
                      style: TextStyle(fontSize: fontCaption(context)),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      constraints: const BoxConstraints(minHeight: 42),
      decoration: BoxDecoration(
        color: hoverBgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: cardBorderColor),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (val) => setState(() => _searchQuery = val),
        style: TextStyle(color: textPrimary, fontSize: fontBody(context)),
        cursorColor: borderColor,
        decoration: InputDecoration(
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
          hintText: 'Search ${_selectedSegment.label.toLowerCase()}...',
          hintStyle: TextStyle(color: textHint, fontSize: fontBody(context)),
          border: InputBorder.none,
          prefixIcon: const Icon(LucideIcons.search, size: 16, color: textHint),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 36,
            minHeight: 36,
          ),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(
                    LucideIcons.x,
                    size: 16,
                    color: textSecondary,
                  ),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                  splashRadius: 16,
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildBodySliver() {
    final controller = _activeController;
    if (controller.isLoading) {
      return const SliverToBoxAdapter(
        child: AppLoadingIndicator(topPadding: 48),
      );
    }

    if (controller.error != null) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 36),
          child: AppErrorView(
            message: controller.error!,
            onRetry: () => _loadSegment(_selectedSegment),
          ),
        ),
      );
    }

    final users = controller.items;
    final filtered = SocialMathUtils.filterUsersByQuery(users, _searchQuery);

    if (users.isEmpty) {
      final emptyText = _selectedSegment == SocialSegment.following
          ? 'No following yet.'
          : 'No followers yet.';
      return SliverToBoxAdapter(
        child: AppEmptyState(icon: LucideIcons.userX, message: emptyText),
      );
    }

    if (filtered.isEmpty && _searchQuery.trim().isNotEmpty) {
      return const SliverToBoxAdapter(
        child: AppEmptyState(
          icon: LucideIcons.search,
          message: 'No users match your search.',
        ),
      );
    }

    return SliverList.separated(
      itemCount: filtered.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) => _buildUserCard(filtered[index]),
    );
  }

  Widget _buildUserCard(SocialUser user) {
    final isSelf = widget.viewerId != null && user.id == widget.viewerId;
    final isToggling = _togglingUserIds.contains(user.id);

    return SocialUserCard(
      user: user,
      isSelf: isSelf,
      isToggling: isToggling,
      onTap: () => _handleOpenProfile(user),
      onToggleFollow: () => _handleToggleFollow(user),
    );
  }
}

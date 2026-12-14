import 'dart:async';
import 'dart:math' as math;

import 'package:goodanime/components/cards/cards.dart';
import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../api/ffi_core.dart';
import '../../../services/app_settings_service.dart';
import '../../../services/user_service.dart';
import '../../../theme/theme.dart';
import '../../../utils/app_navigation.dart';
import '../../../utils/app_options.dart';
import '../../../utils/paged_list_controller.dart';
import '../../../utils/utils.dart';

/// Signature for fetching initial or single-category paginated favourites.
typedef FetchUserFavouritesCallback =
    Future<UserFavourites> Function({
      required int userId,
      FavouriteCategory? category,
      int page,
    });

/// Profile tab displaying a user's favourited anime, manga, characters, staff, and studios.
class ProfileFavouritesTab extends StatefulWidget {
  /// Target profile user ID.
  final int userId;

  /// Monotonic counter incremented when the parent profile refreshes.
  final int refreshTrigger;

  /// Optional cached favourites state from parent profile page.
  final UserFavourites? initialFavourites;

  /// Callback invoked whenever favourites load or paginate.
  final ValueChanged<UserFavourites>? onFavouritesChanged;

  /// Optional override for fetching favourites (used in tests).
  final FetchUserFavouritesCallback? fetchFavourites;

  /// Optional override for media card navigation.
  final ValueChanged<int>? onOpenMedia;

  /// Optional override for character card navigation.
  final ValueChanged<Character>? onOpenCharacter;

  /// Optional override for staff card navigation.
  final ValueChanged<Staff>? onOpenStaff;

  /// Optional override for studio card navigation.
  final ValueChanged<int>? onOpenStudio;

  /// Creates a profile favourites tab.
  const ProfileFavouritesTab({
    super.key,
    required this.userId,
    this.refreshTrigger = 0,
    this.initialFavourites,
    this.onFavouritesChanged,
    this.fetchFavourites,
    this.onOpenMedia,
    this.onOpenCharacter,
    this.onOpenStaff,
    this.onOpenStudio,
  });

  @override
  State<ProfileFavouritesTab> createState() => _ProfileFavouritesTabState();
}

class _ProfileFavouritesTabState extends State<ProfileFavouritesTab> {
  final Set<FavouriteCategory> _loadingCategories = {};
  final RateLimitRetryRunner _retryRunner = RateLimitRetryRunner();

  UserFavourites _favourites = const UserFavourites();
  bool _hasLoadedData = false;
  bool _isLoading = true;
  int _requestToken = 0;
  String? _error;

  Future<UserFavourites> _performFetch({
    FavouriteCategory? category,
    int page = 1,
    bool forceRefresh = false,
    int? requestToken,
  }) {
    if (widget.fetchFavourites != null) {
      return widget.fetchFavourites!(
        userId: widget.userId,
        category: category,
        page: page,
      );
    }
    return UserService.getUserFavourites(
      userId: widget.userId,
      category: category,
      page: page,
      forceRefresh: forceRefresh,
      onBackgroundUpdated: category == null && page == 1
          ? (fresh) {
              if (!mounted || requestToken != _requestToken) return;
              setState(() {
                _favourites = fresh;
                _hasLoadedData = true;
                _isLoading = false;
                _error = null;
              });
              widget.onFavouritesChanged?.call(fresh);
            }
          : null,
      onBackgroundError: (error) {
        if (!mounted || requestToken != _requestToken) return;
        if (error is RateLimitException) {
          AppNavigation.showRateLimitToast();
        }
      },
    );
  }

  @override
  void initState() {
    super.initState();
    AppSettingsService.displayAdultContent.addListener(
      _onDisplayAdultContentChanged,
    );
    if (widget.initialFavourites != null) {
      _favourites = widget.initialFavourites!;
      _hasLoadedData = true;
      _isLoading = false;
    } else {
      _loadInitial();
    }
  }

  void _onDisplayAdultContentChanged() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(ProfileFavouritesTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userId != widget.userId) {
      _retryRunner.cancel();
      _favourites = const UserFavourites();
      _hasLoadedData = false;
      _loadInitial();
    } else if (oldWidget.refreshTrigger != widget.refreshTrigger) {
      _loadInitial(forceRefresh: true);
    }
  }

  @override
  void dispose() {
    AppSettingsService.displayAdultContent.removeListener(
      _onDisplayAdultContentChanged,
    );
    _retryRunner.dispose();
    super.dispose();
  }

  PagedFavourites<MediaMin> _filterMediaSlice(PagedFavourites<MediaMin> slice) {
    final filtered = slice.items.where((m) => !m.isAdult).toList();
    if (filtered.length == slice.items.length) return slice;
    final removedCount = slice.items.length - filtered.length;
    final nextTotal = slice.total > removedCount
        ? slice.total - removedCount
        : filtered.length;
    return PagedFavourites<MediaMin>(
      items: filtered,
      hasNextPage: slice.hasNextPage,
      currentPage: slice.currentPage,
      total: nextTotal,
    );
  }

  UserFavourites get _visibleFavourites {
    if (AppSettingsService.displayAdultContent.value) {
      return _favourites;
    }
    return _favourites.copyWith(
      anime: _filterMediaSlice(_favourites.anime),
      manga: _filterMediaSlice(_favourites.manga),
    );
  }

  Future<void> _loadInitial({bool forceRefresh = false}) async {
    _retryRunner.cancel();
    final token = ++_requestToken;
    setState(() {
      _isLoading = !_hasLoadedData;
      _error = null;
      _loadingCategories.clear();
    });

    try {
      final loaded = await _performFetch(
        forceRefresh: forceRefresh,
        requestToken: token,
      );
      if (!mounted || token != _requestToken) return;
      setState(() {
        _favourites = loaded;
        _hasLoadedData = true;
        _isLoading = false;
      });
      widget.onFavouritesChanged?.call(loaded);
    } on RateLimitException catch (e) {
      if (!mounted || token != _requestToken) return;
      if (_hasLoadedData) {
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
      AppNavigation.showDelayedLoadToast();
      _retryRunner.schedule(
        e.retryAfterSeconds,
        () => unawaited(_loadInitial(forceRefresh: forceRefresh)),
      );
    } catch (_) {
      if (!mounted || token != _requestToken) return;
      if (_hasLoadedData) {
        setState(() => _isLoading = false);
        return;
      }
      setState(() {
        _error = 'Failed to load favourites.';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMoreCategory(FavouriteCategory category) async {
    if (_isLoading ||
        _loadingCategories.contains(category) ||
        !_favourites.hasNextPageFor(category)) {
      return;
    }

    final token = _requestToken;
    final nextPage = _favourites.currentPageFor(category) + 1;
    setState(() => _loadingCategories.add(category));

    try {
      final incoming = await _performFetch(
        category: category,
        page: nextPage,
        requestToken: token,
      );
      if (!mounted || token != _requestToken) return;
      final updated = _favourites.mergeCategoryPage(category, incoming);
      setState(() {
        _favourites = updated;
        _loadingCategories.remove(category);
      });
      widget.onFavouritesChanged?.call(updated);
    } on RateLimitException {
      if (!mounted || token != _requestToken) return;
      setState(() => _loadingCategories.remove(category));
      AppNavigation.showRateLimitToast();
    } catch (_) {
      if (!mounted || token != _requestToken) return;
      setState(() => _loadingCategories.remove(category));
    }
  }

  double _mediaRowHeight(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final titleHeight = scaler.scale(18) * 1.25 * 2;
    final nativeHeight = scaler.scale(15) * 1.25;
    final subHeight = scaler.scale(12) * 1.25;
    return (titleHeight + nativeHeight + subHeight + 28).clamp(110.0, 168.0);
  }

  double _cardWidth(double availableWidth, {required bool hasMultiCols}) {
    if (availableWidth <= 0) return 280.0;
    if (!hasMultiCols) {
      return math.min(availableWidth, 320.0);
    }
    return math.min(
      availableWidth,
      (availableWidth * 0.85).clamp(240.0, 320.0),
    );
  }

  double _entityRowHeight(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final titleHeight = scaler.scale(fontTitle(context)) * 1.25 * 2;
    final nativeHeight = scaler.scale(fontMedium(context)) * 1.25;
    final subHeight = scaler.scale(fontSmall(context)) * 1.25;
    return (titleHeight + nativeHeight + subHeight + 28).clamp(88.0, 156.0);
  }

  double _studioRowHeight(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final nameHeight = scaler.scale(fontBody(context)) * 1.25 * 2;
    return (nameHeight + 24).clamp(52.0, 96.0);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = screenWidth < 360 ? 14.0 : 20.0;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoading) {
      return const AppLoadingIndicator(topPadding: 48);
    }

    if (_error != null) {
      return AppErrorView(
        message: _error!,
        topPadding: 36,
        onRetry: _loadInitial,
      );
    }

    final visible = _visibleFavourites;
    final categories = visible.nonEmptyCategories;
    if (categories.isEmpty) {
      return AppEmptyState(
        icon: LucideIcons.heart,
        iconSize: getResponsiveSize(context, 40),
        message: 'No favourites added yet.',
        fontSize: fontBody(context),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < categories.length; i++)
          _buildCategorySection(
            context,
            favourites: visible,
            category: categories[i],
            isFirst: i == 0,
          ),
      ],
    );
  }

  Widget _buildCategorySection(
    BuildContext context, {
    required UserFavourites favourites,
    required FavouriteCategory category,
    required bool isFirst,
  }) {
    final total = favourites.totalFor(category);
    return Section(
      title: category.label,
      topSpacing: isFirst ? 4 : getResponsiveSize(context, 24),
      innerSpacing: getResponsiveSize(context, 10),
      trailing: total > 0 ? _buildCountBadge(context, total) : null,
      children: [
        switch (category) {
          FavouriteCategory.anime => _buildPagedCarousel<MediaMin>(
            context,
            category: category,
            slice: favourites.anime,
            rowHeight: _mediaRowHeight(context),
            itemBuilder: (media) => _buildMediaFavouriteCard(context, media),
          ),
          FavouriteCategory.manga => _buildPagedCarousel<MediaMin>(
            context,
            category: category,
            slice: favourites.manga,
            rowHeight: _mediaRowHeight(context),
            itemBuilder: (media) => _buildMediaFavouriteCard(context, media),
          ),
          FavouriteCategory.characters => _buildPagedCarousel<Character>(
            context,
            category: FavouriteCategory.characters,
            slice: favourites.characters,
            rowHeight: _entityRowHeight(context),
            itemBuilder: (character) {
              final favCount = character.favourites ?? 0;
              final subtitle = favCount > 0
                  ? '${StringUtils.formatCompactNumber(favCount)} favourites'
                  : '';

              return EntityCard(
                imageUrl:
                    character.image?.large ?? character.image?.medium ?? '',
                name: character.name?.displayName ?? 'Unknown',
                nativeName: character.name?.secondaryName,
                subtitle: subtitle,
                onTap: () {
                  if ((character.id ?? 0) <= 0) return;
                  if (widget.onOpenCharacter != null) {
                    widget.onOpenCharacter!(character);
                  } else {
                    AppNavigation.toCharacter(
                      context,
                      character: character.toMin(),
                    );
                  }
                },
              );
            },
          ),
          FavouriteCategory.staff => _buildPagedCarousel<Staff>(
            context,
            category: FavouriteCategory.staff,
            slice: favourites.staff,
            rowHeight: _entityRowHeight(context),
            itemBuilder: (staff) {
              final favCount = staff.favourites ?? 0;
              final subtitle = staff.primaryOccupations.isNotEmpty
                  ? staff.primaryOccupations.join(', ')
                  : (favCount > 0
                        ? '${StringUtils.formatCompactNumber(favCount)} favourites'
                        : '');

              return EntityCard(
                imageUrl: staff.image?.large ?? staff.image?.medium ?? '',
                name: staff.name?.displayName ?? 'Unknown',
                nativeName: staff.name?.secondaryName,
                subtitle: subtitle,
                onTap: () {
                  if (staff.id <= 0) return;
                  if (widget.onOpenStaff != null) {
                    widget.onOpenStaff!(staff);
                  } else {
                    AppNavigation.toStaff(context, staff.toMin());
                  }
                },
              );
            },
          ),
          FavouriteCategory.studios => _buildPagedCarousel<Studio>(
            context,
            category: FavouriteCategory.studios,
            slice: favourites.studios,
            rowHeight: _studioRowHeight(context),
            loadingTailWidth: 64,
            itemBuilder: (studio) => StudioCard(
              studio: studio,
              compact: true,
              onTap: () {
                if (studio.id <= 0) return;
                if (widget.onOpenStudio != null) {
                  widget.onOpenStudio!(studio.id);
                } else {
                  AppNavigation.toStudio(context, studio.id);
                }
              },
            ),
          ),
        },
      ],
    );
  }

  Widget _buildCountBadge(BuildContext context, int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: hoverBgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cardBorderColor),
      ),
      child: Text(
        StringUtils.formatCompactNumber(count),
        style: TextStyle(
          color: textSecondary,
          fontSize: fontMini(context),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildMediaFavouriteCard(BuildContext context, MediaMin media) {
    return RelationCard.fromMedia(
      media: media,
      trailing: media.averageScore > 0
          ? ScoreBadge.fromAverageScore(media.averageScore)
          : null,
      onTap: () {
        if (media.id <= 0) return;
        if (widget.onOpenMedia != null) {
          widget.onOpenMedia!(media.id);
        } else {
          AppNavigation.toMedia(context, media.id);
        }
      },
      onLongPress: media.id > 0
          ? () => unawaited(showMediaOptionsForMedia(context, media))
          : null,
    );
  }

  Widget _buildPagedCarousel<T>(
    BuildContext context, {
    required FavouriteCategory category,
    required PagedFavourites<T> slice,
    required double rowHeight,
    required Widget Function(T item) itemBuilder,
    double loadingTailWidth = 80,
  }) {
    final isLoadingMore = _loadingCategories.contains(category);
    final items = slice.items;
    final crossAxisCount = items.length == 1 ? 1 : 2;
    final spacing = getResponsiveSize(context, 12);
    final carouselHeight = crossAxisCount == 1
        ? rowHeight
        : rowHeight * 2 + spacing;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = _cardWidth(
          constraints.maxWidth,
          hasMultiCols: items.length > crossAxisCount,
        );

        return SizedBox(
          height: carouselHeight,
          child: PagedScrollListener(
            axis: Axis.horizontal,
            threshold: 200,
            hasMore: slice.hasNextPage,
            isLoading: isLoadingMore,
            onLoadMore: () => _loadMoreCategory(category),
            child: GridView.builder(
              key: ValueKey('favourites_${category.apiKey}'),
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.zero,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                childAspectRatio: rowHeight / cardWidth,
                crossAxisSpacing: spacing,
                mainAxisSpacing: spacing,
              ),
              itemCount: items.length + (isLoadingMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == items.length) {
                  return SizedBox(
                    width: loadingTailWidth,
                    child: const Center(
                      child: AppLoadingIndicator(topPadding: 0),
                    ),
                  );
                }
                return itemBuilder(items[index]);
              },
            ),
          ),
        );
      },
    );
  }
}

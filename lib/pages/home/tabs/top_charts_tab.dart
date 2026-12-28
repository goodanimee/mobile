import 'dart:async';

import 'package:goodanime/components/cards/cards.dart';
import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/models/discovery/discovery.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../api/ffi_core.dart';
import '../../../proto/api.pb.dart';
import '../../../services/app_settings_service.dart';
import '../../../services/search_service.dart';
import '../../../theme/theme.dart';
import '../../../utils/app_navigation.dart';
import '../../../utils/app_options.dart';
import '../../../utils/paged_list_controller.dart';

/// Top Charts tab ranking top-scored Anime and Manga with format/period filters.
class TopChartsTab extends StatefulWidget {
  /// Optional test override for fetching paginated chart entries.
  @visibleForTesting
  final Future<SearchResult> Function(FetchMediaSearchRequest request)?
  fetchPage;

  /// Creates the Top Charts tab.
  const TopChartsTab({super.key, this.fetchPage});

  /// Creates the mutable state for [TopChartsTab].
  @override
  State<TopChartsTab> createState() => _TopChartsTabState();
}

class _TopChartsTabState extends State<TopChartsTab>
    with SingleTickerProviderStateMixin {
  late final PagedListController<MediaMin> _controller;
  late final AnimationController _optionsController;
  late final Animation<double> _optionsAnimation;

  TopChartsFilter _filter = const TopChartsFilter();
  bool _showMoreOptions = false;
  bool _lastEffectiveAdultDiscover = false;

  @override
  void initState() {
    super.initState();
    _lastEffectiveAdultDiscover =
        AppSettingsService.effectiveIncludeAdultInDiscover;
    _controller = PagedListController<MediaMin>(itemKey: (m) => m.id)
      ..addListener(_onControllerChanged);
    _optionsController = AnimationController(
      vsync: this,
      duration: kAnimStandard,
    );
    _optionsAnimation = CurvedAnimation(
      parent: _optionsController,
      curve: kCurveEnter,
      reverseCurve: kCurveExit,
    );
    AppSettingsService.titleLanguage.addListener(_onTitleLanguageChanged);
    AppSettingsService.adultDiscoverListenable.addListener(
      _onAdultDiscoverChanged,
    );
    unawaited(_loadFirstPage());
  }

  void _onTitleLanguageChanged() {
    if (mounted) setState(() {});
  }

  void _onAdultDiscoverChanged() {
    if (!mounted) return;
    final next = AppSettingsService.effectiveIncludeAdultInDiscover;
    if (next == _lastEffectiveAdultDiscover) return;
    _lastEffectiveAdultDiscover = next;
    unawaited(_loadFirstPage(clearBeforeLoad: true));
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    AppSettingsService.titleLanguage.removeListener(_onTitleLanguageChanged);
    AppSettingsService.adultDiscoverListenable.removeListener(
      _onAdultDiscoverChanged,
    );
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    _optionsController.dispose();
    super.dispose();
  }

  Future<PagedResult<MediaMin>> _performFetch({
    required int page,
    required TopChartsFilter activeFilter,
    required bool forceRefresh,
    required int requestToken,
  }) async {
    final request = activeFilter.toSearchRequest(
      page: page,
      allowAdult: AppSettingsService.effectiveIncludeAdultInDiscover,
    );
    final fetcher = widget.fetchPage;
    final result = fetcher != null
        ? await fetcher(request)
        : await SearchService.searchMedia(
            request,
            forceRefresh: forceRefresh,
            onBackgroundUpdated: page == 1
                ? (fresh) {
                    if (!mounted || _filter != activeFilter) return;
                    _controller.applyBackgroundUpdate(
                      PagedResult(
                        items: fresh.media,
                        currentPage: fresh.pageInfo.currentPage,
                        hasNextPage: fresh.pageInfo.hasNextPage,
                      ),
                      requestToken: requestToken,
                    );
                  }
                : null,
            onBackgroundError: (error) {
              if (!mounted || !_controller.isCurrentToken(requestToken)) return;
              if (error is RateLimitException) {
                AppNavigation.showRateLimitToast();
              }
            },
          );
    return PagedResult(
      items: result.media,
      currentPage: result.pageInfo.currentPage,
      hasNextPage: result.pageInfo.hasNextPage,
    );
  }

  Future<void> _loadFirstPage({
    bool forceRefresh = false,
    bool clearBeforeLoad = false,
  }) {
    final activeFilter = _filter;
    return _controller.loadFirstPage(
      clearBeforeLoad: clearBeforeLoad,
      fetch: (token) => _performFetch(
        page: 1,
        activeFilter: activeFilter,
        forceRefresh: forceRefresh,
        requestToken: token,
      ),
    );
  }

  Future<void> _loadNextPage() {
    final activeFilter = _filter;
    return _controller.loadMore(
      fetch: (nextPage, token) => _performFetch(
        page: nextPage,
        activeFilter: activeFilter,
        forceRefresh: false,
        requestToken: token,
      ),
    );
  }

  void _updateFilter(TopChartsFilter next) {
    if (_filter == next) return;
    setState(() => _filter = next);
    unawaited(_loadFirstPage(clearBeforeLoad: true));
  }

  void _toggleMoreOptions() {
    setState(() => _showMoreOptions = !_showMoreOptions);
    if (_showMoreOptions) {
      unawaited(_optionsController.forward());
    } else {
      unawaited(_optionsController.reverse());
    }
  }

  Color _rankColor(int rank) {
    return switch (rank) {
      1 => rankGold,
      2 => rankSilver,
      3 => rankBronze,
      _ => textMuted,
    };
  }

  /// Builds the Top Charts tab.
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(context),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => _loadFirstPage(forceRefresh: true),
            color: paletteBlue,
            backgroundColor: hoverBgColor,
            child: PagedScrollListener(
              hasMore: _controller.hasNextPage && !_controller.isLoading,
              isLoading: _controller.isLoadingMore,
              onLoadMore: _loadNextPage,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      kPageHorizontalPadding,
                      12,
                      kPageHorizontalPadding,
                      10,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: _buildFiltersSection(context),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      kPageHorizontalPadding,
                      0,
                      kPageHorizontalPadding,
                      120,
                    ),
                    sliver: _buildChartResults(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      decoration: const BoxDecoration(
        color: bgColor,
        border: Border(bottom: BorderSide(color: cardBorderColor)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              _filter.subheading,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: textPrimary,
                fontSize: fontTitle(context),
                fontWeight: FontWeight.bold,
                height: 1.1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  ButtonStyle _actionButtonStyle(
    EdgeInsetsGeometry padding, {
    AlignmentGeometry? alignment,
  }) {
    return TextButton.styleFrom(
      padding: padding,
      minimumSize: const Size(0, 44),
      tapTargetSize: MaterialTapTargetSize.padded,
      alignment: alignment,
    );
  }

  Widget _buildFiltersSection(BuildContext context) {
    final formats = TopChartsFormat.forMediaType(_filter.mediaType);
    final periods = TopChartsTimePeriod.forMediaType(_filter.mediaType);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (var i = 0; i < TopChartsMediaType.values.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              _buildTypePill(context, TopChartsMediaType.values[i]),
            ],
          ],
        ),
        SizeTransition(
          sizeFactor: _optionsAnimation,
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Format',
                    style: TextStyle(
                      color: textSecondary,
                      fontSize: fontSmall(context),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildOptionChip(
                        context,
                        label: 'All',
                        isSelected: _filter.format == null,
                        onTap: () => _updateFilter(_filter.withFormat(null)),
                      ),
                      for (final fmt in formats)
                        _buildOptionChip(
                          context,
                          label: fmt.label,
                          isSelected: _filter.format == fmt,
                          onTap: () => _updateFilter(_filter.withFormat(fmt)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Time Period',
                    style: TextStyle(
                      color: textSecondary,
                      fontSize: fontSmall(context),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final period in periods)
                        _buildOptionChip(
                          context,
                          label: period.label,
                          isSelected: _filter.timePeriod == period,
                          onTap: () =>
                              _updateFilter(_filter.withTimePeriod(period)),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            TextButton(
              onPressed: _toggleMoreOptions,
              style: _actionButtonStyle(
                const EdgeInsets.fromLTRB(0, 10, 12, 10),
                alignment: Alignment.centerLeft,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _showMoreOptions
                        ? 'Hide More Options'
                        : 'Show More Options',
                    style: TextStyle(
                      color: textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: fontSmall(context),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    _showMoreOptions
                        ? LucideIcons.chevronUp
                        : LucideIcons.chevronDown,
                    color: textPrimary,
                    size: getResponsiveSize(context, 16),
                  ),
                ],
              ),
            ),
            if (_filter.hasActiveFilters) ...[
              const SizedBox(width: 8),
              TextButton(
                onPressed: () => _updateFilter(_filter.reset()),
                style: _actionButtonStyle(
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
                child: Text(
                  'Reset',
                  style: TextStyle(
                    color: paletteRed,
                    fontWeight: FontWeight.bold,
                    fontSize: fontSmall(context),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildTypePill(BuildContext context, TopChartsMediaType type) {
    final isSelected = _filter.mediaType == type;
    return GestureDetector(
      onTap: () {
        if (!isSelected) {
          _updateFilter(_filter.withMediaType(type));
        }
      },
      child: Container(
        height: getResponsiveSize(context, 32),
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(
          horizontal: getResponsiveSize(context, 16),
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? borderColor.withValues(alpha: 0.15)
              : transparentColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? borderColor : cardBorderColor),
        ),
        child: Text(
          type.label,
          style: TextStyle(
            color: isSelected ? textPrimary : textMuted,
            fontSize: fontSmall(context),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildOptionChip(
    BuildContext context, {
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return AppFilterChip(
      label: label,
      selected: isSelected,
      onTap: onTap,
      selectedBackgroundColor: borderColor.withValues(alpha: 0.15),
      unselectedBackgroundColor: transparentColor,
    );
  }

  Widget _buildChartResults(BuildContext context) {
    final entries = _controller.items;

    if (_controller.isLoading && entries.isEmpty) {
      return SliverToBoxAdapter(child: Skeleton.list(padding: EdgeInsets.zero));
    }

    if (_controller.error != null && entries.isEmpty) {
      return SliverToBoxAdapter(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: AppErrorView(
              message: _controller.error!,
              onRetry: () => unawaited(_loadFirstPage(forceRefresh: true)),
            ),
          ),
        ),
      );
    }

    if (entries.isEmpty) {
      return SliverToBoxAdapter(
        child: AppEmptyState(
          message: 'No chart entries found',
          padding: const EdgeInsets.symmetric(vertical: 40),
          fontSize: fontBody(context),
        ),
      );
    }

    final itemCount = entries.length + (_controller.isLoadingMore ? 1 : 0);
    return SliverList.builder(
      itemCount: itemCount,
      itemBuilder: (context, index) {
        if (index >= entries.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: AppLoadingIndicator(topPadding: 0),
          );
        }
        return _buildChartCard(context, entries[index], index);
      },
    );
  }

  Widget _buildChartCard(BuildContext context, MediaMin media, int index) {
    final rank = index + 1;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: kHorizontalCardVerticalGap),
      child: SizedBox(
        height: RelationCard.preferredHeight(context),
        child: RelationCard.fromMedia(
          media: media,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '#$rank',
                style: TextStyle(
                  color: _rankColor(rank),
                  fontSize: fontSizeCaption,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (media.averageScore > 0) ...[
                const SizedBox(width: 8),
                ScoreBadge.fromAverageScore(media.averageScore),
              ],
            ],
          ),
          onTap: () => AppNavigation.toMedia(context, media.id),
          onLongPress: () =>
              unawaited(showMediaOptionsForMedia(context, media)),
        ),
      ),
    );
  }
}

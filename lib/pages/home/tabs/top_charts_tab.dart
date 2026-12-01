import 'dart:async';

import 'package:goodanime/components/cards/cards.dart';
import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/models/discovery/discovery.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../api/ffi_core.dart';
import '../../../proto/api.pb.dart';
import '../../../services/search_service.dart';
import '../../../theme/theme.dart';
import '../../../utils/app_navigation.dart';
import '../../../utils/app_options.dart';
import '../../../utils/utils.dart';

/// Top Charts tab ranking top-scored Anime and Manga with format/period filters.
class TopChartsTab extends StatefulWidget {
  /// Optional test override for fetching paginated chart entries.
  @visibleForTesting
  final Future<SearchResult> Function(FetchMediaSearchRequest request)?
  fetchPage;

  /// Creates the Top Charts tab.
  const TopChartsTab({super.key, this.fetchPage});

  @override
  State<TopChartsTab> createState() => _TopChartsTabState();
}

class _TopChartsTabState extends State<TopChartsTab>
    with SingleTickerProviderStateMixin {
  final List<MediaMin> _entries = <MediaMin>[];

  late final AnimationController _optionsController;
  late final Animation<double> _optionsAnimation;

  Timer? _rateLimitRetryTimer;
  TopChartsFilter _filter = const TopChartsFilter();
  bool _showMoreOptions = false;
  int _currentPage = 1;
  bool _hasNextPage = false;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  int _requestToken = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _optionsController = AnimationController(
      vsync: this,
      duration: kAnimStandard,
    );
    _optionsAnimation = CurvedAnimation(
      parent: _optionsController,
      curve: kCurveEnter,
      reverseCurve: kCurveExit,
    );
    unawaited(_loadFirstPage());
  }

  @override
  void dispose() {
    _rateLimitRetryTimer?.cancel();
    _optionsController.dispose();
    super.dispose();
  }

  Future<SearchResult> _performFetch({
    required int page,
    required TopChartsFilter activeFilter,
    required bool forceRefresh,
    required int requestToken,
  }) {
    final request = activeFilter.toSearchRequest(page: page);
    final fetcher = widget.fetchPage;
    if (fetcher != null) {
      return fetcher(request);
    }

    return SearchService.searchMedia(
      request,
      forceRefresh: forceRefresh,
      onBackgroundUpdated: page == 1
          ? (fresh) {
              if (!mounted ||
                  requestToken != _requestToken ||
                  _filter != activeFilter) {
                return;
              }
              setState(() {
                _entries
                  ..clear()
                  ..addAll(fresh.media);
                _currentPage = fresh.pageInfo.currentPage > 0
                    ? fresh.pageInfo.currentPage
                    : 1;
                _hasNextPage = fresh.pageInfo.hasNextPage;
                _isLoading = false;
                _error = null;
              });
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

  Future<void> _loadFirstPage({bool forceRefresh = false}) async {
    _rateLimitRetryTimer?.cancel();
    _rateLimitRetryTimer = null;
    final token = ++_requestToken;
    final activeFilter = _filter;

    setState(() {
      _isLoading = _entries.isEmpty;
      _isLoadingMore = false;
      _error = null;
    });

    try {
      final result = await _performFetch(
        page: 1,
        activeFilter: activeFilter,
        forceRefresh: forceRefresh,
        requestToken: token,
      );
      if (!mounted || token != _requestToken) return;
      setState(() {
        _entries
          ..clear()
          ..addAll(result.media);
        _currentPage = result.pageInfo.currentPage > 0
            ? result.pageInfo.currentPage
            : 1;
        _hasNextPage = result.pageInfo.hasNextPage;
        _isLoading = false;
        _error = null;
      });
    } on RateLimitException catch (e) {
      if (!mounted || token != _requestToken) return;
      if (_entries.isNotEmpty) {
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
      final delaySeconds = e.retryAfterSeconds > 0 ? e.retryAfterSeconds : 60;
      _rateLimitRetryTimer?.cancel();
      _rateLimitRetryTimer = Timer(
        Duration(seconds: delaySeconds),
        () => unawaited(_loadFirstPage(forceRefresh: forceRefresh)),
      );
    } catch (e) {
      if (!mounted || token != _requestToken) return;
      if (_entries.isNotEmpty) {
        setState(() => _isLoading = false);
        return;
      }
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _loadNextPage() async {
    if (_isLoading || _isLoadingMore || !_hasNextPage) return;
    final token = _requestToken;
    final activeFilter = _filter;
    setState(() => _isLoadingMore = true);

    try {
      final nextPageNum = _currentPage + 1;
      final result = await _performFetch(
        page: nextPageNum,
        activeFilter: activeFilter,
        forceRefresh: false,
        requestToken: token,
      );
      if (!mounted || token != _requestToken) return;
      final existingIds = _entries.map((m) => m.id).toSet();
      final newEntries = result.media
          .where((m) => existingIds.add(m.id))
          .toList();
      setState(() {
        _entries.addAll(newEntries);
        _currentPage = result.pageInfo.currentPage > 0
            ? result.pageInfo.currentPage
            : nextPageNum;
        _hasNextPage = result.pageInfo.hasNextPage;
        _isLoadingMore = false;
      });
    } on RateLimitException {
      if (!mounted || token != _requestToken) return;
      setState(() => _isLoadingMore = false);
      AppNavigation.showRateLimitToast();
    } catch (_) {
      if (!mounted || token != _requestToken) return;
      setState(() => _isLoadingMore = false);
    }
  }

  void _updateFilter(TopChartsFilter next) {
    if (_filter == next) return;
    setState(() {
      _filter = next;
      _entries.clear();
      _currentPage = 1;
      _hasNextPage = false;
    });
    unawaited(_loadFirstPage());
  }

  void _toggleMoreOptions() {
    setState(() => _showMoreOptions = !_showMoreOptions);
    if (_showMoreOptions) {
      unawaited(_optionsController.forward());
    } else {
      unawaited(_optionsController.reverse());
    }
  }

  String _resolveTitle(MediaMin media) {
    if (media.title.userPreferred.isNotEmpty) return media.title.userPreferred;
    if (media.title.romaji.isNotEmpty) return media.title.romaji;
    if (media.title.english.isNotEmpty) return media.title.english;
    return 'Unknown';
  }

  String _buildSubtitle(MediaMin media) {
    var subtitle = media.format.replaceAll('_', ' ');
    if (media.type == 'ANIME' && media.episodes > 0) {
      subtitle +=
          ' \u00B7 ${media.episodes} ${StringUtils.pluralize(media.episodes, 'Episode', 'Episodes')}';
    } else if (media.type == 'MANGA' && media.chapters > 0) {
      subtitle +=
          ' \u00B7 ${media.chapters} ${StringUtils.pluralize(media.chapters, 'Chapter', 'Chapters')}';
    }
    return subtitle;
  }

  Color _rankColor(int rank) {
    return switch (rank) {
      1 => const Color(0xFFFACC15),
      2 => const Color(0xFFE2E8F0),
      3 => const Color(0xFFFB923C),
      _ => textMuted,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => _loadFirstPage(forceRefresh: true),
            color: paletteBlue,
            backgroundColor: hoverBgColor,
            child: PagedScrollListener(
              hasMore: _hasNextPage && !_isLoading,
              isLoading: _isLoadingMore,
              onLoadMore: _loadNextPage,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildFiltersSection(context),
                    const SizedBox(height: 10),
                    _buildChartResults(context),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 56,
      decoration: const BoxDecoration(
        color: bgColor,
        border: Border(bottom: BorderSide(color: cardBorderColor)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              _filter.subheading,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
                height: 1.0,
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
              : Colors.transparent,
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
    return Material(
      color: isSelected
          ? borderColor.withValues(alpha: 0.15)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        splashColor: pressBgColor,
        highlightColor: pressBgColor,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? borderColor : cardBorderColor,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? textPrimary : textSecondary,
              fontSize: 12.5,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChartResults(BuildContext context) {
    if (_isLoading && _entries.isEmpty) {
      return Skeleton.list(padding: EdgeInsets.zero);
    }

    if (_error != null && _entries.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: AppErrorView(
            message: _error!,
            onRetry: () => unawaited(_loadFirstPage(forceRefresh: true)),
          ),
        ),
      );
    }

    if (_entries.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Text(
            'No chart entries found',
            style: TextStyle(color: textMuted, fontSize: fontBody(context)),
          ),
        ),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < _entries.length; i++) _buildChartCard(context, i),
        if (_isLoadingMore)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: AppLoadingIndicator(topPadding: 0),
          ),
      ],
    );
  }

  Widget _buildChartCard(BuildContext context, int index) {
    final media = _entries[index];
    final rank = index + 1;
    final coverUrl = media.coverImage.large.isNotEmpty
        ? media.coverImage.large
        : media.coverImage.medium;
    final color = ColorUtils.fromHex(
      media.coverImage.color,
      fallback: Colors.transparent,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: SizedBox(
        height: 110,
        child: RelationCard(
          imageUrl: coverUrl,
          title: _resolveTitle(media),
          nativeTitle: media.title.native,
          subtitle: _buildSubtitle(media),
          color: color != Colors.transparent ? color : null,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '#$rank',
                style: TextStyle(
                  color: _rankColor(rank),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (media.averageScore > 0) ...[
                const SizedBox(width: 8),
                const Icon(LucideIcons.star, color: Colors.amber, size: 14),
                const SizedBox(width: 4),
                Text(
                  (media.averageScore / 10).toStringAsFixed(1),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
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

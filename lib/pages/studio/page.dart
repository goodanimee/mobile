import 'dart:async';

import 'package:goodanime/components/cards/cards.dart';
import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/detail/detail.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/components/navigation/navigation.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:material_ui/material_ui.dart';

import '../../api/ffi_core.dart';
import '../../services/app_settings_service.dart';
import '../../services/media_service.dart';
import '../../theme/theme.dart';
import '../../utils/adult_content_filter.dart';
import '../../utils/app_navigation.dart';
import '../../utils/app_options.dart';
import '../../utils/detail_page_helpers.dart';

/// A page displaying details for a production studio
class StudioPage extends StatefulWidget {
  /// The ID of the studio to display
  final int studioId;

  /// Optional override for loading studio details in widget tests.
  @visibleForTesting
  final Future<Studio> Function(int studioId, int page)? fetchStudioOverride;

  /// Creates a studio page
  const StudioPage({
    super.key,
    required this.studioId,
    this.fetchStudioOverride,
  });

  /// Creates state for [StudioPage].
  @override
  State<StudioPage> createState() => _StudioPageState();
}

class _StudioPageState extends State<StudioPage> {
  final DetailFetchController _fetchController = DetailFetchController();
  final List<MediaMin> _mediaNodes = [];
  int _currentPage = 1;
  bool _hasNextPage = false;
  bool _isFetchingMore = false;
  bool _hasNonAdultMediaOnFirstPage = true;
  bool _isFavouriteLoading = false;
  bool _isLoading = true;
  Studio? _studio;
  String? _error;

  @override
  void initState() {
    super.initState();
    AppSettingsService.displayLanguageListenable.addListener(
      _onDisplayLanguageChanged,
    );
    AppSettingsService.displayAdultContent.addListener(
      _onDisplayAdultContentChanged,
    );
    _fetchStudioDetails();
  }

  void _onDisplayLanguageChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _onDisplayAdultContentChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    AppSettingsService.displayLanguageListenable.removeListener(
      _onDisplayLanguageChanged,
    );
    AppSettingsService.displayAdultContent.removeListener(
      _onDisplayAdultContentChanged,
    );
    _fetchController.dispose();
    super.dispose();
  }

  Future<void> _fetchStudioDetails() {
    return _fetchController.load<Studio>(
      context: () => context,
      isMounted: () => mounted,
      fetch: (onBackgroundUpdated, onBackgroundError) {
        if (widget.fetchStudioOverride != null) {
          return widget.fetchStudioOverride!(widget.studioId, 1);
        }
        return MediaService.getStudio(
          widget.studioId,
          1,
          onBackgroundUpdated: onBackgroundUpdated,
          onBackgroundError: onBackgroundError,
        );
      },
      hasData: () => _studio != null,
      onData: (data, {required isBackgroundUpdate}) {
        setState(() {
          _studio = data;
          if (!(isBackgroundUpdate && _currentPage > 1)) {
            _mediaNodes
              ..clear()
              ..addAll(data.media?.nodes ?? []);
            _hasNonAdultMediaOnFirstPage = (data.media?.nodes ?? []).any(
              (m) => !m.isAdult,
            );
            _hasNextPage = data.media?.pageInfo.hasNextPage ?? false;
            _currentPage = 1;
          }
          _isLoading = false;
          _error = null;
        });
      },
      onRateLimitedWithData: () {
        setState(() {
          _isLoading = false;
          _error = null;
        });
      },
      onColdRateLimit: () {
        setState(() {
          _isLoading = true;
          _error = null;
        });
      },
      onErrorWithData: () => setState(() => _isLoading = false),
      onError: (message) {
        setState(() {
          _error = message;
          _isLoading = false;
        });
      },
      errorPrefix: 'Failed to load studio',
      errorToastMessage: 'Failed to load studio details.',
    );
  }

  Future<void> _toggleFavourite() {
    return DetailPageHelpers.toggleFavourite<Studio>(
      isMounted: () => mounted,
      current: _studio,
      isLoading: _isFavouriteLoading,
      setLoading: (loading) => setState(() => _isFavouriteLoading = loading),
      optimisticValue: (previous) {
        final wasFav = previous.isFavourite ?? false;
        return previous.copyWith(
          isFavourite: !wasFav,
          favourites: DetailPageHelpers.nextFavouriteCount(
            previous.favourites ?? 0,
            wasFav,
          ),
        );
      },
      applyState: (value) => setState(() => _studio = value),
      performToggle: (previous) =>
          MediaService.toggleFavouriteStudio(previous.id),
    );
  }

  Future<void> _loadMore() async {
    if (_isFetchingMore || !_hasNextPage) return;

    setState(() {
      _isFetchingMore = true;
    });

    try {
      final data = widget.fetchStudioOverride != null
          ? await widget.fetchStudioOverride!(widget.studioId, _currentPage + 1)
          : await MediaService.getStudio(widget.studioId, _currentPage + 1);
      if (mounted) {
        setState(() {
          final newNodes = data.media?.nodes ?? [];
          _mediaNodes.addAll(newNodes);
          _currentPage++;
          _hasNextPage = data.media?.pageInfo.hasNextPage ?? false;
          _isFetchingMore = false;
        });
      }
    } on RateLimitException {
      if (mounted) {
        setState(() => _isFetchingMore = false);
        AppNavigation.showRateLimitToast();
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isFetchingMore = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final String stateKey;
    Widget body;
    if (_isLoading) {
      stateKey = 'loading';
      body = Skeleton.list();
    } else if (_error != null || _studio == null) {
      stateKey = 'error';
      body = AppErrorView(
        message: _error ?? 'Studio not found',
        onRetry: () {
          setState(() {
            _isLoading = true;
            _error = null;
          });
          _fetchStudioDetails();
        },
      );
    } else {
      stateKey = 'content';
      final visibleMedia = filterFilmographyByAdult<MediaMin>(
        _mediaNodes,
        displayAdult: AppSettingsService.displayAdultContent.value,
        hasNonAdultOnFirstPage: _hasNonAdultMediaOnFirstPage,
        isAdult: (media) => media.isAdult,
      );
      body = PagedScrollListener(
        onLoadMore: _loadMore,
        hasMore: _hasNextPage && visibleMedia.isNotEmpty,
        isLoading: _isFetchingMore || _isLoading,
        child: YearGroupedList<MediaMin>(
          items: visibleMedia,
          yearOf: (media) => media.startYear,
          emptyMessage: 'No media found for this studio',
          emptyFontSize: fontBody(context),
          emptyPadding: EdgeInsets.zero,
          isLoadingMore: _isFetchingMore,
          shrinkWrap: false,
          physics: null,
          bottomSpacerWhenDone: _hasNextPage ? 0 : 80,
          itemBuilder: (context, media) => RelationCard.fromMedia(
            media: media,
            onTap: () => AppNavigation.toMedia(context, media.id),
            onLongPress: () =>
                unawaited(showMediaOptionsForMedia(context, media)),
          ),
        ),
      );
    }

    final isFav = _studio?.isFavourite ?? false;
    final studioName = _studio?.name ?? 'Studio';

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Column(
            children: [
              DetailHeader(
                title: _isLoading ? 'Loading...' : studioName,
                onBack: () => Navigator.of(context).pop(),
                isFavourite: isFav,
                favouritesCount: _studio?.favourites ?? 0,
                onToggleFavourite: _toggleFavourite,
                isFavouriteLoading: _isFavouriteLoading,
                showFavourite: !_isLoading,
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: kAnimFast,
                  switchInCurve: kCurveEnter,
                  switchOutCurve: kCurveExit,
                  child: KeyedSubtree(key: ValueKey(stateKey), child: body),
                ),
              ),
            ],
          ),
          Positioned.fill(
            child: FloatingControlsDock(
              children: [
                FloatingNav(
                  selectedIndex: -1,
                  onTap: (index) => AppNavigation.handleNavTap(context, index),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/components/navigation/navigation.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/utils/app_navigation.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../services/app_settings_service.dart';
import '../../services/media_list_controller.dart';
import '../../services/media_service.dart';
import '../../theme/theme.dart';
import '../../utils/app_options.dart';
import '../../utils/detail_page_helpers.dart';
import 'tabs/content_tab.dart';
import 'tabs/info_tab.dart';
import 'tabs/people_tab.dart';
import 'tabs/rankings_tab.dart';
import 'tabs/relations_tab.dart';
import 'tabs/reviews_tab.dart';
import 'widgets/edit_entry_fab.dart';
import 'widgets/header.dart';
import 'widgets/sticky_header.dart';

/// A page displaying detailed information about a media item
class MediaPage extends StatefulWidget {
  /// The ID of the media to display
  final int mediaId;

  /// Optional override for loading media details in widget tests.
  @visibleForTesting
  final Future<Media?> Function(int mediaId, {bool forceRefresh})?
  fetchMediaOverride;

  /// Creates a media page
  const MediaPage({super.key, required this.mediaId, this.fetchMediaOverride});

  /// Creates state for [MediaPage].
  @override
  State<MediaPage> createState() => _MediaPageState();
}

/// State for MediaPage
class _MediaPageState extends State<MediaPage> {
  bool _isLoading = true;
  Media? _mediaData;
  String? _error;
  bool _showSpoilers = false;
  int _selectedTabIndex = 0;
  final Set<int> _initializedTabs = <int>{0};
  bool _didUpdate = false;
  bool _isTogglingFavourite = false;
  int _refreshCount = 0;

  /// Whether the sticky header bar is visible
  bool _showStickyBar = false;
  final ScrollController _scrollController = ScrollController();
  final DetailFetchController _fetchController = DetailFetchController();

  @override
  void initState() {
    super.initState();
    AppSettingsService.displayLanguageListenable.addListener(
      _onDisplayLanguageChanged,
    );
    _fetchMediaDetails();
    _scrollController.addListener(_scrollListener);
  }

  void _onDisplayLanguageChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    AppSettingsService.displayLanguageListenable.removeListener(
      _onDisplayLanguageChanged,
    );
    _fetchController.dispose();
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  /// Listener for scroll changes to toggle sticky header visibility
  void _scrollListener() {
    if (_scrollController.offset > 200 && !_showStickyBar) {
      setState(() => _showStickyBar = true);
    } else if (_scrollController.offset <= 200 && _showStickyBar) {
      setState(() => _showStickyBar = false);
    }
  }

  /// Fetches media details from cache or network
  Future<void> _fetchMediaDetails({bool forceRefresh = false}) {
    return _fetchController.load<Media?>(
      context: () => context,
      isMounted: () => mounted,
      fetch: (onBackgroundUpdated, onBackgroundError) {
        if (widget.fetchMediaOverride != null) {
          return widget.fetchMediaOverride!(
            widget.mediaId,
            forceRefresh: forceRefresh,
          );
        }
        return MediaService.getMediaDetails(
          widget.mediaId,
          forceRefresh: forceRefresh,
          onBackgroundUpdated: onBackgroundUpdated,
          onBackgroundError: onBackgroundError,
        );
      },
      hasData: () => _mediaData != null,
      onData: (data, {required isBackgroundUpdate}) {
        setState(() {
          _mediaData = data;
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
      errorToastMessage: 'Failed to load media details.',
    );
  }

  /// Toggles the media's favourite status
  Future<void> _toggleFavourite() {
    return DetailPageHelpers.toggleFavourite<Media>(
      isMounted: () => mounted,
      current: _mediaData,
      isLoading: _isTogglingFavourite,
      setLoading: (loading) => setState(() => _isTogglingFavourite = loading),
      optimisticValue: (previous) =>
          previous.copyWith(isFavourite: !previous.isFavourite),
      applyState: (value) => setState(() => _mediaData = value),
      performToggle: (previous) => previous.type == 'MANGA'
          ? MediaService.toggleFavouriteManga(widget.mediaId, previous)
          : MediaService.toggleFavouriteAnime(widget.mediaId, previous),
      onSuccess: () => _didUpdate = true,
      errorPrefix: 'Failed to toggle favourite',
    );
  }

  /// Shows the media options bottom sheet
  Future<void> _showItemOptions() async {
    if (_mediaData == null) return;

    final media = _mediaData!;
    final typedEntry = MediaListEntryWithMedia(
      id: media.mediaListEntry?.id ?? 0,
      status: media.mediaListEntry?.status,
      progress: media.mediaListEntry?.progress ?? 0,
      score: media.mediaListEntry?.score ?? 0,
      repeat: media.mediaListEntry?.repeat ?? 0,
      progressVolumes: media.mediaListEntry?.progressVolumes ?? 0,
      startedAt: media.mediaListEntry?.startedAt,
      completedAt: media.mediaListEntry?.completedAt,
      private: media.mediaListEntry?.private ?? false,
      hiddenFromStatusLists:
          media.mediaListEntry?.hiddenFromStatusLists ?? false,
      customLists: media.mediaListEntry?.customLists ?? const [],
      notes: media.mediaListEntry?.notes ?? '',
      updatedAt: media.mediaListEntry?.updatedAt ?? 0,
      media: media,
    );
    final result = await showMediaOptions(context, typedEntry);

    if (result != null && mounted) {
      _didUpdate = true;
      setState(() {
        if (result.deleted) {
          _mediaData = media.copyWith(clearMediaListEntry: true);
        } else if (result.entry != null) {
          _mediaData = media.copyWith(
            mediaListEntry: result.entry!.toMediaListEntry(),
          );
        }
      });

      await MediaService.saveCachedMediaDetails(_mediaData!);
      await MediaListController.forType(
        media.type,
      ).updateEntry(widget.mediaId, result);
    }
  }

  /// Handles manual pull-to-refresh
  Future<void> _handleRefresh() async {
    await _fetchMediaDetails(forceRefresh: true);
    if (!mounted) return;
    if (_initializedTabs.contains(5) || _selectedTabIndex == 5) {
      setState(() {
        _refreshCount++;
      });
    }
  }

  Widget _buildTabContent(int index, Media media) {
    switch (index) {
      case 0:
        return MediaInfoTab(
          media: media,
          showSpoilers: _showSpoilers,
          onToggleSpoilers: () =>
              setState(() => _showSpoilers = !_showSpoilers),
        );
      case 1:
        return MediaContentTab(media: media);
      case 2:
        return MediaPeopleTab(
          mediaId: widget.mediaId,
          initialCharacters: media.characters,
          initialStaff: media.staff,
        );
      case 3:
        return MediaRelationsTab(
          mediaId: widget.mediaId,
          relationsData: media.relations,
          initialRecommendations: media.recommendations,
          isParentMediaAdult: media.isAdult,
        );
      case 4:
        return MediaRankingsTab(media: media);
      case 5:
        return MediaReviewsTab(
          mediaId: widget.mediaId,
          mediaName: media.title.displayTitle,
          mediaType: media.type,
          initialData: media.reviews,
          refreshTrigger: _refreshCount,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  /// Builds initialized tabs lazily and keeps inactive tabs mounted offstage.
  Widget _buildActiveTab(Media media) {
    final children = <Widget>[];
    for (var i = 0; i < 6; i++) {
      if (!_initializedTabs.contains(i)) continue;
      final isSelected = i == _selectedTabIndex;
      children.add(
        KeyedSubtree(
          key: ValueKey<int>(i),
          child: Offstage(
            offstage: !isSelected,
            child: TickerMode(
              enabled: isSelected,
              child: _buildTabContent(i, media),
            ),
          ),
        ),
      );
    }
    return Stack(children: children);
  }

  @override
  Widget build(BuildContext context) {
    final media = (!_isLoading && _error == null) ? _mediaData : null;
    final Widget bodyContent;
    List<QuickNavSection>? quickNavItems;

    if (_isLoading) {
      bodyContent = KeyedSubtree(
        key: const ValueKey('loading'),
        child: Skeleton.detailPage(),
      );
    } else if (_error != null || media == null) {
      bodyContent = KeyedSubtree(
        key: const ValueKey('error'),
        child: AppErrorView(
          message: _error ?? 'Anime not found',
          onRetry: () => _fetchMediaDetails(forceRefresh: true),
        ),
      );
    } else {
      quickNavItems = QuickNavSection.fromTabs(
        tabs: const [
          (icon: LucideIcons.info, label: 'Info'),
          (icon: LucideIcons.monitorPlay, label: 'Content'),
          (icon: LucideIcons.users, label: 'People'),
          (icon: LucideIcons.network, label: 'Relations'),
          (icon: LucideIcons.barChart3, label: 'Stats'),
          (icon: LucideIcons.messageSquareHeart, label: 'Social'),
        ],
        selectedIndex: _selectedTabIndex,
        onSelect: (index) => setState(() {
          _selectedTabIndex = index;
          _initializedTabs.add(index);
        }),
        scrollController: _scrollController,
      );

      bodyContent = KeyedSubtree(
        key: const ValueKey('content'),
        child: RefreshIndicator(
          color: borderColor,
          backgroundColor: hoverBgColor,
          onRefresh: _handleRefresh,
          child: CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: MediaHeader(media: media)),
              SliverToBoxAdapter(child: _buildActiveTab(media)),
              const SliverToBoxAdapter(child: SizedBox(height: 128)),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: bgColor,
      appBar: (!_isLoading && (_error != null || _mediaData == null))
          ? AppBar(
              backgroundColor: bgColor,
              iconTheme: const IconThemeData(color: textPrimary),
            )
          : null,
      body: PopScope(
        canPop: media == null,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          Navigator.of(context).pop(_didUpdate);
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            AnimatedSwitcher(
              duration: kAnimFast,
              switchInCurve: kCurveEnter,
              switchOutCurve: kCurveExit,
              child: bodyContent,
            ),
            if (media != null)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: StickyHeader(
                  media: media,
                  showStickyBar: _showStickyBar,
                  isFavourite: media.isFavourite,
                  isFavouriteLoading: _isTogglingFavourite,
                  onBack: () => Navigator.of(context).pop(_didUpdate),
                  onToggleFavourite: _toggleFavourite,
                ),
              ),
            Positioned.fill(
              child: FloatingControlsDock(
                children: [
                  if (media != null) ...[
                    EditEntryFab(
                      onTap: _showItemOptions,
                      isEdit: media.mediaListEntry != null,
                    ),
                    const SizedBox(height: 8),
                  ],
                  FloatingNav(
                    selectedIndex: -1,
                    onTap: (index) =>
                        AppNavigation.handleNavTap(context, index),
                    quickNavSections: quickNavItems,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

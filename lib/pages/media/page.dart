import 'package:goodanime/utils/app_navigation.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../api/ffi_core.dart';
import '../../components/error_view.dart';
import '../../components/floating_nav.dart';
import '../../components/skeleton.dart';
import '../../models/media.dart';
import '../../models/media_list.dart';
import '../../services/media_list_controller.dart';
import '../../services/media_service.dart';
import '../../theme/theme.dart';
import '../../utils/app_options.dart';
import 'tabs/content_tab.dart';
import 'tabs/info_tab.dart';
import 'tabs/people_tab.dart';
import 'tabs/placeholder_tab.dart';
import 'tabs/rankings_tab.dart';
import 'tabs/relations_tab.dart';
import 'tabs/reviews_tab.dart';
import 'widgets/layout/edit_entry_fab.dart';
import 'widgets/layout/header.dart';
import 'widgets/layout/sticky_header.dart';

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
  bool _didUpdate = false;
  bool _isTogglingFavourite = false;
  int _refreshCount = 0;

  /// Whether the sticky header bar is visible
  bool _showStickyBar = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _fetchMediaDetails();
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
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
  Future<void> _fetchMediaDetails({bool forceRefresh = false}) async {
    try {
      final data = widget.fetchMediaOverride != null
          ? await widget.fetchMediaOverride!(
              widget.mediaId,
              forceRefresh: forceRefresh,
            )
          : await MediaService.getMediaDetails(
              widget.mediaId,
              forceRefresh: forceRefresh,
              onBackgroundUpdated: (fresh) {
                if (!mounted) return;
                setState(() {
                  _mediaData = fresh;
                  _isLoading = false;
                  _error = null;
                });
              },
              onBackgroundError: (error) {
                if (!mounted) return;
                if (error is RateLimitException) {
                  AppNavigation.showRateLimitToast();
                }
              },
            );

      if (mounted) {
        setState(() {
          _mediaData = data;
          _isLoading = false;
          _error = null;
        });
      }
    } on RateLimitException {
      if (!mounted) return;
      if (_mediaData != null) {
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
      AppNavigation.handleColdRateLimit(context);
    } catch (e) {
      if (!mounted) return;
      if (_mediaData != null) {
        setState(() => _isLoading = false);
        return;
      }
      setState(() {
        _error = 'Failed to load details: $e';
        _isLoading = false;
      });
      AppNavigation.showSnackBar('Failed to load media details.');
    }
  }

  /// Toggles the media's favourite status
  Future<void> _toggleFavourite() async {
    if (_mediaData == null || _isTogglingFavourite) return;
    final bool currentFav = _mediaData!.isFavourite;

    setState(() => _isTogglingFavourite = true);

    try {
      if (_mediaData!.type == 'MANGA') {
        await MediaService.toggleFavouriteManga(widget.mediaId, _mediaData!);
      } else {
        await MediaService.toggleFavouriteAnime(widget.mediaId, _mediaData!);
      }
      setState(
        () => _mediaData = _mediaData!.copyWith(isFavourite: !currentFav),
      );
      _didUpdate = true;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to toggle favourite: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isTogglingFavourite = false);
      }
    }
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
    if (_selectedTabIndex == 5) {
      setState(() {
        _refreshCount++;
      });
    }
  }

  /// Builds the content of the currently selected tab
  Widget _buildActiveTab(Media media) {
    switch (_selectedTabIndex) {
      case 0:
        return MediaInfoTab(
          media: media,
          showSpoilers: _showSpoilers,
          onToggleSpoilers: () =>
              setState(() => _showSpoilers = !_showSpoilers),
          isNested: true,
        );
      case 1:
        return MediaContentTab(media: media, isNested: true);
      case 2:
        return MediaPeopleTab(
          mediaId: widget.mediaId,
          isNested: true,
          initialCharacters: media.characters,
          initialStaff: media.staff,
        );
      case 3:
        return MediaRelationsTab(
          mediaId: widget.mediaId,
          relationsData: media.relations,
          initialRecommendations: media.recommendations,
          isNested: true,
        );
      case 4:
        return MediaRankingsTab(media: media, isNested: true);
      case 5:
        final name = media.title.english.isNotEmpty
            ? media.title.english
            : media.title.romaji.isNotEmpty
            ? media.title.romaji
            : media.title.userPreferred;
        return MediaReviewsTab(
          mediaId: widget.mediaId,
          mediaName: name,
          mediaType: media.type,
          initialData: media.reviews,
          isNested: true,
          refreshTrigger: _refreshCount,
        );
      default:
        return const PlaceholderTab(title: 'Overview Section');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(backgroundColor: bgColor, body: Skeleton.detailPage());
    }

    if (_error != null || _mediaData == null) {
      return Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          backgroundColor: bgColor,
          iconTheme: const IconThemeData(color: textPrimary),
        ),
        body: AppErrorView(
          message: _error ?? 'Anime not found',
          onRetry: () => _fetchMediaDetails(forceRefresh: true),
        ),
      );
    }

    final media = _mediaData!;

    final quickNavItems = QuickNavSection.fromTabs(
      tabs: const [
        (icon: LucideIcons.info, label: 'Info'),
        (icon: LucideIcons.monitorPlay, label: 'Content'),
        (icon: LucideIcons.users, label: 'People'),
        (icon: LucideIcons.network, label: 'Relations'),
        (icon: LucideIcons.barChart3, label: 'Stats'),
        (icon: LucideIcons.messageSquareHeart, label: 'Social'),
      ],
      selectedIndex: _selectedTabIndex,
      onSelect: (index) => setState(() => _selectedTabIndex = index),
      scrollController: _scrollController,
    );

    return Scaffold(
      backgroundColor: bgColor,
      body: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          Navigator.of(context).pop(_didUpdate);
        },
        child: Stack(
          children: [
            RefreshIndicator(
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
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: StickyHeader(
                media: media,
                showStickyBar: _showStickyBar,
                isFavourite: _mediaData?.isFavourite ?? false,
                isFavouriteLoading: _isTogglingFavourite,
                onBack: () => Navigator.of(context).pop(_didUpdate),
                onToggleFavourite: _toggleFavourite,
              ),
            ),
            Positioned(
              bottom: 24,
              right: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  EditEntryFab(
                    onTap: _showItemOptions,
                    isEdit: media.mediaListEntry != null,
                  ),
                  const SizedBox(height: 8),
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

import 'package:goodanime/models/media/media.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../api/ffi_core.dart';
import '../../components/detail_header.dart';
import '../../components/error_view.dart';
import '../../components/floating_nav.dart';
import '../../components/paged_scroll_listener.dart';
import '../../components/skeleton.dart';
import '../../services/media_service.dart';
import '../../theme/theme.dart';
import '../../utils/app_navigation.dart';
import 'tabs/characters_tab.dart';
import 'tabs/info_tab.dart';
import 'tabs/media_tab.dart';

/// A page displaying details for a staff member.
class StaffPage extends StatefulWidget {
  /// The staff data.
  final StaffMin staff;

  /// Optional override for loading staff details in widget tests.
  @visibleForTesting
  final Future<Staff> Function(int staffId, int charPage, int staffPage)?
  fetchStaffOverride;

  /// Creates a staff page.
  const StaffPage({super.key, required this.staff, this.fetchStaffOverride});

  @override
  State<StaffPage> createState() => _StaffPageState();
}

class _StaffPageState extends State<StaffPage> {
  final ScrollController _scrollController = ScrollController();
  int _selectedTabIndex = 0;
  bool _isFavouriteLoading = false;
  bool _isLoading = true;
  Staff? _staff;
  String? _error;

  int _staffMediaPage = 1;
  int _characterMediaPage = 1;
  bool _hasNextStaffMediaPage = false;
  bool _hasNextCharacterMediaPage = false;
  bool _isFetchingMoreStaffMedia = false;
  bool _isFetchingMoreCharacterMedia = false;

  @override
  void initState() {
    super.initState();
    _fetchStaffDetails();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onLoadMore() {
    if (_staff == null || _isLoading) return;

    if (_selectedTabIndex == 1) {
      _loadMoreStaffMedia();
    } else if (_selectedTabIndex == 2) {
      _loadMoreCharacterMedia();
    }
  }

  Future<void> _fetchStaffDetails() async {
    try {
      final data = widget.fetchStaffOverride != null
          ? await widget.fetchStaffOverride!(widget.staff.id, 1, 1)
          : await MediaService.getStaffDetails(
              widget.staff.id,
              1,
              1,
              onBackgroundUpdated: (fresh) {
                if (!mounted) return;
                setState(() {
                  _staff = fresh;
                  _hasNextStaffMediaPage =
                      fresh.staffMedia?.pageInfo.hasNextPage ?? false;
                  _hasNextCharacterMediaPage =
                      fresh.characterMedia?.pageInfo.hasNextPage ?? false;
                  _isLoading = false;
                  _error = null;
                });
              },
              onBackgroundError: (error) {
                if (mounted && error is RateLimitException) {
                  AppNavigation.showRateLimitToast();
                }
              },
            );
      if (mounted) {
        setState(() {
          _staff = data;
          _hasNextStaffMediaPage =
              data.staffMedia?.pageInfo.hasNextPage ?? false;
          _hasNextCharacterMediaPage =
              data.characterMedia?.pageInfo.hasNextPage ?? false;
          _staffMediaPage = 1;
          _characterMediaPage = 1;
          _isLoading = false;
          _error = null;
        });
      }
    } on RateLimitException {
      if (!mounted) return;
      if (_staff != null) {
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
      if (_staff != null) {
        setState(() => _isLoading = false);
        return;
      }
      setState(() {
        _error = 'Failed to load staff details: $e';
        _isLoading = false;
      });
      AppNavigation.showSnackBar('Failed to load staff details.');
    }
  }

  Future<void> _loadMoreStaffMedia() async {
    if (_isFetchingMoreStaffMedia ||
        !_hasNextStaffMediaPage ||
        _staff == null) {
      return;
    }

    setState(() {
      _isFetchingMoreStaffMedia = true;
    });

    try {
      final data = widget.fetchStaffOverride != null
          ? await widget.fetchStaffOverride!(
              widget.staff.id,
              1,
              _staffMediaPage + 1,
            )
          : await MediaService.getStaffDetails(
              widget.staff.id,
              1,
              _staffMediaPage + 1,
            );

      if (mounted) {
        setState(() {
          final currentStaffMedia = _staff!.staffMedia;
          if (currentStaffMedia != null && data.staffMedia != null) {
            final newEdges = [
              ...currentStaffMedia.edges,
              ...data.staffMedia!.edges,
            ];
            _staff = _staff!.copyWith(
              staffMedia: StaffMediaConnection(
                edges: newEdges,
                pageInfo: data.staffMedia!.pageInfo,
              ),
            );
          }
          _staffMediaPage++;
          _hasNextStaffMediaPage =
              data.staffMedia?.pageInfo.hasNextPage ?? false;
          _isFetchingMoreStaffMedia = false;
        });
      }
    } on RateLimitException {
      if (mounted) {
        setState(() => _isFetchingMoreStaffMedia = false);
        AppNavigation.showRateLimitToast();
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isFetchingMoreStaffMedia = false;
        });
      }
    }
  }

  Future<void> _loadMoreCharacterMedia() async {
    if (_isFetchingMoreCharacterMedia ||
        !_hasNextCharacterMediaPage ||
        _staff == null) {
      return;
    }

    setState(() {
      _isFetchingMoreCharacterMedia = true;
    });

    try {
      final data = widget.fetchStaffOverride != null
          ? await widget.fetchStaffOverride!(
              widget.staff.id,
              _characterMediaPage + 1,
              1,
            )
          : await MediaService.getStaffDetails(
              widget.staff.id,
              _characterMediaPage + 1,
              1,
            );

      if (mounted) {
        setState(() {
          final currentCharacterMedia = _staff!.characterMedia;
          if (currentCharacterMedia != null && data.characterMedia != null) {
            final newEdges = [
              ...currentCharacterMedia.edges,
              ...data.characterMedia!.edges,
            ];
            _staff = _staff!.copyWith(
              characterMedia: StaffCharacterMediaConnection(
                edges: newEdges,
                pageInfo: data.characterMedia!.pageInfo,
              ),
            );
          }
          _characterMediaPage++;
          _hasNextCharacterMediaPage =
              data.characterMedia?.pageInfo.hasNextPage ?? false;
          _isFetchingMoreCharacterMedia = false;
        });
      }
    } on RateLimitException {
      if (mounted) {
        setState(() => _isFetchingMoreCharacterMedia = false);
        AppNavigation.showRateLimitToast();
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isFetchingMoreCharacterMedia = false;
        });
      }
    }
  }

  Future<void> _toggleFavourite() async {
    if (_staff == null || _isFavouriteLoading) return;

    setState(() {
      _isFavouriteLoading = true;
    });

    try {
      await MediaService.toggleFavouriteStaff(_staff!.id);
      if (mounted) {
        setState(() {
          final wasFav = _staff!.isFavourite ?? false;
          final currentCount = _staff!.favourites ?? 0;
          _staff = _staff!.copyWith(
            isFavourite: !wasFav,
            favourites: !wasFav
                ? currentCount + 1
                : (currentCount > 0 ? currentCount - 1 : 0),
          );
          _isFavouriteLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isFavouriteLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update favourite: $e')),
        );
      }
    }
  }

  Widget _buildActiveTab() {
    if (_isLoading) {
      return Skeleton.tabContent();
    }

    if (_error != null || _staff == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: AppErrorView(
          message: _error ?? 'Staff details not found',
          onRetry: () {
            setState(() {
              _isLoading = true;
              _error = null;
            });
            _fetchStaffDetails();
          },
        ),
      );
    }

    switch (_selectedTabIndex) {
      case 0:
        return StaffInfoTab(staff: _staff!);
      case 1:
        return StaffMediaTab(
          staff: _staff!,
          isLoadingMore: _isFetchingMoreStaffMedia,
        );
      case 2:
        return StaffCharactersTab(
          staff: _staff!,
          isLoadingMore: _isFetchingMoreCharacterMedia,
        );
      default:
        return StaffInfoTab(staff: _staff!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final staffName =
        _staff?.name?.userPreferred ??
        _staff?.name?.full ??
        widget.staff.name?.userPreferred ??
        widget.staff.name?.full ??
        'Staff Member';

    final isFav = _staff?.isFavourite ?? false;
    final favouritesCount = _staff?.favourites ?? 0;

    final quickNavItems = QuickNavSection.fromTabs(
      tabs: const [
        (icon: LucideIcons.info, label: 'Info'),
        (icon: LucideIcons.film, label: 'Media'),
        (icon: LucideIcons.users, label: 'Characters'),
      ],
      selectedIndex: _selectedTabIndex,
      onSelect: (index) => setState(() => _selectedTabIndex = index),
      scrollController: _scrollController,
    );

    final hasMore = switch (_selectedTabIndex) {
      1 => _hasNextStaffMediaPage,
      2 => _hasNextCharacterMediaPage,
      _ => false,
    };
    final isFetchingMore = switch (_selectedTabIndex) {
      1 => _isFetchingMoreStaffMedia,
      2 => _isFetchingMoreCharacterMedia,
      _ => false,
    };

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          PagedScrollListener(
            hasMore: hasMore,
            isLoading: isFetchingMore,
            onLoadMore: _onLoadMore,
            child: CustomScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: MediaQuery.of(context).padding.top + 56 + 16,
                  ),
                ),
                SliverToBoxAdapter(child: _buildActiveTab()),
                const SliverToBoxAdapter(child: SizedBox(height: 128)),
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: DetailHeader(
              title: staffName,
              onBack: () => Navigator.of(context).pop(),
              isFavourite: isFav,
              favouritesCount: favouritesCount,
              onToggleFavourite: _toggleFavourite,
              isFavouriteLoading: _isFavouriteLoading,
              showFavourite: !_isLoading && _staff != null,
            ),
          ),
          Positioned(
            bottom: 24,
            right: 20,
            child: FloatingNav(
              selectedIndex: -1,
              onTap: (index) => AppNavigation.handleNavTap(context, index),
              quickNavSections: quickNavItems,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:goodanime/components/detail/detail.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../api/ffi_core.dart';
import '../../services/app_settings_service.dart';
import '../../services/media_service.dart';
import '../../theme/theme.dart';
import '../../utils/app_navigation.dart';
import '../../utils/detail_page_helpers.dart';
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

  /// Creates state for [StaffPage].
  @override
  State<StaffPage> createState() => _StaffPageState();
}

class _StaffPageState extends State<StaffPage> {
  final ScrollController _scrollController = ScrollController();
  final DetailFetchController _fetchController = DetailFetchController();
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
  bool _hasNonAdultStaffMediaOnFirstPage = true;
  bool _hasNonAdultCharacterMediaOnFirstPage = true;

  @override
  void initState() {
    super.initState();
    AppSettingsService.displayLanguageListenable.addListener(
      _onDisplayLanguageChanged,
    );
    AppSettingsService.displayAdultContent.addListener(
      _onDisplayAdultContentChanged,
    );
    _fetchStaffDetails();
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

  Future<void> _fetchStaffDetails() {
    return _fetchController.load<Staff>(
      context: () => context,
      isMounted: () => mounted,
      fetch: (onBackgroundUpdated, onBackgroundError) {
        if (widget.fetchStaffOverride != null) {
          return widget.fetchStaffOverride!(widget.staff.id, 1, 1);
        }
        return MediaService.getStaffDetails(
          widget.staff.id,
          1,
          1,
          onBackgroundUpdated: onBackgroundUpdated,
          onBackgroundError: onBackgroundError,
        );
      },
      hasData: () => _staff != null,
      onData: (data, {required isBackgroundUpdate}) {
        setState(() {
          final keepStaffMedia =
              isBackgroundUpdate && _staffMediaPage > 1 && _staff != null;
          final keepCharMedia =
              isBackgroundUpdate && _characterMediaPage > 1 && _staff != null;
          _staff = data.copyWith(
            staffMedia: keepStaffMedia ? _staff!.staffMedia : data.staffMedia,
            characterMedia: keepCharMedia
                ? _staff!.characterMedia
                : data.characterMedia,
          );
          if (!keepStaffMedia) {
            _hasNextStaffMediaPage =
                data.staffMedia?.pageInfo.hasNextPage ?? false;
            _hasNonAdultStaffMediaOnFirstPage = (data.staffMedia?.edges ?? [])
                .any((e) => e.node != null && !e.node!.isAdult);
            _staffMediaPage = 1;
          }
          if (!keepCharMedia) {
            _hasNextCharacterMediaPage =
                data.characterMedia?.pageInfo.hasNextPage ?? false;
            _hasNonAdultCharacterMediaOnFirstPage =
                (data.characterMedia?.edges ?? []).any(
                  (e) => e.node != null && !e.node!.isAdult,
                );
            _characterMediaPage = 1;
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
      errorPrefix: 'Failed to load staff details',
      errorToastMessage: 'Failed to load staff details.',
    );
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

  Future<void> _toggleFavourite() {
    return DetailPageHelpers.toggleFavourite<Staff>(
      isMounted: () => mounted,
      current: _staff,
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
      applyState: (value) => setState(() => _staff = value),
      performToggle: (previous) =>
          MediaService.toggleFavouriteStaff(previous.id),
    );
  }

  Widget _buildActiveTab() {
    final String stateKey;
    final Widget content;

    if (_isLoading) {
      stateKey = 'loading';
      content = Skeleton.tabContent();
    } else if (_error != null || _staff == null) {
      stateKey = 'error';
      content = Padding(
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
    } else {
      stateKey = 'tab_$_selectedTabIndex';
      content = switch (_selectedTabIndex) {
        1 => StaffMediaTab(
          staff: _staff!,
          isLoadingMore: _isFetchingMoreStaffMedia,
          hasNonAdultOnFirstPage: _hasNonAdultStaffMediaOnFirstPage,
        ),
        2 => StaffCharactersTab(
          staff: _staff!,
          isLoadingMore: _isFetchingMoreCharacterMedia,
          hasNonAdultOnFirstPage: _hasNonAdultCharacterMediaOnFirstPage,
        ),
        _ => StaffInfoTab(staff: _staff!),
      };
    }

    return AnimatedSwitcher(
      duration: kAnimFast,
      switchInCurve: kCurveEnter,
      switchOutCurve: kCurveExit,
      child: KeyedSubtree(key: ValueKey<String>(stateKey), child: content),
    );
  }

  @override
  Widget build(BuildContext context) {
    final staffName =
        _staff?.name?.displayName ??
        widget.staff.name?.displayName ??
        'Staff Member';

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

    return TabbedDetailScaffold(
      title: staffName,
      onBack: () => Navigator.of(context).pop(),
      isFavourite: _staff?.isFavourite ?? false,
      favouritesCount: _staff?.favourites ?? 0,
      onToggleFavourite: _toggleFavourite,
      isFavouriteLoading: _isFavouriteLoading,
      showFavourite: !_isLoading && _staff != null,
      tabs: const [
        (icon: LucideIcons.info, label: 'Info'),
        (icon: LucideIcons.film, label: 'Media'),
        (icon: LucideIcons.users, label: 'Characters'),
      ],
      selectedTabIndex: _selectedTabIndex,
      onTabSelected: (index) => setState(() => _selectedTabIndex = index),
      scrollController: _scrollController,
      body: _buildActiveTab(),
      hasMore: hasMore,
      isFetchingMore: isFetchingMore,
      onLoadMore: _onLoadMore,
    );
  }
}

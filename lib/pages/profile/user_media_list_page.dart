import 'dart:async';

import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/components/navigation/navigation.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../api/ffi_core.dart';
import '../../services/app_settings_service.dart';
import '../../services/cache/cache.dart';
import '../../services/media_list_service.dart';
import '../../theme/theme.dart';
import '../../utils/app_navigation.dart';
import '../../utils/app_options.dart';
import '../../utils/utils.dart';
import '../media_list/widgets/grid_view.dart';
import '../media_list/widgets/list_view.dart';

/// A read-only page displaying another user's anime or manga list.
class UserMediaListPage extends StatefulWidget {
  /// The AniList user ID whose list is displayed.
  final int userId;

  /// The display name of the user.
  final String username;

  /// The media type ('ANIME' or 'MANGA').
  final String mediaType;

  /// Optional callback to fetch public user lists (for testing)
  final Future<List<MediaList>> Function(int userId, String mediaType)?
  fetchLists;

  /// Creates a read-only user media list page.
  const UserMediaListPage({
    super.key,
    required this.userId,
    required this.username,
    required this.mediaType,
    this.fetchLists,
  });

  @override
  State<UserMediaListPage> createState() => _UserMediaListPageState();
}

class _UserMediaListPageState extends State<UserMediaListPage>
    with SingleTickerProviderStateMixin {
  final _gridScrollController = ScrollController();
  final _listScrollController = ScrollController();
  late final AnimationController _viewController;
  late final ReverseAnimation _reverseView;
  late final CurvedAnimation _gridFade;
  late final CurvedAnimation _listFade;
  late final Animation<double> _gridScale;
  late final Animation<double> _listScale;

  List<MediaList> _lists = [];
  bool _isLoading = true;
  String? _error;
  MediaListStatus? _activeStatus = MediaListStatus.current;
  String? _activeCustomList;
  bool _isGridMode = true;

  bool _showSortMenu = false;
  String _sortType = 'score';
  final Map<String, bool> _sortDirections = {
    'score': false,
    'title': true,
    'progress': false,
    'release_date': false,
    'started_date': false,
    'completed_date': false,
  };

  bool get _isManga => widget.mediaType.toUpperCase() == 'MANGA';

  @override
  void initState() {
    super.initState();
    _viewController = AnimationController(
      vsync: this,
      duration: kAnimStandard,
      value: _isGridMode ? 1.0 : 0.0,
    )..addStatusListener(_onViewAnimationStatus);
    _reverseView = ReverseAnimation(_viewController);
    _gridFade = CurvedAnimation(
      parent: _viewController,
      curve: const Interval(0.35, 1.0, curve: kCurveEnter),
      reverseCurve: const Interval(0.55, 1.0, curve: kCurveEnter),
    );
    _listFade = CurvedAnimation(
      parent: _reverseView,
      curve: const Interval(0.35, 1.0, curve: kCurveEnter),
      reverseCurve: const Interval(0.55, 1.0, curve: kCurveEnter),
    );
    _gridScale = Tween<double>(begin: 0.96, end: 1.0).animate(_gridFade);
    _listScale = Tween<double>(begin: 0.96, end: 1.0).animate(_listFade);
    AppSettingsService.titleLanguage.addListener(_onTitleLanguageChanged);
    unawaited(_initPreferencesAndLists());
  }

  void _onViewAnimationStatus(AnimationStatus status) {
    if (mounted &&
        (status == AnimationStatus.completed ||
            status == AnimationStatus.dismissed)) {
      setState(() {});
    }
  }

  void _onTitleLanguageChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    AppSettingsService.titleLanguage.removeListener(_onTitleLanguageChanged);
    _viewController.removeStatusListener(_onViewAnimationStatus);
    _gridFade.dispose();
    _listFade.dispose();
    _viewController.dispose();
    _gridScrollController.dispose();
    _listScrollController.dispose();
    super.dispose();
  }

  Future<void> _initPreferencesAndLists() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedGrid = prefs.getBool('cached_is_grid_mode');
      if (cachedGrid != null && mounted) {
        _viewController.value = cachedGrid ? 1.0 : 0.0;
        setState(() => _isGridMode = cachedGrid);
      }
    } catch (_) {}
    await _loadLists();
  }

  Future<void> _loadLists({bool forceRefresh = false}) async {
    if (_lists.isEmpty) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    if (!forceRefresh && widget.fetchLists == null) {
      final cached = await MediaListService.getCachedPublicUserLists(
        widget.userId,
        widget.mediaType,
      );
      if (cached != null && mounted) {
        _applyLoadedLists(cached.value);
        if (cached.isFresh || !RateLimitGuard.canRunBackgroundRefresh()) {
          return;
        }
      }
    }

    try {
      final lists = widget.fetchLists != null
          ? await widget.fetchLists!(widget.userId, widget.mediaType)
          : await MediaListService.getPublicUserLists(
              widget.userId,
              widget.mediaType,
              forceRefresh: true,
            );
      if (!mounted) return;
      _applyLoadedLists(lists);
    } on RateLimitException {
      if (!mounted) return;
      if (_lists.isNotEmpty) {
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
    } catch (_) {
      if (!mounted) return;
      if (_lists.isNotEmpty) {
        setState(() => _isLoading = false);
        return;
      }
      setState(() {
        _error = 'Failed to load user lists.';
        _isLoading = false;
      });
    }
  }

  void _applyLoadedLists(List<MediaList> lists) {
    MediaListStatus? nextStatus = _activeStatus;
    String? nextCustom = _activeCustomList;

    if (nextCustom == null) {
      final currentList = lists
          .where((l) => l.status == nextStatus)
          .firstOrNull;
      if (currentList == null || currentList.entries.isEmpty) {
        final firstNonEmpty = lists
            .where((l) => l.entries.isNotEmpty)
            .firstOrNull;
        if (firstNonEmpty != null) {
          if (firstNonEmpty.isCustomList) {
            nextCustom = firstNonEmpty.name;
            nextStatus = null;
          } else {
            nextStatus = firstNonEmpty.status;
          }
        }
      }
    }

    setState(() {
      _lists = lists;
      _activeStatus = nextStatus;
      _activeCustomList = nextCustom;
      _isLoading = false;
      _error = null;
    });
  }

  void _toggleGridMode() {
    setState(() => _isGridMode = !_isGridMode);
    if (_isGridMode) {
      unawaited(_viewController.forward());
    } else {
      unawaited(_viewController.reverse());
    }
  }

  void _toggleSortMenu() {
    setState(() => _showSortMenu = !_showSortMenu);
  }

  void _scrollActiveToTop() {
    final controller = _isGridMode
        ? _gridScrollController
        : _listScrollController;
    if (controller.hasClients) {
      controller.jumpTo(0);
    }
  }

  void _selectStatusSection(MediaListStatus status) {
    if (_activeCustomList == null && _activeStatus == status) return;
    setState(() {
      _activeStatus = status;
      _activeCustomList = null;
    });
    _scrollActiveToTop();
  }

  void _selectCustomSection(String name) {
    if (_activeCustomList == name) return;
    setState(() {
      _activeCustomList = name;
      _activeStatus = null;
    });
    _scrollActiveToTop();
  }

  IconData _statusIcon(MediaListStatus status) => switch (status) {
    MediaListStatus.current =>
      _isManga ? LucideIcons.bookOpenText : LucideIcons.playCircle,
    MediaListStatus.planning => LucideIcons.bookmark,
    MediaListStatus.completed => LucideIcons.badgeCheck,
    MediaListStatus.repeating => LucideIcons.rotateCcw,
    MediaListStatus.paused => LucideIcons.circlePause,
    MediaListStatus.dropped => LucideIcons.ban,
  };

  List<String> get _customListNames =>
      _lists.where((l) => l.isCustomList).map((l) => l.name).toList();

  List<QuickNavSection> _buildQuickNavSections() {
    return _lists
        .where((l) => !l.isCustomList && l.status != null)
        .map(
          (l) => QuickNavSection(
            icon: _statusIcon(l.status!),
            label: l.name,
            isSelected: _activeCustomList == null && _activeStatus == l.status,
            onTap: () => _selectStatusSection(l.status!),
          ),
        )
        .toList();
  }

  Widget _buildHeader({String? activeSectionName}) {
    final typeTitle = _isManga ? 'Manga List' : 'Anime List';
    final subtitle = "${widget.username}'s $typeTitle";

    return Container(
      height: 56,
      decoration: const BoxDecoration(
        color: bgColor,
        border: Border(bottom: BorderSide(color: cardBorderColor)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(LucideIcons.arrowLeft, color: textPrimary),
              onPressed: () => Navigator.of(context).pop(),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activeSectionName ?? subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: getResponsiveSize(context, 17),
                      fontWeight: FontWeight.bold,
                      color: textPrimary,
                      height: 1.15,
                    ),
                  ),
                  if (activeSectionName != null)
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: fontSmall(context),
                        color: textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            if (activeSectionName != null)
              IconButton(
                icon: const Icon(LucideIcons.sortDesc, color: textPrimary),
                onPressed: _toggleSortMenu,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return Column(
        children: [
          _buildHeader(),
          const Expanded(child: AppLoadingIndicator()),
        ],
      );
    }

    if (_error != null) {
      return Column(
        children: [
          _buildHeader(),
          Expanded(
            child: AppErrorView(
              message: _error!,
              onRetry: () => _loadLists(forceRefresh: true),
            ),
          ),
        ],
      );
    }

    if (_lists.isEmpty) {
      final typeLabel = _isManga ? 'manga' : 'anime';
      return Column(
        children: [
          _buildHeader(),
          Expanded(child: AppErrorView(message: 'No $typeLabel lists found.')),
        ],
      );
    }

    final activeList = _activeCustomList != null
        ? _lists.firstWhere(
            (l) => l.isCustomList && l.name == _activeCustomList,
            orElse: () => _lists.first,
          )
        : _lists.firstWhere(
            (l) => l.status == _activeStatus,
            orElse: () => _lists.first,
          );
    final activeName = activeList.name;
    final sortedEntries = List<MediaListEntryWithMedia>.from(
      activeList.entries,
    );
    MediaListSortUtils.sortEntries(
      sortedEntries,
      sortType: _sortType,
      isAscending: _sortDirections[_sortType] ?? false,
    );
    final emptyLabel = _isManga ? 'No manga' : 'No anime';
    final showGrid = _isGridMode || _viewController.value != 0.0;
    final showList = !_isGridMode || _viewController.value != 1.0;

    return Stack(
      children: [
        Column(
          children: [
            _buildHeader(activeSectionName: activeName),
            Expanded(
              child: RefreshIndicator(
                color: borderColor,
                backgroundColor: hoverBgColor,
                onRefresh: () => _loadLists(forceRefresh: true),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (showList)
                      IgnorePointer(
                        ignoring: _isGridMode,
                        child: TickerMode(
                          enabled: !_isGridMode,
                          child: FadeTransition(
                            opacity: _listFade,
                            child: ScaleTransition(
                              scale: _listScale,
                              child: MediaListView(
                                key: const ValueKey<bool>(false),
                                activeName: activeName,
                                entries: sortedEntries,
                                scrollController: _listScrollController,
                                onRefresh: () =>
                                    unawaited(_loadLists(forceRefresh: true)),
                                onLongPress: (ctx, entry) => unawaited(
                                  showMediaOptionsForMedia(ctx, entry.media),
                                ),
                                emptyLabel: emptyLabel,
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (showGrid)
                      IgnorePointer(
                        ignoring: !_isGridMode,
                        child: TickerMode(
                          enabled: _isGridMode,
                          child: FadeTransition(
                            opacity: _gridFade,
                            child: ScaleTransition(
                              scale: _gridScale,
                              child: MediaListGridView(
                                key: const ValueKey<bool>(true),
                                activeName: activeName,
                                entries: sortedEntries,
                                scrollController: _gridScrollController,
                                onRefresh: () =>
                                    unawaited(_loadLists(forceRefresh: true)),
                                onLongPress: (ctx, entry) => unawaited(
                                  showMediaOptionsForMedia(ctx, entry.media),
                                ),
                                emptyLabel: emptyLabel,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
        SortMenuOverlay(
          visible: _showSortMenu,
          options: const [
            (type: 'score', label: 'Score'),
            (type: 'title', label: 'Title'),
            (type: 'progress', label: 'Progress'),
            (type: 'release_date', label: 'Release date'),
            (type: 'started_date', label: 'Started date'),
            (type: 'completed_date', label: 'Completed date'),
          ],
          activeSortType: _sortType,
          sortDirections: _sortDirections,
          topOffset: 60,
          rightOffset: 16,
          onDismiss: _toggleSortMenu,
          onSelected: (type) {
            setState(() {
              if (_sortType == type) {
                _sortDirections[type] = !(_sortDirections[type] ?? false);
              } else {
                _sortType = type;
              }
            });
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasLists = !_isLoading && _error == null && _lists.isNotEmpty;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            _buildContent(),
            Positioned.fill(
              child: FloatingControlsDock(
                children: [
                  FloatingNav(
                    selectedIndex: -1,
                    onTap: (index) =>
                        AppNavigation.handleNavTap(context, index),
                    quickNavSections: hasLists
                        ? _buildQuickNavSections()
                        : null,
                    isGridMode: hasLists ? _isGridMode : null,
                    onToggleGridMode: hasLists ? _toggleGridMode : null,
                    mediaType: widget.mediaType,
                    customLists: hasLists ? _customListNames : null,
                    activeCustomList: _activeCustomList,
                    onSelectCustomList: _selectCustomSection,
                    showCustomListManagement: false,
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

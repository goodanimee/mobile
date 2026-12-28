import 'dart:async';

import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/components/navigation/navigation.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/app_settings_service.dart';
import '../../services/launch_tab_resolver.dart';
import '../../services/media_list_controller.dart';
import '../../theme/theme.dart';
import '../../utils/app_options.dart';
import '../../utils/utils.dart';
import 'widgets/grid_view.dart';
import 'widgets/list_view.dart';

/// Unified tab widget for displaying user's anime or manga lists.
class MediaListTab extends StatefulWidget {
  /// The media type ('ANIME' or 'MANGA').
  final String mediaType;

  /// Whether to display items in a grid.
  final bool isGridMode;

  /// Encoded initial sub-tab to restore on first load.
  final String? initialSubTab;

  /// Callback invoked when the active status or custom list sub-tab changes.
  final ValueChanged<String>? onSubTabChanged;

  /// Callback when the list of categories changes.
  final void Function(
    List<MediaListStatus> statuses,
    MediaListStatus? activeStatus,
    void Function(MediaListStatus) scrollTo,
  )?
  onSectionsChanged;

  /// Creates a media list tab.
  const MediaListTab({
    super.key,
    required this.mediaType,
    this.isGridMode = false,
    this.initialSubTab,
    this.onSubTabChanged,
    this.onSectionsChanged,
  });

  /// Creates the mutable state for [MediaListTab].
  @override
  State<MediaListTab> createState() => _MediaListTabState();
}

class _MediaListTabState extends State<MediaListTab>
    with SingleTickerProviderStateMixin {
  final _gridScrollController = ScrollController();
  final _listScrollController = ScrollController();
  late final AnimationController _viewController;
  late final ReverseAnimation _reverseView;
  late final CurvedAnimation _gridFade;
  late final CurvedAnimation _listFade;
  late final Animation<double> _gridScale;
  late final Animation<double> _listScale;
  late MediaListController _controller;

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

  List<MediaListEntryWithMedia>? _lastSourceEntries;
  String? _lastSortType;
  bool? _lastSortAscending;
  TitleLanguage? _lastTitleLanguage;
  String? _lastReportedSubTab;
  List<MediaListEntryWithMedia> _cachedSortedEntries = const [];

  String get _sortTypePrefKey => '${widget.mediaType.toLowerCase()}_sort_type';
  String _sortDirPrefKey(String key) =>
      '${widget.mediaType.toLowerCase()}_sort_dir_$key';

  @override
  void initState() {
    super.initState();
    _viewController = AnimationController(
      vsync: this,
      duration: kAnimStandard,
      value: widget.isGridMode ? 1.0 : 0.0,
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
    _controller = MediaListController.forType(widget.mediaType);
    if (widget.initialSubTab != null) {
      _controller.setPendingInitialSubTab(widget.initialSubTab);
    }
    _controller.addListener(_onControllerUpdated);
    AppSettingsService.titleLanguage.addListener(_onTitleLanguageChanged);

    _loadSortSettings().then((_) {
      if (mounted) {
        if (_controller.needsRefresh || _controller.lists.isEmpty) {
          unawaited(
            _controller
                .fetchLists(forceRefresh: _controller.needsRefresh)
                .catchError((_) {}),
          );
        } else {
          _reportActiveSubTab();
          _notifySections();
        }
      }
    });
  }

  void _onViewAnimationStatus(AnimationStatus status) {
    if (mounted &&
        (status == AnimationStatus.completed ||
            status == AnimationStatus.dismissed)) {
      setState(() {});
    }
  }

  @override
  void didUpdateWidget(covariant MediaListTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isGridMode != widget.isGridMode) {
      if (widget.isGridMode) {
        unawaited(_viewController.forward());
      } else {
        unawaited(_viewController.reverse());
      }
    }
    if (oldWidget.mediaType != widget.mediaType) {
      _lastReportedSubTab = null;
      _controller.removeListener(_onControllerUpdated);
      _controller = MediaListController.forType(widget.mediaType);
      if (widget.initialSubTab != null) {
        _controller.setPendingInitialSubTab(widget.initialSubTab);
      }
      _controller.addListener(_onControllerUpdated);
      _loadSortSettings();
      if (_controller.lists.isEmpty || _controller.needsRefresh) {
        unawaited(
          _controller
              .fetchLists(forceRefresh: _controller.needsRefresh)
              .catchError((_) {}),
        );
      } else {
        _reportActiveSubTab();
        _notifySections();
      }
    }
  }

  @override
  void dispose() {
    AppSettingsService.titleLanguage.removeListener(_onTitleLanguageChanged);
    _controller.removeListener(_onControllerUpdated);
    _viewController.removeStatusListener(_onViewAnimationStatus);
    _gridFade.dispose();
    _listFade.dispose();
    _viewController.dispose();
    _gridScrollController.dispose();
    _listScrollController.dispose();
    super.dispose();
  }

  void _onTitleLanguageChanged() {
    if (!mounted) return;
    setState(() {
      _lastSortType = null;
    });
  }

  void _reportActiveSubTab() {
    final encoded = encodeMediaListSubTab(
      status: _controller.activeStatus,
      customList: _controller.activeCustomList,
    );
    if (encoded != null && encoded != _lastReportedSubTab) {
      _lastReportedSubTab = encoded;
      widget.onSubTabChanged?.call(encoded);
    }
  }

  void _onControllerUpdated() {
    if (!mounted) return;
    _reportActiveSubTab();
    _notifySections();
    setState(() {});
    if (_controller.needsRefresh) {
      unawaited(_controller.fetchLists(forceRefresh: true).catchError((_) {}));
    }
  }

  void _notifySections() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.onSectionsChanged?.call(
        _controller.lists
            .where((l) => !l.isCustomList && l.status != null)
            .map((l) => l.status!)
            .toList(),
        _controller.activeStatus,
        _selectSection,
      );
    });
  }

  void _scrollActiveToTop() {
    final controller = widget.isGridMode
        ? _gridScrollController
        : _listScrollController;
    if (controller.hasClients) {
      controller.jumpTo(0);
    }
  }

  void _selectSection(MediaListStatus status) {
    if (_controller.activeStatus == status &&
        _controller.activeCustomList == null) {
      return;
    }
    _controller.setActiveStatus(status);
    _reportActiveSubTab();
    _notifySections();
    _scrollActiveToTop();
  }

  void _toggleSortMenu() {
    setState(() {
      _showSortMenu = !_showSortMenu;
    });
  }

  Future<void> _showItemOptions(
    BuildContext context,
    MediaListEntryWithMedia entry,
  ) async {
    final result = await showMediaOptions(context, entry);
    if (result != null && mounted) {
      final mediaId = entry.media.id;
      if (mediaId != 0) {
        await _controller.updateEntry(mediaId, result);
      }
    }
  }

  Future<void> _loadSortSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      final type = prefs.getString(_sortTypePrefKey);
      final updatedDirections = <String, bool>{};
      for (final key in _sortDirections.keys) {
        final val = prefs.getBool(_sortDirPrefKey(key));
        if (val != null) {
          updatedDirections[key] = val;
        }
      }
      if (type != null || updatedDirections.isNotEmpty) {
        setState(() {
          if (type != null) {
            _sortType = type;
          }
          _sortDirections.addAll(updatedDirections);
        });
      }
    } catch (_) {}
  }

  Future<void> _saveSortSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_sortTypePrefKey, _sortType);
      for (final entry in _sortDirections.entries) {
        await prefs.setBool(_sortDirPrefKey(entry.key), entry.value);
      }
    } catch (_) {}
  }

  List<MediaListEntryWithMedia> _getSortedEntries(
    List<MediaListEntryWithMedia> activeEntries,
  ) {
    final titleLanguage = AppSettingsService.titleLanguage.value;
    final isAscending = _sortDirections[_sortType] ?? false;
    if (identical(_lastSourceEntries, activeEntries) &&
        _lastSortType == _sortType &&
        _lastSortAscending == isAscending &&
        _lastTitleLanguage == titleLanguage) {
      return _cachedSortedEntries;
    }
    final sorted = List<MediaListEntryWithMedia>.from(activeEntries);
    MediaListSortUtils.sortEntries(
      sorted,
      sortType: _sortType,
      isAscending: isAscending,
    );
    _lastSourceEntries = activeEntries;
    _lastSortType = _sortType;
    _lastSortAscending = isAscending;
    _lastTitleLanguage = titleLanguage;
    _cachedSortedEntries = sorted;
    return sorted;
  }

  /// Builds the media list tab view.
  @override
  Widget build(BuildContext context) {
    if (_controller.isLoading) {
      return const AppLoadingIndicator();
    }

    if (_controller.error != null) {
      return AppErrorView(
        message: _controller.error!,
        onRetry: () => _controller.fetchLists(forceRefresh: true),
      );
    }

    if (_controller.lists.isEmpty) {
      final typeLabel = widget.mediaType.toLowerCase();
      return AppErrorView(message: 'No $typeLabel lists found.');
    }

    final activeList = _controller.activeCustomList != null
        ? _controller.lists.firstWhere(
            (l) => l.isCustomList && l.name == _controller.activeCustomList,
            orElse: () => _controller.lists.firstWhere(
              (l) => !l.isCustomList,
              orElse: () => _controller.lists.first,
            ),
          )
        : _controller.lists.firstWhere(
            (l) => l.status == _controller.activeStatus,
            orElse: () => _controller.lists.first,
          );
    final activeName = activeList.name;
    final sortedEntries = _getSortedEntries(activeList.entries);
    final showGrid = widget.isGridMode || _viewController.value != 0.0;
    final showList = !widget.isGridMode || _viewController.value != 1.0;
    final emptyLabel = widget.mediaType.toUpperCase() == 'MANGA'
        ? 'No manga'
        : 'No anime';

    return Stack(
      children: [
        Column(
          children: [
            Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsets.only(
                left: 16,
                right: 4,
                top: 6,
                bottom: 6,
              ),
              decoration: const BoxDecoration(
                color: bgColor,
                border: Border(bottom: BorderSide(color: cardBorderColor)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      activeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: fontTitle(context),
                        fontWeight: FontWeight.bold,
                        color: textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      LucideIcons.sortDesc,
                      color: textPrimary,
                      size: scaledIconSize(context, 22.0),
                    ),
                    onPressed: _toggleSortMenu,
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: borderColor,
                backgroundColor: hoverBgColor,
                onRefresh: () => _controller.fetchLists(forceRefresh: true),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (showList)
                      IgnorePointer(
                        ignoring: widget.isGridMode,
                        child: TickerMode(
                          enabled: !widget.isGridMode,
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
                                    _controller.fetchLists(forceRefresh: true),
                                onEntryUpdated: _controller.updateEntry,
                                onLongPress: _showItemOptions,
                                emptyLabel: emptyLabel,
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (showGrid)
                      IgnorePointer(
                        ignoring: !widget.isGridMode,
                        child: TickerMode(
                          enabled: widget.isGridMode,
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
                                    _controller.fetchLists(forceRefresh: true),
                                onLongPress: _showItemOptions,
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
            _saveSortSettings();
          },
        ),
      ],
    );
  }
}

import 'dart:async';

import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/navigation/navigation.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:material_ui/material_ui.dart';

import '../../api/ffi_core.dart';
import '../../proto/api.pb.dart';
import '../../services/app_settings_service.dart';
import '../../services/floating_notification_service.dart';
import '../../services/genre_service.dart';
import '../../services/search_service.dart';
import '../../services/user_service.dart';
import '../../theme/theme.dart';
import '../../utils/adult_content_filter.dart';
import '../../utils/anilist_url_parser.dart';
import '../../utils/app_navigation.dart';
import 'utils/search_filter_state.dart';
import 'utils/search_sort_options.dart';
import 'widgets/controls/active_dropdown.dart';
import 'widgets/controls/search_sort_button.dart';
import 'widgets/controls/search_top_bar.dart';
import 'widgets/filters/search_filter_sheets.dart';
import 'widgets/filters/search_filters_panel.dart';
import 'widgets/results/search_results_switch.dart';

/// A page that allows users to search for media and filter results.
class SearchPage extends StatefulWidget {
  /// Optional override for fetching genres in tests.
  @visibleForTesting
  final Future<List<String>> Function()? fetchGenresOverride;

  /// Optional override for fetching tags in tests.
  @visibleForTesting
  final Future<List<MediaTag>> Function()? fetchTagsOverride;

  /// Optional override for executing media search in tests.
  @visibleForTesting
  final Future<SearchResult> Function(FetchMediaSearchRequest)?
  searchMediaOverride;

  /// Optional picker callback invoked with a selected entity's AniList URL.
  final ValueChanged<String>? onSelectEntityUrl;

  /// Creates a search page.
  const SearchPage({
    super.key,
    this.fetchGenresOverride,
    this.fetchTagsOverride,
    this.searchMediaOverride,
    this.onSelectEntityUrl,
  });

  /// Creates state for [SearchPage].
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _hasSearchText = false;

  final SearchFilterState _filterState = SearchFilterState();
  final List<String> _allGenres = [];
  final List<MediaTag> _allTags = [];
  bool _showAllFilters = true;
  ActiveDropdown? _activeDropdown;

  late final AnimationController _filtersController;
  late final Animation<double> _filtersAnimation;

  Timer? _debounceTimer;
  Timer? _retryTimer;
  String _lastQueryText = '';
  int _searchGeneration = 0;
  bool _hasInitialSearchRun = false;
  final ScrollController _scrollController = ScrollController();
  final List<MediaMin> _mediaResults = [];
  final List<Studio> _studioResults = [];
  final List<Character> _characterResults = [];
  final List<Staff> _staffResults = [];
  final List<SocialUser> _userResults = [];
  int? _viewerId;
  bool _isSearching = false;
  bool _isSearchingMore = false;
  bool _hasNextPage = false;
  int _currentPage = 1;
  String? _searchError;
  bool _lastDisplayAdultContent = false;
  bool _lastEffectiveAdultSearch = false;

  @override
  void initState() {
    super.initState();
    _lastDisplayAdultContent = AppSettingsService.displayAdultContent.value;
    _lastEffectiveAdultSearch =
        AppSettingsService.effectiveIncludeAdultInSearch;
    final defaultAdult = _lastEffectiveAdultSearch ? null : false;
    _filterState.defaultIsAdult = defaultAdult;
    _filterState.isAdult = defaultAdult;
    _loadGenresAndTags();
    if (widget.onSelectEntityUrl != null) {
      UserService.getCachedUserId()
          .then((id) {
            if (mounted && id != null) {
              setState(() => _viewerId = id);
            }
          })
          .catchError((_) {});
    } else {
      UserService.getCachedUserId()
          .then((id) async {
            final resolvedId = id ?? (await UserService.getViewer())?.id;
            if (mounted && resolvedId != null) {
              setState(() => _viewerId = resolvedId);
            }
          })
          .catchError((_) {});
    }
    _searchController.addListener(_onSearchChanged);
    AppNavigation.pendingFiltersVersion.addListener(_checkPendingFilters);
    AppSettingsService.displayLanguageListenable.addListener(
      _onDisplayLanguageChanged,
    );
    AppSettingsService.titleLanguage.addListener(_onTitleLanguageChanged);
    AppSettingsService.adultSearchListenable.addListener(
      _onAdultSearchSettingChanged,
    );
    _filtersController = AnimationController(
      vsync: this,
      duration: kAnimStandard,
    );
    _filtersAnimation = CurvedAnimation(
      parent: _filtersController,
      curve: kCurveSymmetric,
    );
    _filtersController.value = 1.0;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkPendingFilters();
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _retryTimer?.cancel();
    _searchController.removeListener(_onSearchChanged);
    AppNavigation.pendingFiltersVersion.removeListener(_checkPendingFilters);
    AppSettingsService.displayLanguageListenable.removeListener(
      _onDisplayLanguageChanged,
    );
    AppSettingsService.titleLanguage.removeListener(_onTitleLanguageChanged);
    AppSettingsService.adultSearchListenable.removeListener(
      _onAdultSearchSettingChanged,
    );
    _searchController.dispose();
    _searchFocusNode.dispose();
    _filtersController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onDisplayLanguageChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _onTitleLanguageChanged() {
    if (!mounted) return;
    final isMediaType =
        _filterState.searchType == 'ANIME' ||
        _filterState.searchType == 'MANGA';
    final isTitleSort =
        _filterState.sortBy == 'title_romaji' ||
        _filterState.sortBy == 'title_romaji_desc';
    if (isMediaType && isTitleSort) {
      unawaited(_performSearch());
    }
  }

  void _onAdultSearchSettingChanged() {
    if (!mounted) return;
    final nextDisplay = AppSettingsService.displayAdultContent.value;
    final nextEffective = AppSettingsService.effectiveIncludeAdultInSearch;
    if (nextDisplay == _lastDisplayAdultContent &&
        nextEffective == _lastEffectiveAdultSearch) {
      return;
    }
    _lastDisplayAdultContent = nextDisplay;
    _lastEffectiveAdultSearch = nextEffective;

    final isMediaType =
        _filterState.searchType == 'ANIME' ||
        _filterState.searchType == 'MANGA';

    if (!nextDisplay) {
      final hadAdultSelection =
          _filterState.genres.entries.any(
            (e) => e.value != null && isAdultGenre(e.key),
          ) ||
          _allTags.any((t) => t.isAdult && _filterState.tags[t.id] != null);
      final prevIsAdult = _filterState.isAdult;
      setState(() {
        for (final key in _filterState.genres.keys.toList()) {
          if (isAdultGenre(key)) {
            _filterState.genres[key] = null;
          }
        }
        for (final tag in _allTags) {
          if (tag.isAdult && _filterState.tags.containsKey(tag.id)) {
            _filterState.tags[tag.id] = null;
          }
        }
        _filterState.defaultIsAdult = false;
        _filterState.isAdult = false;
      });
      if (isMediaType && (hadAdultSelection || prevIsAdult != false)) {
        unawaited(_performSearch());
      }
      return;
    }

    final nextDefault = nextEffective ? null : false;
    final prevDefault = _filterState.defaultIsAdult;
    final prevIsAdult = _filterState.isAdult;
    final shouldUpdateCurrent = prevIsAdult == prevDefault;
    setState(() {
      _filterState.defaultIsAdult = nextDefault;
      if (shouldUpdateCurrent) {
        _filterState.isAdult = nextDefault;
      }
    });
    if (shouldUpdateCurrent && prevIsAdult != nextDefault && isMediaType) {
      unawaited(_performSearch());
    }
  }

  List<String> get _visibleGenres =>
      AppSettingsService.displayAdultContent.value
      ? _allGenres
      : _allGenres.where((g) => !isAdultGenre(g)).toList();

  List<MediaTag> get _visibleTags =>
      AppSettingsService.displayAdultContent.value
      ? _allTags
      : _allTags.where((t) => !t.isAdult).toList();

  Future<void> _loadGenresAndTags() async {
    try {
      final results = await Future.wait<Object>([
        widget.fetchGenresOverride?.call() ?? GenreService.getGenres(),
        widget.fetchTagsOverride?.call() ?? GenreService.getTags(),
      ]);
      final genresList = results[0] as List<String>;
      final tagsList = results[1] as List<MediaTag>;
      if (mounted) {
        setState(() {
          _allGenres.addAll(genresList);
          _allTags.addAll(tagsList);
          for (final genre in genresList) {
            if (!_filterState.genres.containsKey(genre)) {
              _filterState.genres[genre] = null;
            }
          }
          for (final tag in tagsList) {
            if (!_filterState.tags.containsKey(tag.id)) {
              _filterState.tags[tag.id] = null;
            }
          }
        });
      }
    } catch (_) {}
    if (!_hasInitialSearchRun &&
        AppNavigation.pendingGenre == null &&
        AppNavigation.pendingTagName == null) {
      _hasInitialSearchRun = true;
      await _performSearch();
    }
  }

  void _checkPendingFilters() {
    if (AppNavigation.pendingGenre != null ||
        AppNavigation.pendingTagName != null) {
      setState(() {
        _resetFilterFields();
        _lastQueryText = '';
        _searchController.clear();
        _hasSearchText = false;
        _userResults.clear();

        _filterState.searchType = AppNavigation.pendingSearchType ?? 'ANIME';

        if (AppNavigation.pendingGenre != null) {
          _filterState.genres[AppNavigation.pendingGenre!] = true;
          AppNavigation.pendingGenre = null;
        }

        if (AppNavigation.pendingTagName != null &&
            AppNavigation.pendingTagId != null) {
          _filterState.tags[AppNavigation.pendingTagId!] = true;
          final hasTag = _allTags.any(
            (t) => t.id == AppNavigation.pendingTagId,
          );
          if (!hasTag) {
            _allTags.add(
              MediaTag(
                id: AppNavigation.pendingTagId!,
                name: AppNavigation.pendingTagName!,
                rank: 0,
                isGeneralSpoiler: false,
                isMediaSpoiler: false,
              ),
            );
          }
          AppNavigation.pendingTagId = null;
          AppNavigation.pendingTagName = null;
        }
        AppNavigation.pendingSearchType = null;
      });

      _hasInitialSearchRun = true;
      _performSearch();
    }
  }

  void _onSearchChanged() {
    final text = _searchController.text;
    final hasText = text.isNotEmpty;
    if (hasText != _hasSearchText) {
      setState(() {
        _hasSearchText = hasText;
      });
    }

    final target = AnilistUrlParser.parse(text);
    if (target != null) {
      _debounceTimer?.cancel();
      _lastQueryText = '';
      _searchController.clear();
      _searchFocusNode.unfocus();
      if (widget.onSelectEntityUrl != null) {
        widget.onSelectEntityUrl!(text.trim());
      } else {
        AppNavigation.openAnilistTarget(target, context: context);
      }
      return;
    }

    if (AnilistUrlParser.isAnilistEntityPath(text)) {
      _debounceTimer?.cancel();
      _lastQueryText = '';
      _searchController.clear();
      _searchFocusNode.unfocus();
      AppNavigation.showToast(
        'Invalid AniList link.',
        tone: FloatingToastTone.error,
      );
      return;
    }

    final trimmedText = text.trim();
    if (trimmedText == _lastQueryText) return;
    _lastQueryText = trimmedText;
    _onSearchInputChanged();
  }

  void _onSearchInputChanged() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(kAnimSearchDebounce, _performSearch);
  }

  void _clearSearch() {
    _debounceTimer?.cancel();
    _searchController.clear();
    _searchFocusNode.requestFocus();
  }

  bool get _hasCurrentResults => switch (_filterState.searchType) {
    'STUDIO' => _studioResults.isNotEmpty,
    'CHARACTER' => _characterResults.isNotEmpty,
    'STAFF' => _staffResults.isNotEmpty,
    'USER' => _userResults.isNotEmpty,
    _ => _mediaResults.isNotEmpty,
  };

  void _clearAllResultLists() {
    _mediaResults.clear();
    _studioResults.clear();
    _characterResults.clear();
    _staffResults.clear();
    _userResults.clear();
  }

  void _applySearchPayload(SearchPagePayload payload, {required bool append}) {
    if (payload.studios != null) {
      if (!append) _studioResults.clear();
      _studioResults.addAll(payload.studios!);
    } else if (payload.characters != null) {
      if (!append) _characterResults.clear();
      _characterResults.addAll(payload.characters!);
    } else if (payload.staff != null) {
      if (!append) _staffResults.clear();
      _staffResults.addAll(payload.staff!);
    } else if (payload.users != null) {
      if (!append) _userResults.clear();
      _userResults.addAll(payload.users!);
    } else if (payload.media != null) {
      if (!append) _mediaResults.clear();
      _mediaResults.addAll(payload.media!);
    }
    _hasNextPage = payload.hasNextPage;
  }

  Future<SearchPagePayload> _runSearchPage(
    int page, {
    void Function(SearchPagePayload fresh)? onBackgroundUpdated,
    void Function(Object error)? onBackgroundError,
  }) {
    return executeTypedSearch(
      searchType: _filterState.searchType,
      page: page,
      query: _searchController.text,
      sortBy: _filterState.sortBy,
      formats: _filterState.formats,
      status: _filterState.status,
      onList: _filterState.onList,
      scoreMin: _filterState.scoreMin,
      scoreMax: _filterState.scoreMax,
      season: _filterState.season,
      startYearMin: _filterState.startYearMin,
      startYearMax: _filterState.startYearMax,
      countMin: _filterState.countMin,
      countMax: _filterState.countMax,
      durationMin: _filterState.durationMin,
      durationMax: _filterState.durationMax,
      isAdult: AppSettingsService.displayAdultContent.value
          ? _filterState.isAdult
          : false,
      isBirthday: _filterState.isBirthday,
      genres: _filterState.genres,
      tags: _filterState.tags,
      allTags: _allTags,
      minTagPercentage: _filterState.minTagPercentage,
      searchMediaOverride: widget.searchMediaOverride,
      onBackgroundUpdated: onBackgroundUpdated,
      onBackgroundError: onBackgroundError,
    );
  }

  Future<void> _performSearch() async {
    _retryTimer?.cancel();
    _retryTimer = null;
    final gen = ++_searchGeneration;
    if (mounted) {
      setState(() {
        _isSearching = true;
        _isSearchingMore = false;
        _searchError = null;
      });
    }
    try {
      final payload = await _runSearchPage(
        1,
        onBackgroundUpdated: (fresh) {
          if (!mounted || gen != _searchGeneration) return;
          setState(() {
            _applySearchPayload(fresh, append: false);
            _currentPage = 1;
            _isSearching = false;
          });
        },
        onBackgroundError: (error) {
          if (!mounted || gen != _searchGeneration) return;
          if (error is RateLimitException) {
            AppNavigation.showRateLimitToast();
          }
        },
      );
      if (!mounted || gen != _searchGeneration) return;
      setState(() {
        _applySearchPayload(payload, append: false);
        _currentPage = 1;
        _isSearching = false;
      });
    } on RateLimitException catch (e) {
      if (!mounted || gen != _searchGeneration) return;
      if (_hasCurrentResults) {
        setState(() {
          _isSearching = false;
          _searchError = null;
        });
        AppNavigation.showRateLimitToast();
        return;
      }
      setState(() {
        _isSearching = true;
        _searchError = null;
      });
      AppNavigation.showDelayedLoadToast();
      final retrySeconds = e.retryAfterSeconds > 0 ? e.retryAfterSeconds : 60;
      _retryTimer = Timer(
        Duration(seconds: retrySeconds),
        () => unawaited(_performSearch()),
      );
    } catch (e) {
      if (!mounted || gen != _searchGeneration) return;
      setState(() {
        _searchError = e.toString();
        _clearAllResultLists();
        _hasNextPage = false;
        _currentPage = 1;
        _isSearching = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_isSearchingMore || !_hasNextPage) return;
    final generation = _searchGeneration;
    setState(() {
      _isSearchingMore = true;
    });
    try {
      final payload = await _runSearchPage(_currentPage + 1);
      if (!mounted || generation != _searchGeneration) return;
      setState(() {
        _applySearchPayload(payload, append: true);
        _currentPage++;
        _isSearchingMore = false;
      });
    } on RateLimitException {
      if (!mounted || generation != _searchGeneration) return;
      setState(() {
        _isSearchingMore = false;
      });
      AppNavigation.showRateLimitToast();
    } catch (_) {
      if (!mounted || generation != _searchGeneration) return;
      setState(() {
        _isSearchingMore = false;
      });
    }
  }

  void _toggleDropdown(ActiveDropdown type) {
    setState(() => _activeDropdown = _activeDropdown == type ? null : type);
  }

  void _resetFilterFields() {
    _filterState.resetFilters();
    _activeDropdown = null;
    _studioResults.clear();
    _characterResults.clear();
    _staffResults.clear();
  }

  Future<void> _openFilterSheet(
    Future<bool> Function(BuildContext, SearchFilterState) open,
  ) async {
    setState(() => _activeDropdown = null);
    if (await open(context, _filterState) && mounted) setState(() {});
  }

  /// Builds the search page layout.
  @override
  Widget build(BuildContext context) {
    final double paddingVal = getResponsiveSize(context, 16.0);

    return GestureDetector(
      onTap: () {
        if (_activeDropdown != null) {
          _toggleDropdown(_activeDropdown!);
        }
      },
      behavior: HitTestBehavior.translucent,
      child: Scaffold(
        backgroundColor: bgColor,
        body: SafeArea(
          top: widget.onSelectEntityUrl == null,
          child: Stack(
            children: [
              Column(
                children: [
                  SearchTopBar(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    hasSearchText: _hasSearchText,
                    onClear: _clearSearch,
                    sortButton: SearchSortButton(
                      isActive: _activeDropdown == ActiveDropdown.sort,
                      sortBy: _filterState.sortBy,
                      onPressed: () => _toggleDropdown(ActiveDropdown.sort),
                    ),
                  ),
                  Expanded(
                    child: PagedScrollListener(
                      onLoadMore: _loadMore,
                      hasMore: _hasNextPage,
                      isLoading: _isSearchingMore || _isSearching,
                      child: CustomScrollView(
                        controller: _scrollController,
                        slivers: [
                          SliverToBoxAdapter(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 16.0),
                                SearchFiltersPanel(
                                  paddingVal: paddingVal,
                                  filterState: _filterState,
                                  onSearchTypeChanged: (value) {
                                    setState(() {
                                      _filterState.switchSearchType(value);
                                      _clearAllResultLists();
                                    });
                                    _performSearch();
                                  },
                                  filtersAnimation: _filtersAnimation,
                                  activeDropdown: _activeDropdown,
                                  allTags: _visibleTags,
                                  showAdultFilter: AppSettingsService
                                      .displayAdultContent
                                      .value,
                                  onToggleDropdown: _toggleDropdown,
                                  onUpdateFilter: setState,
                                  onBirthdayChanged: (val) {
                                    setState(() {
                                      _filterState.isBirthday = val;
                                    });
                                    _performSearch();
                                  },
                                  showGenreBottomSheet: () => _openFilterSheet(
                                    (ctx, state) =>
                                        SearchFilterSheets.showGenres(
                                          ctx,
                                          filterState: state,
                                          allGenres: _visibleGenres,
                                        ),
                                  ),
                                  showTagBottomSheet: () => _openFilterSheet(
                                    (ctx, state) => SearchFilterSheets.showTags(
                                      ctx,
                                      filterState: state,
                                      allTags: _visibleTags,
                                    ),
                                  ),
                                  showAllFilters: _showAllFilters,
                                  onToggleFilters: () {
                                    if (_showAllFilters) {
                                      _filtersController.reverse();
                                      setState(() {
                                        _showAllFilters = false;
                                        _activeDropdown = null;
                                      });
                                    } else {
                                      setState(() {
                                        _showAllFilters = true;
                                      });
                                      _filtersController.forward();
                                    }
                                  },
                                  onReset: () => setState(_resetFilterFields),
                                  onApply: _performSearch,
                                ),
                                const SizedBox(height: 16.0),
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: paddingVal,
                                  ),
                                  child: const Divider(
                                    color: cardBorderColor,
                                    height: 1.0,
                                  ),
                                ),
                                const SizedBox(height: 16.0),
                              ],
                            ),
                          ),
                          SearchResultsSwitch(
                            searchType: _filterState.searchType,
                            studioResults: _studioResults,
                            characterResults: _characterResults,
                            staffResults: _staffResults,
                            userResults: _userResults,
                            mediaResults: _mediaResults,
                            isSearching: _isSearching,
                            isSearchingMore: _isSearchingMore,
                            searchError: _searchError,
                            onRetry: _performSearch,
                            viewerId: _viewerId,
                            onSelectEntityUrl: widget.onSelectEntityUrl,
                          ),
                          const SliverToBoxAdapter(
                            child: SizedBox(height: 100),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              SortMenuOverlay(
                visible: _activeDropdown == ActiveDropdown.sort,
                options:
                    searchSortOptions[_filterState.searchType] ??
                    searchSortOptions['ANIME']!,
                activeSortType: _filterState.sortBy,
                onDismiss: () => _toggleDropdown(ActiveDropdown.sort),
                onSelected: (val) {
                  setState(() {
                    _filterState.sortBy = val;
                  });
                  _performSearch();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

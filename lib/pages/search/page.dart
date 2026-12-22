import 'dart:async';

import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/navigation/navigation.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:material_ui/material_ui.dart';

import '../../api/ffi_core.dart';
import '../../proto/api.pb.dart';
import '../../services/app_settings_service.dart';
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
import 'widgets/filters/search_filters_panel.dart';
import 'widgets/filters/tri_state_filter_sheet.dart';
import 'widgets/results/character_results_list.dart';
import 'widgets/results/search_results_list.dart';
import 'widgets/results/staff_results_list.dart';
import 'widgets/results/studio_results_list.dart';
import 'widgets/results/user_results_list.dart';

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

  @override
  void initState() {
    super.initState();
    final defaultAdult = AppSettingsService.effectiveIncludeAdultInSearch
        ? null
        : false;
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
      UserService.getViewer()
          .then((v) {
            if (mounted && v != null) {
              setState(() => _viewerId = v.id);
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
    final isMediaType =
        _filterState.searchType == 'ANIME' ||
        _filterState.searchType == 'MANGA';

    if (!AppSettingsService.displayAdultContent.value) {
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
      if (isMediaType) {
        unawaited(_performSearch());
      }
      return;
    }

    final nextDefault = AppSettingsService.effectiveIncludeAdultInSearch
        ? null
        : false;
    final prevDefault = _filterState.defaultIsAdult;
    final shouldUpdateCurrent = _filterState.isAdult == prevDefault;
    setState(() {
      _filterState.defaultIsAdult = nextDefault;
      if (shouldUpdateCurrent) {
        _filterState.isAdult = nextDefault;
      }
    });
    if (shouldUpdateCurrent && isMediaType) {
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
      final genresList =
          await (widget.fetchGenresOverride?.call() ??
              GenreService.getGenres());
      final tagsList =
          await (widget.fetchTagsOverride?.call() ?? GenreService.getTags());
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
      AppNavigation.showSnackBar('Invalid AniList link.');
      return;
    }

    if (text == _lastQueryText) return;
    _lastQueryText = text;
    _onSearchInputChanged();
  }

  void _onSearchInputChanged() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), _performSearch);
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
    setState(() {
      if (_activeDropdown == type) {
        _activeDropdown = null;
      } else {
        _activeDropdown = type;
      }
    });
  }

  void _resetFilterFields() {
    _filterState.resetFilters();
    _activeDropdown = null;
    _studioResults.clear();
    _characterResults.clear();
    _staffResults.clear();
  }

  void _resetAllFilters() {
    setState(_resetFilterFields);
  }

  Future<void> _showGenreBottomSheet() async {
    setState(() {
      _activeDropdown = null;
    });

    final result = await TriStateFilterSheet.showGenres(
      context,
      initialGenres: _filterState.genres,
      allGenres: _visibleGenres,
    );

    if (result != null && mounted) {
      setState(() {
        _filterState.genres.clear();
        _filterState.genres.addAll(result);
      });
    }
  }

  Future<void> _showTagBottomSheet() async {
    setState(() {
      _activeDropdown = null;
    });

    final result = await TriStateFilterSheet.showTags(
      context,
      initialTags: _filterState.tags,
      initialMinPercentage: _filterState.minTagPercentage,
      allTags: _visibleTags,
    );

    if (result != null && mounted) {
      setState(() {
        _filterState.tags.clear();
        _filterState.tags.addAll(result.tags);
        _filterState.minTagPercentage = result.minPercentage;
      });
    }
  }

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
                      child: SingleChildScrollView(
                        controller: _scrollController,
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
                              showAdultFilter:
                                  AppSettingsService.displayAdultContent.value,
                              onToggleDropdown: _toggleDropdown,
                              onUpdateFilter: setState,
                              onBirthdayChanged: (val) {
                                setState(() {
                                  _filterState.isBirthday = val;
                                });
                                _performSearch();
                              },
                              showGenreBottomSheet: _showGenreBottomSheet,
                              showTagBottomSheet: _showTagBottomSheet,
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
                              onReset: _resetAllFilters,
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
                                thickness: 1.0,
                              ),
                            ),
                            const SizedBox(height: 16.0),
                            _buildResultsList(),
                          ],
                        ),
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

  Widget _buildResultsList() {
    return switch (_filterState.searchType) {
      'STUDIO' => StudioResultsList(
        studioResults: _studioResults,
        isSearching: _isSearching,
        isSearchingMore: _isSearchingMore,
        searchError: _searchError,
        onRetry: _performSearch,
        onSelectEntityUrl: widget.onSelectEntityUrl,
      ),
      'CHARACTER' => CharacterResultsList(
        characterResults: _characterResults,
        isSearching: _isSearching,
        isSearchingMore: _isSearchingMore,
        searchError: _searchError,
        onRetry: _performSearch,
        onSelectEntityUrl: widget.onSelectEntityUrl,
      ),
      'STAFF' => StaffResultsList(
        staffResults: _staffResults,
        isSearching: _isSearching,
        isSearchingMore: _isSearchingMore,
        searchError: _searchError,
        onRetry: _performSearch,
        onSelectEntityUrl: widget.onSelectEntityUrl,
      ),
      'USER' => UserResultsList(
        userResults: _userResults,
        isSearching: _isSearching,
        isSearchingMore: _isSearchingMore,
        searchError: _searchError,
        onRetry: _performSearch,
        viewerId: _viewerId,
        onUserTap: widget.onSelectEntityUrl != null
            ? (user) {
                final slug = user.name.isNotEmpty
                    ? Uri.encodeComponent(user.name)
                    : '${user.id}';
                widget.onSelectEntityUrl!('https://anilist.co/user/$slug');
              }
            : null,
      ),
      _ => SearchResultsList(
        mediaResults: _mediaResults,
        isSearching: _isSearching,
        isSearchingMore: _isSearchingMore,
        searchError: _searchError,
        onRetry: _performSearch,
        onSelectEntityUrl: widget.onSelectEntityUrl,
      ),
    };
  }
}

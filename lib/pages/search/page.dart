import 'dart:async';

import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/navigation/navigation.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:material_ui/material_ui.dart';

import '../../api/ffi_core.dart';
import '../../proto/api.pb.dart';
import '../../services/genre_service.dart';
import '../../services/search_service.dart';
import '../../services/user_service.dart';
import '../../theme/theme.dart';
import '../../utils/anilist_url_parser.dart';
import '../../utils/app_navigation.dart';
import 'utils/search_sort_options.dart';
import 'widgets/common/active_dropdown.dart';
import 'widgets/layout/character_results_list.dart';
import 'widgets/layout/search_filters_panel.dart';
import 'widgets/layout/search_results_list.dart';
import 'widgets/layout/search_sort_button.dart';
import 'widgets/layout/search_top_bar.dart';
import 'widgets/layout/staff_results_list.dart';
import 'widgets/layout/studio_results_list.dart';
import 'widgets/layout/user_results_list.dart';
import 'widgets/panels/genre_filter_sheet.dart';
import 'widgets/panels/tag_filter_sheet.dart';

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

class _SearchPageState extends State<SearchPage> with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _hasSearchText = false;
  String _searchType = 'ANIME';
  bool? _onList;
  final Map<String, bool?> _formats = {
    'TV': null,
    'MOVIE': null,
    'SPECIAL': null,
    'OVA': null,
    'ONA': null,
    'MUSIC': null,
    'MANGA': null,
    'NOVEL': null,
    'ONE_SHOT': null,
  };
  final List<String> _allGenres = [];
  final List<MediaTag> _allTags = [];
  final Map<String, bool?> _genres = {};
  final Map<int, bool?> _tags = {};
  int _minTagPercentage = 18;

  ActiveDropdown? _activeDropdown;
  bool _showAllFilters = true;
  String _sortBy = 'search_match';
  String? _status;
  String? _season;
  int? _startYearMin;
  int? _startYearMax;
  int? _countMin;
  int? _countMax;
  int? _durationMin;
  int? _durationMax;
  double? _scoreMin;
  double? _scoreMax;
  bool? _isAdult;
  bool? _isBirthday;

  final LayerLink _formatLayerLink = LayerLink();
  final LayerLink _statusLayerLink = LayerLink();
  final LayerLink _seasonLayerLink = LayerLink();
  final LayerLink _yearLayerLink = LayerLink();
  final LayerLink _countLayerLink = LayerLink();
  final LayerLink _durationLayerLink = LayerLink();
  final LayerLink _scoreLayerLink = LayerLink();
  late final AnimationController _sortMenuController;
  late final Animation<double> _sortMenuAnimation;
  late final Animation<double> _iconsFade;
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
    _sortMenuController = AnimationController(
      vsync: this,
      duration: kAnimStandard,
    );
    _sortMenuAnimation = CurvedAnimation(
      parent: _sortMenuController,
      curve: kCurveSymmetric,
    );
    _iconsFade = CurvedAnimation(
      parent: _sortMenuController,
      curve: const Interval(0.5, 1.0, curve: Curves.easeIn),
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
    _searchController.dispose();
    _searchFocusNode.dispose();
    _sortMenuController.dispose();
    _filtersController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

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
            if (!_genres.containsKey(genre)) {
              _genres[genre] = null;
            }
          }
          for (final tag in tagsList) {
            if (!_tags.containsKey(tag.id)) {
              _tags[tag.id] = null;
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

        _searchType = AppNavigation.pendingSearchType ?? 'ANIME';

        if (AppNavigation.pendingGenre != null) {
          _genres[AppNavigation.pendingGenre!] = true;
          AppNavigation.pendingGenre = null;
        }

        if (AppNavigation.pendingTagName != null &&
            AppNavigation.pendingTagId != null) {
          _tags[AppNavigation.pendingTagId!] = true;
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

  bool get _hasCurrentResults => switch (_searchType) {
    'STUDIO' => _studioResults.isNotEmpty,
    'CHARACTER' => _characterResults.isNotEmpty,
    'STAFF' => _staffResults.isNotEmpty,
    'USER' => _userResults.isNotEmpty,
    _ => _mediaResults.isNotEmpty,
  };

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
      searchType: _searchType,
      page: page,
      query: _searchController.text,
      sortBy: _sortBy,
      formats: _formats,
      status: _status,
      onList: _onList,
      scoreMin: _scoreMin,
      scoreMax: _scoreMax,
      season: _season,
      startYearMin: _startYearMin,
      startYearMax: _startYearMax,
      countMin: _countMin,
      countMax: _countMax,
      durationMin: _durationMin,
      durationMax: _durationMax,
      isAdult: _isAdult,
      isBirthday: _isBirthday,
      genres: _genres,
      tags: _tags,
      allTags: _allTags,
      minTagPercentage: _minTagPercentage,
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
        _mediaResults.clear();
        _studioResults.clear();
        _characterResults.clear();
        _staffResults.clear();
        _userResults.clear();
        _hasNextPage = false;
        _currentPage = 1;
        _isSearching = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_isSearchingMore || !_hasNextPage) return;
    setState(() {
      _isSearchingMore = true;
    });
    try {
      final payload = await _runSearchPage(_currentPage + 1);
      if (!mounted) return;
      setState(() {
        _applySearchPayload(payload, append: true);
        _currentPage++;
        _isSearchingMore = false;
      });
    } on RateLimitException {
      if (!mounted) return;
      setState(() {
        _isSearchingMore = false;
      });
      AppNavigation.showRateLimitToast();
    } catch (_) {
      if (mounted) {
        setState(() {
          _isSearchingMore = false;
        });
      }
    }
  }

  void _toggleDropdown(ActiveDropdown type) {
    if (type == ActiveDropdown.sort) {
      if (_activeDropdown == ActiveDropdown.sort) {
        _sortMenuController.reverse().then((_) {
          if (mounted) {
            setState(() {
              _activeDropdown = null;
            });
          }
        });
      } else {
        setState(() {
          _activeDropdown = ActiveDropdown.sort;
        });
        _sortMenuController.forward();
      }
      return;
    }

    setState(() {
      if (_activeDropdown == type) {
        _activeDropdown = null;
      } else {
        if (_activeDropdown == ActiveDropdown.sort) {
          _sortMenuController.reverse();
        }
        _activeDropdown = type;
      }
    });
  }

  bool _hasActiveFilters() {
    if (_onList != null) return true;
    if (_formats.values.any((val) => val != null)) return true;
    if (_status != null) return true;
    if (_season != null) return true;
    if (_startYearMin != null || _startYearMax != null) return true;
    if (_countMin != null || _countMax != null) return true;
    if (_durationMin != null || _durationMax != null) return true;
    if (_scoreMin != null || _scoreMax != null) return true;
    if (_isAdult != null) return true;
    if (_isBirthday != null) return true;
    if (_genres.values.any((val) => val != null)) return true;
    if (_tags.values.any((val) => val != null)) return true;
    if (_minTagPercentage != 18) return true;
    return false;
  }

  void _resetFilterFields() {
    _onList = null;
    _formats.updateAll((key, val) => null);
    _status = null;
    _season = null;
    _startYearMin = null;
    _startYearMax = null;
    _countMin = null;
    _countMax = null;
    _durationMin = null;
    _durationMax = null;
    _scoreMin = null;
    _scoreMax = null;
    _isAdult = null;
    _isBirthday = null;
    _genres.updateAll((key, val) => null);
    _tags.updateAll((key, val) => null);
    _minTagPercentage = 18;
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

    final Map<String, bool?>? result =
        await showModalBottomSheet<Map<String, bool?>>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (BuildContext context) {
            return DraggableScrollableSheet(
              initialChildSize: 0.65,
              minChildSize: 0.3,
              maxChildSize: 0.85,
              expand: false,
              builder: (context, scrollController) {
                return GenreFilterSheet(
                  initialGenres: _genres,
                  allGenres: _allGenres,
                  scrollController: scrollController,
                );
              },
            );
          },
        );

    if (result != null) {
      setState(() {
        _genres.clear();
        _genres.addAll(result);
      });
    }
  }

  Future<void> _showTagBottomSheet() async {
    setState(() {
      _activeDropdown = null;
    });

    final Map<String, dynamic>? result =
        await showModalBottomSheet<Map<String, dynamic>>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (BuildContext context) {
            return DraggableScrollableSheet(
              initialChildSize: 0.65,
              minChildSize: 0.3,
              maxChildSize: 0.85,
              expand: false,
              builder: (context, scrollController) {
                return TagFilterSheet(
                  initialTags: _tags,
                  initialMinPercentage: _minTagPercentage,
                  allTags: _allTags,
                  scrollController: scrollController,
                );
              },
            );
          },
        );

    if (result != null) {
      setState(() {
        _tags.clear();
        _tags.addAll(result['tags'] as Map<int, bool?>);
        _minTagPercentage = result['minPercentage'] as int;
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
                      sortBy: _sortBy,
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
                              searchType: _searchType,
                              onSearchTypeChanged: (value) {
                                setState(() {
                                  _searchType = value;
                                  _countMin = null;
                                  _countMax = null;
                                  _durationMin = null;
                                  _durationMax = null;
                                  _formats.updateAll((key, val) => null);
                                  _isBirthday = null;
                                  _sortBy = 'search_match';
                                  _mediaResults.clear();
                                  _studioResults.clear();
                                  _characterResults.clear();
                                  _staffResults.clear();
                                  _userResults.clear();
                                });
                                _performSearch();
                              },
                              filtersAnimation: _filtersAnimation,
                              formats: _formats,
                              status: _status,
                              onList: _onList,
                              scoreMin: _scoreMin,
                              scoreMax: _scoreMax,
                              activeDropdown: _activeDropdown,
                              formatLayerLink: _formatLayerLink,
                              statusLayerLink: _statusLayerLink,
                              scoreLayerLink: _scoreLayerLink,
                              onToggleDropdown: _toggleDropdown,
                              onFormatChanged: (key, state) {
                                setState(() {
                                  _formats[key] = state;
                                });
                              },
                              onStatusChanged: (status) {
                                setState(() {
                                  _status = status;
                                });
                              },
                              onOnListChanged: (val) {
                                setState(() {
                                  _onList = val;
                                });
                              },
                              onScoreChanged: (min, max) {
                                setState(() {
                                  if (min == 0.0 && max == 10.0) {
                                    _scoreMin = null;
                                    _scoreMax = null;
                                  } else {
                                    _scoreMin = min;
                                    _scoreMax = max;
                                  }
                                });
                              },
                              season: _season,
                              startYearMin: _startYearMin,
                              startYearMax: _startYearMax,
                              seasonLayerLink: _seasonLayerLink,
                              yearLayerLink: _yearLayerLink,
                              onSeasonChanged: (season) {
                                setState(() {
                                  _season = season;
                                });
                              },
                              onYearChanged: (min, max) {
                                setState(() {
                                  final int maxLimit = DateTime.now().year + 1;
                                  if (min == 1917 && max == maxLimit) {
                                    _startYearMin = null;
                                    _startYearMax = null;
                                  } else {
                                    _startYearMin = min;
                                    _startYearMax = max;
                                  }
                                });
                              },
                              countMin: _countMin,
                              countMax: _countMax,
                              durationMin: _durationMin,
                              durationMax: _durationMax,
                              countLayerLink: _countLayerLink,
                              durationLayerLink: _durationLayerLink,
                              onCountChanged: (min, max) {
                                setState(() {
                                  _countMin = min;
                                  _countMax = max;
                                });
                              },
                              onDurationChanged: (min, max) {
                                setState(() {
                                  _durationMin = min;
                                  _durationMax = max;
                                });
                              },
                              isAdult: _isAdult,
                              onAdultChanged: (val) {
                                setState(() {
                                  _isAdult = val;
                                });
                              },
                              isBirthday: _isBirthday,
                              onBirthdayChanged: (val) {
                                setState(() {
                                  _isBirthday = val;
                                });
                                _performSearch();
                              },
                              genres: _genres,
                              tags: _tags,
                              allTags: _allTags,
                              showGenreBottomSheet: _showGenreBottomSheet,
                              showTagBottomSheet: _showTagBottomSheet,
                              showAllFilters: _showAllFilters,
                              hasActiveFilters: _hasActiveFilters(),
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
                            if (_searchType == 'STUDIO')
                              StudioResultsList(
                                studioResults: _studioResults,
                                isSearching: _isSearching,
                                isSearchingMore: _isSearchingMore,
                                searchError: _searchError,
                                onRetry: _performSearch,
                                onSelectEntityUrl: widget.onSelectEntityUrl,
                              )
                            else if (_searchType == 'CHARACTER')
                              CharacterResultsList(
                                characterResults: _characterResults,
                                isSearching: _isSearching,
                                isSearchingMore: _isSearchingMore,
                                searchError: _searchError,
                                onRetry: _performSearch,
                                onSelectEntityUrl: widget.onSelectEntityUrl,
                              )
                            else if (_searchType == 'STAFF')
                              StaffResultsList(
                                staffResults: _staffResults,
                                isSearching: _isSearching,
                                isSearchingMore: _isSearchingMore,
                                searchError: _searchError,
                                onRetry: _performSearch,
                                onSelectEntityUrl: widget.onSelectEntityUrl,
                              )
                            else if (_searchType == 'USER')
                              UserResultsList(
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
                                        widget.onSelectEntityUrl!(
                                          'https://anilist.co/user/$slug',
                                        );
                                      }
                                    : null,
                              )
                            else
                              SearchResultsList(
                                mediaResults: _mediaResults,
                                isSearching: _isSearching,
                                isSearchingMore: _isSearchingMore,
                                searchError: _searchError,
                                onRetry: _performSearch,
                                onSelectEntityUrl: widget.onSelectEntityUrl,
                              ),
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
                    searchSortOptions[_searchType] ??
                    searchSortOptions['ANIME']!,
                activeSortType: _sortBy,
                sizeAnimation: _sortMenuAnimation,
                fadeAnimation: _iconsFade,
                onDismiss: () => _toggleDropdown(ActiveDropdown.sort),
                onSelected: (val) {
                  setState(() {
                    _sortBy = val;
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

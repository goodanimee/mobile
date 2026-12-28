import 'package:goodanime/components/detail/detail.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../api/ffi_core.dart';
import '../../services/app_settings_service.dart';
import '../../services/character_service.dart';
import '../../theme/theme.dart';
import '../../utils/adult_content_filter.dart';
import '../../utils/app_navigation.dart';
import '../../utils/detail_page_helpers.dart';
import 'tabs/info_tab.dart';
import 'tabs/media_tab.dart';
import 'widgets/language_fab.dart';
import 'widgets/language_sheet.dart';

/// A page displaying details for a character
class CharacterPage extends StatefulWidget {
  /// The character ID
  final int? characterId;

  /// Initial minimal character data
  final CharacterMin? character;

  /// Optional override for loading character details in widget tests.
  @visibleForTesting
  final Future<Character> Function(int characterId, int page)?
  fetchCharacterOverride;

  /// Creates a character page
  const CharacterPage({
    super.key,
    this.characterId,
    this.character,
    this.fetchCharacterOverride,
  });

  /// Creates state for [CharacterPage].
  @override
  State<CharacterPage> createState() => _CharacterPageState();
}

class _CharacterPageState extends State<CharacterPage> {
  final ScrollController _scrollController = ScrollController();
  final DetailFetchController _fetchController = DetailFetchController();
  int _selectedTabIndex = 0;
  bool _isFavouriteLoading = false;
  bool _isLoading = true;
  Character? _character;
  String? _error;

  int _mediaPage = 1;
  bool _hasNextMediaPage = false;
  bool _isFetchingMoreMedia = false;
  bool _hasNonAdultMediaOnFirstPage = true;
  String _selectedLanguage = 'Japanese';

  @override
  void initState() {
    super.initState();
    AppSettingsService.displayLanguageListenable.addListener(
      _onDisplayLanguageChanged,
    );
    AppSettingsService.displayAdultContent.addListener(
      _onDisplayAdultContentChanged,
    );
    _fetchCharacterDetails();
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

  int? get _resolvedId => widget.characterId ?? widget.character?.id;

  List<String> get _availableLanguages {
    final edges = filterFilmographyByAdult<CharacterMediaEdge>(
      _character?.media?.edges ?? [],
      displayAdult: AppSettingsService.displayAdultContent.value,
      hasNonAdultOnFirstPage: _hasNonAdultMediaOnFirstPage,
      isAdult: (edge) => edge.node?.isAdult ?? false,
    );
    final languages = <String>{};
    for (final edge in edges) {
      for (final va in edge.voiceActors) {
        if (va.languageV2 != null && va.languageV2!.isNotEmpty) {
          languages.add(va.languageV2!);
        }
      }
    }
    final list = languages.toList();
    list.sort((a, b) {
      if (a.toLowerCase() == 'japanese') return -1;
      if (b.toLowerCase() == 'japanese') return 1;
      return a.compareTo(b);
    });
    return list;
  }

  void _showLanguageSelector() {
    final languages = _availableLanguages;
    if (languages.isEmpty) return;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: transparentColor,
      builder: (context) => CharacterLanguageSheet(
        languages: languages,
        selectedLanguage: _selectedLanguage,
        onLanguageSelected: (language) {
          setState(() {
            _selectedLanguage = language;
          });
        },
      ),
    );
  }

  void _onLoadMore() {
    if (_character == null || _isLoading) return;
    if (_selectedTabIndex == 1) {
      _loadMoreMedia();
    }
  }

  Future<void> _fetchCharacterDetails() async {
    final id = _resolvedId;
    if (id == null) {
      setState(() {
        _error = 'Invalid character identifier';
        _isLoading = false;
      });
      return;
    }

    await _fetchController.load<Character>(
      context: () => context,
      isMounted: () => mounted,
      fetch: (onBackgroundUpdated, onBackgroundError) {
        if (widget.fetchCharacterOverride != null) {
          return widget.fetchCharacterOverride!(id, 1);
        }
        return CharacterService.getCharacterDetails(
          id,
          1,
          onBackgroundUpdated: onBackgroundUpdated,
          onBackgroundError: onBackgroundError,
        );
      },
      hasData: () => _character != null,
      onData: (data, {required isBackgroundUpdate}) {
        setState(() {
          if (isBackgroundUpdate && _mediaPage > 1 && _character != null) {
            _character = data.copyWith(media: _character!.media);
          } else {
            _character = data;
            _hasNextMediaPage = data.media?.pageInfo.hasNextPage ?? false;
            _hasNonAdultMediaOnFirstPage = (data.media?.edges ?? []).any(
              (e) => e.node != null && !e.node!.isAdult,
            );
            _mediaPage = 1;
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
      errorPrefix: 'Failed to load character details',
      errorToastMessage: 'Failed to load character details.',
    );
  }

  Future<void> _loadMoreMedia() async {
    final id = _resolvedId;
    if (_isFetchingMoreMedia ||
        !_hasNextMediaPage ||
        _character == null ||
        id == null) {
      return;
    }

    setState(() {
      _isFetchingMoreMedia = true;
    });

    try {
      final data = widget.fetchCharacterOverride != null
          ? await widget.fetchCharacterOverride!(id, _mediaPage + 1)
          : await CharacterService.getCharacterDetails(id, _mediaPage + 1);

      if (mounted) {
        setState(() {
          final currentMedia = _character!.media;
          if (currentMedia != null && data.media != null) {
            final newEdges = [...currentMedia.edges, ...data.media!.edges];
            _character = _character!.copyWith(
              media: CharacterMediaConnection(
                edges: newEdges,
                pageInfo: data.media!.pageInfo,
              ),
            );
          }
          _mediaPage++;
          _hasNextMediaPage = data.media?.pageInfo.hasNextPage ?? false;
          _isFetchingMoreMedia = false;
        });
      }
    } on RateLimitException {
      if (mounted) {
        setState(() => _isFetchingMoreMedia = false);
        AppNavigation.showRateLimitToast();
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isFetchingMoreMedia = false;
        });
      }
    }
  }

  Future<void> _toggleFavourite() async {
    final id = _character?.id ?? _resolvedId;
    if (id == null) return;

    await DetailPageHelpers.toggleFavourite<Character>(
      isMounted: () => mounted,
      current: _character,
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
      applyState: (value) => setState(() => _character = value),
      performToggle: (_) => CharacterService.toggleFavouriteCharacter(id),
    );
  }

  Widget _buildActiveTab() {
    final String stateKey;
    final Widget content;

    if (_isLoading && _character == null) {
      stateKey = 'loading';
      content = Skeleton.tabContent();
    } else if (_error != null && _character == null) {
      stateKey = 'error';
      content = Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: AppErrorView(
          message: _error!,
          onRetry: () {
            setState(() {
              _isLoading = true;
              _error = null;
            });
            _fetchCharacterDetails();
          },
        ),
      );
    } else if (_character == null) {
      stateKey = 'loading';
      content = Skeleton.tabContent();
    } else {
      stateKey = 'tab_$_selectedTabIndex';
      content = switch (_selectedTabIndex) {
        1 => CharacterMediaTab(
          character: _character!,
          isLoadingMore: _isFetchingMoreMedia,
          selectedLanguage: _selectedLanguage,
          hasNonAdultOnFirstPage: _hasNonAdultMediaOnFirstPage,
        ),
        _ => CharacterInfoTab(
          character: _character!,
          fallbackMin: widget.character,
        ),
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
    final characterName =
        _character?.name?.displayName ??
        widget.character?.name?.displayName ??
        'Character';

    return TabbedDetailScaffold(
      title: characterName,
      onBack: () => Navigator.of(context).pop(),
      isFavourite: _character?.isFavourite ?? false,
      favouritesCount: _character?.favourites ?? 0,
      onToggleFavourite: _toggleFavourite,
      isFavouriteLoading: _isFavouriteLoading,
      showFavourite: !_isLoading && _character != null,
      tabs: const [
        (icon: LucideIcons.info, label: 'Info'),
        (icon: LucideIcons.film, label: 'Media'),
      ],
      selectedTabIndex: _selectedTabIndex,
      onTabSelected: (index) => setState(() => _selectedTabIndex = index),
      scrollController: _scrollController,
      body: _buildActiveTab(),
      hasMore: _selectedTabIndex == 1 && _hasNextMediaPage,
      isFetchingMore: _selectedTabIndex == 1 && _isFetchingMoreMedia,
      onLoadMore: _onLoadMore,
      extraFab: CharacterLanguageFab(
        isVisible: _selectedTabIndex == 1 && _availableLanguages.isNotEmpty,
        onTap: _showLanguageSelector,
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/media/media.dart';

import '../api/ffi_core.dart';
import '../services/media_list_service.dart';
import '../services/media_service.dart';
import '../services/user_service.dart';
import '../utils/app_navigation.dart';
import '../utils/app_options.dart';
import 'cache/cache.dart';
import 'launch_tab_resolver.dart';

/// Controller managing state, caching, and invalidation for media lists.
class MediaListController extends ChangeNotifier {
  /// Priority order used when selecting a default status list.
  static const List<MediaListStatus> defaultStatusPriority = [
    MediaListStatus.current,
    MediaListStatus.planning,
    MediaListStatus.completed,
    MediaListStatus.paused,
    MediaListStatus.dropped,
    MediaListStatus.repeating,
  ];

  /// Selects the default status from [lists] using [defaultStatusPriority].
  static MediaListStatus? resolveDefaultStatus(List<MediaList> lists) {
    if (lists.isEmpty) return null;
    for (final status in defaultStatusPriority) {
      for (final list in lists) {
        if (!list.isCustomList &&
            list.status == status &&
            list.entries.isNotEmpty) {
          return status;
        }
      }
    }
    for (final list in lists) {
      if (!list.isCustomList && list.entries.isNotEmpty) {
        return list.status;
      }
    }
    for (final list in lists) {
      if (!list.isCustomList) {
        return list.status;
      }
    }
    return lists.first.status;
  }

  /// The media type handled by this controller (e.g., 'ANIME' or 'MANGA').
  final String mediaType;

  static final Map<String, MediaListController> _instances = {};

  /// Returns the controller instance for the given media type.
  static MediaListController forType(String mediaType) {
    final key = mediaType.toUpperCase();
    return _instances.putIfAbsent(key, () => MediaListController._(key));
  }

  /// Convenience getter for the anime list controller.
  static MediaListController get anime => forType('ANIME');

  /// Convenience getter for the manga list controller.
  static MediaListController get manga => forType('MANGA');

  /// Resets state for all cached controllers.
  static void resetAll() {
    for (final controller in _instances.values) {
      controller.reset();
    }
  }

  MediaListController._(this.mediaType);

  bool _isLoading = true;
  bool _hasLoaded = false;
  DateTime? _lastSyncedAt;
  int _listsGeneration = 0;
  Future<void> _mutationChain = Future<void>.value();
  List<MediaList> _lists = [];
  String? _error;
  MediaListStatus? _activeStatus;
  String? _activeCustomList;
  String? _pendingSubTab;
  bool _needsRefresh = false;
  Timer? _retryTimer;

  /// Whether list data is currently loading.
  bool get isLoading => _isLoading;

  /// Whether lists have been hydrated into memory from cache or network.
  bool get hasLoaded => _hasLoaded;

  /// Timestamp of the last cache hydration or full network sync.
  DateTime? get lastSyncedAt => _lastSyncedAt;

  /// The loaded media lists.
  List<MediaList> get lists => _lists;

  /// Error message if list loading failed.
  String? get error => _error;

  /// The active status category filter.
  MediaListStatus? get activeStatus => _activeStatus;

  /// The active custom list name filter.
  String? get activeCustomList => _activeCustomList;

  /// Whether the cached list data needs a refresh.
  bool get needsRefresh => _needsRefresh;

  static MediaListEntryWithMedia? _findEntryInLists(
    List<MediaList> lists,
    int mediaId,
  ) {
    if (mediaId <= 0) return null;
    for (final list in lists) {
      if (list.isCustomList) continue;
      for (final entry in list.entries) {
        if (entry.media.id == mediaId) {
          return entry;
        }
      }
    }
    for (final list in lists) {
      if (!list.isCustomList) continue;
      for (final entry in list.entries) {
        if (entry.media.id == mediaId) {
          return entry;
        }
      }
    }
    return null;
  }

  static bool _fuzzyDateEquals(FuzzyDate? a, FuzzyDate? b) =>
      a?.year == b?.year && a?.month == b?.month && a?.day == b?.day;

  static bool _entriesMatch(MediaListEntryWithMedia existing, Media media) {
    final incoming = media.mediaListEntry;
    if (incoming == null) return false;
    return existing.media.isFavourite == media.isFavourite &&
        existing.id == incoming.id &&
        existing.status == incoming.status &&
        existing.progress == incoming.progress &&
        existing.progressVolumes == incoming.progressVolumes &&
        existing.score == incoming.score &&
        existing.repeat == incoming.repeat &&
        _fuzzyDateEquals(existing.startedAt, incoming.startedAt) &&
        _fuzzyDateEquals(existing.completedAt, incoming.completedAt) &&
        existing.private == incoming.private &&
        existing.hiddenFromStatusLists == incoming.hiddenFromStatusLists &&
        existing.notes == incoming.notes &&
        existing.updatedAt == incoming.updatedAt &&
        listEquals(existing.customLists, incoming.customLists);
  }

  /// Looks up a cached [MediaListEntryWithMedia] by [mediaId] across status and custom lists.
  MediaListEntryWithMedia? findEntryByMediaId(int mediaId) =>
      _findEntryInLists(_lists, mediaId);

  /// Ensures local cached lists are hydrated into memory before looking up an entry.
  Future<void> ensureCacheLoaded() async {
    if (_lists.isNotEmpty) return;
    final userId = await UserService.getUserId();
    if (userId == null) return;
    final lists = await MediaListService.getLists(userId, mediaType);
    if (_lists.isEmpty && lists.isNotEmpty) {
      _updateLists(lists);
    }
  }

  /// Marks that the list data is stale and requires refreshing.
  void markNeedsRefresh() {
    _needsRefresh = true;
    notifyListeners();
  }

  /// Sets a pending encoded sub-tab to restore when lists are available.
  void setPendingInitialSubTab(String? encoded) {
    if (encoded == null || encoded.isEmpty) {
      _pendingSubTab = null;
      return;
    }
    _pendingSubTab = encoded;
    if (_lists.isNotEmpty &&
        _activeStatus == null &&
        _activeCustomList == null) {
      if (!_applyPendingSubTab(_lists)) {
        _activeStatus = resolveDefaultStatus(_lists);
      }
      notifyListeners();
    }
  }

  bool _applyPendingSubTab(List<MediaList> lists) {
    final pending = _pendingSubTab;
    _pendingSubTab = null;
    if (pending == null) return false;
    final decoded = decodeMediaListSubTab(pending);
    if (decoded.customList != null) {
      final exists = lists.any(
        (l) => l.isCustomList && l.name == decoded.customList,
      );
      if (exists) {
        _activeCustomList = decoded.customList;
        _activeStatus = null;
        return true;
      }
    }
    if (decoded.status != null) {
      final exists = lists.any(
        (l) => !l.isCustomList && l.status == decoded.status,
      );
      if (exists) {
        _activeStatus = decoded.status;
        _activeCustomList = null;
        return true;
      }
    }
    return false;
  }

  /// Sets the active section status category.
  void setActiveStatus(MediaListStatus status) {
    _pendingSubTab = null;
    if (_activeStatus == status && _activeCustomList == null) return;
    _activeStatus = status;
    _activeCustomList = null;
    notifyListeners();
  }

  /// Sets the active custom list filter.
  void setActiveCustomList(String listName) {
    _pendingSubTab = null;
    if (_activeCustomList == listName) return;
    _activeCustomList = listName;
    _activeStatus = null;
    notifyListeners();
  }

  /// Removes a custom list, strips its name from entries, and updates caches.
  void removeCustomList(String listName) {
    final affectedMediaIds = <int>{};
    final updatedLists = <MediaList>[];

    for (final list in _lists) {
      if (list.isCustomList && list.name == listName) {
        for (final entry in list.entries) {
          if (entry.media.id > 0) affectedMediaIds.add(entry.media.id);
        }
        continue;
      }

      var listChanged = false;
      final updatedEntries = list.entries.map((entry) {
        if (!entry.customLists.contains(listName)) {
          return entry;
        }
        if (entry.media.id > 0) affectedMediaIds.add(entry.media.id);
        listChanged = true;
        return entry.copyWith(
          customLists: entry.customLists
              .where((name) => name != listName)
              .toList(),
        );
      }).toList();

      updatedLists.add(
        listChanged ? list.copyWith(entries: updatedEntries) : list,
      );
    }

    _lists = updatedLists;
    _listsGeneration++;
    if (_activeCustomList == listName) {
      _activeCustomList = null;
      _activeStatus = resolveDefaultStatus(_lists);
    }
    if (_hasLoaded) {
      unawaited(MediaListService.saveListsToCache(_lists, mediaType));
    } else {
      unawaited(MediaListService.invalidateOwnCache(mediaType));
      _needsRefresh = true;
    }
    unawaited(
      MediaService.removeCustomListFromCachedMedia(affectedMediaIds, listName),
    );
    notifyListeners();
  }

  /// Adds a new empty custom list to the controller.
  void addCustomList(String listName) {
    if (!_hasLoaded) {
      unawaited(MediaListService.invalidateOwnCache(mediaType));
      _needsRefresh = true;
      return;
    }
    final exists = _lists.any((l) => l.isCustomList && l.name == listName);
    if (!exists) {
      _lists.add(
        MediaList(name: listName, isCustomList: true, entries: const []),
      );
      _listsGeneration++;
      unawaited(MediaListService.saveListsToCache(_lists, mediaType));
      notifyListeners();
    }
  }

  /// Fetches media lists for the authenticated user.
  Future<void> fetchLists({bool forceRefresh = false}) async {
    _retryTimer?.cancel();
    _retryTimer = null;
    try {
      final userId = await UserService.getUserId();
      if (userId == null) {
        if (_lists.isEmpty) {
          _error = 'Failed to get user ID';
          _isLoading = false;
          notifyListeners();
        }
        return;
      }

      if (!forceRefresh) {
        final cached = await MediaListService.getCachedLists(userId, mediaType);
        if (cached != null) {
          if (!_hasLoaded ||
              _lastSyncedAt == null ||
              cached.updatedAt.isAfter(_lastSyncedAt!)) {
            _lastSyncedAt = cached.updatedAt;
          }
          if (cached.isFresh && !_needsRefresh) {
            if (!_hasLoaded) _updateLists(cached.value);
            return;
          }
          if (!_hasLoaded) {
            _updateLists(cached.value);
          }
          if (!_needsRefresh && !RateLimitGuard.canRunBackgroundRefresh()) {
            return;
          }
        }
      }

      final freshLists = await MediaListService.getLists(
        userId,
        mediaType,
        forceRefresh: true,
      );
      _lastSyncedAt = CacheStore.instance.now();
      _needsRefresh = false;
      _updateLists(freshLists);
    } on RateLimitException catch (e) {
      if (_lists.isNotEmpty) {
        _isLoading = false;
        _error = null;
        notifyListeners();
        AppNavigation.showRateLimitToast();
        return;
      }
      _isLoading = true;
      _error = null;
      notifyListeners();
      AppNavigation.showDelayedLoadToast();
      final retrySeconds = e.retryAfterSeconds > 0 ? e.retryAfterSeconds : 60;
      _retryTimer = Timer(
        Duration(seconds: retrySeconds),
        () => unawaited(fetchLists(forceRefresh: true)),
      );
    } catch (e) {
      if (_lists.isEmpty) {
        _error = e.toString();
        _isLoading = false;
        notifyListeners();
      }
      rethrow;
    }
  }

  void _updateLists(List<MediaList> newLists) {
    _lists = newLists;
    _listsGeneration++;
    _hasLoaded = true;
    _isLoading = false;
    _error = null;

    if (_activeCustomList != null) {
      final exists = newLists.any(
        (l) => l.isCustomList && l.name == _activeCustomList,
      );
      if (!exists) {
        _activeCustomList = null;
      }
    }

    if (_activeCustomList == null &&
        _activeStatus == null &&
        newLists.isNotEmpty) {
      if (_pendingSubTab != null) {
        _applyPendingSubTab(newLists);
      }
      if (_activeCustomList == null && _activeStatus == null) {
        _activeStatus = resolveDefaultStatus(newLists);
      }
    }
    notifyListeners();
  }

  /// Populates lists directly for unit tests.
  @visibleForTesting
  void setListsForTesting(List<MediaList> lists) => _updateLists(lists);

  /// Patches the favourite flag for [mediaId] across cached lists in-place.
  void patchMediaFavourite(int mediaId, bool isFavourite) {
    var changed = false;
    _lists = _lists.map((section) {
      var sectionChanged = false;
      final updatedEntries = section.entries.map((entry) {
        if (entry.media.id == mediaId &&
            entry.media.isFavourite != isFavourite) {
          sectionChanged = true;
          changed = true;
          return entry.copyWith(
            media: entry.media.copyWith(isFavourite: isFavourite),
          );
        }
        return entry;
      }).toList();
      if (!sectionChanged) return section;
      return section.copyWith(entries: updatedEntries);
    }).toList();
    if (changed) {
      unawaited(MediaListService.saveListsToCache(_lists, mediaType));
      notifyListeners();
    }
  }

  Future<void> _enqueueMutation(Future<void> Function() task) {
    final next = _mutationChain.then((_) => task());
    _mutationChain = next.catchError((_) {});
    return next;
  }

  /// Updates an entry across lists and persists modifications.
  Future<void> updateEntry(int mediaId, MediaOptionsResult result) {
    return _enqueueMutation(() async {
      final gen = _listsGeneration;
      await MediaService.patchCachedMediaEntry(mediaId, result);
      if (gen != _listsGeneration) return;
      if (!_hasLoaded) {
        await MediaListService.invalidateOwnCache(mediaType);
        if (gen != _listsGeneration || _hasLoaded) return;
        _needsRefresh = true;
        notifyListeners();
        return;
      }
      final updatedLists = await MediaListService.updateEntryInLists(
        _lists,
        mediaId,
        result,
        mediaType,
        preserveTimestamp: true,
      );
      if (gen != _listsGeneration || !_hasLoaded) return;
      _updateLists(updatedLists);
    });
  }

  /// Reconciles live and cached list state against a freshly fetched [media].
  Future<void> reconcileFromMedia(Media media) {
    final type = media.type.toUpperCase();
    if (media.id <= 0 || type != mediaType) {
      return Future<void>.value();
    }

    return _enqueueMutation(() async {
      final gen = _listsGeneration;
      if (!_hasLoaded) {
        final cached = await MediaListService.getCachedLists(0, mediaType);
        if (cached == null || gen != _listsGeneration || _hasLoaded) return;
        final existing = _findEntryInLists(cached.value, media.id);
        final incoming = media.mediaListEntry;
        final differs = incoming == null
            ? existing != null
            : (existing == null || !_entriesMatch(existing, media));
        if (differs) {
          await MediaListService.invalidateOwnCache(mediaType);
          if (gen != _listsGeneration || _hasLoaded) return;
          _needsRefresh = true;
          notifyListeners();
        }
        return;
      }

      final existing = findEntryByMediaId(media.id);
      final incoming = media.mediaListEntry;
      if (incoming == null) {
        if (existing == null) return;
        final updated = await MediaListService.updateEntryInLists(
          _lists,
          media.id,
          const MediaOptionsResult(deleted: true),
          mediaType,
          preserveTimestamp: true,
        );
        if (gen != _listsGeneration || !_hasLoaded) return;
        _updateLists(updated);
        return;
      }

      if (existing != null && _entriesMatch(existing, media)) return;

      final fullEntry = MediaListEntryWithMedia(
        id: incoming.id,
        status: incoming.status,
        progress: incoming.progress,
        score: incoming.score,
        repeat: incoming.repeat,
        progressVolumes: incoming.progressVolumes,
        startedAt: incoming.startedAt,
        completedAt: incoming.completedAt,
        private: incoming.private,
        hiddenFromStatusLists: incoming.hiddenFromStatusLists,
        customLists: incoming.customLists,
        notes: incoming.notes,
        updatedAt: incoming.updatedAt,
        media: media,
      );
      final updated = await MediaListService.updateEntryInLists(
        _lists,
        media.id,
        MediaOptionsResult(entry: fullEntry),
        mediaType,
        preserveTimestamp: true,
      );
      if (gen != _listsGeneration || !_hasLoaded) return;
      _updateLists(updated);
    });
  }

  /// Resets controller state.
  void reset() {
    _retryTimer?.cancel();
    _retryTimer = null;
    _listsGeneration++;
    _isLoading = true;
    _hasLoaded = false;
    _lastSyncedAt = null;
    _lists = [];
    _error = null;
    _activeStatus = null;
    _activeCustomList = null;
    _pendingSubTab = null;
    _needsRefresh = false;
    notifyListeners();
  }
}

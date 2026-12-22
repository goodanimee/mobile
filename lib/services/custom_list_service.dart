import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/media_list_api.dart';
import '../proto/api.pb.dart';
import '../utils/app_navigation.dart';
import 'auth_service.dart';
import 'floating_notification_service.dart';
import 'user_service.dart';

/// Service managing custom media lists, drawer open/close persistence,
/// and synchronization with AniList.
class CustomListService extends ChangeNotifier {
  /// SharedPreferences key for panel open state
  static const String keyPanelOpen = 'cached_custom_list_panel_open';

  /// SharedPreferences key for cached anime custom lists
  static const String keyAnimeCustomLists = 'cached_anime_custom_lists';

  /// SharedPreferences key for cached manga custom lists
  static const String keyMangaCustomLists = 'cached_manga_custom_lists';

  static final CustomListService _instance = CustomListService._();

  /// Singleton instance of [CustomListService].
  static CustomListService get instance => _instance;

  CustomListService._();

  bool _isPanelOpen = false;
  List<String> _animeCustomLists = [];
  List<String> _mangaCustomLists = [];
  bool _initialized = false;
  String? _lastError;

  /// Whether the custom list management panel is expanded.
  bool get isPanelOpen => _isPanelOpen;

  /// Whether the service has loaded its initial state from cache.
  bool get isInitialized => _initialized;

  /// Last sync error message, if the most recent remote sync failed.
  String? get lastError => _lastError;

  /// Initializes the service by loading cached preferences and lists.
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _isPanelOpen = prefs.getBool(keyPanelOpen) ?? false;
    _animeCustomLists = prefs.getStringList(keyAnimeCustomLists) ?? [];
    _mangaCustomLists = prefs.getStringList(keyMangaCustomLists) ?? [];
    _initialized = true;
    notifyListeners();

    await syncFromRemote();
  }

  /// Synchronizes custom lists from AniList viewer settings.
  Future<void> syncFromRemote({bool forceRefresh = false}) async {
    try {
      final token = await AuthService.getRawToken();
      if (token == null || token.isEmpty) return;

      final viewer = await UserService.getViewer(forceRefresh: forceRefresh);
      if (viewer == null) return;

      final prefs = await SharedPreferences.getInstance();
      _animeCustomLists = List.from(viewer.animeCustomLists);
      _mangaCustomLists = List.from(viewer.mangaCustomLists);
      await prefs.setStringList(keyAnimeCustomLists, _animeCustomLists);
      await prefs.setStringList(keyMangaCustomLists, _mangaCustomLists);
      notifyListeners();
    } catch (_) {}
  }

  Future<SharedPreferences> _writeLocalLists(
    bool isManga,
    List<String> lists, {
    SharedPreferences? prefs,
    bool notify = true,
  }) async {
    final copy = List<String>.from(lists);
    if (isManga) {
      _mangaCustomLists = copy;
    } else {
      _animeCustomLists = copy;
    }
    final resolvedPrefs = prefs ?? await SharedPreferences.getInstance();
    await resolvedPrefs.setStringList(
      isManga ? keyMangaCustomLists : keyAnimeCustomLists,
      copy,
    );
    if (notify) {
      notifyListeners();
    }
    return resolvedPrefs;
  }

  Future<bool> _commitAndSyncLists({
    required bool isManga,
    required List<String> previousLists,
    required List<String> updatedLists,
    required bool acceptEmptyServerLists,
    required String errorPrefix,
  }) async {
    _lastError = null;
    final prefs = await _writeLocalLists(isManga, updatedLists);

    try {
      final token = await AuthService.getRawToken();
      if (token != null && token.isNotEmpty) {
        final req = UpdateCustomListsRequest(
          mediaType: isManga ? 'MANGA' : 'ANIME',
          customLists: updatedLists,
        );
        final response = await MediaListApi.updateCustomLists(req, token);
        final remoteLists = isManga
            ? response.mangaCustomLists
            : response.animeCustomLists;
        if (acceptEmptyServerLists || remoteLists.isNotEmpty) {
          await _writeLocalLists(
            isManga,
            remoteLists,
            prefs: prefs,
            notify: false,
          );
        }
        await UserService.clearCache();
      }
      return true;
    } catch (e) {
      await _writeLocalLists(isManga, previousLists, prefs: prefs);
      final msg = e.toString().replaceFirst('Exception: ', '');
      _lastError = '$errorPrefix: $msg';
      AppNavigation.showToast(_lastError!, tone: FloatingToastTone.error);
      return false;
    }
  }

  /// Sets the custom lists for the given [mediaType] and persists them.
  Future<void> setCustomLists(String mediaType, List<String> lists) async {
    final isManga = mediaType.toUpperCase() == 'MANGA';
    final sanitized = lists
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList();
    await _writeLocalLists(isManga, sanitized);
  }

  /// Sets whether the custom list management drawer is open and persists the state.
  Future<void> setPanelOpen(bool open) async {
    if (_isPanelOpen == open) return;
    _isPanelOpen = open;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(keyPanelOpen, open);
    notifyListeners();
  }

  /// Toggles the drawer open/closed state.
  Future<void> togglePanel() async {
    await setPanelOpen(!_isPanelOpen);
  }

  /// Returns the custom list names for the given [mediaType] ('ANIME' or 'MANGA').
  List<String> getCustomLists(String mediaType) {
    final isManga = mediaType.toUpperCase() == 'MANGA';
    return List.unmodifiable(isManga ? _mangaCustomLists : _animeCustomLists);
  }

  /// Adds a custom list for the specified [mediaType].
  Future<bool> addCustomList(String mediaType, String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return false;

    final isManga = mediaType.toUpperCase() == 'MANGA';
    final currentLists = isManga ? _mangaCustomLists : _animeCustomLists;

    final exists = currentLists.any(
      (item) => item.toLowerCase() == trimmed.toLowerCase(),
    );
    if (exists) return false;

    final previousLists = List<String>.from(currentLists);
    final updated = List<String>.from(currentLists)..add(trimmed);
    return _commitAndSyncLists(
      isManga: isManga,
      previousLists: previousLists,
      updatedLists: updated,
      acceptEmptyServerLists: false,
      errorPrefix: 'Failed to sync custom list',
    );
  }

  /// Deletes a custom list by [name] for the specified [mediaType].
  Future<bool> deleteCustomList(String mediaType, String name) async {
    final trimmed = name.trim();
    final isManga = mediaType.toUpperCase() == 'MANGA';
    final currentLists = isManga ? _mangaCustomLists : _animeCustomLists;

    final updated = currentLists
        .where((item) => item.toLowerCase() != trimmed.toLowerCase())
        .toList();

    if (updated.length == currentLists.length) return false;

    final previousLists = List<String>.from(currentLists);
    return _commitAndSyncLists(
      isManga: isManga,
      previousLists: previousLists,
      updatedLists: updated,
      acceptEmptyServerLists: true,
      errorPrefix: 'Failed to sync list deletion',
    );
  }

  /// Resets state for logout or testing.
  void reset() {
    _isPanelOpen = false;
    _animeCustomLists = [];
    _mangaCustomLists = [];
    _initialized = false;
    _lastError = null;
    notifyListeners();
  }
}

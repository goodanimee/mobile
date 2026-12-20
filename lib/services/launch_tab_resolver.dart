import 'package:goodanime/models/common/common.dart';

import 'app_settings_enums.dart';

/// SharedPreferences key storing the last active top-level tab index (`0..4`).
const String keyLastHomeTab = 'cached_last_home_tab_index';

/// SharedPreferences key storing the last active Home sub-tab index (`0..2`).
const String keyLastHomeSubTab = 'cached_last_home_sub_tab_index';

/// SharedPreferences key storing the last active Anime sub-tab encoding.
const String keyLastAnimeSubTab = 'cached_last_anime_sub_tab';

/// SharedPreferences key storing the last active Manga sub-tab encoding.
const String keyLastMangaSubTab = 'cached_last_manga_sub_tab';

/// SharedPreferences key storing the last active Profile sub-tab index (`0..4`).
const String keyLastProfileSubTab = 'cached_last_profile_sub_tab_index';

/// Resolved initial tab and sub-tab targets for launching [HomePage].
class LaunchTarget {
  /// Top-level bottom navigation tab index (`0..4`).
  final int tabIndex;

  /// Initial Home hub sub-tab index (`0..2`).
  final int homeSubTab;

  /// Encoded initial Anime list sub-tab, or `null` to use default priority.
  final String? animeSubTab;

  /// Encoded initial Manga list sub-tab, or `null` to use default priority.
  final String? mangaSubTab;

  /// Initial Profile sub-tab index (`0..4`).
  final int profileSubTab;

  /// Creates a resolved [LaunchTarget].
  const LaunchTarget({
    this.tabIndex = 0,
    this.homeSubTab = 0,
    this.animeSubTab,
    this.mangaSubTab,
    this.profileSubTab = 0,
  });
}

/// Resolves the initial [LaunchTarget] from [setting] and persisted last-visited state.
LaunchTarget resolveLaunchTarget({
  required DefaultLaunchTab setting,
  int? lastTabIndex,
  int? lastHomeSubTab,
  String? lastAnimeSubTab,
  String? lastMangaSubTab,
  int? lastProfileSubTab,
}) {
  if (setting != DefaultLaunchTab.resume) {
    return LaunchTarget(tabIndex: setting.fixedTabIndex!);
  }

  final tabIndex =
      (lastTabIndex != null && lastTabIndex >= 0 && lastTabIndex < 5)
      ? lastTabIndex
      : 0;
  return LaunchTarget(
    tabIndex: tabIndex,
    homeSubTab: tabIndex == 0 ? (lastHomeSubTab?.clamp(0, 2) ?? 0) : 0,
    animeSubTab: tabIndex == 1 ? lastAnimeSubTab : null,
    mangaSubTab: tabIndex == 2 ? lastMangaSubTab : null,
    profileSubTab: tabIndex == 4 ? (lastProfileSubTab?.clamp(0, 4) ?? 0) : 0,
  );
}

/// Encodes an active media list sub-tab (custom list or status) for persistence.
String? encodeMediaListSubTab({MediaListStatus? status, String? customList}) {
  if (customList != null && customList.isNotEmpty) {
    return 'custom:$customList';
  }
  if (status != null) {
    return 'status:${status.name}';
  }
  return null;
}

/// Decodes a persisted media list sub-tab string into status or custom list name.
({MediaListStatus? status, String? customList}) decodeMediaListSubTab(
  String? raw,
) {
  if (raw == null || raw.isEmpty) {
    return (status: null, customList: null);
  }
  if (raw.startsWith('custom:')) {
    final name = raw.substring('custom:'.length);
    if (name.isEmpty) return (status: null, customList: null);
    return (status: null, customList: name);
  }
  if (raw.startsWith('status:')) {
    final name = raw.substring('status:'.length).trim().toLowerCase();
    for (final status in MediaListStatus.values) {
      if (status.name == name) {
        return (status: status, customList: null);
      }
    }
  }
  return (status: null, customList: null);
}

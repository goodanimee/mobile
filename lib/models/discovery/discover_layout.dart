import 'dart:convert';

import 'package:flutter/foundation.dart';

/// Section identifiers for customizable Home Discover layout order and visibility.
enum DiscoverSectionKey {
  /// Upcoming airing anime episodes for watching list.
  upNext('Up Next', 'Anime episodes airing soon'),

  /// Popular anime of the current season.
  currentSeasonAnime('This Season', 'Most popular anime of the current season'),

  /// Anticipated anime of the upcoming season.
  nextSeasonAnime(
    'Coming Soon',
    'Most anticipated anime of the upcoming season',
  ),

  /// Popular manga started in the current year.
  newThisYearManga('Hot Manga', 'Popular manga started this year'),

  /// Manga completed in the past year.
  recentlyFinishedManga(
    'Recently Finished Manga',
    'Manga completed in the past year',
  ),

  /// Trending anime on AniList.
  trendingAnime('Trending Anime', 'Anime gaining momentum right now'),

  /// Trending manga on AniList.
  trendingManga('Trending Manga', 'Manga gaining momentum right now'),

  /// Personalized anime recommendations.
  recommendedAnime('Recommended Anime', 'Anime picks based on your taste'),

  /// Personalized manga recommendations.
  recommendedManga('Recommended Manga', 'Manga picks based on your taste'),

  /// Newly added anime entries.
  newlyAddedAnime('Fresh Anime', 'Newly added anime on AniList'),

  /// Newly added manga entries.
  newlyAddedManga('Fresh Manga', 'Newly added manga on AniList');

  /// Display title shown in Discover and layout settings.
  final String title;

  /// Short description shown below [title] in layout settings.
  final String description;

  const DiscoverSectionKey(this.title, this.description);

  /// Parses a section key from its persisted enum name, or `null` if unknown.
  static DiscoverSectionKey? fromStorageKey(String raw) {
    for (final section in values) {
      if (section.name == raw) return section;
    }
    return null;
  }
}

/// Built-in presets for Discover section order and visibility.
enum DiscoverLayoutPreset {
  /// Layout enabling only manga sections.
  onlyManga(
    label: 'Only Manga',
    enabled: [
      DiscoverSectionKey.newThisYearManga,
      DiscoverSectionKey.recentlyFinishedManga,
      DiscoverSectionKey.trendingManga,
      DiscoverSectionKey.recommendedManga,
      DiscoverSectionKey.newlyAddedManga,
    ],
    disabled: [
      DiscoverSectionKey.upNext,
      DiscoverSectionKey.currentSeasonAnime,
      DiscoverSectionKey.nextSeasonAnime,
      DiscoverSectionKey.trendingAnime,
      DiscoverSectionKey.recommendedAnime,
      DiscoverSectionKey.newlyAddedAnime,
    ],
  ),

  /// Layout prioritizing manga sections with all sections enabled.
  mostlyManga(
    label: 'Mostly Manga',
    enabled: [
      DiscoverSectionKey.upNext,
      DiscoverSectionKey.newThisYearManga,
      DiscoverSectionKey.recentlyFinishedManga,
      DiscoverSectionKey.currentSeasonAnime,
      DiscoverSectionKey.nextSeasonAnime,
      DiscoverSectionKey.trendingManga,
      DiscoverSectionKey.trendingAnime,
      DiscoverSectionKey.recommendedManga,
      DiscoverSectionKey.recommendedAnime,
      DiscoverSectionKey.newlyAddedManga,
      DiscoverSectionKey.newlyAddedAnime,
    ],
    disabled: [],
  ),

  /// Default layout prioritizing anime sections with all sections enabled.
  mostlyAnime(
    label: 'Mostly Anime',
    enabled: [
      DiscoverSectionKey.upNext,
      DiscoverSectionKey.currentSeasonAnime,
      DiscoverSectionKey.nextSeasonAnime,
      DiscoverSectionKey.newThisYearManga,
      DiscoverSectionKey.recentlyFinishedManga,
      DiscoverSectionKey.trendingAnime,
      DiscoverSectionKey.trendingManga,
      DiscoverSectionKey.recommendedAnime,
      DiscoverSectionKey.recommendedManga,
      DiscoverSectionKey.newlyAddedAnime,
      DiscoverSectionKey.newlyAddedManga,
    ],
    disabled: [],
  ),

  /// Layout enabling only anime sections.
  onlyAnime(
    label: 'Only Anime',
    enabled: [
      DiscoverSectionKey.upNext,
      DiscoverSectionKey.currentSeasonAnime,
      DiscoverSectionKey.nextSeasonAnime,
      DiscoverSectionKey.trendingAnime,
      DiscoverSectionKey.recommendedAnime,
      DiscoverSectionKey.newlyAddedAnime,
    ],
    disabled: [
      DiscoverSectionKey.newThisYearManga,
      DiscoverSectionKey.recentlyFinishedManga,
      DiscoverSectionKey.trendingManga,
      DiscoverSectionKey.recommendedManga,
      DiscoverSectionKey.newlyAddedManga,
    ],
  );

  /// Human-readable preset name.
  final String label;

  /// Ordered enabled sections for this preset.
  final List<DiscoverSectionKey> enabled;

  /// Disabled sections for this preset.
  final List<DiscoverSectionKey> disabled;

  const DiscoverLayoutPreset({
    required this.label,
    required this.enabled,
    required this.disabled,
  });
}

/// Ordered enabled and disabled Discover sections configuration.
class DiscoverLayoutState {
  /// Ordered list of active Discover sections.
  final List<DiscoverSectionKey> enabled;

  /// List of hidden Discover sections.
  final List<DiscoverSectionKey> disabled;

  DiscoverLayoutState._({
    required List<DiscoverSectionKey> enabled,
    required List<DiscoverSectionKey> disabled,
  }) : enabled = List<DiscoverSectionKey>.unmodifiable(enabled),
       disabled = List<DiscoverSectionKey>.unmodifiable(disabled);

  /// Creates a normalized layout containing each section key exactly once.
  factory DiscoverLayoutState({
    required List<DiscoverSectionKey> enabled,
    List<DiscoverSectionKey>? disabled,
  }) {
    return DiscoverLayoutState.normalize(enabled: enabled, disabled: disabled);
  }

  /// Creates a normalized layout containing each section key exactly once.
  factory DiscoverLayoutState.normalize({
    required List<DiscoverSectionKey> enabled,
    List<DiscoverSectionKey>? disabled,
  }) {
    final seen = <DiscoverSectionKey>{};
    final normalizedEnabled = <DiscoverSectionKey>[];
    for (final section in enabled) {
      if (seen.add(section)) {
        normalizedEnabled.add(section);
      }
    }

    final normalizedDisabled = <DiscoverSectionKey>[];
    if (disabled != null) {
      for (final section in disabled) {
        if (seen.add(section)) {
          normalizedDisabled.add(section);
        }
      }
    }

    for (final section in DiscoverSectionKey.values) {
      if (seen.add(section)) {
        normalizedDisabled.add(section);
      }
    }

    return DiscoverLayoutState._(
      enabled: normalizedEnabled,
      disabled: normalizedDisabled,
    );
  }

  /// Creates the default `Mostly Anime` layout state.
  factory DiscoverLayoutState.mostlyAnime() {
    return DiscoverLayoutState._(
      enabled: DiscoverLayoutPreset.mostlyAnime.enabled,
      disabled: DiscoverLayoutPreset.mostlyAnime.disabled,
    );
  }

  /// Creates a layout state matching [preset].
  factory DiscoverLayoutState.fromPreset(DiscoverLayoutPreset preset) {
    return DiscoverLayoutState._(
      enabled: preset.enabled,
      disabled: preset.disabled,
    );
  }

  /// Decodes a layout state from persisted JSON, falling back to [mostlyAnime].
  factory DiscoverLayoutState.fromJsonString(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return DiscoverLayoutState.mostlyAnime();
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return DiscoverLayoutState.mostlyAnime();
      }
      final rawEnabled = decoded['enabled'];
      if (rawEnabled is! List) {
        return DiscoverLayoutState.mostlyAnime();
      }
      final parsedEnabled = <DiscoverSectionKey>[];
      for (final item in rawEnabled) {
        if (item is String) {
          final key = DiscoverSectionKey.fromStorageKey(item);
          if (key != null) parsedEnabled.add(key);
        }
      }
      if (rawEnabled.isNotEmpty && parsedEnabled.isEmpty) {
        return DiscoverLayoutState.mostlyAnime();
      }
      final rawDisabled = decoded['disabled'];
      final parsedDisabled = <DiscoverSectionKey>[];
      if (rawDisabled is List) {
        for (final item in rawDisabled) {
          if (item is String) {
            final key = DiscoverSectionKey.fromStorageKey(item);
            if (key != null) parsedDisabled.add(key);
          }
        }
      }
      return DiscoverLayoutState.normalize(
        enabled: parsedEnabled,
        disabled: parsedDisabled,
      );
    } catch (_) {
      return DiscoverLayoutState.mostlyAnime();
    }
  }

  /// Encodes this layout state to a JSON string using enum names.
  String toJsonString() {
    return jsonEncode(<String, List<String>>{
      'enabled': enabled.map((section) => section.name).toList(),
      'disabled': disabled.map((section) => section.name).toList(),
    });
  }

  /// Matching built-in preset if [enabled] order matches, otherwise `null`.
  DiscoverLayoutPreset? get activePreset {
    for (final preset in DiscoverLayoutPreset.values) {
      if (listEquals(enabled, preset.enabled)) {
        return preset;
      }
    }
    return null;
  }

  /// Active preset display label or `Custom` when modified.
  String get activePresetLabel => activePreset?.label ?? 'Custom';

  /// Summary text shown on the parent settings card.
  String get summaryLabel => '$activePresetLabel (${enabled.length} enabled)';

  /// Returns a new state with an enabled section moved from [oldIndex] to [newIndex].
  DiscoverLayoutState reorderEnabled(int oldIndex, int newIndex) {
    final nextEnabled = List<DiscoverSectionKey>.from(enabled);
    final moved = nextEnabled.removeAt(oldIndex);
    nextEnabled.insert(newIndex, moved);
    return DiscoverLayoutState(enabled: nextEnabled, disabled: disabled);
  }

  /// Returns a new state with [section] moved between enabled and disabled lists.
  DiscoverLayoutState setSectionEnabled(
    DiscoverSectionKey section,
    bool isEnabled,
  ) {
    final nextEnabled = List<DiscoverSectionKey>.from(enabled);
    final nextDisabled = List<DiscoverSectionKey>.from(disabled);
    if (isEnabled) {
      nextDisabled.remove(section);
      if (!nextEnabled.contains(section)) {
        nextEnabled.add(section);
      }
    } else {
      nextEnabled.remove(section);
      nextDisabled.remove(section);
      nextDisabled.insert(0, section);
    }
    return DiscoverLayoutState(enabled: nextEnabled, disabled: nextDisabled);
  }

  /// Compares two layout states by ordered [enabled] and [disabled] lists.
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DiscoverLayoutState &&
        listEquals(enabled, other.enabled) &&
        listEquals(disabled, other.disabled);
  }

  /// Hash code derived from ordered [enabled] and [disabled] lists.
  @override
  int get hashCode =>
      Object.hash(Object.hashAll(enabled), Object.hashAll(disabled));
}

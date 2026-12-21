import 'package:flutter/foundation.dart';
import 'package:goodanime/components/settings/settings.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/theme.dart';
import 'settings_ui_widgets.dart';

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

  /// Creates a Discover layout state.
  DiscoverLayoutState({
    required List<DiscoverSectionKey> enabled,
    required List<DiscoverSectionKey> disabled,
  }) : enabled = List<DiscoverSectionKey>.unmodifiable(enabled),
       disabled = List<DiscoverSectionKey>.unmodifiable(disabled);

  /// Creates the default `Mostly Anime` layout state.
  factory DiscoverLayoutState.mostlyAnime() {
    return DiscoverLayoutState(
      enabled: DiscoverLayoutPreset.mostlyAnime.enabled,
      disabled: DiscoverLayoutPreset.mostlyAnime.disabled,
    );
  }

  /// Creates a layout state matching [preset].
  factory DiscoverLayoutState.fromPreset(DiscoverLayoutPreset preset) {
    return DiscoverLayoutState(
      enabled: preset.enabled,
      disabled: preset.disabled,
    );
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
}

/// Draggable bottom sheet for customizing Home Discover section order and visibility.
class DiscoverLayoutSheet extends StatefulWidget {
  /// Initial Discover layout configuration.
  final DiscoverLayoutState initialState;

  /// Callback invoked whenever presets, order, or toggles change.
  final ValueChanged<DiscoverLayoutState>? onChanged;

  /// Creates a Discover layout customization sheet.
  const DiscoverLayoutSheet({
    super.key,
    required this.initialState,
    this.onChanged,
  });

  /// Displays the Discover layout sheet and returns the final layout state.
  static Future<DiscoverLayoutState?> show(
    BuildContext context, {
    required DiscoverLayoutState initialState,
    ValueChanged<DiscoverLayoutState>? onChanged,
  }) {
    return showModalBottomSheet<DiscoverLayoutState>(
      context: context,
      isScrollControlled: true,
      backgroundColor: transparentColor,
      builder: (_) =>
          DiscoverLayoutSheet(initialState: initialState, onChanged: onChanged),
    );
  }

  /// Creates state for the Discover layout sheet.
  @override
  State<DiscoverLayoutSheet> createState() => _DiscoverLayoutSheetState();
}

class _DiscoverLayoutSheetState extends State<DiscoverLayoutSheet> {
  late DiscoverLayoutState _state;

  /// Initializes the local Discover layout state.
  @override
  void initState() {
    super.initState();
    _state = widget.initialState;
  }

  void _updateState(DiscoverLayoutState next) {
    setState(() => _state = next);
    widget.onChanged?.call(next);
  }

  Widget _buildRowCard(
    BuildContext context, {
    Key? key,
    required DiscoverSectionKey section,
    required bool isEnabled,
    int? index,
  }) {
    final gripIcon = Icon(
      LucideIcons.gripVertical,
      color: isEnabled ? textMuted : textHint,
      size: 18,
    );

    return Padding(
      key: key,
      padding: const EdgeInsets.only(bottom: 8),
      child: SettingsCard(
        child: Row(
          children: [
            if (isEnabled && index != null)
              ReorderableDragStartListener(
                index: index,
                child: Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: gripIcon,
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: gripIcon,
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    section.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isEnabled ? textPrimary : textSecondary,
                      fontSize: fontMedium(context),
                      fontWeight: FontWeight.w600,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    section.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isEnabled ? textMuted : textHint,
                      fontSize: fontSmall(context),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            SettingsSwitch(
              value: isEnabled,
              onChanged: (value) =>
                  _updateState(_state.setSectionEnabled(section, value)),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the Discover layout customization sheet.
  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom + 20;
    final activePreset = _state.activePreset;

    return SettingsModalSheetShell(
      title: 'Customize Discover Layout',
      subtitle: 'Drag active sections to reorder or toggle visibility',
      initialChildSize: 0.78,
      bodyBuilder: (context, scrollController) {
        return ListView(
          controller: scrollController,
          padding: EdgeInsets.fromLTRB(20, 16, 20, bottomPadding),
          children: [
            const SettingsSectionHeader(title: 'Presets'),
            SettingsSegmentedControl<DiscoverLayoutPreset>(
              backgroundColor: bgColor,
              options: const [
                (value: DiscoverLayoutPreset.onlyManga, label: 'Only Manga'),
                (
                  value: DiscoverLayoutPreset.mostlyManga,
                  label: 'Mostly Manga',
                ),
                (
                  value: DiscoverLayoutPreset.mostlyAnime,
                  label: 'Mostly Anime',
                ),
                (value: DiscoverLayoutPreset.onlyAnime, label: 'Only Anime'),
              ],
              selectedValue: activePreset,
              onChanged: (preset) =>
                  _updateState(DiscoverLayoutState.fromPreset(preset)),
            ),
            const SizedBox(height: 16),
            const SettingsSectionHeader(title: 'Enabled'),
            if (_state.enabled.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'No enabled sections',
                  style: TextStyle(
                    color: textMuted,
                    fontSize: fontSmall(context),
                  ),
                ),
              )
            else
              ReorderableListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,
                proxyDecorator: (child, index, animation) {
                  return Material(
                    color: transparentColor,
                    elevation: 4,
                    child: child,
                  );
                },
                itemCount: _state.enabled.length,
                onReorderItem: (oldIndex, newIndex) =>
                    _updateState(_state.reorderEnabled(oldIndex, newIndex)),
                itemBuilder: (context, index) {
                  final section = _state.enabled[index];
                  return _buildRowCard(
                    context,
                    key: ValueKey<DiscoverSectionKey>(section),
                    section: section,
                    isEnabled: true,
                    index: index,
                  );
                },
              ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(height: 1, color: cardBorderColor),
            ),
            const SettingsSectionHeader(title: 'Disabled'),
            if (_state.disabled.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'No disabled sections',
                  style: TextStyle(
                    color: textMuted,
                    fontSize: fontSmall(context),
                  ),
                ),
              )
            else
              for (final section in _state.disabled)
                _buildRowCard(context, section: section, isEnabled: false),
          ],
        );
      },
    );
  }
}

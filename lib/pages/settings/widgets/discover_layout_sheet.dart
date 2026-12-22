import 'package:goodanime/components/settings/settings.dart';
import 'package:goodanime/models/discovery/discovery.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/theme.dart';
import 'settings_ui_widgets.dart';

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

  /// Displays the Discover layout sheet.
  static Future<void> show(
    BuildContext context, {
    required DiscoverLayoutState initialState,
    ValueChanged<DiscoverLayoutState>? onChanged,
  }) {
    return showModalBottomSheet<void>(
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
          padding: EdgeInsets.fromLTRB(
            kPageHorizontalPadding,
            16,
            kPageHorizontalPadding,
            bottomPadding,
          ),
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
                _buildRowCard(
                  context,
                  key: ValueKey<DiscoverSectionKey>(section),
                  section: section,
                  isEnabled: false,
                ),
          ],
        );
      },
    );
  }
}

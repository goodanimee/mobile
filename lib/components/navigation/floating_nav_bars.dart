import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../services/media_list_controller.dart';
import '../../theme/theme.dart';

/// Shared container decoration for expanded floating navigation bars.
final BoxDecoration floatingNavBarDecoration = BoxDecoration(
  color: bgColor,
  borderRadius: BorderRadius.circular(16),
  border: Border.all(color: cardBorderColor),
);

const _navItems = [
  (icon: LucideIcons.house, label: 'Home'),
  (icon: LucideIcons.tv, label: 'Anime'),
  (icon: LucideIcons.library, label: 'Manga'),
  (icon: LucideIcons.search, label: 'Search'),
  (icon: LucideIcons.circleUser, label: 'Profile'),
];

/// Represents a section in the quick navigation menu.
class QuickNavSection {
  /// Icon for the section.
  final IconData icon;

  /// Label for the section.
  final String label;

  /// Callback when the section is tapped.
  final VoidCallback onTap;

  /// Whether the section is currently active.
  final bool isSelected;

  /// Creates a quick nav section.
  const QuickNavSection({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isSelected = false,
  });

  /// Builds quick navigation sections from tab definitions.
  static List<QuickNavSection> fromTabs({
    required List<({IconData icon, String label})> tabs,
    required int selectedIndex,
    required void Function(int index) onSelect,
    ScrollController? scrollController,
  }) {
    return List.generate(tabs.length, (index) {
      final tab = tabs[index];
      return QuickNavSection(
        icon: tab.icon,
        label: tab.label,
        isSelected: selectedIndex == index,
        onTap: () {
          onSelect(index);
          scrollController?.animateTo(
            0,
            duration: kAnimStandard,
            curve: kCurveEnter,
          );
        },
      );
    });
  }
}

/// Expanded horizontal primary navigation bar inside [FloatingNav].
class FloatingNavBar extends StatelessWidget {
  /// Currently selected primary navigation index.
  final int selectedIndex;

  /// Expanded bar width constrained to fit within the viewport dock.
  final double targetWidth;

  /// Animated expansion progress controlling bar width.
  final double widthFactor;

  /// Animated opacity applied to bar icons.
  final double iconsFade;

  /// Whether the dock is anchored on the left side.
  final bool isLeft;

  /// Callback invoked when a primary navigation item is tapped.
  final ValueChanged<int> onSelectItem;

  /// Creates an expanded horizontal navigation bar.
  const FloatingNavBar({
    super.key,
    required this.selectedIndex,
    required this.targetWidth,
    required this.widthFactor,
    required this.iconsFade,
    required this.isLeft,
    required this.onSelectItem,
  });

  /// Builds the expanded horizontal navigation bar.
  @override
  Widget build(BuildContext context) {
    final double fabSize = scaledFabSize(context);
    final double iconSize = scaledIconSize(context, 22.0);
    final double itemHorizontalPadding = controlScale(context) > 1.05
        ? 4.0
        : 8.0;

    return Container(
      width: targetWidth * widthFactor,
      height: fabSize,
      decoration: floatingNavBarDecoration,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Opacity(
          opacity: iconsFade,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: OverflowBox(
              minWidth: targetWidth,
              maxWidth: targetWidth,
              alignment: isLeft ? Alignment.centerRight : Alignment.centerLeft,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(_navItems.length, (i) {
                  final item = _navItems[i];
                  final selected = selectedIndex == i;
                  return Tooltip(
                    message: item.label,
                    child: GestureDetector(
                      onTap: () => onSelectItem(i),
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: itemHorizontalPadding,
                          vertical: 8,
                        ),
                        child: Icon(
                          item.icon,
                          size: iconSize,
                          color: selected ? borderColor : textMuted,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Expanded vertical quick navigation bar inside [FloatingNav].
class FloatingQuickNavBar extends StatelessWidget {
  /// Sections shown in the vertical quick nav rail.
  final List<QuickNavSection> sections;

  /// Expanded rail height including optional custom lists divider and trigger.
  final double totalHeight;

  /// Animated expansion progress controlling rail height.
  final double widthFactor;

  /// Animated opacity applied to rail icons.
  final double iconsFade;

  /// Optional media type enabling the custom lists trigger.
  final String? mediaType;

  /// Optional explicit custom list names for non-viewer profiles.
  final List<String>? customLists;

  /// Currently selected custom list name when [customLists] is provided.
  final String? activeCustomList;

  /// Whether the custom lists side panel is currently open.
  final bool isPanelOpen;

  /// Callback toggling the custom lists panel.
  final VoidCallback onTogglePanel;

  /// Callback closing the floating nav menu after selecting a section.
  final VoidCallback onCloseMenu;

  /// Creates a vertical quick navigation bar.
  const FloatingQuickNavBar({
    super.key,
    required this.sections,
    required this.totalHeight,
    required this.widthFactor,
    required this.iconsFade,
    this.mediaType,
    this.customLists,
    this.activeCustomList,
    required this.isPanelOpen,
    required this.onTogglePanel,
    required this.onCloseMenu,
  });

  /// Builds the expanded vertical quick navigation bar.
  @override
  Widget build(BuildContext context) {
    final double fabSize = scaledFabSize(context);
    final bool showCustomListButton = mediaType != null;
    final double iconSize = scaledIconSize(context, 20.0);

    return Container(
      width: fabSize,
      height: totalHeight * widthFactor,
      decoration: floatingNavBarDecoration,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Opacity(
          opacity: iconsFade,
          child: OverflowBox(
            minHeight: totalHeight,
            maxHeight: totalHeight,
            alignment: Alignment.topCenter,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ...sections.map((section) {
                  return Tooltip(
                    message: section.label,
                    child: GestureDetector(
                      onTap: () {
                        section.onTap();
                        onCloseMenu();
                      },
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 8,
                        ),
                        child: Icon(
                          section.icon,
                          size: iconSize,
                          color: section.isSelected
                              ? borderColor
                              : textSecondary,
                        ),
                      ),
                    ),
                  );
                }),
                if (showCustomListButton) ...[
                  Container(
                    height: 1,
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    color: cardBorderColor,
                  ),
                  Tooltip(
                    message: 'Custom Lists',
                    child: GestureDetector(
                      onTap: onTogglePanel,
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 8,
                        ),
                        child: customLists != null
                            ? Icon(
                                LucideIcons.folderCog,
                                size: iconSize,
                                color: (isPanelOpen || activeCustomList != null)
                                    ? borderColor
                                    : textSecondary,
                              )
                            : ListenableBuilder(
                                listenable: MediaListController.forType(
                                  mediaType!,
                                ),
                                builder: (context, _) {
                                  final isCustomListActive =
                                      MediaListController.forType(
                                        mediaType!,
                                      ).activeCustomList !=
                                      null;
                                  return Icon(
                                    LucideIcons.folderCog,
                                    size: iconSize,
                                    color: (isPanelOpen || isCustomListActive)
                                        ? borderColor
                                        : textSecondary,
                                  );
                                },
                              ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

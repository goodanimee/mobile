import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../services/custom_list_service.dart';
import '../../services/media_list_controller.dart';
import '../../theme/theme.dart';
import 'custom_list_card_shell.dart';

/// Expandable management panel for creating, viewing, and deleting custom lists.
class CustomListPanel extends StatelessWidget {
  /// The media type (`'ANIME'` or `'MANGA'`).
  final String mediaType;

  /// Optional width to match the bottom navigation bar.
  final double? width;

  /// Optional height to match the vertical quick navigation bar.
  final double? height;

  /// Optional callback invoked when a custom list is selected.
  final void Function(String name)? onSelectList;

  /// Whether create and delete management controls are enabled.
  final bool showManagementControls;

  /// Optional custom lists to display (falls back to [CustomListService] if null).
  final List<String>? customLists;

  /// Optional active custom list name for selection highlight.
  final String? activeCustomList;

  /// Creates a custom list management panel.
  const CustomListPanel({
    super.key,
    required this.mediaType,
    this.width,
    this.height,
    this.onSelectList,
    this.showManagementControls = true,
    this.customLists,
    this.activeCustomList,
  });

  Future<void> _deleteList(String name) async {
    final success = await CustomListService.instance.deleteCustomList(
      mediaType,
      name,
    );
    if (success) {
      MediaListController.forType(mediaType).removeCustomList(name);
    }
  }

  double _resolveDefaultWidth(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return (screenWidth < 486.0)
        ? (360.0 * (screenWidth / 486.0)).clamp(200.0, 360.0)
        : 360.0;
  }

  @override
  Widget build(BuildContext context) {
    final panelWidth = width ?? _resolveDefaultWidth(context);
    final panelHeight = height;
    final controller = showManagementControls
        ? MediaListController.forType(mediaType)
        : null;

    final listenables = <Listenable>[
      if (customLists == null) CustomListService.instance,
      ?controller,
    ];

    Widget buildPanel() {
      final lists =
          customLists ?? CustomListService.instance.getCustomLists(mediaType);
      final selectedList = activeCustomList ?? controller?.activeCustomList;

      return CustomListCardShell(
        mediaType: mediaType,
        isEmpty: lists.isEmpty,
        showAddControls: showManagementControls,
        width: panelWidth,
        height: panelHeight,
        constraints: panelHeight == null
            ? BoxConstraints(maxHeight: getResponsiveSize(context, 320.0))
            : null,
        boxShadow: [
          BoxShadow(
            color: shadowColor.withValues(alpha: 0.5),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        expandBody: panelHeight != null,
        body: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          itemCount: lists.length,
          separatorBuilder: (_, _) => const SizedBox(height: 2),
          itemBuilder: (context, index) {
            final listName = lists[index];
            final isSelected = selectedList == listName;
            return Container(
              decoration: BoxDecoration(
                color: isSelected
                    ? borderColor.withValues(alpha: 0.15)
                    : transparentColor,
                borderRadius: BorderRadius.circular(8),
                border: isSelected
                    ? Border.all(color: borderColor.withValues(alpha: 0.35))
                    : null,
              ),
              child: InkWell(
                onTap: () => onSelectList?.call(listName),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        LucideIcons.list,
                        size: 16,
                        color: isSelected ? borderColor : textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          listName,
                          style: TextStyle(
                            fontSize: fontMedium(context),
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: isSelected ? borderColor : textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (showManagementControls)
                        GestureDetector(
                          onTap: () => _deleteList(listName),
                          behavior: HitTestBehavior.opaque,
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              LucideIcons.trash2,
                              size: 16,
                              color: dangerColor.withValues(alpha: 0.8),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
    }

    if (listenables.isNotEmpty) {
      return ListenableBuilder(
        listenable: Listenable.merge(listenables),
        builder: (context, _) => buildPanel(),
      );
    }
    return buildPanel();
  }
}

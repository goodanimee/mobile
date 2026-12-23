import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../services/custom_list_service.dart';
import '../../theme/theme.dart';
import '../custom_lists/custom_lists.dart';

/// Selector component for managing and assigning media entries to custom lists.
class CustomListSelector extends StatelessWidget {
  /// The media type (`'ANIME'` or `'MANGA'`).
  final String mediaType;

  /// Custom lists currently selected for this entry.
  final List<String> selectedCustomLists;

  /// Callback when the selected custom lists change.
  final ValueChanged<List<String>> onCustomListsChanged;

  /// Creates a custom list selector widget.
  const CustomListSelector({
    super.key,
    required this.mediaType,
    required this.selectedCustomLists,
    required this.onCustomListsChanged,
  });

  void _toggleList(String listName, bool select) {
    final updated = List<String>.from(selectedCustomLists);
    if (select) {
      if (!updated.contains(listName)) updated.add(listName);
    } else {
      updated.remove(listName);
    }
    onCustomListsChanged(updated);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: CustomListService.instance,
      builder: (context, _) {
        final lists = CustomListService.instance.getCustomLists(mediaType);

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: CustomListCardShell(
            mediaType: mediaType,
            isEmpty: lists.isEmpty,
            width: double.infinity,
            backgroundColor: surfaceElevated,
            maxBodyHeight: 180.0,
            onListCreated: (name) => _toggleList(name, true),
            body: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (int index = 0; index < lists.length; index++) ...[
                  if (index > 0)
                    const Divider(
                      height: 1,
                      thickness: 0.5,
                      color: cardBorderColor,
                    ),
                  _buildRow(context, lists[index]),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRow(BuildContext context, String listName) {
    final isSelected = selectedCustomLists.contains(listName);

    return InkWell(
      onTap: () => _toggleList(listName, !isSelected),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: Row(
          children: [
            const Icon(LucideIcons.list, size: 16, color: textSecondary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                listName,
                style: TextStyle(
                  fontSize: fontMedium(context),
                  fontWeight: FontWeight.w500,
                  color: textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Switch(
              value: isSelected,
              onChanged: (val) => _toggleList(listName, val),
              activeTrackColor: borderColor,
              activeThumbColor: textPrimary,
              inactiveTrackColor: textPrimary.withValues(alpha: 0.08),
              inactiveThumbColor: textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

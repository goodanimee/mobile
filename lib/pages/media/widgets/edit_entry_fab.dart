import 'package:goodanime/components/common/common.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/theme.dart';

/// Floating action button to trigger entry editing
class EditEntryFab extends StatelessWidget {
  /// Callback when the FAB is tapped
  final VoidCallback onTap;

  /// Whether we are editing an existing entry or adding a new one
  final bool isEdit;

  /// Creates an edit entry floating action button
  const EditEntryFab({super.key, required this.onTap, this.isEdit = true});

  /// Builds the edit entry floating action button.
  @override
  Widget build(BuildContext context) {
    final double iconSize = scaledIconSize(context, 22.0);
    return AppFab(
      onTap: onTap,
      tooltip: isEdit ? 'Edit entry' : 'Add to list',
      child: Icon(
        isEdit ? LucideIcons.pencil : LucideIcons.plus,
        color: textPrimary,
        size: iconSize,
      ),
    );
  }
}

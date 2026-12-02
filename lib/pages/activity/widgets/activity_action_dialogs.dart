import 'package:goodanime/models/activity/activity.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../api/ffi_core.dart';
import '../../../services/activity_service.dart';
import '../../../services/auth_service.dart';
import '../../../services/user_service.dart';
import '../../../theme/theme.dart';
import '../../../utils/app_navigation.dart';
import '../activity_composer_page.dart';

/// User selection from [showActivityActionSheet].
enum ActivityActionChoice {
  /// Open the editor for the selected activity or reply.
  edit,

  /// Delete the selected activity or reply after confirmation.
  delete,
}

/// Shows a bottom action sheet offering Edit and/or Delete for an activity or reply.
Future<ActivityActionChoice?> showActivityActionSheet(
  BuildContext context, {
  required bool canEdit,
  required bool canDelete,
}) {
  if (!canEdit && !canDelete) {
    return Future<ActivityActionChoice?>.value();
  }
  return showModalBottomSheet<ActivityActionChoice>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cardBorderColor),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              if (canEdit)
                _ActionSheetTile(
                  icon: LucideIcons.pencil,
                  label: 'Edit',
                  color: textPrimary,
                  onTap: () =>
                      Navigator.of(sheetContext).pop(ActivityActionChoice.edit),
                ),
              if (canEdit && canDelete)
                const Divider(height: 1, thickness: 1, color: cardBorderColor),
              if (canDelete)
                _ActionSheetTile(
                  icon: LucideIcons.trash2,
                  label: 'Delete',
                  color: Colors.redAccent,
                  onTap: () => Navigator.of(
                    sheetContext,
                  ).pop(ActivityActionChoice.delete),
                ),
              const SizedBox(height: 6),
            ],
          ),
        ),
      );
    },
  );
}

class _ActionSheetTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionSheetTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      splashColor: pressBgColor,
      highlightColor: pressBgColor,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shows a confirmation dialog matching [ProfileFab]'s sign-out dialog styling.
Future<bool> showDeleteConfirmationDialog(
  BuildContext context, {
  required String title,
  required String message,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: bgColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: cardBorderColor),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: textPrimary,
                  fontSize: fontTitle(dialogContext),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                message,
                style: TextStyle(
                  color: textSecondary,
                  fontSize: fontBody(dialogContext),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                    style: TextButton.styleFrom(
                      foregroundColor: textSecondary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(true),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.redAccent,
                      backgroundColor: Colors.redAccent.withValues(alpha: 0.12),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                        side: BorderSide(
                          color: Colors.redAccent.withValues(alpha: 0.35),
                        ),
                      ),
                    ),
                    child: const Text('Delete'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
  return confirmed == true;
}

/// Resolves the authenticated viewer ID from cache or token without throwing.
Future<int?> resolveViewerIdSafely() async {
  try {
    final cached = await UserService.getCachedUserId();
    if (cached != null && cached > 0) return cached;
    final token = await AuthService.getRawToken();
    if (token != null && token.isNotEmpty) {
      return await UserService.getUserId();
    }
  } catch (_) {}
  return null;
}

/// Handles long-press edit/delete actions for [activity] when permitted for [viewerId].
Future<void> handleActivityLongPress(
  BuildContext context, {
  required UserActivity activity,
  required int? viewerId,
  required ValueChanged<UserActivity> onUpdated,
  required ValueChanged<int> onDeleted,
}) async {
  final canEdit = activity.canEdit(viewerId);
  final canDelete = activity.canDelete(viewerId);
  if (!canEdit && !canDelete) return;

  final choice = await showActivityActionSheet(
    context,
    canEdit: canEdit,
    canDelete: canDelete,
  );
  if (!context.mounted || choice == null) return;

  if (choice == ActivityActionChoice.edit) {
    final mode = activity.kind == UserActivityKind.message
        ? ActivityComposerMode.message
        : ActivityComposerMode.status;
    final edited = await AppNavigation.toActivityComposer(
      context,
      mode: mode,
      recipientId: activity.recipient?.id,
      recipientName: activity.recipient?.name,
      initialActivity: activity,
    );
    if (edited != null) {
      onUpdated(edited);
    }
    return;
  }

  final confirmed = await showDeleteConfirmationDialog(
    context,
    title: 'Delete Activity',
    message: 'Are you sure you want to delete this activity?',
  );
  if (!context.mounted || !confirmed) return;

  try {
    final deleted = await ActivityService.deleteActivity(activity.id);
    if (deleted) {
      onDeleted(activity.id);
    }
  } on RateLimitException {
    AppNavigation.showRateLimitToast();
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete activity: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}

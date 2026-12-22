import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/feedback/feedback.dart';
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
    isScrollControlled: true,
    backgroundColor: transparentColor,
    builder: (sheetContext) =>
        _ActivityActionSheet(canEdit: canEdit, canDelete: canDelete),
  );
}

class _ActivityActionSheet extends StatefulWidget {
  final bool canEdit;
  final bool canDelete;

  const _ActivityActionSheet({required this.canEdit, required this.canDelete});

  @override
  State<_ActivityActionSheet> createState() => _ActivityActionSheetState();
}

class _ActivityActionSheetState extends State<_ActivityActionSheet> {
  static const double _minChildSize = 0.16;
  static const double _maxChildSize = 0.35;
  late final DraggableScrollableController _sheetController;

  @override
  void initState() {
    super.initState();
    _sheetController = DraggableScrollableController();
  }

  @override
  void dispose() {
    _sheetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final initialSize = widget.canEdit && widget.canDelete ? 0.24 : 0.18;
    return DraggableScrollableSheet(
      controller: _sheetController,
      initialChildSize: initialSize,
      minChildSize: _minChildSize,
      maxChildSize: _maxChildSize,
      expand: false,
      builder: (sheetContext, scrollController) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: cardBorderColor),
              ),
              child: Material(
                color: bgColor,
                borderRadius: BorderRadius.circular(16),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    BottomSheetDragHeader(
                      controller: _sheetController,
                      minChildSize: _minChildSize,
                      maxChildSize: _maxChildSize,
                      child: Center(
                        child: Container(
                          width: 36,
                          height: 4,
                          margin: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: textPrimary.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                    Flexible(
                      child: SingleChildScrollView(
                        controller: scrollController,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (widget.canEdit)
                              _ActionSheetTile(
                                icon: LucideIcons.pencil,
                                label: 'Edit',
                                color: textPrimary,
                                onTap: () => Navigator.of(
                                  sheetContext,
                                ).pop(ActivityActionChoice.edit),
                              ),
                            if (widget.canEdit && widget.canDelete)
                              const Divider(
                                height: 1,
                                thickness: 1,
                                color: cardBorderColor,
                              ),
                            if (widget.canDelete)
                              _ActionSheetTile(
                                icon: LucideIcons.trash2,
                                label: 'Delete',
                                color: dangerColor,
                                onTap: () => Navigator.of(
                                  sheetContext,
                                ).pop(ActivityActionChoice.delete),
                              ),
                            const SizedBox(height: 6),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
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
                fontSize: fontMedium(context),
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
}) {
  return showAppConfirmationDialog(
    context,
    title: title,
    message: message,
    confirmLabel: 'Delete',
  );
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
    if (!context.mounted) return;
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
    if (!context.mounted) return;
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

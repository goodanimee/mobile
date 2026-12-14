import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/theme.dart';

/// Bottom reply composer bar with optional editing or replying status banner.
class ActivityReplyComposerBar extends StatelessWidget {
  /// Controller backing the reply input field.
  final TextEditingController controller;

  /// Focus node attached to the reply input field.
  final FocusNode focusNode;

  /// Whether a reply submission is currently in flight.
  final bool isSubmitting;

  /// Callback invoked when the user submits a non-empty reply.
  final VoidCallback onSubmit;

  /// Optional status banner label shown above the input field.
  final String? statusLabel;

  /// Callback invoked when the user dismisses [statusLabel].
  final VoidCallback? onCancelStatus;

  /// Creates an activity reply composer bar.
  const ActivityReplyComposerBar({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.isSubmitting,
    required this.onSubmit,
    this.statusLabel,
    this.onCancelStatus,
  });

  @override
  Widget build(BuildContext context) {
    final hasText = controller.text.trim().isNotEmpty;
    final canSubmit = hasText && !isSubmitting;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (statusLabel != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: paletteBlue.withValues(alpha: 0.12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    statusLabel!,
                    style: const TextStyle(
                      color: paletteBlue,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: onCancelStatus,
                  behavior: HitTestBehavior.opaque,
                  child: const Icon(LucideIcons.x, size: 14, color: textMuted),
                ),
              ],
            ),
          ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xEB16181E),
            border: Border(
              top: BorderSide(color: cardBorderColor.withValues(alpha: 0.8)),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: cardBorderColor.withValues(alpha: 0.8),
                      ),
                    ),
                    child: TextField(
                      controller: controller,
                      focusNode: focusNode,
                      style: const TextStyle(
                        color: textPrimary,
                        fontSize: 13.5,
                      ),
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => onSubmit(),
                      decoration: const InputDecoration(
                        hintText: 'Add a comment...',
                        hintStyle: TextStyle(color: textMuted, fontSize: 13.5),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: canSubmit ? onSubmit : null,
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: canSubmit ? paletteBlue : Colors.white12,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: isSubmitting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Icon(
                              LucideIcons.send,
                              size: 16,
                              color: canSubmit ? Colors.white : textMuted,
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

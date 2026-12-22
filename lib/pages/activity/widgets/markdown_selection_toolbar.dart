import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/theme.dart';
import '../../../utils/markdown/markdown_editor_helper.dart';

/// Custom text selection toolbar combining system edit actions with AniList Markdown helpers.
class MarkdownSelectionToolbar extends StatelessWidget {
  /// Editable text state supplied by [TextField.contextMenuBuilder].
  final EditableTextState editableTextState;

  /// Controller updated when a Markdown helper action is applied.
  final TextEditingController controller;

  /// Focus node preserved/restored after applying a Markdown helper.
  final FocusNode? focusNode;

  /// Creates a Markdown selection context menu toolbar.
  const MarkdownSelectionToolbar({
    super.key,
    required this.editableTextState,
    required this.controller,
    this.focusNode,
  });

  static const List<
    ({MarkdownHelperAction action, IconData icon, String tooltip})
  >
  _helperButtons = [
    (
      action: MarkdownHelperAction.bold,
      icon: LucideIcons.bold,
      tooltip: 'Bold',
    ),
    (
      action: MarkdownHelperAction.italic,
      icon: LucideIcons.italic,
      tooltip: 'Italic',
    ),
    (
      action: MarkdownHelperAction.underline,
      icon: LucideIcons.underline,
      tooltip: 'Underline',
    ),
    (
      action: MarkdownHelperAction.strikethrough,
      icon: LucideIcons.strikethrough,
      tooltip: 'Strikethrough',
    ),
    (
      action: MarkdownHelperAction.spoiler,
      icon: LucideIcons.eyeOff,
      tooltip: 'Spoiler',
    ),
    (
      action: MarkdownHelperAction.heading,
      icon: LucideIcons.heading,
      tooltip: 'Heading',
    ),
    (
      action: MarkdownHelperAction.link,
      icon: LucideIcons.link,
      tooltip: 'Link',
    ),
    (
      action: MarkdownHelperAction.image,
      icon: LucideIcons.image,
      tooltip: 'Image',
    ),
    (
      action: MarkdownHelperAction.youtube,
      icon: LucideIcons.playCircle,
      tooltip: 'YouTube',
    ),
    (
      action: MarkdownHelperAction.video,
      icon: LucideIcons.video,
      tooltip: 'Video',
    ),
    (
      action: MarkdownHelperAction.orderedList,
      icon: LucideIcons.listOrdered,
      tooltip: 'Ordered List',
    ),
    (
      action: MarkdownHelperAction.unorderedList,
      icon: LucideIcons.list,
      tooltip: 'Unordered List',
    ),
    (
      action: MarkdownHelperAction.justify,
      icon: LucideIcons.alignCenter,
      tooltip: 'Center',
    ),
    (
      action: MarkdownHelperAction.blockquote,
      icon: LucideIcons.quote,
      tooltip: 'Blockquote',
    ),
    (
      action: MarkdownHelperAction.inlineCode,
      icon: LucideIcons.code,
      tooltip: 'Inline Code',
    ),
  ];

  String _labelForItem(ContextMenuButtonItem item) {
    if (item.label != null && item.label!.isNotEmpty) {
      return item.label!;
    }
    return switch (item.type) {
      ContextMenuButtonType.cut => 'Cut',
      ContextMenuButtonType.copy => 'Copy',
      ContextMenuButtonType.paste => 'Paste',
      ContextMenuButtonType.selectAll => 'Select All',
      ContextMenuButtonType.delete => 'Delete',
      ContextMenuButtonType.lookUp => 'Look Up',
      ContextMenuButtonType.searchWeb => 'Search Web',
      ContextMenuButtonType.share => 'Share',
      ContextMenuButtonType.liveTextInput => 'Scan Text',
      ContextMenuButtonType.custom => 'Action',
    };
  }

  void _applyMarkdownAction(MarkdownHelperAction action) {
    final updated = MarkdownEditorHelper.applyHelper(controller.value, action);
    editableTextState.hideToolbar();
    controller.value = updated;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      focusNode?.requestFocus();
    });
  }

  /// Builds the floating markdown selection toolbar.
  @override
  Widget build(BuildContext context) {
    final anchors = editableTextState.contextMenuAnchors;
    final buttonItems = editableTextState.contextMenuButtonItems;
    final maxWidth = MediaQuery.of(context).size.width - 24;

    return CustomSingleChildLayout(
      delegate: TextSelectionToolbarLayoutDelegate(
        anchorAbove: anchors.primaryAnchor,
        anchorBelow: anchors.secondaryAnchor ?? anchors.primaryAnchor,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth > 0 ? maxWidth : 320),
        child: Material(
          color: transparentColor,
          child: Container(
            decoration: BoxDecoration(
              color: Color.alphaBlend(surfaceBackground, bgColor),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: cardBorderColor),
              boxShadow: [
                BoxShadow(
                  color: shadowColor.withValues(alpha: 0.45),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (buttonItems.isNotEmpty) ...[
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final item in buttonItems)
                          InkWell(
                            onTap: item.onPressed,
                            borderRadius: BorderRadius.circular(8),
                            splashColor: pressBgColor,
                            highlightColor: pressBgColor,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              child: Text(
                                _labelForItem(item),
                                style: TextStyle(
                                  color: textPrimary,
                                  fontSize: fontCaption(context),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: cardBorderColor,
                  ),
                ],
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final btn in _helperButtons)
                        Tooltip(
                          message: btn.tooltip,
                          child: InkWell(
                            onTap: () => _applyMarkdownAction(btn.action),
                            borderRadius: BorderRadius.circular(8),
                            splashColor: pressBgColor,
                            highlightColor: pressBgColor,
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Icon(
                                btn.icon,
                                size: 17,
                                color: textSecondary,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

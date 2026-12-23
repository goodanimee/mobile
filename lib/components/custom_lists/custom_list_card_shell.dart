import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../services/custom_list_service.dart';
import '../../services/media_list_controller.dart';
import '../../theme/theme.dart';

/// Shared card shell providing inline list creation and empty state for custom list widgets.
class CustomListCardShell extends StatefulWidget {
  /// Media type (`'ANIME'` or `'MANGA'`) for list creation.
  final String mediaType;

  /// Whether the list collection is currently empty.
  final bool isEmpty;

  /// Content rendered below the header when [isEmpty] is `false`.
  final Widget body;

  /// Whether the inline create controls and empty-state CTA are shown.
  final bool showAddControls;

  /// Optional callback invoked after a new list is created.
  final ValueChanged<String>? onListCreated;

  /// Optional explicit card width.
  final double? width;

  /// Optional explicit card height.
  final double? height;

  /// Optional constraints applied to the card container.
  final BoxConstraints? constraints;

  /// Surface background color of the card container.
  final Color backgroundColor;

  /// Optional shadow list applied to the card container.
  final List<BoxShadow>? boxShadow;

  /// Optional maximum height for a scrollable body area.
  final double? maxBodyHeight;

  /// Whether the body should fill remaining vertical space via [Expanded].
  final bool expandBody;

  /// Creates a [CustomListCardShell].
  const CustomListCardShell({
    super.key,
    required this.mediaType,
    required this.isEmpty,
    required this.body,
    this.showAddControls = true,
    this.onListCreated,
    this.width,
    this.height,
    this.constraints,
    this.backgroundColor = bgColor,
    this.boxShadow,
    this.maxBodyHeight,
    this.expandBody = false,
  });

  @override
  State<CustomListCardShell> createState() => _CustomListCardShellState();
}

class _CustomListCardShellState extends State<CustomListCardShell> {
  bool _isAdding = false;
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String? _errorMessage;

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _startAdding() {
    setState(() {
      _isAdding = true;
      _errorMessage = null;
      _textController.clear();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  void _cancelAdding() {
    setState(() {
      _isAdding = false;
      _errorMessage = null;
      _textController.clear();
    });
  }

  Future<void> _submitAdd() async {
    final text = _textController.text.trim();
    if (text.isEmpty) {
      setState(() => _errorMessage = 'Name cannot be empty');
      return;
    }

    final duplicate = CustomListService.instance
        .getCustomLists(widget.mediaType)
        .any((e) => e.toLowerCase() == text.toLowerCase());
    if (duplicate) {
      setState(() => _errorMessage = 'List already exists');
      return;
    }

    final success = await CustomListService.instance.addCustomList(
      widget.mediaType,
      text,
    );

    if (!mounted) return;

    if (!success) {
      setState(
        () => _errorMessage =
            CustomListService.instance.lastError ??
            'Failed to sync custom list',
      );
      return;
    }

    MediaListController.forType(widget.mediaType).addCustomList(text);
    widget.onListCreated?.call(text);

    setState(() {
      _isAdding = false;
      _errorMessage = null;
      _textController.clear();
    });
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(LucideIcons.folder, size: 28, color: textMuted),
            const SizedBox(height: 8),
            Text(
              'No custom lists yet',
              style: TextStyle(fontSize: fontSmall(context), color: textMuted),
              textAlign: TextAlign.center,
            ),
            if (widget.showAddControls) ...[
              const SizedBox(height: 10),
              InkWell(
                onTap: _startAdding,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        LucideIcons.plus,
                        size: 14,
                        color: borderColor,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Create a custom list',
                        style: TextStyle(
                          fontSize: fontSmall(context),
                          fontWeight: FontWeight.w600,
                          color: borderColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAddInputRow() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 36,
                      child: TextField(
                        controller: _textController,
                        focusNode: _focusNode,
                        style: TextStyle(
                          color: textPrimary,
                          fontSize: fontCaption(context),
                        ),
                        decoration: InputDecoration(
                          hintText: 'New list name...',
                          hintStyle: TextStyle(
                            color: textMuted,
                            fontSize: fontSmall(context),
                          ),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 8,
                          ),
                          filled: true,
                          fillColor: hoverBgColor,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: cardBorderColor,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: borderColor),
                          ),
                        ),
                        onSubmitted: (_) => _submitAdd(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: _submitAdd,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      height: 34,
                      width: 34,
                      decoration: BoxDecoration(
                        color: borderColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        LucideIcons.check,
                        size: 16,
                        color: textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 4),
                Text(
                  _errorMessage!,
                  style: TextStyle(
                    color: dangerColor,
                    fontSize: fontMini(context),
                  ),
                ),
              ],
            ],
          ),
        ),
        const Divider(height: 1, thickness: 1, color: cardBorderColor),
      ],
    );
  }

  Widget _wrapBody(Widget rawContent) {
    if (widget.maxBodyHeight != null) {
      return ConstrainedBox(
        constraints: BoxConstraints(maxHeight: widget.maxBodyHeight!),
        child: SingleChildScrollView(child: rawContent),
      );
    }
    if (widget.expandBody) {
      return Expanded(child: rawContent);
    }
    return Flexible(child: rawContent);
  }

  @override
  Widget build(BuildContext context) {
    final innerContent = widget.isEmpty ? _buildEmptyState() : widget.body;

    return Container(
      width: widget.width,
      height: widget.height,
      constraints: widget.constraints,
      decoration: BoxDecoration(
        color: widget.backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorderColor),
        boxShadow: widget.boxShadow,
      ),
      child: Column(
        mainAxisSize: widget.expandBody ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                const Icon(LucideIcons.folderCog, size: 16, color: borderColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Custom Lists',
                    style: TextStyle(
                      fontSize: fontParagraph(context),
                      fontWeight: FontWeight.bold,
                      color: textPrimary,
                    ),
                  ),
                ),
                if (widget.showAddControls)
                  GestureDetector(
                    onTap: _isAdding ? _cancelAdding : _startAdding,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        _isAdding ? LucideIcons.x : LucideIcons.plus,
                        size: 16,
                        color: textPrimary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1, color: cardBorderColor),
          if (widget.showAddControls && _isAdding) _buildAddInputRow(),
          _wrapBody(innerContent),
        ],
      ),
    );
  }
}

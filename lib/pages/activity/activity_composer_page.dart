import 'package:goodanime/components/html/html.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../api/ffi_core.dart';
import '../../services/activity_service.dart';
import '../../theme/theme.dart';
import '../../utils/anilist_markdown_converter.dart';
import '../../utils/app_navigation.dart';
import '../../utils/markdown_editor_helper.dart';
import 'widgets/attach_media_sheet.dart';
import 'widgets/markdown_selection_toolbar.dart';

/// Composer target mode for [ActivityComposerPage].
enum ActivityComposerMode {
  /// Public profile/feed text status post.
  status,

  /// Profile wall message to a recipient user.
  message,
}

/// Full-screen page for creating or editing a status post or profile message.
class ActivityComposerPage extends StatefulWidget {
  /// Whether composing a status post or a profile wall message.
  final ActivityComposerMode mode;

  /// Target recipient ID when composing a profile wall message.
  final int? recipientId;

  /// Optional display username shown for message recipients.
  final String? recipientName;

  /// Existing activity being edited, or `null` when creating.
  final UserActivity? initialActivity;

  /// Creates an activity composer page.
  const ActivityComposerPage({
    super.key,
    required this.mode,
    this.recipientId,
    this.recipientName,
    this.initialActivity,
  });

  @override
  State<ActivityComposerPage> createState() => _ActivityComposerPageState();
}

class _ActivityComposerPageState extends State<ActivityComposerPage> {
  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();

  bool _isPreview = false;
  bool _isPrivate = false;
  bool _isSubmitting = false;

  bool get _isEditing => widget.initialActivity != null;

  int? get _resolvedRecipientId =>
      widget.recipientId ?? widget.initialActivity?.recipient?.id;

  String? get _resolvedRecipientName {
    final name =
        widget.recipientName ?? widget.initialActivity?.recipient?.name;
    if (name == null || name.trim().isEmpty) return null;
    return name.trim();
  }

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.initialActivity?.editableText ?? '',
    );
    _isPrivate = widget.initialActivity?.isPrivate ?? false;
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    setState(() {});
  }

  String _formatCount(int count) {
    final raw = count.toString();
    if (raw.length <= 3) return raw;
    final buf = StringBuffer();
    for (var i = 0; i < raw.length; i++) {
      if (i > 0 && (raw.length - i) % 3 == 0) {
        buf.write(',');
      }
      buf.write(raw[i]);
    }
    return buf.toString();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  Future<void> _handleAttach() async {
    final url = await showAttachMediaSheet(context);
    if (!mounted || url == null || url.trim().isEmpty) return;

    final updated = MarkdownEditorHelper.insertAtCursor(
      _controller.value,
      url.trim(),
    );
    setState(() {
      _isPreview = false;
      _controller.value = updated;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  Future<void> _handleSubmit() async {
    if (_isSubmitting) return;

    final rawText = _controller.text;
    final validationError = widget.mode == ActivityComposerMode.status
        ? UserActivity.validateStatusText(rawText)
        : UserActivity.validateMessageText(rawText);
    if (validationError != null) {
      _showMessage(validationError);
      return;
    }

    final trimmedText = rawText.trim();
    if (widget.mode == ActivityComposerMode.message &&
        (_resolvedRecipientId == null || _resolvedRecipientId! <= 0)) {
      _showMessage('Missing message recipient.');
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final saved = widget.mode == ActivityComposerMode.status
          ? await ActivityService.saveTextActivity(
              id: widget.initialActivity?.id,
              text: trimmedText,
            )
          : await ActivityService.saveMessageActivity(
              id: widget.initialActivity?.id,
              recipientId: _resolvedRecipientId!,
              message: trimmedText,
              isPrivate: _isPrivate,
            );
      if (!mounted) return;
      Navigator.of(context).pop(saved);
    } on RateLimitException {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      AppNavigation.showRateLimitToast();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _showMessage('Failed to publish: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final trimmedLength = _controller.text.trim().runes.length;
    final isOverLimit = trimmedLength > UserActivity.activityMaxLength;
    final minLength = widget.mode == ActivityComposerMode.status
        ? UserActivity.textActivityMinLength
        : UserActivity.messageActivityMinLength;
    final isValidLength =
        trimmedLength >= minLength &&
        trimmedLength <= UserActivity.activityMaxLength;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(trimmedLength, isOverLimit),
            Expanded(
              child: _isPreview ? _buildPreviewBody() : _buildEditorBody(),
            ),
            _buildBottomBar(isValidLength),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(int trimmedLength, bool isOverLimit) {
    final title = switch (widget.mode) {
      ActivityComposerMode.status =>
        _isEditing ? 'Edit Status Post' : 'Create Status Post',
      ActivityComposerMode.message =>
        _isEditing ? 'Edit Message' : 'Create Message',
    };
    final recipientName = widget.mode == ActivityComposerMode.message
        ? _resolvedRecipientName
        : null;

    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: const BoxDecoration(
        color: bgColor,
        border: Border(bottom: BorderSide(color: cardBorderColor)),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(LucideIcons.arrowLeft, color: textPrimary),
            onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (recipientName != null)
                  Text(
                    '@$recipientName',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: textMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Text(
              '${_formatCount(trimmedLength)} / 10,000',
              style: TextStyle(
                color: isOverLimit ? paletteRed : textMuted,
                fontSize: 12,
                fontWeight: isOverLimit ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditorBody() {
    final hint = widget.mode == ActivityComposerMode.status
        ? "Write what's on your mind..."
        : 'Write a message...';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Container(
        decoration: BoxDecoration(
          color: hoverBgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: cardBorderColor),
        ),
        padding: const EdgeInsets.all(14),
        child: TextField(
          controller: _controller,
          focusNode: _focusNode,
          expands: true,
          maxLines: null,
          keyboardType: TextInputType.multiline,
          textAlignVertical: TextAlignVertical.top,
          style: const TextStyle(
            color: textPrimary,
            fontSize: 15,
            height: 1.45,
          ),
          contextMenuBuilder: (context, editableTextState) {
            return MarkdownSelectionToolbar(
              editableTextState: editableTextState,
              controller: _controller,
              focusNode: _focusNode,
            );
          },
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: textMuted, fontSize: 15),
            border: InputBorder.none,
            isCollapsed: true,
          ),
        ),
      ),
    );
  }

  Widget _buildPreviewBody() {
    final raw = _controller.text;
    final html = AnilistMarkdownConverter.toHtml(raw);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: hoverBgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: cardBorderColor),
        ),
        child: html.isEmpty
            ? const Center(
                child: Text(
                  'Nothing to preview yet.',
                  style: TextStyle(color: textMuted, fontSize: 14),
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(14),
                child: HtmlDescription(
                  html: html,
                  preserveNewlines: true,
                  style: const TextStyle(
                    color: textSecondary,
                    fontSize: 14.5,
                    height: 1.5,
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildBottomBar(bool isValidLength) {
    final submitIcon = _isEditing ? LucideIcons.check : LucideIcons.send;
    final submitLabel = switch (widget.mode) {
      ActivityComposerMode.status => _isEditing ? 'Save' : 'Post',
      ActivityComposerMode.message => _isEditing ? 'Save' : 'Send',
    };

    return Container(
      decoration: const BoxDecoration(
        color: bgColor,
        border: Border(top: BorderSide(color: cardBorderColor)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            _buildActionChip(
              icon: _isPreview ? LucideIcons.pencil : LucideIcons.eye,
              label: 'Preview',
              isActive: _isPreview,
              onTap: _isSubmitting
                  ? null
                  : () => setState(() => _isPreview = !_isPreview),
            ),
            const SizedBox(width: 8),
            _buildActionChip(
              icon: LucideIcons.paperclip,
              label: 'Attach',
              isActive: false,
              onTap: _isSubmitting ? null : _handleAttach,
            ),
            const Spacer(),
            if (widget.mode == ActivityComposerMode.message) ...[
              _buildVisibilityButton(),
              const SizedBox(width: 8),
            ],
            _buildSubmitButton(
              icon: submitIcon,
              label: submitLabel,
              isHighlighted: isValidLength && !_isSubmitting,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionChip({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback? onTap,
  }) {
    return Material(
      color: isActive ? paletteBlue.withValues(alpha: 0.2) : hoverBgColor,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        splashColor: pressBgColor,
        highlightColor: pressBgColor,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: isActive ? borderColor : cardBorderColor),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: isActive ? textPrimary : textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: isActive ? textPrimary : textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVisibilityButton() {
    return Material(
      color: _isPrivate ? palettePurple.withValues(alpha: 0.22) : hoverBgColor,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: _isSubmitting
            ? null
            : () => setState(() => _isPrivate = !_isPrivate),
        borderRadius: BorderRadius.circular(10),
        splashColor: pressBgColor,
        highlightColor: pressBgColor,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: _isPrivate
                  ? palettePurple.withValues(alpha: 0.65)
                  : cardBorderColor,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _isPrivate ? LucideIcons.lock : LucideIcons.globe,
                size: 15,
                color: _isPrivate ? textPrimary : textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                _isPrivate ? 'Private' : 'Public',
                style: TextStyle(
                  color: _isPrivate ? textPrimary : textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSubmitButton({
    required IconData icon,
    required String label,
    required bool isHighlighted,
  }) {
    return Material(
      color: isHighlighted ? paletteBlue : hoverBgColor,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: _isSubmitting ? null : _handleSubmit,
        borderRadius: BorderRadius.circular(10),
        splashColor: paletteBlueDark,
        highlightColor: paletteBlueDark,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isHighlighted ? borderColor : cardBorderColor,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_isSubmitting)
                const SizedBox(
                  width: 15,
                  height: 15,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: textPrimary,
                  ),
                )
              else
                Icon(
                  icon,
                  size: 15,
                  color: isHighlighted ? textPrimary : textMuted,
                ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: isHighlighted ? textPrimary : textMuted,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

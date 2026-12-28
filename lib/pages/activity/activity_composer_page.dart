import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/html/html.dart';
import 'package:goodanime/models/activity/activity.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../api/ffi_core.dart';
import '../../services/activity_service.dart';
import '../../services/auth_service.dart';
import '../../services/floating_notification_service.dart';
import '../../services/user_service.dart';
import '../../theme/theme.dart';
import '../../utils/app_navigation.dart';
import '../../utils/markdown/markdown_editor_helper.dart';
import 'widgets/attach_media_sheet.dart';
import 'widgets/markdown_selection_toolbar.dart';

/// Composer target mode for [ActivityComposerPage].
enum ActivityComposerMode {
  /// Public profile/feed text status post.
  status,

  /// Profile wall message to a recipient user.
  message,

  /// Authenticated user's profile bio.
  bio,
}

/// Full-screen page for creating or editing a status post, profile message, or bio.
class ActivityComposerPage extends StatefulWidget {
  /// Whether composing a status post, profile wall message, or bio.
  final ActivityComposerMode mode;

  /// Target recipient ID when composing a profile wall message.
  final int? recipientId;

  /// Optional display username shown for message recipients.
  final String? recipientName;

  /// Existing activity being edited, or `null` when creating.
  final UserActivity? initialActivity;

  /// Initial bio text when editing the authenticated user's profile bio.
  final String? initialBio;

  /// User ID whose profile cache should be patched after saving a bio.
  final int? userId;

  /// Username whose profile cache should be patched after saving a bio.
  final String? username;

  /// Creates an activity composer page.
  const ActivityComposerPage({
    super.key,
    required this.mode,
    this.recipientId,
    this.recipientName,
    this.initialActivity,
    this.initialBio,
    this.userId,
    this.username,
  });

  /// Creates the mutable state for [ActivityComposerPage].
  @override
  State<ActivityComposerPage> createState() => _ActivityComposerPageState();
}

class _ActivityComposerPageState extends State<ActivityComposerPage> {
  static final NumberFormat _countFormat = NumberFormat.decimalPattern();

  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();

  bool _isPreview = false;
  bool _isPrivate = false;
  bool _isSubmitting = false;

  bool get _isEditing => widget.initialActivity != null;

  bool get _isBio => widget.mode == ActivityComposerMode.bio;

  int? get _resolvedRecipientId =>
      widget.recipientId ?? widget.initialActivity?.recipient?.id;

  String? get _resolvedRecipientName {
    final name =
        widget.recipientName ?? widget.initialActivity?.recipient?.name;
    if (name == null || name.trim().isEmpty) return null;
    return name.trim();
  }

  /// Initializes the editor controller and private flag.
  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: _isBio
          ? (widget.initialBio ?? '')
          : (widget.initialActivity?.editableText ?? ''),
    );
    _isPrivate = widget.initialActivity?.isPrivate ?? false;
    _controller.addListener(_onTextChanged);
  }

  /// Releases the editor controller and focus node.
  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    if (!_isBio) {
      setState(() {});
    }
  }

  void _showMessage(
    String message, {
    FloatingToastTone tone = FloatingToastTone.error,
  }) {
    if (!mounted) return;
    AppNavigation.showToast(message, tone: tone);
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
    final trimmedText = rawText.trim();

    if (!_isBio) {
      final validationError = widget.mode == ActivityComposerMode.status
          ? UserActivity.validateStatusText(rawText)
          : UserActivity.validateMessageText(rawText);
      if (validationError != null) {
        _showMessage(validationError, tone: FloatingToastTone.warning);
        return;
      }

      if (widget.mode == ActivityComposerMode.message &&
          (_resolvedRecipientId == null || _resolvedRecipientId! <= 0)) {
        _showMessage('Missing message recipient.');
        return;
      }
    }

    setState(() => _isSubmitting = true);

    try {
      final Object result;
      if (_isBio) {
        result = await UserService.updateUserBio(
          trimmedText,
          userId: widget.userId,
          username: widget.username,
        );
      } else {
        result = widget.mode == ActivityComposerMode.status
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
      }
      if (!mounted) return;
      Navigator.of(context).pop(result);
    } on AuthExpiredException {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _showMessage('Session expired. Please sign in again.');
    } on RateLimitException {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      AppNavigation.showRateLimitToast();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      final failureLabel = _isBio ? 'save bio' : 'publish';
      _showMessage('Failed to $failureLabel: $e');
    }
  }

  /// Builds the composer page layout.
  @override
  Widget build(BuildContext context) {
    final trimmedLength = _controller.text.trim().runes.length;
    final isOverLimit =
        !_isBio && trimmedLength > UserActivity.activityMaxLength;
    final minLength = widget.mode == ActivityComposerMode.status
        ? UserActivity.textActivityMinLength
        : UserActivity.messageActivityMinLength;
    final isValidLength =
        _isBio ||
        (trimmedLength >= minLength &&
            trimmedLength <= UserActivity.activityMaxLength);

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
      ActivityComposerMode.bio => 'Edit Bio',
    };
    final recipientName = widget.mode == ActivityComposerMode.message
        ? _resolvedRecipientName
        : null;

    return Container(
      constraints: const BoxConstraints(minHeight: kTopBarMinHeight),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: const BoxDecoration(
        color: bgColor,
        border: Border(bottom: BorderSide(color: cardBorderColor)),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            icon: Icon(
              LucideIcons.arrowLeft,
              color: textPrimary,
              size: scaledIconSize(context, 24),
            ),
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
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: fontTitle(context),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (recipientName != null)
                  Text(
                    '@$recipientName',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: textMuted,
                      fontSize: fontSmall(context),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
          if (!_isBio)
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: Text(
                '${_countFormat.format(trimmedLength)} / ${_countFormat.format(UserActivity.activityMaxLength)}',
                style: TextStyle(
                  color: isOverLimit ? paletteRed : textMuted,
                  fontSize: fontSmall(context),
                  fontWeight: isOverLimit ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEditorBody() {
    final hint = switch (widget.mode) {
      ActivityComposerMode.status => "Write what's on your mind...",
      ActivityComposerMode.message => 'Write a message...',
      ActivityComposerMode.bio => 'Write something about yourself...',
    };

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
          style: TextStyle(
            color: textPrimary,
            fontSize: fontMedium(context),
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
            hintStyle: TextStyle(
              color: textMuted,
              fontSize: fontMedium(context),
            ),
            border: InputBorder.none,
            isCollapsed: true,
          ),
        ),
      ),
    );
  }

  Widget _buildPreviewBody() {
    final raw = _controller.text;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: hoverBgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: cardBorderColor),
        ),
        child: raw.trim().isEmpty
            ? Center(
                child: Text(
                  'Nothing to preview yet.',
                  style: TextStyle(
                    color: textMuted,
                    fontSize: fontParagraph(context),
                  ),
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(14),
                child: HtmlDescription(
                  markdown: raw,
                  style: TextStyle(
                    color: textSecondary,
                    fontSize: fontParagraph(context),
                    height: 1.5,
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildBottomBar(bool isValidLength) {
    final submitIcon = (_isEditing || _isBio)
        ? LucideIcons.check
        : LucideIcons.send;
    final submitLabel = switch (widget.mode) {
      ActivityComposerMode.status => _isEditing ? 'Save' : 'Post',
      ActivityComposerMode.message => _isEditing ? 'Save' : 'Send',
      ActivityComposerMode.bio => 'Save',
    };

    return Container(
      decoration: const BoxDecoration(
        color: bgColor,
        border: Border(top: BorderSide(color: cardBorderColor)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildActionChip(
                    icon: _isPreview ? LucideIcons.pencil : LucideIcons.eye,
                    label: 'Preview',
                    isActive: _isPreview,
                    onTap: _isSubmitting
                        ? null
                        : () => setState(() => _isPreview = !_isPreview),
                  ),
                  _buildActionChip(
                    icon: LucideIcons.paperclip,
                    label: 'Attach',
                    isActive: false,
                    onTap: _isSubmitting ? null : _handleAttach,
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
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
            ],
          ),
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
    return AppFilterChip(
      label: label,
      selected: isActive,
      onTap: onTap,
      icon: icon,
      iconSize: 16,
      borderRadius: 10,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      fontSize: fontCaption(context),
      fontWeight: FontWeight.w600,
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
                  fontSize: fontCaption(context),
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
                  fontSize: fontCaption(context),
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

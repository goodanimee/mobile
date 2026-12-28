import 'package:material_ui/material_ui.dart';
import '../../theme/theme.dart';
import 'option_section_card.dart';

/// Editor component for personal notes on a media list entry
class NotesEditor extends StatefulWidget {
  /// The current notes content
  final String notes;

  /// Callback when notes text changes
  final ValueChanged<String> onNotesChanged;

  /// Creates a notes editor widget
  const NotesEditor({
    super.key,
    required this.notes,
    required this.onNotesChanged,
  });

  @override
  State<NotesEditor> createState() => _NotesEditorState();
}

class _NotesEditorState extends State<NotesEditor> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.notes);
  }

  @override
  void didUpdateWidget(NotesEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.notes != widget.notes && _controller.text != widget.notes) {
      _controller.text = widget.notes;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return OptionSectionCard(
      title: 'NOTES',
      child: TextField(
        controller: _controller,
        minLines: 3,
        maxLines: 6,
        keyboardType: TextInputType.multiline,
        textCapitalization: TextCapitalization.sentences,
        style: TextStyle(
          color: textPrimary,
          fontSize: fontParagraph(context),
          height: 1.4,
        ),
        decoration: const InputDecoration(
          hintText: 'Add personal notes...',
          hintStyle: TextStyle(color: textMuted),
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.zero,
        ),
        onChanged: widget.onNotesChanged,
      ),
    );
  }
}

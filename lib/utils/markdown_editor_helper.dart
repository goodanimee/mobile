import 'package:material_ui/material_ui.dart';

/// Markdown formatting actions ordered left-to-right for the selection toolbar.
enum MarkdownHelperAction {
  /// Bold formatting (`__text__`).
  bold,

  /// Italic formatting (`_text_`).
  italic,

  /// Underline formatting (`<u>text</u>`).
  underline,

  /// Strikethrough formatting (`~~text~~`).
  strikethrough,

  /// Spoiler formatting (`~!text!~`).
  spoiler,

  /// Heading prefix (`# `).
  heading,

  /// Markdown link (`[text](url)`).
  link,

  /// Markdown image (`![alt](url)`).
  image,

  /// AniList YouTube embed (`youtube(url)`).
  youtube,

  /// AniList WebM video embed (`webm(url)`).
  video,

  /// Ordered list prefix (`1. `).
  orderedList,

  /// Unordered list prefix (`- `).
  unorderedList,

  /// Center/justify block (`~~~text~~~`).
  justify,

  /// Blockquote prefix (`> `).
  blockquote,

  /// Double-backtick inline code (`` ``text`` ``).
  inlineCode,
}

/// Pure text editing helpers for applying AniList Markdown formatting.
class MarkdownEditorHelper {
  const MarkdownEditorHelper._();

  static final RegExp _urlPrefixRegex = RegExp(
    r'^https?:\/\/',
    caseSensitive: false,
  );
  static final RegExp _whitespaceRegex = RegExp(r'\s');

  /// Applies [action] to [value] and returns the updated [TextEditingValue].
  static TextEditingValue applyHelper(
    TextEditingValue value,
    MarkdownHelperAction action,
  ) {
    final text = value.text;
    final selection = value.selection.isValid
        ? value.selection
        : TextSelection.collapsed(offset: text.length);
    final start = selection.start;
    final end = selection.end;
    final selected = text.substring(start, end);

    return switch (action) {
      MarkdownHelperAction.bold => _wrapSelection(
        value,
        start,
        end,
        '__',
        '__',
      ),
      MarkdownHelperAction.italic => _wrapSelection(
        value,
        start,
        end,
        '_',
        '_',
      ),
      MarkdownHelperAction.underline => _wrapSelection(
        value,
        start,
        end,
        '<u>',
        '</u>',
      ),
      MarkdownHelperAction.strikethrough => _wrapSelection(
        value,
        start,
        end,
        '~~',
        '~~',
      ),
      MarkdownHelperAction.spoiler => _wrapSelection(
        value,
        start,
        end,
        '~!',
        '!~',
      ),
      MarkdownHelperAction.justify => _wrapSelection(
        value,
        start,
        end,
        '~~~',
        '~~~',
      ),
      MarkdownHelperAction.inlineCode => _wrapSelection(
        value,
        start,
        end,
        '``',
        '``',
      ),
      MarkdownHelperAction.heading => _prefixLines(
        value,
        start,
        end,
        (_) => '# ',
      ),
      MarkdownHelperAction.orderedList => _prefixLines(
        value,
        start,
        end,
        (index) => '${index + 1}. ',
      ),
      MarkdownHelperAction.unorderedList => _prefixLines(
        value,
        start,
        end,
        (_) => '- ',
      ),
      MarkdownHelperAction.blockquote => _prefixLines(
        value,
        start,
        end,
        (_) => '> ',
      ),
      MarkdownHelperAction.link => _applyLinkOrImage(
        text,
        start,
        end,
        selected,
        prefix: '[',
        defaultLabel: 'display text',
        defaultUrl: 'link',
        selectUrlWhenEmpty: false,
      ),
      MarkdownHelperAction.image => _applyLinkOrImage(
        text,
        start,
        end,
        selected,
        prefix: '![',
        defaultLabel: 'alternate text',
        defaultUrl: 'link to image',
        selectUrlWhenEmpty: true,
      ),
      MarkdownHelperAction.youtube => _wrapSelection(
        value,
        start,
        end,
        'youtube(',
        ')',
      ),
      MarkdownHelperAction.video => _wrapSelection(
        value,
        start,
        end,
        'webm(',
        ')',
      ),
    };
  }

  /// Inserts [insertion] at the current cursor/selection with spacing if adjacent to text.
  static TextEditingValue insertAtCursor(
    TextEditingValue value,
    String insertion,
  ) {
    final text = value.text;
    final selection = value.selection.isValid
        ? value.selection
        : TextSelection.collapsed(offset: text.length);
    final start = selection.start;
    final end = selection.end;

    final needsLeadingSpace =
        start > 0 && !_whitespaceRegex.hasMatch(text[start - 1]);
    final needsTrailingSpace =
        end < text.length && !_whitespaceRegex.hasMatch(text[end]);

    final effectiveInsertion =
        '${needsLeadingSpace ? ' ' : ''}$insertion${needsTrailingSpace ? ' ' : ''}';
    final nextText = text.replaceRange(start, end, effectiveInsertion);
    final cursorOffset = start + effectiveInsertion.length;

    return value.copyWith(
      text: nextText,
      selection: TextSelection.collapsed(offset: cursorOffset),
      composing: TextRange.empty,
    );
  }

  static TextEditingValue _wrapSelection(
    TextEditingValue value,
    int start,
    int end,
    String prefix,
    String suffix,
  ) {
    final text = value.text;
    final selected = text.substring(start, end);
    final replacement = '$prefix$selected$suffix';
    final nextText = text.replaceRange(start, end, replacement);
    final nextSelection = selected.isEmpty
        ? TextSelection.collapsed(offset: start + prefix.length)
        : TextSelection(
            baseOffset: start + prefix.length,
            extentOffset: start + prefix.length + selected.length,
          );
    return value.copyWith(
      text: nextText,
      selection: nextSelection,
      composing: TextRange.empty,
    );
  }

  static TextEditingValue _prefixLines(
    TextEditingValue value,
    int start,
    int end,
    String Function(int lineIndex) prefixBuilder,
  ) {
    final text = value.text;
    final lineStart = start == 0 ? 0 : text.lastIndexOf('\n', start - 1) + 1;
    final effectiveEnd = (end > start && text[end - 1] == '\n') ? end - 1 : end;
    final nextNewline = text.indexOf('\n', effectiveEnd);
    final lineEnd = nextNewline == -1 ? text.length : nextNewline;

    final block = text.substring(lineStart, lineEnd);
    final lines = block.split('\n');
    final transformed = <String>[
      for (var i = 0; i < lines.length; i++) '${prefixBuilder(i)}${lines[i]}',
    ].join('\n');

    final nextText = text.replaceRange(lineStart, lineEnd, transformed);
    final nextSelection = start == end
        ? TextSelection.collapsed(offset: lineStart + transformed.length)
        : TextSelection(
            baseOffset: lineStart,
            extentOffset: lineStart + transformed.length,
          );

    return value.copyWith(
      text: nextText,
      selection: nextSelection,
      composing: TextRange.empty,
    );
  }

  static TextEditingValue _applyLinkOrImage(
    String text,
    int start,
    int end,
    String selected, {
    required String prefix,
    required String defaultLabel,
    required String defaultUrl,
    required bool selectUrlWhenEmpty,
  }) {
    if (_urlPrefixRegex.hasMatch(selected.trim())) {
      final url = selected.trim();
      final replacement = '$prefix$defaultLabel]($url)';
      return TextEditingValue(
        text: text.replaceRange(start, end, replacement),
        selection: TextSelection(
          baseOffset: start + prefix.length,
          extentOffset: start + prefix.length + defaultLabel.length,
        ),
      );
    }

    if (selected.isNotEmpty) {
      final replacement = '$prefix$selected]($defaultUrl)';
      final urlStart = start + prefix.length + selected.length + 2;
      return TextEditingValue(
        text: text.replaceRange(start, end, replacement),
        selection: TextSelection(
          baseOffset: urlStart,
          extentOffset: urlStart + defaultUrl.length,
        ),
      );
    }

    final replacement = '$prefix$defaultLabel]($defaultUrl)';
    final selStart = selectUrlWhenEmpty
        ? start + prefix.length + defaultLabel.length + 2
        : start + prefix.length;
    final selLength = selectUrlWhenEmpty
        ? defaultUrl.length
        : defaultLabel.length;
    return TextEditingValue(
      text: text.replaceRange(start, end, replacement),
      selection: TextSelection(
        baseOffset: selStart,
        extentOffset: selStart + selLength,
      ),
    );
  }
}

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
      MarkdownHelperAction.link => _applyLink(text, start, end, selected),
      MarkdownHelperAction.image => _applyImage(text, start, end, selected),
      MarkdownHelperAction.youtube => _applyFunctionEmbed(
        text,
        start,
        end,
        selected,
        'youtube',
      ),
      MarkdownHelperAction.video => _applyFunctionEmbed(
        text,
        start,
        end,
        selected,
        'webm',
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

  static TextEditingValue _applyLink(
    String text,
    int start,
    int end,
    String selected,
  ) {
    const defaultLabel = 'display text';
    const defaultUrl = 'link';

    if (_urlPrefixRegex.hasMatch(selected.trim())) {
      final url = selected.trim();
      final replacement = '[$defaultLabel]($url)';
      return TextEditingValue(
        text: text.replaceRange(start, end, replacement),
        selection: TextSelection(
          baseOffset: start + 1,
          extentOffset: start + 1 + defaultLabel.length,
        ),
      );
    }

    if (selected.isNotEmpty) {
      final replacement = '[$selected]($defaultUrl)';
      final urlStart = start + selected.length + 3;
      return TextEditingValue(
        text: text.replaceRange(start, end, replacement),
        selection: TextSelection(
          baseOffset: urlStart,
          extentOffset: urlStart + defaultUrl.length,
        ),
      );
    }

    const replacement = '[$defaultLabel]($defaultUrl)';
    return TextEditingValue(
      text: text.replaceRange(start, end, replacement),
      selection: TextSelection(
        baseOffset: start + 1,
        extentOffset: start + 1 + defaultLabel.length,
      ),
    );
  }

  static TextEditingValue _applyImage(
    String text,
    int start,
    int end,
    String selected,
  ) {
    const defaultAlt = 'alternate text';
    const defaultUrl = 'link to image';

    if (_urlPrefixRegex.hasMatch(selected.trim())) {
      final url = selected.trim();
      final replacement = '![$defaultAlt]($url)';
      return TextEditingValue(
        text: text.replaceRange(start, end, replacement),
        selection: TextSelection(
          baseOffset: start + 2,
          extentOffset: start + 2 + defaultAlt.length,
        ),
      );
    }

    if (selected.isNotEmpty) {
      final replacement = '![$selected]($defaultUrl)';
      final urlStart = start + selected.length + 4;
      return TextEditingValue(
        text: text.replaceRange(start, end, replacement),
        selection: TextSelection(
          baseOffset: urlStart,
          extentOffset: urlStart + defaultUrl.length,
        ),
      );
    }

    const replacement = '![$defaultAlt]($defaultUrl)';
    final urlStart = start + 2 + defaultAlt.length + 2;
    return TextEditingValue(
      text: text.replaceRange(start, end, replacement),
      selection: TextSelection(
        baseOffset: urlStart,
        extentOffset: urlStart + defaultUrl.length,
      ),
    );
  }

  static TextEditingValue _applyFunctionEmbed(
    String text,
    int start,
    int end,
    String selected,
    String fnName,
  ) {
    final prefix = '$fnName(';
    final replacement = '$prefix$selected)';
    final nextText = text.replaceRange(start, end, replacement);
    final innerStart = start + prefix.length;
    final nextSelection = selected.isEmpty
        ? TextSelection.collapsed(offset: innerStart)
        : TextSelection(
            baseOffset: innerStart,
            extentOffset: innerStart + selected.length,
          );
    return TextEditingValue(text: nextText, selection: nextSelection);
  }
}

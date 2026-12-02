/// Converts AniList-flavored Markdown into HTML compatible with `HtmlDescription`.
class AnilistMarkdownConverter {
  const AnilistMarkdownConverter._();

  static final RegExp _fencedCodeRegex = RegExp(
    r'```[^\n]*\n([\s\S]*?)```',
    multiLine: true,
  );
  static final RegExp _doubleInlineCodeRegex = RegExp(r'``([^`\n]+?)``');
  static final RegExp _singleInlineCodeRegex = RegExp(r'`([^`\n]+?)`');
  static final RegExp _multilineCenterRegex = RegExp(
    r'^~~~[ \t]*\n([\s\S]*?)\n~~~[ \t]*$',
    multiLine: true,
  );
  static final RegExp _inlineCenterRegex = RegExp(r'~~~(.+?)~~~');
  static final RegExp _multilineSpoilerRegex = RegExp(
    r'~!([\s\S]*?\n[\s\S]*?)!~',
  );
  static final RegExp _inlineSpoilerRegex = RegExp(r'~!(.+?)!~');
  static final RegExp _underlineOpenRegex = RegExp(
    r'<u>',
    caseSensitive: false,
  );
  static final RegExp _underlineCloseRegex = RegExp(
    r'</u>',
    caseSensitive: false,
  );
  static final RegExp _headingRegex = RegExp(r'^(#{1,6})\s+(.+)$');
  static final RegExp _orderedListRegex = RegExp(r'^\d+\.\s+(.+)$');
  static final RegExp _unorderedListRegex = RegExp(r'^[-*]\s+(.+)$');
  static final RegExp _blockquoteRegex = RegExp(r'^>\s?(.*)$');
  static final RegExp _hrRegex = RegExp(r'^(?:---+|\*\*\*+|___+)$');
  static final RegExp _markdownImageRegex = RegExp(
    r'!\[([^\]]*)\]\(([^)\s]+)\)',
  );
  static final RegExp _anilistImgRegex = RegExp(
    r'\bimg(\d+%?)?\(([^)\s]+)\)',
    caseSensitive: false,
  );
  static final RegExp _youtubeRegex = RegExp(
    r'\byoutube\(([^)\s]+)\)',
    caseSensitive: false,
  );
  static final RegExp _webmRegex = RegExp(
    r'\bwebm\(([^)\s]+)\)',
    caseSensitive: false,
  );
  static final RegExp _markdownLinkRegex = RegExp(r'\[([^\]]+)\]\(([^)\s]+)\)');
  static final RegExp _bareUrlRegex = RegExp(r'https?:\/\/[^\s<>()]+');
  static final RegExp _boldAsteriskRegex = RegExp(
    r'\*\*(?!\s)(.+?)(?<!\s)\*\*',
  );
  static final RegExp _boldUnderscoreRegex = RegExp(
    r'(?<!\w)__(?!\s)(.+?)(?<!\s)__(?!\w)',
  );
  static final RegExp _strikeRegex = RegExp(r'~~(?!\s)(.+?)(?<!\s)~~');
  static final RegExp _italicAsteriskRegex = RegExp(
    r'(?<!\*)\*(?!\s|\*)(.+?)(?<!\s|\*)\*(?!\*)',
  );
  static final RegExp _italicUnderscoreRegex = RegExp(
    r'(?<!\w)_(?!\s|_)(.+?)(?<!\s|_)_(?!\w)',
  );
  static final RegExp _trailingPunctRegex = RegExp(r'[.,;:!?]+$');
  static final RegExp _standalonePlaceholderRegex = RegExp(
    r'^\u0000PH\d+\u0000$',
  );

  /// Converts AniList [markdown] text to HTML for local live preview.
  static String toHtml(String markdown) {
    final normalized = markdown.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    if (normalized.trim().isEmpty) return '';

    final placeholders = <String>[];
    String hold(String html) {
      final token = '\u0000PH${placeholders.length}\u0000';
      placeholders.add(html);
      return token;
    }

    var working = normalized;
    working = working.replaceAllMapped(_fencedCodeRegex, (m) {
      final code = _escapeHtml(m.group(1) ?? '');
      return '\n${hold('<pre><code>$code</code></pre>')}\n';
    });
    working = working.replaceAllMapped(_doubleInlineCodeRegex, (m) {
      return hold('<code>${_escapeHtml(m.group(1) ?? '')}</code>');
    });
    working = working.replaceAllMapped(_singleInlineCodeRegex, (m) {
      return hold('<code>${_escapeHtml(m.group(1) ?? '')}</code>');
    });

    working = working.replaceAllMapped(_multilineCenterRegex, (m) {
      final inner = _convertBlocks(m.group(1) ?? '', hold);
      return '\n${hold('<center>$inner</center>')}\n';
    });

    working = working.replaceAllMapped(_multilineSpoilerRegex, (m) {
      final inner = _convertBlocks(m.group(1) ?? '', hold);
      return '\n${hold('<div class="markdown_spoiler">$inner</div>')}\n';
    });

    var result = _convertBlocks(working, hold);
    for (var i = placeholders.length - 1; i >= 0; i--) {
      result = result.replaceAll('\u0000PH$i\u0000', placeholders[i]);
    }
    return result;
  }

  static String _convertBlocks(String text, String Function(String html) hold) {
    final lines = text.split('\n');
    final out = StringBuffer();
    var i = 0;

    while (i < lines.length) {
      final line = lines[i];
      final trimmed = line.trim();

      if (trimmed.isEmpty) {
        i++;
        continue;
      }

      if (_isStandalonePlaceholder(trimmed)) {
        out.write(trimmed);
        i++;
        continue;
      }

      if (_hrRegex.hasMatch(trimmed)) {
        out.write('<hr>');
        i++;
        continue;
      }

      final headingMatch = _headingRegex.firstMatch(trimmed);
      if (headingMatch != null) {
        final level = headingMatch.group(1)!.length;
        final content = _convertInline(headingMatch.group(2)!, hold);
        out.write('<h$level>$content</h$level>');
        i++;
        continue;
      }

      var quoteMatch = _blockquoteRegex.firstMatch(trimmed);
      if (quoteMatch != null) {
        final quoteLines = <String>[];
        while (quoteMatch != null) {
          quoteLines.add(quoteMatch.group(1) ?? '');
          i++;
          quoteMatch = i < lines.length
              ? _blockquoteRegex.firstMatch(lines[i].trim())
              : null;
        }
        final inner = _convertBlocks(quoteLines.join('\n'), hold);
        out.write('<blockquote>$inner</blockquote>');
        continue;
      }

      final nextOrdered = _tryWriteListBlock(
        lines: lines,
        startIndex: i,
        pattern: _orderedListRegex,
        tag: 'ol',
        out: out,
        hold: hold,
      );
      if (nextOrdered != null) {
        i = nextOrdered;
        continue;
      }

      final nextUnordered = _tryWriteListBlock(
        lines: lines,
        startIndex: i,
        pattern: _unorderedListRegex,
        tag: 'ul',
        out: out,
        hold: hold,
      );
      if (nextUnordered != null) {
        i = nextUnordered;
        continue;
      }

      final paragraphLines = <String>[];
      while (i < lines.length) {
        final current = lines[i].trim();
        if (current.isEmpty ||
            _isStandalonePlaceholder(current) ||
            _hrRegex.hasMatch(current) ||
            _headingRegex.hasMatch(current) ||
            _blockquoteRegex.hasMatch(current) ||
            _orderedListRegex.hasMatch(current) ||
            _unorderedListRegex.hasMatch(current)) {
          break;
        }
        paragraphLines.add(_convertInline(lines[i], hold));
        i++;
      }
      if (paragraphLines.isNotEmpty) {
        out.write('<p>${paragraphLines.join('<br>')}</p>');
      }
    }

    return out.toString();
  }

  static int? _tryWriteListBlock({
    required List<String> lines,
    required int startIndex,
    required RegExp pattern,
    required String tag,
    required StringBuffer out,
    required String Function(String html) hold,
  }) {
    var match = pattern.firstMatch(lines[startIndex].trim());
    if (match == null) return null;

    var i = startIndex;
    out.write('<$tag>');
    while (match != null) {
      out.write('<li>${_convertInline(match.group(1)!, hold)}</li>');
      i++;
      match = i < lines.length ? pattern.firstMatch(lines[i].trim()) : null;
    }
    out.write('</$tag>');
    return i;
  }

  static bool _isStandalonePlaceholder(String trimmed) =>
      _standalonePlaceholderRegex.hasMatch(trimmed);

  static String _convertInline(
    String input,
    String Function(String html) hold,
  ) {
    var s = input;

    s = s.replaceAllMapped(_underlineOpenRegex, (_) => hold('<u>'));
    s = s.replaceAllMapped(_underlineCloseRegex, (_) => hold('</u>'));

    s = s.replaceAllMapped(_inlineCenterRegex, (m) {
      final inner = _convertInline(m.group(1) ?? '', hold);
      return hold('<center>$inner</center>');
    });

    s = s.replaceAllMapped(_markdownImageRegex, (m) {
      final alt = _escapeAttr(m.group(1) ?? '');
      final url = _escapeAttr(m.group(2) ?? '');
      return hold('<img src="$url" alt="$alt">');
    });

    s = s.replaceAllMapped(_anilistImgRegex, (m) {
      final width = m.group(1);
      final url = _escapeAttr(m.group(2) ?? '');
      final widthAttr = (width != null && width.isNotEmpty)
          ? ' width="${_escapeAttr(width)}"'
          : '';
      return hold('<img src="$url"$widthAttr>');
    });

    s = s.replaceAllMapped(_youtubeRegex, (m) {
      final raw = _escapeAttr(m.group(1) ?? '');
      return hold('<div class="youtube" id="$raw"></div>');
    });

    s = s.replaceAllMapped(_webmRegex, (m) {
      final url = _escapeAttr(m.group(1) ?? '');
      return hold('<video><source src="$url"></video>');
    });

    s = s.replaceAllMapped(_markdownLinkRegex, (m) {
      final label = _convertInline(m.group(1) ?? '', hold);
      final url = _escapeAttr(m.group(2) ?? '');
      return hold('<a href="$url">$label</a>');
    });

    s = s.replaceAllMapped(_bareUrlRegex, (m) {
      var cleanUrl = m.group(0)!;
      var trailing = '';
      final punct = _trailingPunctRegex.firstMatch(cleanUrl);
      if (punct != null) {
        trailing = punct.group(0)!;
        cleanUrl = cleanUrl.substring(0, punct.start);
      }
      return '${hold(_escapeHtml(cleanUrl))}$trailing';
    });

    s = _escapeHtml(s);

    s = s.replaceAllMapped(_inlineSpoilerRegex, (m) {
      final inner = _applyTextFormatting(m.group(1) ?? '');
      return hold('<span class="markdown_spoiler"><span>$inner</span></span>');
    });

    return _applyTextFormatting(s);
  }

  static String _applyTextFormatting(String s) {
    var out = s;
    out = out.replaceAllMapped(
      _boldAsteriskRegex,
      (m) => '<strong>${m.group(1)}</strong>',
    );
    out = out.replaceAllMapped(
      _boldUnderscoreRegex,
      (m) => '<strong>${m.group(1)}</strong>',
    );
    out = out.replaceAllMapped(_strikeRegex, (m) => '<del>${m.group(1)}</del>');
    out = out.replaceAllMapped(
      _italicAsteriskRegex,
      (m) => '<em>${m.group(1)}</em>',
    );
    out = out.replaceAllMapped(
      _italicUnderscoreRegex,
      (m) => '<em>${m.group(1)}</em>',
    );
    return out;
  }

  static String _escapeHtml(String text) {
    return text
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;');
  }

  static String _escapeAttr(String value) {
    return _escapeHtml(value).replaceAll('"', '&quot;');
  }
}

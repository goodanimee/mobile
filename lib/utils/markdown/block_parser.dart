import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html_parser;

import 'ast.dart';
import 'html_preprocessor.dart';
import 'inline_parser.dart';

/// Parses AniList Markdown and HTML documents into an [MdDocument] AST.
class BlockParser {
  static final RegExp _fenceOpenRegex = RegExp(r'^\s{0,3}(`{3,})(.*)$');
  static final RegExp _alignOpenRegex = RegExp(r'^\s{0,3}~~~(?!~)(.*)$');
  static final RegExp _thematicBreakRegex = RegExp(
    r'^\s{0,3}(?:(\*\s*){3,}|(-\s*){3,}|(_\s*){3,})$',
  );
  static final RegExp _atxHeadingRegex = RegExp(
    r'^\s{0,3}(#{1,6})(?:$|\s+(.*)|(?=[*_~<\[!])(.*))$',
  );
  static final RegExp _setextUnderlineRegex = RegExp(
    r'^\s{0,3}(={2,}|-{2,})\s*$',
  );
  static final RegExp _blockquoteRegex = RegExp(r'^\s{0,3}> ?(.*)$');
  static final RegExp _unorderedListRegex = RegExp(r'^([ ]*)([-*+])\s+(.*)$');
  static final RegExp _orderedListRegex = RegExp(r'^([ ]*)(\d+)\.\s+(.*)$');
  static final RegExp _hrTagStartRegex = RegExp(
    r'^\s*<hr\b[^>]*>(.*)$',
    caseSensitive: false,
  );
  static final RegExp _hrTagInlineRegex = RegExp(
    r'<hr\b[^>]*>',
    caseSensitive: false,
  );
  static final RegExp _blockHtmlOpenRegex = RegExp(
    r'^\s*<(center|p|div|blockquote|pre|ul|ol|video|h[1-6])\b([^>]*)>',
    caseSensitive: false,
  );
  static final RegExp _lonePunctuationRegex = RegExp(r'^[\s.,;:!?]+$');
  static const Set<String> _pureBlockContainers = {
    'body',
    'div',
    'center',
    'ul',
    'ol',
    'blockquote',
  };

  /// Parses an AniList Markdown string into an [MdDocument].
  static MdDocument parseMarkdown(
    String markdown, {
    bool preserveNewlines = true,
  }) {
    return MdDocument(
      parseMarkdownBlocks(markdown, preserveNewlines: preserveNewlines),
    );
  }

  /// Parses an AniList HTML string into an [MdDocument].
  static MdDocument parseHtml(String html, {bool preserveNewlines = false}) {
    final cleanHtml = HtmlPreprocessor.unpackAccidentalCodeBlocks(html);
    final document = html_parser.parse(cleanHtml);
    final body = document.body;
    if (body == null) return const MdDocument([]);
    return MdDocument(
      parseHtmlDomNodes(body.nodes, preserveNewlines: preserveNewlines),
    );
  }

  /// Parses AniList Markdown into a normalized list of [MdBlock]s.
  static List<MdBlock> parseMarkdownBlocks(
    String markdown, {
    bool preserveNewlines = true,
  }) {
    final normalized = markdown.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final lines = normalized.split('\n').toList();
    final blocks = <MdBlock>[];
    var idx = 0;

    while (idx < lines.length) {
      final line = lines[idx];

      if (line.trim().isEmpty) {
        idx++;
        continue;
      }

      final fenceMatch = _fenceOpenRegex.firstMatch(line);
      if (fenceMatch != null && !fenceMatch.group(2)!.contains('`')) {
        final fenceLen = fenceMatch.group(1)!.length;
        final langRaw = fenceMatch.group(2)!.trim();
        final language = langRaw.isEmpty ? null : langRaw;
        final closeRegex = RegExp('^\\s{0,3}`{$fenceLen,}\\s*\$');
        final codeLines = <String>[];
        idx++;
        while (idx < lines.length && !closeRegex.hasMatch(lines[idx])) {
          codeLines.add(lines[idx]);
          idx++;
        }
        if (idx < lines.length) idx++;
        blocks.add(MdCodeBlock(codeLines.join('\n'), language: language));
        continue;
      }

      final alignResult = _tryConsumeMarkdownAlignBlock(
        lines,
        idx,
        preserveNewlines: preserveNewlines,
      );
      if (alignResult != null) {
        blocks.addAll(alignResult.blocks);
        idx = alignResult.nextIndex;
        continue;
      }

      final hrStartMatch = _hrTagStartRegex.firstMatch(line);
      if (hrStartMatch != null) {
        blocks.add(const MdThematicBreakBlock());
        final rest = hrStartMatch.group(1)!.trimLeft();
        if (rest.isEmpty) {
          idx++;
        } else {
          lines[idx] = rest;
        }
        continue;
      }

      if (_splitMidLineHrIfPresent(lines, idx)) {
        continue;
      }

      final htmlBlockResult = _tryConsumeMarkdownHtmlBlock(
        lines,
        idx,
        preserveNewlines: preserveNewlines,
      );
      if (htmlBlockResult != null) {
        blocks.addAll(htmlBlockResult.blocks);
        idx = htmlBlockResult.nextIndex;
        continue;
      }

      if (_thematicBreakRegex.hasMatch(line)) {
        blocks.add(const MdThematicBreakBlock());
        idx++;
        continue;
      }

      final atxMatch = _atxHeadingRegex.firstMatch(line);
      if (atxMatch != null) {
        final level = atxMatch.group(1)!.length;
        var text = (atxMatch.group(2) ?? atxMatch.group(3) ?? '').trimRight();
        text = text.replaceFirst(RegExp(r'\s+#+\s*$'), '');
        final centeredMatch = RegExp(
          r'^~~~([\s\S]*)~~~$',
        ).firstMatch(text.trim());
        if (centeredMatch != null) {
          final innerText = centeredMatch.group(1)!.trim();
          final inlines = InlineParser.parseMarkdownInlines(
            innerText,
            preserveNewlines: false,
          );
          blocks.add(
            MdAlignBlock(MdTextAlign.center, [MdHeadingBlock(level, inlines)]),
          );
        } else {
          final inlines = InlineParser.parseMarkdownInlines(
            text,
            preserveNewlines: false,
          );
          blocks.add(MdHeadingBlock(level, inlines));
        }
        idx++;
        continue;
      }

      if (_blockquoteRegex.hasMatch(line)) {
        final quoteLines = <String>[];
        while (idx < lines.length) {
          final qMatch = _blockquoteRegex.firstMatch(lines[idx]);
          if (qMatch != null) {
            quoteLines.add(qMatch.group(1)!);
            idx++;
          } else {
            break;
          }
        }
        final children = parseMarkdownBlocks(
          quoteLines.join('\n'),
          preserveNewlines: preserveNewlines,
        );
        blocks.add(MdBlockquoteBlock(children));
        continue;
      }

      final listMatch = _matchListLine(line);
      if (listMatch != null && listMatch.indent < 4) {
        final listResult = _consumeMarkdownList(
          lines,
          idx,
          baseIndent: listMatch.indent,
          ordered: listMatch.ordered,
          preserveNewlines: preserveNewlines,
        );
        blocks.add(listResult.block);
        idx = listResult.nextIndex;
        continue;
      }

      if (_isIndentedCodeLine(line)) {
        final codeLines = <String>[];
        while (idx < lines.length) {
          final current = lines[idx];
          if (current.trim().isEmpty) {
            var nextNonBlank = idx + 1;
            while (nextNonBlank < lines.length &&
                lines[nextNonBlank].trim().isEmpty) {
              nextNonBlank++;
            }
            if (nextNonBlank < lines.length &&
                _isIndentedCodeLine(lines[nextNonBlank])) {
              codeLines.add('');
              idx++;
              continue;
            }
            break;
          }
          if (!_isIndentedCodeLine(current)) break;
          codeLines.add(_stripIndentFour(current));
          idx++;
        }
        while (codeLines.isNotEmpty && codeLines.last.isEmpty) {
          codeLines.removeLast();
        }
        blocks.add(MdCodeBlock(codeLines.join('\n')));
        continue;
      }

      final paraLines = <String>[];
      var spoilerDepth = 0;
      var setextHeadingLevel = 0;

      while (idx < lines.length) {
        final current = lines[idx];
        final effectiveDepth =
            (spoilerDepth > 0 && lines.skip(idx).any((l) => l.contains('!~')))
            ? spoilerDepth
            : 0;
        if (effectiveDepth == 0) {
          if (current.trim().isEmpty) break;
          if (paraLines.isNotEmpty) {
            final setextMatch = _setextUnderlineRegex.firstMatch(current);
            if (setextMatch != null) {
              setextHeadingLevel = setextMatch.group(1)!.startsWith('=')
                  ? 1
                  : 2;
              idx++;
              break;
            }
            if (_startsBlockInterrupt(lines, idx)) {
              break;
            }
          }
        }
        paraLines.add(current);
        spoilerDepth = _updateSpoilerDepth(current, spoilerDepth);
        idx++;
      }

      if (setextHeadingLevel > 0) {
        final headingText = paraLines.join('\n').trim();
        final inlines = InlineParser.parseMarkdownInlines(
          headingText,
          preserveNewlines: preserveNewlines,
        );
        blocks.add(MdHeadingBlock(setextHeadingLevel, inlines));
      } else if (paraLines.isNotEmpty) {
        final rawPara = paraLines.join('\n');
        final tokens = InlineParser.parseMarkdownTokens(
          rawPara,
          preserveNewlines: preserveNewlines,
        );
        blocks.addAll(_tokensToBlocks(tokens));
      }
    }

    return _normalizeBlocks(blocks);
  }

  /// Parses HTML DOM [nodes] into a normalized list of [MdBlock]s.
  static List<MdBlock> parseHtmlDomNodes(
    List<dom.Node> nodes, {
    bool preserveNewlines = false,
  }) {
    final blocks = <MdBlock>[];
    final currentInlineTokens = <MdInlineToken>[];

    void flushInlineTokens() {
      if (currentInlineTokens.isEmpty) return;
      blocks.addAll(_tokensToBlocks(currentInlineTokens));
      currentInlineTokens.clear();
    }

    for (final node in nodes) {
      if (node.nodeType == dom.Node.TEXT_NODE) {
        final text = _processHtmlTextNode(
          node,
          preserveNewlines: preserveNewlines,
        );
        if (text.trim().isEmpty) {
          final parent = node.parent;
          if (parent != null &&
              _pureBlockContainers.contains(parent.localName?.toLowerCase())) {
            continue;
          }
        }
        currentInlineTokens.addAll(
          InlineParser.parseMarkdownTokens(
            text,
            preserveNewlines: preserveNewlines,
            allowMentions: false,
            allowHtmlTags: false,
          ),
        );
        continue;
      }

      if (node.nodeType != dom.Node.ELEMENT_NODE || node is! dom.Element) {
        continue;
      }

      final tag = node.localName?.toLowerCase() ?? '';

      if (tag == 'hr') {
        flushInlineTokens();
        blocks.add(const MdThematicBreakBlock());
        continue;
      }

      if (tag == 'br') {
        currentInlineTokens.add(const MdInlineNode(MdLineBreakInline()));
        continue;
      }

      if (tag == 'img') {
        final src = node.attributes['src']?.trim();
        if (src != null && src.isNotEmpty) {
          currentInlineTokens.add(
            MdImageCandidateNode(
              src: HtmlPreprocessor.upgradeImageUrl(src),
              widthAttr: node.attributes['width']?.trim(),
              alt: node.attributes['alt'],
            ),
          );
        }
        continue;
      }

      if (tag == 'div' && node.classes.contains('youtube')) {
        final rawId = node.attributes['id']?.trim() ?? '';
        if (rawId.isNotEmpty) {
          flushInlineTokens();
          blocks.add(MdYoutubeBlock(rawId));
        }
        continue;
      }

      if (tag == 'video') {
        final src = _extractHtmlVideoSrc(node);
        if (src != null) {
          flushInlineTokens();
          blocks.add(MdVideoBlock(src));
        }
        continue;
      }

      if (_isDivSpoiler(node, tag)) {
        flushInlineTokens();
        final payloadNodes = _extractHtmlSpoilerPayloadNodes(node);
        final innerBlocks = parseHtmlDomNodes(
          payloadNodes,
          preserveNewlines: true,
        );
        blocks.add(MdSpoilerBlock(innerBlocks));
        continue;
      }

      if (tag == 'span' && node.classes.contains('markdown_spoiler')) {
        currentInlineTokens.add(_buildHtmlSpoilerToken(node));
        continue;
      }

      if (tag == 'blockquote') {
        flushInlineTokens();
        final children = parseHtmlDomNodes(
          node.nodes,
          preserveNewlines: preserveNewlines,
        );
        blocks.add(MdBlockquoteBlock(children));
        continue;
      }

      if (tag == 'center') {
        flushInlineTokens();
        final children = parseHtmlDomNodes(node.nodes, preserveNewlines: true);
        if (children.isNotEmpty) {
          blocks.add(MdAlignBlock(MdTextAlign.center, children));
        }
        continue;
      }

      if (tag == 'pre') {
        flushInlineTokens();
        final codeBlock = _parseHtmlPre(node);
        if (codeBlock != null) {
          blocks.add(codeBlock);
        }
        continue;
      }

      if (tag.length == 2 && tag.startsWith('h')) {
        final level = int.tryParse(tag.substring(1));
        if (level != null && level >= 1 && level <= 6) {
          flushInlineTokens();
          final headingTokens = <MdInlineToken>[];
          for (final child in node.nodes) {
            headingTokens.addAll(
              _parseHtmlInlineNode(
                child,
                preserveNewlines: preserveNewlines,
                allowPromotions: false,
                allowMarkdown: true,
              ),
            );
          }
          final inlines = InlineParser.trimInlineEdgeSpaces(
            InlineParser.tokensToInlines(headingTokens),
          );
          if (inlines.isNotEmpty) {
            blocks.add(MdHeadingBlock(level, inlines));
          }
          continue;
        }
      }

      if (tag == 'ul' || tag == 'ol') {
        flushInlineTokens();
        final ordered = tag == 'ol';
        final start = ordered
            ? (int.tryParse(node.attributes['start'] ?? '') ?? 1)
            : 1;
        final items = <MdListItem>[];
        for (final child in node.children) {
          if (child.localName?.toLowerCase() == 'li') {
            final itemBlocks = parseHtmlDomNodes(
              child.nodes,
              preserveNewlines: preserveNewlines,
            );
            items.add(MdListItem(itemBlocks));
          }
        }
        if (items.isNotEmpty) {
          blocks.add(MdListBlock(ordered, items, start: start));
        }
        continue;
      }

      if (tag == 'p' || tag == 'div') {
        flushInlineTokens();
        final align = _parseAlignAttr(node.attributes['align']);
        final effectivePreserveNewlines =
            preserveNewlines || align == MdTextAlign.center;
        final children = parseHtmlDomNodes(
          node.nodes,
          preserveNewlines: effectivePreserveNewlines,
        );
        if (align != null) {
          if (children.isNotEmpty) {
            blocks.add(MdAlignBlock(align, children));
          }
        } else {
          blocks.addAll(children);
        }
        continue;
      }

      currentInlineTokens.addAll(
        _parseHtmlInlineNode(
          node,
          preserveNewlines: preserveNewlines,
          allowPromotions: true,
          allowMarkdown: true,
        ),
      );
    }

    flushInlineTokens();
    return _normalizeBlocks(blocks);
  }

  static List<MdInlineToken> _parseHtmlInlineNode(
    dom.Node node, {
    required bool preserveNewlines,
    required bool allowPromotions,
    required bool allowMarkdown,
  }) {
    if (node.nodeType == dom.Node.TEXT_NODE) {
      final text = _processHtmlTextNode(
        node,
        preserveNewlines: preserveNewlines,
      );
      return InlineParser.parseMarkdownTokens(
        text,
        preserveNewlines: preserveNewlines,
        allowPromotions: allowPromotions,
        allowMarkdown: allowMarkdown,
        allowMentions: false,
        allowHtmlTags: false,
      );
    }

    if (node.nodeType != dom.Node.ELEMENT_NODE || node is! dom.Element) {
      return const [];
    }

    final tag = node.localName?.toLowerCase() ?? '';

    if (tag == 'br') {
      return const [MdInlineNode(MdLineBreakInline())];
    }

    if (tag == 'img') {
      final src = node.attributes['src']?.trim();
      if (src == null || src.isEmpty) return const [];
      final upgraded = HtmlPreprocessor.upgradeImageUrl(src);
      if (allowPromotions) {
        return [
          MdImageCandidateNode(
            src: upgraded,
            widthAttr: node.attributes['width']?.trim(),
            alt: node.attributes['alt'],
          ),
        ];
      }
      return [
        MdInlineNode(
          MdInlineImage(
            upgraded,
            widthAttr: node.attributes['width']?.trim(),
            alt: node.attributes['alt'],
          ),
        ),
      ];
    }

    if (tag == 'span' && node.classes.contains('markdown_spoiler')) {
      if (allowPromotions) {
        return [_buildHtmlSpoilerToken(node)];
      }
      final payloadNodes = _extractHtmlSpoilerPayloadNodes(node);
      final childTokens = <MdInlineToken>[];
      for (final child in payloadNodes) {
        childTokens.addAll(
          _parseHtmlInlineNode(
            child,
            preserveNewlines: false,
            allowPromotions: false,
            allowMarkdown: allowMarkdown,
          ),
        );
      }
      return [
        MdInlineNode(
          MdInlineSpoiler(
            InlineParser.trimInlineEdgeSpaces(
              InlineParser.tokensToInlines(childTokens),
            ),
          ),
        ),
      ];
    }

    if (tag == 'code') {
      final childTokens = <MdInlineToken>[];
      for (final child in node.nodes) {
        childTokens.addAll(
          _parseHtmlInlineNode(
            child,
            preserveNewlines: preserveNewlines,
            allowPromotions: false,
            allowMarkdown: false,
          ),
        );
      }
      return [
        MdInlineNode(
          MdFormattedInline(
            MdFormatStyle.code,
            InlineParser.tokensToInlines(childTokens),
          ),
        ),
      ];
    }

    if (tag == 'a') {
      final href = node.attributes['href']?.trim();
      if (href == null || href.isEmpty) {
        final childTokens = <MdInlineToken>[];
        for (final child in node.nodes) {
          childTokens.addAll(
            _parseHtmlInlineNode(
              child,
              preserveNewlines: preserveNewlines,
              allowPromotions: allowPromotions,
              allowMarkdown: allowMarkdown,
            ),
          );
        }
        return _wrapFormattedTokens(MdFormatStyle.colored, childTokens);
      }

      final childTokens = <MdInlineToken>[];
      for (final child in node.nodes) {
        childTokens.addAll(
          _parseHtmlInlineNode(
            child,
            preserveNewlines: preserveNewlines,
            allowPromotions: false,
            allowMarkdown: allowMarkdown,
          ),
        );
      }
      final inlines = InlineParser.tokensToInlines(childTokens);
      final trimmedInlines = InlineParser.trimInlineEdgeSpaces(inlines);
      if (trimmedInlines.length == 1 && trimmedInlines.first is MdInlineImage) {
        final img = trimmedInlines.first as MdInlineImage;
        if (allowPromotions) {
          return [
            MdImageCandidateNode(
              src: img.src,
              widthAttr: img.widthAttr,
              alt: img.alt,
              linkUrl: href,
            ),
          ];
        }
        return [
          MdInlineNode(
            MdInlineImage(
              img.src,
              widthAttr: img.widthAttr,
              alt: img.alt,
              linkUrl: href,
            ),
          ),
        ];
      }

      final linkNode = MdLinkInline(href, inlines);
      final plainLabel = InlineParser.plainTextOfInlines(inlines);
      final hasEmbeddedMedia = node.querySelector('img, video') != null;
      final hasLineBreak =
          node.querySelector('br') != null || plainLabel.contains('\n');
      if (allowPromotions && !hasEmbeddedMedia && !hasLineBreak) {
        final candidate = InlineParser.maybeBuildCardCandidate(
          rawUrl: href,
          visibleLabel: plainLabel,
          inlineFallback: linkNode,
        );
        return [candidate ?? MdInlineNode(linkNode)];
      }
      return [MdInlineNode(linkNode)];
    }

    final style = switch (tag) {
      'b' || 'strong' => MdFormatStyle.bold,
      'i' || 'em' => MdFormatStyle.italic,
      'u' => MdFormatStyle.underline,
      'del' || 's' || 'strike' => MdFormatStyle.strikethrough,
      _ => null,
    };

    final childTokens = <MdInlineToken>[];
    for (final child in node.nodes) {
      childTokens.addAll(
        _parseHtmlInlineNode(
          child,
          preserveNewlines: preserveNewlines,
          allowPromotions: allowPromotions,
          allowMarkdown: allowMarkdown,
        ),
      );
    }

    if (style != null) {
      return _wrapFormattedTokens(style, childTokens);
    }
    return childTokens;
  }

  static List<MdInlineToken> _wrapFormattedTokens(
    MdFormatStyle style,
    List<MdInlineToken> innerTokens,
  ) {
    final hasPromotion = innerTokens.any(
      (t) =>
          t is MdPromotedBlockNode ||
          t is MdCardCandidateNode ||
          t is MdImageCandidateNode,
    );
    if (!hasPromotion) {
      return [
        MdInlineNode(
          MdFormattedInline(style, InlineParser.tokensToInlines(innerTokens)),
        ),
      ];
    }

    final out = <MdInlineToken>[];
    final buffer = <MdInline>[];
    void flushBuffer() {
      if (buffer.isEmpty) return;
      out.add(
        MdInlineNode(
          MdFormattedInline(
            style,
            InlineParser.mergeAdjacentTextInlines(buffer),
          ),
        ),
      );
      buffer.clear();
    }

    for (final token in innerTokens) {
      switch (token) {
        case MdInlineNode(:final inline):
          buffer.add(inline);
        case MdCardCandidateNode():
          flushBuffer();
          out.add(
            MdCardCandidateNode(
              target: token.target,
              rawUrl: token.rawUrl,
              fallbackLabel: token.fallbackLabel,
              isUrlLabel: token.isUrlLabel,
              inlineFallback: MdFormattedInline(style, [token.inlineFallback]),
            ),
          );
        case MdImageCandidateNode():
          flushBuffer();
          out.add(token);
        case MdPromotedBlockNode():
          flushBuffer();
          out.add(token);
      }
    }
    flushBuffer();
    return out;
  }

  static List<MdBlock> _tokensToBlocks(List<MdInlineToken> tokens) {
    if (tokens.isEmpty) return const [];

    final hasSpecial = tokens.any(
      (t) =>
          t is MdPromotedBlockNode ||
          t is MdCardCandidateNode ||
          t is MdImageCandidateNode,
    );

    if (!hasSpecial) {
      final inlines = _trimParagraphEdges(InlineParser.tokensToInlines(tokens));
      if (inlines.isEmpty) return const [];
      return [MdParagraphBlock(inlines)];
    }

    final lines = _splitTokensIntoLines(tokens);
    final blocks = <MdBlock>[];
    final pendingParagraphLines = <List<MdInline>>[];

    void flushPendingParagraph() {
      while (pendingParagraphLines.isNotEmpty &&
          _isBlankInlineList(pendingParagraphLines.first)) {
        pendingParagraphLines.removeAt(0);
      }
      while (pendingParagraphLines.isNotEmpty &&
          _isBlankInlineList(pendingParagraphLines.last)) {
        pendingParagraphLines.removeLast();
      }
      if (pendingParagraphLines.isEmpty) return;

      final combined = <MdInline>[];
      for (var i = 0; i < pendingParagraphLines.length; i++) {
        if (i > 0) combined.add(const MdLineBreakInline());
        combined.addAll(pendingParagraphLines[i]);
      }
      pendingParagraphLines.clear();

      final trimmed = _trimParagraphEdges(combined);
      if (trimmed.isNotEmpty) {
        blocks.add(MdParagraphBlock(trimmed));
      }
    }

    for (final line in lines) {
      var hasImage = false;
      var hasNonImageNonWhitespace = false;
      var nonBlankCount = 0;

      for (final token in line) {
        switch (token) {
          case MdImageCandidateNode():
            hasImage = true;
            nonBlankCount++;
          case MdInlineNode(:final inline):
            if (!_isBlankInline(inline)) {
              hasNonImageNonWhitespace = true;
              nonBlankCount++;
            }
          case MdCardCandidateNode():
          case MdPromotedBlockNode():
            hasNonImageNonWhitespace = true;
            nonBlankCount++;
        }
      }

      if (hasImage && !hasNonImageNonWhitespace) {
        flushPendingParagraph();
        for (final token in line) {
          if (token is MdImageCandidateNode) {
            blocks.add(token.toBlock());
          }
        }
        continue;
      }

      final hasPromotedOnLine = line.any((t) {
        if (t is MdPromotedBlockNode) return true;
        if (t is MdCardCandidateNode) {
          return t.isUrlLabel || nonBlankCount == 1;
        }
        return false;
      });

      if (!hasPromotedOnLine) {
        final lineInlines = InlineParser.tokensToInlines(line);
        if (!_isBlankInlineList(lineInlines)) {
          pendingParagraphLines.add(lineInlines);
        }
        continue;
      }

      final currentSegment = <MdInline>[];
      var trimLeadingOnNext = false;
      var afterPromotedBlock = false;

      for (final token in line) {
        final promotedBlock = switch (token) {
          MdPromotedBlockNode(:final block) => block,
          MdCardCandidateNode() when token.isUrlLabel || nonBlankCount == 1 =>
            MdAnilistCardBlock(
              token.target,
              token.rawUrl,
              fallbackLabel: token.fallbackLabel,
            ),
          _ => null,
        };

        if (promotedBlock != null) {
          _trimSegmentEdges(currentSegment, trailing: true);
          if (!_isBlankInlineList(currentSegment)) {
            pendingParagraphLines.add(List<MdInline>.from(currentSegment));
          }
          currentSegment.clear();
          flushPendingParagraph();
          blocks.add(promotedBlock);
          trimLeadingOnNext = true;
          afterPromotedBlock = true;
        } else {
          final inline = switch (token) {
            MdInlineNode(:final inline) => inline,
            MdCardCandidateNode(:final inlineFallback) => inlineFallback,
            MdImageCandidateNode() => token.toInline(),
            MdPromotedBlockNode() => null,
          };
          if (inline != null) {
            currentSegment.add(inline);
            if (trimLeadingOnNext) {
              _trimSegmentEdges(currentSegment, trailing: false);
              if (!_isBlankInlineList(currentSegment)) {
                trimLeadingOnNext = false;
              }
            }
          }
        }
      }

      final mergedRemainder = InlineParser.mergeAdjacentTextInlines(
        currentSegment,
      );
      if (!_isBlankInlineList(mergedRemainder) &&
          !(afterPromotedBlock && _isIgnorableRemainder(mergedRemainder))) {
        pendingParagraphLines.add(mergedRemainder);
      }
    }

    flushPendingParagraph();
    return blocks;
  }

  static List<List<MdInlineToken>> _splitTokensIntoLines(
    List<MdInlineToken> tokens,
  ) {
    final expanded = <MdInlineToken>[];
    for (final token in tokens) {
      if (token is MdInlineNode) {
        expanded.addAll(_expandInlineLineBreaks(token.inline));
      } else {
        expanded.add(token);
      }
    }

    final lines = <List<MdInlineToken>>[<MdInlineToken>[]];
    for (final token in expanded) {
      if (token is MdInlineNode && token.inline is MdLineBreakInline) {
        lines.add(<MdInlineToken>[]);
      } else {
        lines.last.add(token);
      }
    }
    return lines;
  }

  static List<MdInlineToken> _expandInlineLineBreaks(MdInline inline) {
    if (inline is MdFormattedInline && _containsLineBreak(inline.children)) {
      final parts = <List<MdInline>>[<MdInline>[]];
      for (final child in inline.children) {
        final sub = _expandInlineLineBreaks(child);
        for (final token in sub) {
          final node = (token as MdInlineNode).inline;
          if (node is MdLineBreakInline) {
            parts.add(<MdInline>[]);
          } else {
            parts.last.add(node);
          }
        }
      }
      final out = <MdInlineToken>[];
      for (var i = 0; i < parts.length; i++) {
        if (i > 0) out.add(const MdInlineNode(MdLineBreakInline()));
        if (parts[i].isNotEmpty) {
          out.add(MdInlineNode(MdFormattedInline(inline.style, parts[i])));
        }
      }
      return out;
    }
    return [MdInlineNode(inline)];
  }

  static bool _containsLineBreak(List<MdInline> inlines) {
    for (final inline in inlines) {
      if (inline is MdLineBreakInline) return true;
      if (inline is MdFormattedInline && _containsLineBreak(inline.children)) {
        return true;
      }
    }
    return false;
  }

  static List<MdInline> _trimParagraphEdges(List<MdInline> inlines) {
    final copy = InlineParser.mergeAdjacentTextInlines(inlines);
    while (copy.isNotEmpty) {
      final first = copy.first;
      if (first is MdLineBreakInline) {
        copy.removeAt(0);
        continue;
      }
      if (first is MdTextInline) {
        final trimmed = first.text.trimLeft();
        if (trimmed.isEmpty) {
          copy.removeAt(0);
          continue;
        }
        copy[0] = MdTextInline(trimmed);
      }
      break;
    }
    while (copy.isNotEmpty) {
      final last = copy.last;
      if (last is MdLineBreakInline) {
        copy.removeLast();
        continue;
      }
      if (last is MdTextInline) {
        final trimmed = last.text.trimRight();
        if (trimmed.isEmpty) {
          copy.removeLast();
          continue;
        }
        copy[copy.length - 1] = MdTextInline(trimmed);
      }
      break;
    }
    return copy;
  }

  static void _trimSegmentEdges(
    List<MdInline> segment, {
    required bool trailing,
  }) {
    while (segment.isNotEmpty) {
      final index = trailing ? segment.length - 1 : 0;
      final edge = segment[index];
      if (edge is! MdTextInline) break;
      final trimmed = trailing ? edge.text.trimRight() : edge.text.trimLeft();
      if (trimmed.isEmpty) {
        segment.removeAt(index);
      } else {
        segment[index] = MdTextInline(trimmed);
        break;
      }
    }
  }

  static bool _isBlankInline(MdInline inline) {
    if (inline is MdTextInline) return inline.text.trim().isEmpty;
    if (inline is MdLineBreakInline) return true;
    return false;
  }

  static bool _isBlankInlineList(List<MdInline> inlines) {
    for (final inline in inlines) {
      if (!_isBlankInline(inline)) return false;
    }
    return true;
  }

  static bool _isIgnorableRemainder(List<MdInline> inlines) {
    if (_isBlankInlineList(inlines)) return true;
    for (final inline in inlines) {
      if (inline is! MdTextInline) return false;
    }
    final text = InlineParser.plainTextOfInlines(inlines);
    return _lonePunctuationRegex.hasMatch(text);
  }

  static List<MdBlock> _normalizeBlocks(List<MdBlock> blocks) {
    if (blocks.isEmpty) return const [];
    final normalized = <MdBlock>[];
    var i = 0;
    while (i < blocks.length) {
      final current = blocks[i];
      if (current is MdImageBlock) {
        final group = <MdImageBlock>[current];
        while (i + 1 < blocks.length && blocks[i + 1] is MdImageBlock) {
          i++;
          group.add(blocks[i] as MdImageBlock);
        }
        if (group.length >= 2) {
          normalized.add(MdImageGroupBlock(group));
        } else {
          normalized.add(group.first);
        }
      } else {
        normalized.add(current);
      }
      i++;
    }
    return normalized;
  }

  static ({List<MdBlock> blocks, int nextIndex})? _tryConsumeMarkdownHtmlBlock(
    List<String> lines,
    int startIdx, {
    required bool preserveNewlines,
  }) {
    final firstLine = lines[startIdx];
    final openMatch = _blockHtmlOpenRegex.firstMatch(firstLine);
    if (openMatch == null) return null;

    final tag = openMatch.group(1)!.toLowerCase();
    final attrText = openMatch.group(2) ?? '';
    final attrs = HtmlPreprocessor.parseAttributes(attrText);

    if (tag == 'div') {
      final hasAlign = _parseAlignAttr(attrs['align']) != null;
      final classes = (attrs['class'] ?? '').split(RegExp(r'\s+'));
      final isSpoiler =
          classes.contains('markdown_spoiler') ||
          attrs['rel']?.toLowerCase() == 'spoiler';
      final isYoutube = classes.contains('youtube');
      if (!hasAlign && !isSpoiler && !isYoutube) {
        return null;
      }
    }

    final openRe = RegExp('<$tag\\b[^>]*>', caseSensitive: false);
    final closeRe = RegExp('</$tag\\s*>', caseSensitive: false);
    var depth = 0;
    var endIdx = -1;
    var closeEndCol = -1;

    for (var j = startIdx; j < lines.length; j++) {
      final line = lines[j];
      var col = (j == startIdx) ? openMatch.start : 0;
      while (col < line.length) {
        final lt = line.indexOf('<', col);
        if (lt == -1) break;
        final sub = line.substring(lt);
        final closeM = closeRe.matchAsPrefix(sub);
        if (closeM != null) {
          depth--;
          if (depth == 0) {
            endIdx = j;
            closeEndCol = lt + closeM.end;
            break;
          }
          col = lt + closeM.end;
          continue;
        }
        final openM = openRe.matchAsPrefix(sub);
        if (openM != null) {
          depth++;
          col = lt + openM.end;
          continue;
        }
        col = lt + 1;
      }
      if (endIdx != -1) break;
    }

    if (endIdx == -1) return null;
    final trailingText = lines[endIdx].substring(closeEndCol).trimLeft();
    final sliceLines = <String>[
      for (var k = startIdx; k < endIdx; k++) lines[k],
      lines[endIdx].substring(0, closeEndCol),
    ];
    final rawSlice = sliceLines.join('\n');
    final nextIndex = trailingText.isEmpty ? endIdx + 1 : endIdx;
    if (trailingText.isNotEmpty) {
      lines[endIdx] = trailingText;
    }

    if (tag == 'pre' ||
        tag == 'ul' ||
        tag == 'ol' ||
        tag == 'video' ||
        (tag.length == 2 && tag.startsWith('h'))) {
      final doc = parseHtml(
        rawSlice,
        preserveNewlines: tag == 'pre' || preserveNewlines,
      );
      return (blocks: doc.blocks, nextIndex: nextIndex);
    }

    final innerStart = openMatch.end;
    final closeMatch = RegExp(
      '</$tag\\s*>\\s*\$',
      caseSensitive: false,
    ).firstMatch(rawSlice);
    if (closeMatch == null) return null;
    final inner = rawSlice.substring(innerStart, closeMatch.start);

    if (tag == 'center') {
      final children = parseMarkdownBlocks(inner);
      return (
        blocks: children.isEmpty
            ? const []
            : [MdAlignBlock(MdTextAlign.center, children)],
        nextIndex: nextIndex,
      );
    }

    if (tag == 'p') {
      final align = _parseAlignAttr(attrs['align']);
      final children = parseMarkdownBlocks(
        inner,
        preserveNewlines: preserveNewlines || align == MdTextAlign.center,
      );
      if (align == null) {
        return (blocks: children, nextIndex: nextIndex);
      }
      return (
        blocks: children.isEmpty ? const [] : [MdAlignBlock(align, children)],
        nextIndex: nextIndex,
      );
    }

    if (tag == 'div') {
      final classes = (attrs['class'] ?? '').split(RegExp(r'\s+'));
      if (classes.contains('youtube')) {
        final rawId = attrs['id']?.trim() ?? '';
        return (
          blocks: rawId.isEmpty ? const [] : [MdYoutubeBlock(rawId)],
          nextIndex: nextIndex,
        );
      }
      if (classes.contains('markdown_spoiler') ||
          attrs['rel']?.toLowerCase() == 'spoiler') {
        final children = parseMarkdownBlocks(inner);
        return (blocks: [MdSpoilerBlock(children)], nextIndex: nextIndex);
      }
      final align = _parseAlignAttr(attrs['align'])!;
      final children = parseMarkdownBlocks(
        inner,
        preserveNewlines: preserveNewlines || align == MdTextAlign.center,
      );
      return (
        blocks: children.isEmpty ? const [] : [MdAlignBlock(align, children)],
        nextIndex: nextIndex,
      );
    }

    if (tag == 'blockquote') {
      final children = parseMarkdownBlocks(
        inner,
        preserveNewlines: preserveNewlines,
      );
      return (blocks: [MdBlockquoteBlock(children)], nextIndex: nextIndex);
    }

    return null;
  }

  static ({List<MdBlock> blocks, int nextIndex})? _tryConsumeMarkdownAlignBlock(
    List<String> lines,
    int startIdx, {
    required bool preserveNewlines,
  }) {
    final openMatch = _alignOpenRegex.firstMatch(lines[startIdx]);
    if (openMatch == null) return null;

    final firstRest = openMatch.group(1)!;
    final sameLineClose = _findAlignCloseInLine(firstRest);
    if (sameLineClose != -1) {
      var innerRaw = firstRest.substring(0, sameLineClose);
      var afterClose = firstRest.substring(sameLineClose + 3);
      if (afterClose.trimLeft().startsWith('!~') &&
          _updateSpoilerDepth(innerRaw, 0) > 0) {
        innerRaw = '$innerRaw!~';
        final trimmedAfter = afterClose.trimLeft();
        afterClose = trimmedAfter.substring(2);
      }
      if (innerRaw.trim().isEmpty && afterClose.trim().isEmpty) {
        return (blocks: const [], nextIndex: startIdx + 1);
      }
      final innerBlocks = parseMarkdownBlocks(
        innerRaw.trim(),
        preserveNewlines: preserveNewlines,
      );
      final emitted = innerBlocks.isEmpty
          ? const <MdBlock>[]
          : [MdAlignBlock(MdTextAlign.center, innerBlocks)];
      final remaining = afterClose.trimLeft();
      if (remaining.isEmpty) {
        return (blocks: emitted, nextIndex: startIdx + 1);
      }
      lines[startIdx] = remaining;
      return (blocks: emitted, nextIndex: startIdx);
    }

    final closeMatch = _findClosingAlignLine(lines, startIdx);
    if (closeMatch == null) return null;

    final innerLines = <String>[];
    if (firstRest.trim().isNotEmpty) {
      innerLines.add(firstRest.trimLeft());
    }
    for (var k = startIdx + 1; k < closeMatch.lineIndex; k++) {
      innerLines.add(lines[k]);
    }
    if (closeMatch.beforeClose.trim().isNotEmpty) {
      innerLines.add(closeMatch.beforeClose.trimRight());
    }
    var innerRaw = innerLines.join('\n');
    if (closeMatch.afterClose.trim() == '!~' &&
        _updateSpoilerDepth(innerRaw, 0) > 0) {
      innerRaw = '$innerRaw!~';
    }

    final innerBlocks = parseMarkdownBlocks(
      innerRaw,
      preserveNewlines: preserveNewlines,
    );
    final emitted = innerBlocks.isEmpty
        ? const <MdBlock>[]
        : [MdAlignBlock(MdTextAlign.center, innerBlocks)];
    return (blocks: emitted, nextIndex: closeMatch.lineIndex + 1);
  }

  static ({int lineIndex, int closeCol, String beforeClose, String afterClose})?
  _findClosingAlignLine(List<String> lines, int startIdx) {
    var fenceTicks = 0;
    for (var j = startIdx + 1; j < lines.length; j++) {
      final candidate = lines[j];
      final fenceM = _fenceOpenRegex.firstMatch(candidate);
      if (fenceM != null && !fenceM.group(2)!.contains('`')) {
        if (fenceTicks == 0) {
          fenceTicks = fenceM.group(1)!.length;
          continue;
        }
      }
      if (fenceTicks > 0) {
        if (RegExp('^\\s{0,3}`{$fenceTicks,}\\s*\$').hasMatch(candidate)) {
          fenceTicks = 0;
        }
        continue;
      }

      final closeCol = _findAlignCloseInLine(candidate);
      if (closeCol == -1) continue;

      final afterClose = candidate.substring(closeCol + 3);
      final trimmedAfter = afterClose.trim();
      if (trimmedAfter.isNotEmpty && trimmedAfter != '!~') {
        continue;
      }

      return (
        lineIndex: j,
        closeCol: closeCol,
        beforeClose: candidate.substring(0, closeCol),
        afterClose: afterClose,
      );
    }
    return null;
  }

  static int _findAlignCloseInLine(String line) {
    var i = 0;
    while (i + 2 < line.length) {
      final c = line.codeUnitAt(i);
      if (c == 0x5C && i + 1 < line.length) {
        i += 2;
        continue;
      }
      if (c == 0x60) {
        var run = 0;
        while (i + run < line.length && line.codeUnitAt(i + run) == 0x60) {
          run++;
        }
        final close = line.indexOf('`' * run, i + run);
        if (close != -1) {
          i = close + run;
          continue;
        }
      }
      if (c == 0x7E &&
          line.codeUnitAt(i + 1) == 0x7E &&
          line.codeUnitAt(i + 2) == 0x7E &&
          (i + 3 >= line.length || line.codeUnitAt(i + 3) != 0x7E)) {
        return i;
      }
      i++;
    }
    return -1;
  }

  static bool _splitMidLineHrIfPresent(List<String> lines, int idx) {
    final line = lines[idx];
    if (!line.toLowerCase().contains('<hr')) return false;

    var inTicks = 0;
    var spoilerDepth = 0;
    var i = 0;
    while (i < line.length) {
      final c = line.codeUnitAt(i);
      if (c == 0x5C && i + 1 < line.length) {
        i += 2;
        continue;
      }
      if (c == 0x60) {
        var run = 0;
        while (i + run < line.length && line.codeUnitAt(i + run) == 0x60) {
          run++;
        }
        if (inTicks == 0) {
          inTicks = run;
        } else if (inTicks == run) {
          inTicks = 0;
        }
        i += run;
        continue;
      }
      if (inTicks == 0) {
        if (c == 0x7E && line.startsWith('~!', i)) {
          spoilerDepth++;
          i += 2;
          continue;
        }
        if (c == 0x21 && line.startsWith('!~', i)) {
          if (spoilerDepth > 0) spoilerDepth--;
          i += 2;
          continue;
        }
        if (spoilerDepth == 0 && c == 0x3C) {
          final match = _hrTagInlineRegex.matchAsPrefix(line.substring(i));
          if (match != null) {
            final before = line.substring(0, i).trimRight();
            final after = line.substring(i + match.end).trimLeft();
            if (before.isEmpty) return false;
            lines[idx] = before;
            lines.insert(idx + 1, '<hr>');
            if (after.isNotEmpty) {
              lines.insert(idx + 2, after);
            }
            return true;
          }
        }
      }
      i++;
    }
    return false;
  }

  static ({MdListBlock block, int nextIndex}) _consumeMarkdownList(
    List<String> lines,
    int startIdx, {
    required int baseIndent,
    required bool ordered,
    required bool preserveNewlines,
  }) {
    final items = <MdListItem>[];
    var startNumber = 1;
    var isFirstItem = true;
    var idx = startIdx;

    while (idx < lines.length) {
      final line = lines[idx];
      if (line.trim().isEmpty) {
        var nextNonBlank = idx + 1;
        while (nextNonBlank < lines.length &&
            lines[nextNonBlank].trim().isEmpty) {
          nextNonBlank++;
        }
        if (nextNonBlank >= lines.length) {
          idx = nextNonBlank;
          break;
        }
        final nextLine = lines[nextNonBlank];
        final nextMatch = _matchListLine(nextLine);
        if (nextMatch != null &&
            nextMatch.indent == baseIndent &&
            nextMatch.ordered == ordered &&
            !_thematicBreakRegex.hasMatch(nextLine)) {
          idx = nextNonBlank;
          continue;
        }
        break;
      }

      if (_thematicBreakRegex.hasMatch(line)) break;

      final match = _matchListLine(line);
      if (match == null ||
          match.indent != baseIndent ||
          match.ordered != ordered) {
        break;
      }

      if (isFirstItem && ordered) {
        startNumber = match.number ?? 1;
      }
      isFirstItem = false;

      final itemLines = <String>[match.content];
      idx++;
      final childIndentStrip = baseIndent + 2;

      while (idx < lines.length) {
        final nextLine = lines[idx];
        if (nextLine.trim().isEmpty) {
          var probe = idx + 1;
          while (probe < lines.length && lines[probe].trim().isEmpty) {
            probe++;
          }
          if (probe < lines.length &&
              _leadingSpaces(lines[probe]) >= childIndentStrip) {
            itemLines.add('');
            idx++;
            continue;
          }
          break;
        }

        if (_thematicBreakRegex.hasMatch(nextLine)) break;

        final leading = _leadingSpaces(nextLine);
        if (leading >= childIndentStrip) {
          itemLines.add(nextLine.substring(childIndentStrip));
          idx++;
          continue;
        }

        final siblingMatch = _matchListLine(nextLine);
        if (siblingMatch != null && siblingMatch.indent <= baseIndent) {
          break;
        }

        if (_startsBlockInterrupt(lines, idx)) {
          break;
        }

        itemLines.add(nextLine.trimLeft());
        idx++;
      }

      final itemBlocks = parseMarkdownBlocks(
        itemLines.join('\n'),
        preserveNewlines: preserveNewlines,
      );
      items.add(MdListItem(itemBlocks));
    }

    return (
      block: MdListBlock(ordered, items, start: ordered ? startNumber : 1),
      nextIndex: idx,
    );
  }

  static ({int indent, bool ordered, int? number, String content})?
  _matchListLine(String line) {
    if (_thematicBreakRegex.hasMatch(line)) return null;
    final uMatch = _unorderedListRegex.firstMatch(line);
    if (uMatch != null) {
      return (
        indent: uMatch.group(1)!.length,
        ordered: false,
        number: null,
        content: uMatch.group(3)!,
      );
    }
    final oMatch = _orderedListRegex.firstMatch(line);
    if (oMatch != null) {
      return (
        indent: oMatch.group(1)!.length,
        ordered: true,
        number: int.tryParse(oMatch.group(2)!),
        content: oMatch.group(3)!,
      );
    }
    return null;
  }

  static bool _startsBlockInterrupt(List<String> lines, int idx) {
    final line = lines[idx];
    if (_thematicBreakRegex.hasMatch(line)) return true;
    if (_atxHeadingRegex.hasMatch(line)) return true;
    if (_blockquoteRegex.hasMatch(line)) return true;
    if (_hasClosingAlignAt(lines, idx)) return true;
    if (_hrTagStartRegex.hasMatch(line)) return true;
    if (_blockHtmlOpenRegex.hasMatch(line)) return true;
    final fence = _fenceOpenRegex.firstMatch(line);
    if (fence != null && !fence.group(2)!.contains('`')) return true;
    final listMatch = _matchListLine(line);
    if (listMatch != null && listMatch.indent < 4) return true;
    return false;
  }

  static bool _hasClosingAlignAt(List<String> lines, int startIdx) {
    final openMatch = _alignOpenRegex.firstMatch(lines[startIdx]);
    if (openMatch == null) return false;
    final firstRest = openMatch.group(1)!;
    if (_findAlignCloseInLine(firstRest) != -1) return true;
    return _findClosingAlignLine(lines, startIdx) != null;
  }

  static bool _isIndentedCodeLine(String line) =>
      line.startsWith('    ') || line.startsWith('\t');

  static String _stripIndentFour(String line) {
    if (line.startsWith('    ')) return line.substring(4);
    if (line.startsWith('\t')) return line.substring(1);
    return line;
  }

  static int _leadingSpaces(String line) {
    var count = 0;
    while (count < line.length && line.codeUnitAt(count) == 0x20) {
      count++;
    }
    return count;
  }

  static int _updateSpoilerDepth(String line, int depth) {
    var i = 0;
    while (i < line.length) {
      final c = line.codeUnitAt(i);
      if (c == 0x5C && i + 1 < line.length) {
        i += 2;
        continue;
      }
      if (c == 0x60) {
        var run = 0;
        while (i + run < line.length && line.codeUnitAt(i + run) == 0x60) {
          run++;
        }
        final close = line.indexOf('`' * run, i + run);
        if (close != -1) {
          i = close + run;
          continue;
        }
      }
      if (c == 0x7E && line.startsWith('~!', i)) {
        depth++;
        i += 2;
        continue;
      }
      if (c == 0x21 && line.startsWith('!~', i)) {
        if (depth > 0) depth--;
        i += 2;
        continue;
      }
      i++;
    }
    return depth;
  }

  static MdInlineToken _buildHtmlSpoilerToken(dom.Element node) {
    final payloadNodes = _extractHtmlSpoilerPayloadNodes(node);
    final innerBlocks = parseHtmlDomNodes(payloadNodes, preserveNewlines: true);
    if (InlineParser.shouldPromoteSpoilerBlocks(innerBlocks)) {
      return MdPromotedBlockNode(MdSpoilerBlock(innerBlocks));
    }
    if (innerBlocks.isEmpty) {
      return const MdInlineNode(MdInlineSpoiler([]));
    }
    final para = innerBlocks.first as MdParagraphBlock;
    return MdInlineNode(
      MdInlineSpoiler(InlineParser.trimInlineEdgeSpaces(para.inlines)),
    );
  }

  static bool _isDivSpoiler(dom.Element node, String tag) {
    if (tag != 'div') return false;
    if (node.classes.contains('markdown_spoiler')) return true;
    return node.attributes['rel']?.toLowerCase() == 'spoiler';
  }

  static List<dom.Node> _extractHtmlSpoilerPayloadNodes(dom.Element node) {
    final elementChildren = node.children;
    final hasNonBlankTextSibling = node.nodes.any(
      (n) =>
          n.nodeType == dom.Node.TEXT_NODE && (n.text ?? '').trim().isNotEmpty,
    );
    if (!hasNonBlankTextSibling &&
        elementChildren.length == 1 &&
        elementChildren.first.localName?.toLowerCase() == 'span') {
      return elementChildren.first.nodes.toList();
    }
    return node.nodes.toList();
  }

  static MdCodeBlock? _parseHtmlPre(dom.Element preNode) {
    dom.Element targetNode = preNode;
    String? language;
    if (preNode.children.length == 1 &&
        preNode.children.first.localName?.toLowerCase() == 'code') {
      targetNode = preNode.children.first;
      for (final cls in targetNode.classes) {
        if (cls.startsWith('language-') && cls.length > 9) {
          language = cls.substring(9);
          break;
        }
      }
    }
    var code = targetNode.text.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    if (code.startsWith('\n')) code = code.substring(1);
    if (code.endsWith('\n')) code = code.substring(0, code.length - 1);
    if (code.isEmpty) return null;
    return MdCodeBlock(code, language: language);
  }

  static String? _extractHtmlVideoSrc(dom.Element videoNode) {
    final direct = videoNode.attributes['src']?.trim();
    if (direct != null && direct.isNotEmpty) return direct;
    for (final child in videoNode.children) {
      if (child.localName?.toLowerCase() == 'source') {
        final src = child.attributes['src']?.trim();
        if (src != null && src.isNotEmpty) return src;
      }
    }
    return null;
  }

  static MdTextAlign? _parseAlignAttr(String? value) {
    if (value == null) return null;
    return switch (value.trim().toLowerCase()) {
      'left' => MdTextAlign.left,
      'center' => MdTextAlign.center,
      'right' => MdTextAlign.right,
      'justify' => MdTextAlign.justify,
      _ => null,
    };
  }

  static String _processHtmlTextNode(
    dom.Node node, {
    required bool preserveNewlines,
  }) {
    var text = node.text ?? '';
    final parent = node.parent;
    dom.Node? prev;
    dom.Node? next;
    if (parent != null) {
      final index = parent.nodes.indexOf(node);
      if (index > 0) prev = parent.nodes[index - 1];
      if (index >= 0 && index + 1 < parent.nodes.length) {
        next = parent.nodes[index + 1];
      }
    }

    if (preserveNewlines) {
      text = text.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
      text = text.replaceAll(RegExp(r'[ \t]*\n[ \t]*'), '\n');
      if (prev is dom.Element &&
          prev.localName?.toLowerCase() == 'br' &&
          text.startsWith('\n')) {
        text = text.substring(1).trimLeft();
      }
      if (next is dom.Element &&
          next.localName?.toLowerCase() == 'br' &&
          text.endsWith('\n')) {
        text = text.substring(0, text.length - 1);
      }
      return text;
    }

    text = text.replaceAll(RegExp(r'[\r\n]\s*'), ' ');
    if (prev is dom.Element && prev.localName?.toLowerCase() == 'br') {
      text = text.trimLeft();
    }
    return text;
  }
}

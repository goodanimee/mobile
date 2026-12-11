import '../anilist_url_parser.dart';
import 'ast.dart';
import 'block_parser.dart';
import 'html_preprocessor.dart';

/// Base token produced by [InlineParser] before paragraph splitting and promotion.
sealed class MdInlineToken {
  /// Creates an [MdInlineToken].
  const MdInlineToken();
}

/// Token wrapping a pure [MdInline] node.
final class MdInlineNode extends MdInlineToken {
  /// The wrapped inline AST node.
  final MdInline inline;

  /// Creates an [MdInlineNode].
  const MdInlineNode(this.inline);
}

/// Token representing an element promoted to a block node.
final class MdPromotedBlockNode extends MdInlineToken {
  /// The promoted block node.
  final MdBlock block;

  /// Creates an [MdPromotedBlockNode].
  const MdPromotedBlockNode(this.block);
}

/// Token representing an AniList entity link eligible for card promotion.
final class MdCardCandidateNode extends MdInlineToken {
  /// Parsed AniList navigation target.
  final AnilistRouteTarget target;

  /// Original link URL.
  final String rawUrl;

  /// Optional custom label when link text is not a URL.
  final String? fallbackLabel;

  /// Whether the visible link label is empty or itself a URL.
  final bool isUrlLabel;

  /// Fallback inline node used when the link stays inline.
  final MdInline inlineFallback;

  /// Creates an [MdCardCandidateNode].
  const MdCardCandidateNode({
    required this.target,
    required this.rawUrl,
    required this.fallbackLabel,
    required this.isUrlLabel,
    required this.inlineFallback,
  });
}

/// Token representing an image that may become a block or inline image.
final class MdImageCandidateNode extends MdInlineToken {
  /// Upgraded image source URL.
  final String src;

  /// Optional width attribute.
  final String? widthAttr;

  /// Optional image alt text.
  final String? alt;

  /// Optional destination URL when wrapped in a link.
  final String? linkUrl;

  /// Creates an [MdImageCandidateNode].
  const MdImageCandidateNode({
    required this.src,
    this.widthAttr,
    this.alt,
    this.linkUrl,
  });

  /// Converts this candidate into a block-level [MdImageBlock].
  MdImageBlock toBlock() =>
      MdImageBlock(src, widthAttr: widthAttr, alt: alt, linkUrl: linkUrl);

  /// Converts this candidate into an inline [MdInlineImage].
  MdInlineImage toInline() =>
      MdInlineImage(src, widthAttr: widthAttr, alt: alt, linkUrl: linkUrl);
}

/// Parses AniList Markdown inline syntax into [MdInline] and promotion tokens.
class InlineParser {
  static final RegExp _trailingUrlPunctuation = RegExp(r'[.,;:!?]+$');
  static final RegExp _mentionRegex = RegExp(r'^@([A-Za-z0-9_]+)');
  static final RegExp _angleAutolinkRegex = RegExp(
    r'^<(https?://[^\s<>]+)>',
    caseSensitive: false,
  );
  static final RegExp _brTagRegex = RegExp(r'^<br\s*/?>', caseSensitive: false);
  static final RegExp _imgPrefixRegex = RegExp(
    r'^img(\d+(?:%|px)?)?\(',
    caseSensitive: false,
  );
  static final RegExp _youtubePrefixRegex = RegExp(
    r'^youtube\(',
    caseSensitive: false,
  );
  static final RegExp _webmPrefixRegex = RegExp(
    r'^webm\(',
    caseSensitive: false,
  );
  static final RegExp _linkedImgRegex = RegExp(
    r'^\[\s*img(\d+(?:%|px)?)?\(([^()\s]+)\)\s*\]\(',
    caseSensitive: false,
  );
  static final RegExp _imgTagRegex = RegExp(
    r'^<img\b([^>]*)>',
    caseSensitive: false,
  );
  static final RegExp _pairedInlineTagRegex = RegExp(
    r'^<(b|strong|i|em|u|del|s|strike|code|a|span)\b([^>]*)>',
    caseSensitive: false,
  );
  static final RegExp _attrRegex = RegExp(
    r"""([a-zA-Z_:][-a-zA-Z0-9_:.]*)\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s"'=<>`]+))""",
  );

  /// Parses [input] into pure [MdInline] nodes without block promotions.
  static List<MdInline> parseMarkdownInlines(
    String input, {
    bool preserveNewlines = true,
    bool allowMentions = true,
  }) {
    final tokens = parseMarkdownTokens(
      input,
      preserveNewlines: preserveNewlines,
      allowPromotions: false,
      allowMentions: allowMentions,
    );
    return tokensToInlines(tokens);
  }

  /// Parses [input] into [MdInlineToken]s supporting block and card promotions.
  static List<MdInlineToken> parseMarkdownTokens(
    String input, {
    bool preserveNewlines = true,
    bool allowPromotions = true,
    bool allowMarkdown = true,
    bool allowMentions = true,
    bool allowHtmlTags = true,
  }) {
    if (input.isEmpty) return const [];

    final tokens = <MdInlineToken>[];
    final textBuffer = StringBuffer();
    var i = 0;
    final len = input.length;

    void flushText() {
      if (textBuffer.isNotEmpty) {
        tokens.add(MdInlineNode(MdTextInline(textBuffer.toString())));
        textBuffer.clear();
      }
    }

    while (i < len) {
      final ch = input.codeUnitAt(i);

      if (ch == 0x0D || ch == 0x0A) {
        if (ch == 0x0D && i + 1 < len && input.codeUnitAt(i + 1) == 0x0A) {
          i += 2;
        } else {
          i += 1;
        }
        if (preserveNewlines) {
          flushText();
          tokens.add(const MdInlineNode(MdLineBreakInline()));
        } else {
          while (i < len &&
              (input.codeUnitAt(i) == 0x20 || input.codeUnitAt(i) == 0x09)) {
            i++;
          }
          textBuffer.write(' ');
        }
        continue;
      }

      if (allowMarkdown && ch == 0x5C && i + 1 < len) {
        final next = input.codeUnitAt(i + 1);
        if (_isAsciiPunctuation(next)) {
          textBuffer.writeCharCode(next);
          i += 2;
          continue;
        }
      }

      if (allowMarkdown && ch == 0x60) {
        final codeMatch = _tryParseInlineCode(input, i);
        if (codeMatch != null) {
          flushText();
          tokens.add(
            MdInlineNode(
              MdFormattedInline(MdFormatStyle.code, [
                MdTextInline(codeMatch.content),
              ]),
            ),
          );
          i = codeMatch.nextIndex;
          continue;
        }
      }

      if (allowMarkdown && ch == 0x7E && input.startsWith('~!', i)) {
        final closeIdx = findBalancedSpoilerEnd(input, i + 2);
        if (closeIdx != -1) {
          flushText();
          final innerRaw = input.substring(i + 2, closeIdx);
          if (allowPromotions) {
            tokens.add(
              _buildMarkdownSpoilerToken(
                innerRaw,
                preserveNewlines: preserveNewlines,
              ),
            );
          } else {
            final innerInlines = parseMarkdownInlines(
              innerRaw.trim(),
              preserveNewlines: false,
              allowMentions: allowMentions,
            );
            tokens.add(MdInlineNode(MdInlineSpoiler(innerInlines)));
          }
          i = closeIdx + 2;
          continue;
        }
      }

      if (allowMarkdown && ch == 0x5B) {
        final linkedImage = _tryParseLinkedImage(input, i);
        if (linkedImage != null) {
          flushText();
          if (allowPromotions) {
            tokens.add(
              MdImageCandidateNode(
                src: HtmlPreprocessor.upgradeImageUrl(linkedImage.imgSrc),
                widthAttr: linkedImage.widthAttr,
                alt: linkedImage.alt,
                linkUrl: linkedImage.href,
              ),
            );
          } else {
            tokens.add(
              MdInlineNode(
                MdInlineImage(
                  HtmlPreprocessor.upgradeImageUrl(linkedImage.imgSrc),
                  widthAttr: linkedImage.widthAttr,
                  alt: linkedImage.alt,
                  linkUrl: linkedImage.href,
                ),
              ),
            );
          }
          i = linkedImage.nextIndex;
          continue;
        }

        final mdLink = _tryParseMarkdownLink(input, i);
        if (mdLink != null) {
          flushText();
          final labelTokens = parseMarkdownTokens(
            mdLink.label,
            preserveNewlines: preserveNewlines,
            allowPromotions: false,
            allowMentions: false,
            allowHtmlTags: allowHtmlTags,
          );
          final labelInlines = tokensToInlines(labelTokens);
          final plainLabel = plainTextOfInlines(labelInlines);
          final linkNode = MdLinkInline(mdLink.url, labelInlines);
          if (allowPromotions && !mdLink.label.contains('\n')) {
            final candidate = maybeBuildCardCandidate(
              rawUrl: mdLink.url,
              visibleLabel: plainLabel,
              inlineFallback: linkNode,
            );
            tokens.add(candidate ?? MdInlineNode(linkNode));
          } else {
            tokens.add(MdInlineNode(linkNode));
          }
          i = mdLink.nextIndex;
          continue;
        }
      }

      if (allowMarkdown && ch == 0x21 && input.startsWith('![', i)) {
        final imgMatch = _tryParseMarkdownImage(input, i);
        if (imgMatch != null) {
          flushText();
          final upgraded = HtmlPreprocessor.upgradeImageUrl(imgMatch.src);
          if (allowPromotions) {
            tokens.add(MdImageCandidateNode(src: upgraded, alt: imgMatch.alt));
          } else {
            tokens.add(
              MdInlineNode(MdInlineImage(upgraded, alt: imgMatch.alt)),
            );
          }
          i = imgMatch.nextIndex;
          continue;
        }
      }

      if (allowMarkdown &&
          (ch == 0x69 || ch == 0x49) &&
          (i == 0 || !_isWordChar(input.codeUnitAt(i - 1)))) {
        final sub = input.substring(i);
        final prefixMatch = _imgPrefixRegex.firstMatch(sub);
        if (prefixMatch != null) {
          final openParen = i + prefixMatch.end - 1;
          final closeParen = _findMatchingParen(input, openParen);
          if (closeParen != -1) {
            final rawSrc = input.substring(openParen + 1, closeParen).trim();
            if (rawSrc.isNotEmpty && !rawSrc.contains('\n')) {
              flushText();
              final upgraded = HtmlPreprocessor.upgradeImageUrl(rawSrc);
              final widthAttr = prefixMatch.group(1);
              if (allowPromotions) {
                tokens.add(
                  MdImageCandidateNode(src: upgraded, widthAttr: widthAttr),
                );
              } else {
                tokens.add(
                  MdInlineNode(MdInlineImage(upgraded, widthAttr: widthAttr)),
                );
              }
              i = closeParen + 1;
              continue;
            }
          }
        }
      }

      if (allowMarkdown &&
          allowPromotions &&
          (ch == 0x79 || ch == 0x59) &&
          (i == 0 || !_isWordChar(input.codeUnitAt(i - 1)))) {
        final sub = input.substring(i);
        final prefixMatch = _youtubePrefixRegex.firstMatch(sub);
        if (prefixMatch != null) {
          final openParen = i + prefixMatch.end - 1;
          final closeParen = _findMatchingParen(input, openParen);
          if (closeParen != -1) {
            final rawId = input.substring(openParen + 1, closeParen).trim();
            if (rawId.isNotEmpty && !rawId.contains('\n')) {
              flushText();
              tokens.add(MdPromotedBlockNode(MdYoutubeBlock(rawId)));
              i = closeParen + 1;
              continue;
            }
          }
        }
      }

      if (allowMarkdown &&
          allowPromotions &&
          (ch == 0x77 || ch == 0x57) &&
          (i == 0 || !_isWordChar(input.codeUnitAt(i - 1)))) {
        final sub = input.substring(i);
        final prefixMatch = _webmPrefixRegex.firstMatch(sub);
        if (prefixMatch != null) {
          final openParen = i + prefixMatch.end - 1;
          final closeParen = _findMatchingParen(input, openParen);
          if (closeParen != -1) {
            final rawSrc = input.substring(openParen + 1, closeParen).trim();
            if (rawSrc.isNotEmpty && !rawSrc.contains('\n')) {
              flushText();
              tokens.add(MdPromotedBlockNode(MdVideoBlock(rawSrc)));
              i = closeParen + 1;
              continue;
            }
          }
        }
      }

      if (ch == 0x3C) {
        if (allowMarkdown) {
          final angleMatch = _angleAutolinkRegex.firstMatch(input.substring(i));
          if (angleMatch != null) {
            final url = angleMatch.group(1)!;
            flushText();
            final linkNode = MdLinkInline(url, [MdTextInline(url)]);
            if (allowPromotions) {
              tokens.add(
                maybeBuildCardCandidate(
                      rawUrl: url,
                      visibleLabel: url,
                      inlineFallback: linkNode,
                    ) ??
                    MdInlineNode(linkNode),
              );
            } else {
              tokens.add(MdInlineNode(linkNode));
            }
            i += angleMatch.end;
            continue;
          }
        }

        if (allowHtmlTags) {
          final htmlToken = _tryParseInlineHtmlTag(
            input,
            i,
            preserveNewlines: preserveNewlines,
            allowPromotions: allowPromotions,
            allowMentions: allowMentions,
          );
          if (htmlToken != null) {
            flushText();
            tokens.addAll(htmlToken.tokens);
            i = htmlToken.nextIndex;
            continue;
          }
        }
      }

      if ((ch == 0x68 || ch == 0x48) &&
          (i == 0 || !_isWordChar(input.codeUnitAt(i - 1)))) {
        final urlMatch = _tryParseBareUrl(input, i);
        if (urlMatch != null) {
          flushText();
          final linkNode = MdLinkInline(urlMatch.url, [
            MdTextInline(urlMatch.url),
          ]);
          if (allowPromotions) {
            tokens.add(
              maybeBuildCardCandidate(
                    rawUrl: urlMatch.url,
                    visibleLabel: null,
                    inlineFallback: linkNode,
                  ) ??
                  MdInlineNode(linkNode),
            );
          } else {
            tokens.add(MdInlineNode(linkNode));
          }
          i = urlMatch.nextIndex;
          continue;
        }
      }

      if (allowMentions &&
          ch == 0x40 &&
          (i == 0 || !_isWordChar(input.codeUnitAt(i - 1)))) {
        final mentionMatch = _mentionRegex.firstMatch(input.substring(i));
        if (mentionMatch != null) {
          final username = mentionMatch.group(1)!;
          flushText();
          tokens.add(
            MdInlineNode(
              MdLinkInline('https://anilist.co/user/$username/', [
                MdTextInline('@$username'),
              ]),
            ),
          );
          i += mentionMatch.end;
          continue;
        }
      }

      if (allowMarkdown && ch == 0x7E && input.startsWith('~~', i)) {
        final closeIdx = _findDoubleDelimiterClose(input, i + 2, '~');
        if (closeIdx != -1) {
          flushText();
          final inner = input.substring(i + 2, closeIdx);
          final innerTokens = parseMarkdownTokens(
            inner,
            preserveNewlines: preserveNewlines,
            allowPromotions: allowPromotions,
            allowMarkdown: allowMarkdown,
            allowMentions: allowMentions,
            allowHtmlTags: allowHtmlTags,
          );
          _emitFormattedTokens(
            tokens,
            MdFormatStyle.strikethrough,
            innerTokens,
          );
          i = closeIdx + 2;
          continue;
        }
      }

      if (allowMarkdown && ch == 0x2A) {
        if (input.startsWith('**', i)) {
          final closeIdx = _findStarBoldClose(input, i + 2);
          if (closeIdx != -1) {
            flushText();
            final inner = input.substring(i + 2, closeIdx);
            final innerTokens = parseMarkdownTokens(
              inner,
              preserveNewlines: preserveNewlines,
              allowPromotions: allowPromotions,
              allowMarkdown: allowMarkdown,
              allowMentions: allowMentions,
              allowHtmlTags: allowHtmlTags,
            );
            _emitFormattedTokens(tokens, MdFormatStyle.bold, innerTokens);
            i = closeIdx + 2;
            continue;
          }
        }
        final closeIdx = _findStarItalicClose(input, i + 1);
        if (closeIdx != -1) {
          flushText();
          final inner = input.substring(i + 1, closeIdx);
          final innerTokens = parseMarkdownTokens(
            inner,
            preserveNewlines: preserveNewlines,
            allowPromotions: allowPromotions,
            allowMarkdown: allowMarkdown,
            allowMentions: allowMentions,
            allowHtmlTags: allowHtmlTags,
          );
          _emitFormattedTokens(tokens, MdFormatStyle.italic, innerTokens);
          i = closeIdx + 1;
          continue;
        }
      }

      if (allowMarkdown &&
          ch == 0x5F &&
          (i == 0 || !_isWordChar(input.codeUnitAt(i - 1)))) {
        if (input.startsWith('__', i)) {
          final closeIdx = _findUnderscoreBoldClose(input, i + 2);
          if (closeIdx != -1) {
            flushText();
            final inner = input.substring(i + 2, closeIdx);
            final innerTokens = parseMarkdownTokens(
              inner,
              preserveNewlines: preserveNewlines,
              allowPromotions: allowPromotions,
              allowMarkdown: allowMarkdown,
              allowMentions: allowMentions,
              allowHtmlTags: allowHtmlTags,
            );
            _emitFormattedTokens(tokens, MdFormatStyle.bold, innerTokens);
            i = closeIdx + 2;
            continue;
          }
        }
        final closeIdx = _findUnderscoreItalicClose(input, i + 1);
        if (closeIdx != -1) {
          flushText();
          final inner = input.substring(i + 1, closeIdx);
          final innerTokens = parseMarkdownTokens(
            inner,
            preserveNewlines: preserveNewlines,
            allowPromotions: allowPromotions,
            allowMarkdown: allowMarkdown,
            allowMentions: allowMentions,
            allowHtmlTags: allowHtmlTags,
          );
          _emitFormattedTokens(tokens, MdFormatStyle.italic, innerTokens);
          i = closeIdx + 1;
          continue;
        }
      }

      textBuffer.writeCharCode(ch);
      i++;
    }

    flushText();
    return tokens;
  }

  /// Finds the matching closing `!~` index for a `~!` spoiler opened before [startIndex].
  static int findBalancedSpoilerEnd(String input, int startIndex) {
    var depth = 1;
    var j = startIndex;
    final len = input.length;
    while (j < len) {
      final c = input.codeUnitAt(j);
      if (c == 0x5C && j + 1 < len) {
        j += 2;
        continue;
      }
      if (c == 0x60) {
        final codeMatch = _tryParseInlineCode(input, j);
        if (codeMatch != null) {
          j = codeMatch.nextIndex;
          continue;
        }
      }
      if (c == 0x7E && input.startsWith('~!', j)) {
        depth++;
        j += 2;
        continue;
      }
      if (c == 0x21 && input.startsWith('!~', j)) {
        depth--;
        if (depth == 0) return j;
        j += 2;
        continue;
      }
      j++;
    }
    return -1;
  }

  /// Builds an [MdCardCandidateNode] if [rawUrl] is an eligible AniList entity link.
  static MdCardCandidateNode? maybeBuildCardCandidate({
    required String rawUrl,
    required String? visibleLabel,
    required MdInline inlineFallback,
  }) {
    final trimmedUrl = rawUrl.trim();
    final trimmedLabel = visibleLabel?.trim();
    if (trimmedLabel != null && trimmedLabel.startsWith('@')) {
      return null;
    }

    final target = AnilistUrlParser.parse(trimmedUrl, allowRelative: true);
    if (target == null || target.type == AnilistEntityType.activity) {
      return null;
    }

    final isUrlLabel =
        trimmedLabel == null ||
        trimmedLabel.isEmpty ||
        trimmedLabel == trimmedUrl ||
        AnilistUrlParser.parse(trimmedLabel, allowRelative: true) != null;

    return MdCardCandidateNode(
      target: target,
      rawUrl: trimmedUrl,
      fallbackLabel: isUrlLabel ? null : trimmedLabel,
      isUrlLabel: isUrlLabel,
      inlineFallback: inlineFallback,
    );
  }

  /// Converts [tokens] to pure [MdInline] nodes without block promotions.
  static List<MdInline> tokensToInlines(List<MdInlineToken> tokens) {
    final out = <MdInline>[];
    for (final token in tokens) {
      switch (token) {
        case MdInlineNode(:final inline):
          out.add(inline);
        case MdCardCandidateNode(:final inlineFallback):
          out.add(inlineFallback);
        case MdImageCandidateNode():
          out.add(token.toInline());
        case MdPromotedBlockNode():
          break;
      }
    }
    return mergeAdjacentTextInlines(out);
  }

  /// Merges consecutive [MdTextInline] nodes into a single [MdTextInline].
  static List<MdInline> mergeAdjacentTextInlines(List<MdInline> inlines) {
    if (inlines.length <= 1) return inlines;
    final merged = <MdInline>[];
    for (final node in inlines) {
      if (node is MdTextInline) {
        if (node.text.isEmpty) continue;
        if (merged.isNotEmpty && merged.last is MdTextInline) {
          final prev = merged.removeLast() as MdTextInline;
          merged.add(MdTextInline('${prev.text}${node.text}'));
        } else {
          merged.add(node);
        }
      } else {
        merged.add(node);
      }
    }
    return merged;
  }

  /// Extracts plain visible text from [inlines].
  static String plainTextOfInlines(List<MdInline> inlines) {
    final buffer = StringBuffer();
    for (final node in inlines) {
      switch (node) {
        case MdTextInline(:final text):
          buffer.write(text);
        case MdLineBreakInline():
          buffer.write('\n');
        case MdFormattedInline(:final children):
          buffer.write(plainTextOfInlines(children));
        case MdLinkInline(:final children):
          buffer.write(plainTextOfInlines(children));
        case MdInlineSpoiler(:final children):
          buffer.write(plainTextOfInlines(children));
        case MdInlineImage(:final alt):
          if (alt != null) buffer.write(alt);
      }
    }
    return buffer.toString();
  }

  /// Returns whether [blocks] inside a spoiler require block-level promotion.
  static bool shouldPromoteSpoilerBlocks(List<MdBlock> blocks) {
    if (blocks.isEmpty) return false;
    if (blocks.length > 1) return true;
    final only = blocks.first;
    if (only is! MdParagraphBlock) return true;
    return containsBlockTriggerInline(only.inlines);
  }

  /// Returns whether [inlines] contains a line break or inline image.
  static bool containsBlockTriggerInline(List<MdInline> inlines) {
    for (final node in inlines) {
      switch (node) {
        case MdLineBreakInline():
        case MdInlineImage():
          return true;
        case MdFormattedInline(:final children):
        case MdLinkInline(:final children):
        case MdInlineSpoiler(:final children):
          if (containsBlockTriggerInline(children)) return true;
        case MdTextInline():
          break;
      }
    }
    return false;
  }

  /// Trims leading and trailing whitespace from an inline spoiler node list.
  static List<MdInline> trimInlineEdgeSpaces(List<MdInline> inlines) {
    final copy = List<MdInline>.from(inlines);
    while (copy.isNotEmpty) {
      final first = copy.first;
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

  static MdInlineToken _buildMarkdownSpoilerToken(
    String innerRaw, {
    required bool preserveNewlines,
  }) {
    final innerBlocks = BlockParser.parseMarkdownBlocks(
      innerRaw,
      preserveNewlines: preserveNewlines,
    );
    if (shouldPromoteSpoilerBlocks(innerBlocks)) {
      return MdPromotedBlockNode(MdSpoilerBlock(innerBlocks));
    }
    if (innerBlocks.isEmpty) {
      return const MdInlineNode(MdInlineSpoiler([]));
    }
    final para = innerBlocks.first as MdParagraphBlock;
    return MdInlineNode(MdInlineSpoiler(trimInlineEdgeSpaces(para.inlines)));
  }

  static void _emitFormattedTokens(
    List<MdInlineToken> out,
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
      out.add(
        MdInlineNode(MdFormattedInline(style, tokensToInlines(innerTokens))),
      );
      return;
    }

    final buffer = <MdInline>[];
    void flushBuffer() {
      if (buffer.isEmpty) return;
      out.add(
        MdInlineNode(
          MdFormattedInline(style, mergeAdjacentTextInlines(buffer)),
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
  }

  static ({String content, int nextIndex})? _tryParseInlineCode(
    String input,
    int start,
  ) {
    var tickCount = 0;
    while (start + tickCount < input.length &&
        input.codeUnitAt(start + tickCount) == 0x60) {
      tickCount++;
    }
    if (tickCount == 0) return null;

    var j = start + tickCount;
    while (j < input.length) {
      if (input.codeUnitAt(j) == 0x60) {
        var run = 0;
        while (j + run < input.length && input.codeUnitAt(j + run) == 0x60) {
          run++;
        }
        if (run == tickCount) {
          var content = input.substring(start + tickCount, j);
          if (content.contains('\n')) return null;
          if (content.length >= 2 &&
              content.startsWith(' ') &&
              content.endsWith(' ') &&
              content.trim().isNotEmpty) {
            content = content.substring(1, content.length - 1);
          }
          return (content: content, nextIndex: j + run);
        }
        j += run;
        continue;
      }
      j++;
    }
    return null;
  }

  static ({
    String imgSrc,
    String? widthAttr,
    String? alt,
    String href,
    int nextIndex,
  })?
  _tryParseLinkedImage(String input, int start) {
    if (input.startsWith('[![', start)) {
      final imgMatch = _tryParseMarkdownImage(input, start + 1);
      if (imgMatch == null) return null;
      final afterImg = imgMatch.nextIndex;
      if (afterImg >= input.length || input.codeUnitAt(afterImg) != 0x5D) {
        return null;
      }
      if (afterImg + 1 >= input.length ||
          input.codeUnitAt(afterImg + 1) != 0x28) {
        return null;
      }
      final hrefMatch = _tryParseLinkDestination(input, afterImg + 1);
      if (hrefMatch == null || hrefMatch.url.isEmpty) return null;
      return (
        imgSrc: imgMatch.src,
        widthAttr: null,
        alt: imgMatch.alt,
        href: hrefMatch.url,
        nextIndex: hrefMatch.nextIndex,
      );
    }

    final match = _linkedImgRegex.firstMatch(input.substring(start));
    if (match == null) return null;
    final afterMatch = start + match.end;
    if (afterMatch >= input.length ||
        input.codeUnitAt(afterMatch - 1) != 0x28) {
      return null;
    }
    final hrefMatch = _tryParseLinkDestination(input, afterMatch - 1);
    if (hrefMatch == null || hrefMatch.url.isEmpty) return null;
    return (
      imgSrc: match.group(2)!.trim(),
      widthAttr: match.group(1),
      alt: null,
      href: hrefMatch.url,
      nextIndex: hrefMatch.nextIndex,
    );
  }

  static ({String alt, String src, int nextIndex})? _tryParseMarkdownImage(
    String input,
    int start,
  ) {
    final bracketClose = _findClosingBracket(input, start + 1);
    if (bracketClose == -1) return null;
    if (bracketClose + 1 >= input.length ||
        input.codeUnitAt(bracketClose + 1) != 0x28) {
      return null;
    }
    final destMatch = _tryParseLinkDestination(input, bracketClose + 1);
    if (destMatch == null || destMatch.url.isEmpty) return null;
    final alt = input.substring(start + 2, bracketClose);
    return (alt: alt, src: destMatch.url, nextIndex: destMatch.nextIndex);
  }

  static ({String label, String url, int nextIndex})? _tryParseMarkdownLink(
    String input,
    int start,
  ) {
    final bracketClose = _findClosingBracket(input, start);
    if (bracketClose == -1) return null;
    if (bracketClose + 1 >= input.length ||
        input.codeUnitAt(bracketClose + 1) != 0x28) {
      return null;
    }
    final destMatch = _tryParseLinkDestination(input, bracketClose + 1);
    if (destMatch == null || destMatch.url.isEmpty) return null;
    final label = input.substring(start + 1, bracketClose);
    if (label.isEmpty) return null;
    return (label: label, url: destMatch.url, nextIndex: destMatch.nextIndex);
  }

  static int _findClosingBracket(String input, int openBracketIndex) {
    var depth = 1;
    var j = openBracketIndex + 1;
    while (j < input.length) {
      final c = input.codeUnitAt(j);
      if (c == 0x5C && j + 1 < input.length) {
        j += 2;
        continue;
      }
      if (c == 0x5B) {
        depth++;
      } else if (c == 0x5D) {
        depth--;
        if (depth == 0) return j;
      }
      j++;
    }
    return -1;
  }

  static ({String url, int nextIndex})? _tryParseLinkDestination(
    String input,
    int openParenIndex,
  ) {
    var j = openParenIndex + 1;
    while (j < input.length && input.codeUnitAt(j) == 0x20) {
      j++;
    }
    if (j >= input.length) return null;

    if (input.codeUnitAt(j) == 0x3C) {
      final closeAngle = input.indexOf('>', j + 1);
      if (closeAngle == -1) return null;
      final url = input.substring(j + 1, closeAngle).trim();
      var k = closeAngle + 1;
      while (k < input.length && input.codeUnitAt(k) == 0x20) {
        k++;
      }
      if (k >= input.length || input.codeUnitAt(k) != 0x29) return null;
      return (url: url, nextIndex: k + 1);
    }

    final urlStart = j;
    var parenDepth = 0;
    while (j < input.length) {
      final c = input.codeUnitAt(j);
      if (c == 0x5C && j + 1 < input.length) {
        j += 2;
        continue;
      }
      if (c == 0x0A || c == 0x0D) return null;
      if (c == 0x20 || c == 0x09) break;
      if (c == 0x28) {
        parenDepth++;
      } else if (c == 0x29) {
        if (parenDepth == 0) {
          final url = input.substring(urlStart, j).trim();
          return (url: url, nextIndex: j + 1);
        }
        parenDepth--;
      }
      j++;
    }

    final url = input.substring(urlStart, j).trim();
    while (j < input.length && input.codeUnitAt(j) == 0x20) {
      j++;
    }
    if (j < input.length &&
        (input.codeUnitAt(j) == 0x22 || input.codeUnitAt(j) == 0x27)) {
      final quote = input.codeUnitAt(j);
      j++;
      while (j < input.length && input.codeUnitAt(j) != quote) {
        if (input.codeUnitAt(j) == 0x5C && j + 1 < input.length) {
          j += 2;
          continue;
        }
        if (input.codeUnitAt(j) == 0x0A) return null;
        j++;
      }
      if (j >= input.length) return null;
      j++;
      while (j < input.length && input.codeUnitAt(j) == 0x20) {
        j++;
      }
    }
    if (j >= input.length || input.codeUnitAt(j) != 0x29) return null;
    return (url: url, nextIndex: j + 1);
  }

  static ({String url, int nextIndex})? _tryParseBareUrl(
    String input,
    int start,
  ) {
    final slice = input.substring(start);
    final lower = slice.toLowerCase();
    if (!lower.startsWith('http://') && !lower.startsWith('https://')) {
      return null;
    }

    var j = start;
    var parenDepth = 0;
    while (j < input.length) {
      final c = input.codeUnitAt(j);
      if (c <= 0x20 || c == 0x3C || c == 0x3E) break;
      if (c == 0x28) {
        parenDepth++;
      } else if (c == 0x29) {
        if (parenDepth == 0) break;
        parenDepth--;
      }
      j++;
    }

    var url = input.substring(start, j);
    final punctMatch = _trailingUrlPunctuation.firstMatch(url);
    if (punctMatch != null) {
      url = url.substring(0, punctMatch.start);
    }
    if (url.length <= 8) return null;
    return (url: url, nextIndex: start + url.length);
  }

  static ({List<MdInlineToken> tokens, int nextIndex})? _tryParseInlineHtmlTag(
    String input,
    int start, {
    required bool preserveNewlines,
    required bool allowPromotions,
    required bool allowMentions,
  }) {
    final slice = input.substring(start);
    final brMatch = _brTagRegex.firstMatch(slice);
    if (brMatch != null) {
      return (
        tokens: const [MdInlineNode(MdLineBreakInline())],
        nextIndex: start + brMatch.end,
      );
    }

    final imgMatch = _imgTagRegex.firstMatch(slice);
    if (imgMatch != null) {
      final attrs = _parseAttributes(imgMatch.group(1) ?? '');
      final rawSrc = attrs['src']?.trim();
      if (rawSrc != null && rawSrc.isNotEmpty) {
        final upgraded = HtmlPreprocessor.upgradeImageUrl(rawSrc);
        final token = allowPromotions
            ? MdImageCandidateNode(
                src: upgraded,
                widthAttr: attrs['width']?.trim(),
                alt: attrs['alt'],
              )
            : MdInlineNode(
                MdInlineImage(
                  upgraded,
                  widthAttr: attrs['width']?.trim(),
                  alt: attrs['alt'],
                ),
              );
        return (tokens: [token], nextIndex: start + imgMatch.end);
      }
      return (tokens: const [], nextIndex: start + imgMatch.end);
    }

    final openMatch = _pairedInlineTagRegex.firstMatch(slice);
    if (openMatch == null) return null;

    final tag = openMatch.group(1)!.toLowerCase();
    final attrText = openMatch.group(2) ?? '';
    final contentStart = start + openMatch.end;
    final closeSpan = _findMatchingCloseTag(input, contentStart, tag);
    if (closeSpan == null) return null;

    final innerRaw = input.substring(contentStart, closeSpan.openIndex);
    final attrs = _parseAttributes(attrText);

    if (tag == 'span') {
      final classes = (attrs['class'] ?? '').split(RegExp(r'\s+'));
      if (!classes.contains('markdown_spoiler')) {
        final innerTokens = parseMarkdownTokens(
          innerRaw,
          preserveNewlines: preserveNewlines,
          allowPromotions: allowPromotions,
          allowMentions: allowMentions,
        );
        return (tokens: innerTokens, nextIndex: closeSpan.endIndex);
      }
      final payload = _unwrapSingleSpan(innerRaw);
      if (allowPromotions) {
        return (
          tokens: [
            _buildMarkdownSpoilerToken(
              payload,
              preserveNewlines: preserveNewlines,
            ),
          ],
          nextIndex: closeSpan.endIndex,
        );
      }
      final innerInlines = parseMarkdownInlines(
        payload.trim(),
        preserveNewlines: false,
        allowMentions: allowMentions,
      );
      return (
        tokens: [MdInlineNode(MdInlineSpoiler(innerInlines))],
        nextIndex: closeSpan.endIndex,
      );
    }

    if (tag == 'code') {
      final innerTokens = parseMarkdownTokens(
        innerRaw,
        preserveNewlines: preserveNewlines,
        allowPromotions: false,
        allowMarkdown: false,
        allowMentions: false,
      );
      return (
        tokens: [
          MdInlineNode(
            MdFormattedInline(MdFormatStyle.code, tokensToInlines(innerTokens)),
          ),
        ],
        nextIndex: closeSpan.endIndex,
      );
    }

    if (tag == 'a') {
      final href = attrs['href']?.trim();
      if (href == null || href.isEmpty) {
        final innerTokens = parseMarkdownTokens(
          innerRaw,
          preserveNewlines: preserveNewlines,
          allowPromotions: allowPromotions,
          allowMentions: allowMentions,
        );
        final out = <MdInlineToken>[];
        _emitFormattedTokens(out, MdFormatStyle.colored, innerTokens);
        return (tokens: out, nextIndex: closeSpan.endIndex);
      }

      final innerTokens = parseMarkdownTokens(
        innerRaw,
        preserveNewlines: preserveNewlines,
        allowPromotions: false,
        allowMentions: false,
      );
      final linkInlines = tokensToInlines(innerTokens);
      final trimmedLinkInlines = trimInlineEdgeSpaces(linkInlines);
      if (trimmedLinkInlines.length == 1 &&
          trimmedLinkInlines.first is MdInlineImage) {
        final img = trimmedLinkInlines.first as MdInlineImage;
        final token = allowPromotions
            ? MdImageCandidateNode(
                src: img.src,
                widthAttr: img.widthAttr,
                alt: img.alt,
                linkUrl: href,
              )
            : MdInlineNode(
                MdInlineImage(
                  img.src,
                  widthAttr: img.widthAttr,
                  alt: img.alt,
                  linkUrl: href,
                ),
              );
        return (tokens: [token], nextIndex: closeSpan.endIndex);
      }

      final linkNode = MdLinkInline(href, linkInlines);
      final plainLabel = plainTextOfInlines(linkInlines);
      if (allowPromotions && !plainLabel.contains('\n')) {
        final candidate = maybeBuildCardCandidate(
          rawUrl: href,
          visibleLabel: plainLabel,
          inlineFallback: linkNode,
        );
        return (
          tokens: [candidate ?? MdInlineNode(linkNode)],
          nextIndex: closeSpan.endIndex,
        );
      }
      return (tokens: [MdInlineNode(linkNode)], nextIndex: closeSpan.endIndex);
    }

    final style = switch (tag) {
      'b' || 'strong' => MdFormatStyle.bold,
      'i' || 'em' => MdFormatStyle.italic,
      'u' => MdFormatStyle.underline,
      'del' || 's' || 'strike' => MdFormatStyle.strikethrough,
      _ => null,
    };
    if (style == null) return null;

    final innerTokens = parseMarkdownTokens(
      innerRaw,
      preserveNewlines: preserveNewlines,
      allowPromotions: allowPromotions,
      allowMentions: allowMentions,
    );
    final out = <MdInlineToken>[];
    _emitFormattedTokens(out, style, innerTokens);
    return (tokens: out, nextIndex: closeSpan.endIndex);
  }

  static String _unwrapSingleSpan(String raw) {
    final trimmed = raw.trim();
    final match = RegExp(
      r'^<span\b[^>]*>([\s\S]*)</span>$',
      caseSensitive: false,
    ).firstMatch(trimmed);
    if (match == null) return raw;
    return match.group(1)!;
  }

  static ({int openIndex, int endIndex})? _findMatchingCloseTag(
    String input,
    int start,
    String tag,
  ) {
    final openRe = RegExp('<$tag\\b[^>]*>', caseSensitive: false);
    final closeRe = RegExp('</$tag\\s*>', caseSensitive: false);
    var depth = 1;
    var j = start;
    while (j < input.length) {
      final nextLt = input.indexOf('<', j);
      if (nextLt == -1) return null;
      final sub = input.substring(nextLt);
      final closeMatch = closeRe.matchAsPrefix(sub);
      if (closeMatch != null) {
        depth--;
        if (depth == 0) {
          return (openIndex: nextLt, endIndex: nextLt + closeMatch.end);
        }
        j = nextLt + closeMatch.end;
        continue;
      }
      final openMatch = openRe.matchAsPrefix(sub);
      if (openMatch != null) {
        depth++;
        j = nextLt + openMatch.end;
        continue;
      }
      j = nextLt + 1;
    }
    return null;
  }

  static Map<String, String> _parseAttributes(String raw) {
    final attrs = <String, String>{};
    for (final m in _attrRegex.allMatches(raw)) {
      final key = m.group(1)!.toLowerCase();
      final val = m.group(2) ?? m.group(3) ?? m.group(4) ?? '';
      attrs[key] = HtmlPreprocessor.decodeEntities(val);
    }
    return attrs;
  }

  static int _findMatchingParen(String input, int openParenIndex) {
    var depth = 1;
    var j = openParenIndex + 1;
    while (j < input.length) {
      final c = input.codeUnitAt(j);
      if (c == 0x28) {
        depth++;
      } else if (c == 0x29) {
        depth--;
        if (depth == 0) return j;
      } else if (c == 0x0A || c == 0x0D) {
        return -1;
      }
      j++;
    }
    return -1;
  }

  static int _findDoubleDelimiterClose(String input, int start, String char) {
    if (start >= input.length || _isWhitespace(input.codeUnitAt(start))) {
      return -1;
    }
    final code = char.codeUnitAt(0);
    var j = start;
    while (j + 1 < input.length) {
      final c = input.codeUnitAt(j);
      if (c == 0x5C && j + 1 < input.length) {
        j += 2;
        continue;
      }
      if (c == 0x60) {
        final codeMatch = _tryParseInlineCode(input, j);
        if (codeMatch != null) {
          j = codeMatch.nextIndex;
          continue;
        }
      }
      if (c == code &&
          input.codeUnitAt(j + 1) == code &&
          j > start &&
          !_isWhitespace(input.codeUnitAt(j - 1))) {
        return j;
      }
      j++;
    }
    return -1;
  }

  static int _findStarBoldClose(String input, int start) {
    if (start >= input.length || _isWhitespace(input.codeUnitAt(start))) {
      return -1;
    }
    var singleOpen = false;
    var j = start;
    while (j < input.length) {
      final c = input.codeUnitAt(j);
      if (c == 0x5C && j + 1 < input.length) {
        j += 2;
        continue;
      }
      if (c == 0x60) {
        final codeMatch = _tryParseInlineCode(input, j);
        if (codeMatch != null) {
          j = codeMatch.nextIndex;
          continue;
        }
      }
      if (c == 0x2A) {
        if (j + 1 < input.length && input.codeUnitAt(j + 1) == 0x2A) {
          if (singleOpen &&
              j + 2 < input.length &&
              input.codeUnitAt(j + 2) == 0x2A &&
              !_isWhitespace(input.codeUnitAt(j - 1))) {
            return j + 1;
          }
          if (j > start && !_isWhitespace(input.codeUnitAt(j - 1))) {
            return j;
          }
          j += 2;
          continue;
        }
        if (!singleOpen &&
            j + 1 < input.length &&
            !_isWhitespace(input.codeUnitAt(j + 1))) {
          singleOpen = true;
        } else if (singleOpen &&
            j > start &&
            !_isWhitespace(input.codeUnitAt(j - 1))) {
          singleOpen = false;
        }
      }
      j++;
    }
    return -1;
  }

  static int _findStarItalicClose(String input, int start) {
    if (start >= input.length ||
        _isWhitespace(input.codeUnitAt(start)) ||
        input.codeUnitAt(start) == 0x2A) {
      return -1;
    }
    var doubleOpen = false;
    var j = start;
    while (j < input.length) {
      final c = input.codeUnitAt(j);
      if (c == 0x5C && j + 1 < input.length) {
        j += 2;
        continue;
      }
      if (c == 0x60) {
        final codeMatch = _tryParseInlineCode(input, j);
        if (codeMatch != null) {
          j = codeMatch.nextIndex;
          continue;
        }
      }
      if (c == 0x2A) {
        if (j + 1 < input.length && input.codeUnitAt(j + 1) == 0x2A) {
          if (doubleOpen &&
              j + 2 < input.length &&
              input.codeUnitAt(j + 2) == 0x2A &&
              !_isWhitespace(input.codeUnitAt(j - 1))) {
            return j + 2;
          }
          if (!doubleOpen &&
              j + 2 < input.length &&
              !_isWhitespace(input.codeUnitAt(j + 2))) {
            doubleOpen = true;
          } else if (doubleOpen &&
              j > start &&
              !_isWhitespace(input.codeUnitAt(j - 1))) {
            doubleOpen = false;
          }
          j += 2;
          continue;
        }
        if (j > start && !_isWhitespace(input.codeUnitAt(j - 1))) {
          return j;
        }
      }
      j++;
    }
    return -1;
  }

  static int _findUnderscoreBoldClose(String input, int start) {
    if (start >= input.length || _isWhitespace(input.codeUnitAt(start))) {
      return -1;
    }
    var singleOpen = false;
    var j = start;
    while (j < input.length) {
      final c = input.codeUnitAt(j);
      if (c == 0x5C && j + 1 < input.length) {
        j += 2;
        continue;
      }
      if (c == 0x60) {
        final codeMatch = _tryParseInlineCode(input, j);
        if (codeMatch != null) {
          j = codeMatch.nextIndex;
          continue;
        }
      }
      if (c == 0x5F) {
        if (j + 1 < input.length && input.codeUnitAt(j + 1) == 0x5F) {
          if (singleOpen &&
              j + 2 < input.length &&
              input.codeUnitAt(j + 2) == 0x5F &&
              !_isWhitespace(input.codeUnitAt(j - 1)) &&
              (j + 3 >= input.length ||
                  !_isWordChar(input.codeUnitAt(j + 3)))) {
            return j + 1;
          }
          if (j > start &&
              !_isWhitespace(input.codeUnitAt(j - 1)) &&
              (j + 2 >= input.length ||
                  !_isWordChar(input.codeUnitAt(j + 2)))) {
            return j;
          }
          j += 2;
          continue;
        }
        if (!singleOpen &&
            j + 1 < input.length &&
            !_isWhitespace(input.codeUnitAt(j + 1))) {
          singleOpen = true;
        } else if (singleOpen &&
            j > start &&
            !_isWhitespace(input.codeUnitAt(j - 1))) {
          singleOpen = false;
        }
      }
      j++;
    }
    return -1;
  }

  static int _findUnderscoreItalicClose(String input, int start) {
    if (start >= input.length ||
        _isWhitespace(input.codeUnitAt(start)) ||
        input.codeUnitAt(start) == 0x5F) {
      return -1;
    }
    var doubleOpen = false;
    var j = start;
    while (j < input.length) {
      final c = input.codeUnitAt(j);
      if (c == 0x5C && j + 1 < input.length) {
        j += 2;
        continue;
      }
      if (c == 0x60) {
        final codeMatch = _tryParseInlineCode(input, j);
        if (codeMatch != null) {
          j = codeMatch.nextIndex;
          continue;
        }
      }
      if (c == 0x5F) {
        if (j + 1 < input.length && input.codeUnitAt(j + 1) == 0x5F) {
          if (doubleOpen &&
              j + 2 < input.length &&
              input.codeUnitAt(j + 2) == 0x5F &&
              !_isWhitespace(input.codeUnitAt(j - 1)) &&
              (j + 3 >= input.length ||
                  !_isWordChar(input.codeUnitAt(j + 3)))) {
            return j + 2;
          }
          if (!doubleOpen &&
              j + 2 < input.length &&
              !_isWhitespace(input.codeUnitAt(j + 2))) {
            doubleOpen = true;
          } else if (doubleOpen &&
              j > start &&
              !_isWhitespace(input.codeUnitAt(j - 1))) {
            doubleOpen = false;
          }
          j += 2;
          continue;
        }
        if (j > start &&
            !_isWhitespace(input.codeUnitAt(j - 1)) &&
            (j + 1 >= input.length || !_isWordChar(input.codeUnitAt(j + 1)))) {
          return j;
        }
      }
      j++;
    }
    return -1;
  }

  static bool _isWordChar(int codeUnit) =>
      (codeUnit >= 0x30 && codeUnit <= 0x39) ||
      (codeUnit >= 0x41 && codeUnit <= 0x5A) ||
      (codeUnit >= 0x61 && codeUnit <= 0x7A) ||
      codeUnit == 0x5F;

  static bool _isWhitespace(int codeUnit) =>
      codeUnit == 0x20 ||
      codeUnit == 0x09 ||
      codeUnit == 0x0A ||
      codeUnit == 0x0D;

  static bool _isAsciiPunctuation(int codeUnit) {
    return (codeUnit >= 0x21 && codeUnit <= 0x2F) ||
        (codeUnit >= 0x3A && codeUnit <= 0x40) ||
        (codeUnit >= 0x5B && codeUnit <= 0x60) ||
        (codeUnit >= 0x7B && codeUnit <= 0x7E);
  }
}

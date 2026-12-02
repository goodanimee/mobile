import 'package:flutter/gestures.dart';
import 'package:html/dom.dart' as dom;
import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';
import '../../utils/anilist_url_parser.dart';
import '../../utils/app_navigation.dart';
import 'html_description_widgets.dart';
import 'html_inline_tokens.dart';

final RegExp _inlineTokenPattern = RegExp(
  r'\[([^\]]+)\]\(([^)\s]+)\)'
  r'|(https?:\/\/[^\s<>()]+)'
  r'|~!(.+?)!~'
  r'|\*\*(?!\s)(.+?)(?<!\s)\*\*'
  r'|(?<!\w)__(?!\s)(.+?)(?<!\s)__(?!\w)'
  r'|~~(?!\s)(.+?)(?<!\s)~~'
  r'|(?<!\*)\*(?!\s|\*)(.+?)(?<!\s|\*)\*(?!\*)'
  r'|(?<!\w)_(?!\s|_)(.+?)(?<!\s|_)_(?!\w)',
);

final RegExp _trailingUrlPunctuation = RegExp(r'[.,;:!?]+$');

/// Converts inline DOM nodes and AniList Markdown tokens into Flutter [InlineSpan]s.
class HtmlSpanBuilder {
  final List<TapGestureRecognizer> _recognizers = [];

  /// Disposes all active gesture recognizers created by previous builds.
  void clear() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();
  }

  /// Releases all gesture recognizers held by this builder.
  void dispose() => clear();

  TapGestureRecognizer _createLinkRecognizer(BuildContext context, String url) {
    final tapRecognizer = TapGestureRecognizer()
      ..onTap = () async {
        await AppNavigation.handleLinkTap(context, url);
      };
    _recognizers.add(tapRecognizer);
    return tapRecognizer;
  }

  InlineSpan _maybeWrapAnilistCandidate({
    required String rawUrl,
    required String? visibleLabel,
    required InlineSpan inlineFallback,
    required bool allowBlockCards,
  }) {
    if (!allowBlockCards) return inlineFallback;
    final target = AnilistUrlParser.parse(rawUrl, allowRelative: true);
    if (target == null) return inlineFallback;

    final trimmedLabel = visibleLabel?.trim();
    final isUrlLabel =
        trimmedLabel == null ||
        trimmedLabel.isEmpty ||
        trimmedLabel == rawUrl.trim() ||
        AnilistUrlParser.parse(trimmedLabel) != null;

    return WidgetSpan(
      child: HtmlAnilistLinkCandidateMarker(
        HtmlCardLinkCandidate(
          target: target,
          rawUrl: rawUrl.trim(),
          fallbackLabel: isUrlLabel ? null : trimmedLabel,
          isUrlLabel: isUrlLabel,
          inlineFallback: inlineFallback,
        ),
      ),
    );
  }

  /// Parses inline Markdown/URL tokens in [text] into styled [InlineSpan]s.
  InlineSpan buildRichTextSpans(
    BuildContext context,
    String text,
    TextStyle style, {
    GestureRecognizer? recognizer,
    bool allowBlockCards = true,
  }) {
    if (text.isEmpty || !_inlineTokenPattern.hasMatch(text)) {
      return TextSpan(text: text, style: style, recognizer: recognizer);
    }

    final spans = <InlineSpan>[];
    var lastEnd = 0;

    for (final match in _inlineTokenPattern.allMatches(text)) {
      if (match.start > lastEnd) {
        spans.add(
          TextSpan(
            text: text.substring(lastEnd, match.start),
            style: style,
            recognizer: recognizer,
          ),
        );
      }

      final mdLabel = match.group(1);
      final mdUrl = match.group(2);
      final bareUrl = match.group(3);
      final spoilerText = match.group(4);
      final boldText = match.group(5) ?? match.group(6);
      final strikeText = match.group(7);
      final italicText = match.group(8) ?? match.group(9);

      if (mdLabel != null && mdUrl != null) {
        final linkRecognizer =
            recognizer ?? _createLinkRecognizer(context, mdUrl);
        final inlineSpan = buildRichTextSpans(
          context,
          mdLabel,
          style.copyWith(color: borderColor),
          recognizer: linkRecognizer,
          allowBlockCards: false,
        );
        spans.add(
          _maybeWrapAnilistCandidate(
            rawUrl: mdUrl,
            visibleLabel: mdLabel,
            inlineFallback: inlineSpan,
            allowBlockCards:
                allowBlockCards &&
                recognizer == null &&
                !mdLabel.contains('\n'),
          ),
        );
      } else if (bareUrl != null) {
        var cleanUrl = bareUrl;
        var trailing = '';
        final punctMatch = _trailingUrlPunctuation.firstMatch(cleanUrl);
        if (punctMatch != null) {
          trailing = punctMatch.group(0)!;
          cleanUrl = cleanUrl.substring(0, punctMatch.start);
        }
        final linkRecognizer =
            recognizer ?? _createLinkRecognizer(context, cleanUrl);
        final inlineSpan = TextSpan(
          text: cleanUrl,
          style: style.copyWith(color: borderColor),
          recognizer: linkRecognizer,
        );
        spans.add(
          _maybeWrapAnilistCandidate(
            rawUrl: cleanUrl,
            visibleLabel: null,
            inlineFallback: inlineSpan,
            allowBlockCards: allowBlockCards && recognizer == null,
          ),
        );
        if (trailing.isNotEmpty) {
          spans.add(
            TextSpan(text: trailing, style: style, recognizer: recognizer),
          );
        }
      } else if (spoilerText != null) {
        final spoilerStyle = style.copyWith(fontSize: fontLarge(context));
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: HtmlInlineSpoiler(
              childrenSpans: [
                buildRichTextSpans(
                  context,
                  spoilerText.trim(),
                  spoilerStyle,
                  recognizer: recognizer,
                  allowBlockCards: false,
                ),
              ],
              style: style,
              revealedStyle: spoilerStyle,
            ),
          ),
        );
      } else if (boldText != null) {
        spans.add(
          buildRichTextSpans(
            context,
            boldText,
            style.copyWith(fontWeight: FontWeight.bold),
            recognizer: recognizer,
            allowBlockCards: allowBlockCards,
          ),
        );
      } else if (strikeText != null) {
        spans.add(
          buildRichTextSpans(
            context,
            strikeText,
            style.copyWith(decoration: TextDecoration.lineThrough),
            recognizer: recognizer,
            allowBlockCards: allowBlockCards,
          ),
        );
      } else if (italicText != null) {
        spans.add(
          buildRichTextSpans(
            context,
            italicText,
            style.copyWith(fontStyle: FontStyle.italic),
            recognizer: recognizer,
            allowBlockCards: allowBlockCards,
          ),
        );
      }

      lastEnd = match.end;
    }

    if (lastEnd < text.length) {
      spans.add(
        TextSpan(
          text: text.substring(lastEnd),
          style: style,
          recognizer: recognizer,
        ),
      );
    }

    return TextSpan(children: spans, style: style);
  }

  /// Recursively builds an [InlineSpan] tree for a DOM [node].
  InlineSpan buildInlineSpan(
    BuildContext context,
    dom.Node node,
    TextStyle parentStyle, {
    GestureRecognizer? recognizer,
    String? activeLinkUrl,
    bool preserveNewlines = false,
    bool preserveWhitespace = false,
    bool allowBlockCards = true,
  }) {
    if (node.nodeType == dom.Node.TEXT_NODE) {
      final text = processHtmlTextNode(
        node,
        preserveNewlines: preserveNewlines,
        preserveWhitespace: preserveWhitespace,
      );
      return buildRichTextSpans(
        context,
        text,
        parentStyle,
        recognizer: recognizer,
        allowBlockCards: allowBlockCards,
      );
    }

    if (node.nodeType == dom.Node.ELEMENT_NODE && node is dom.Element) {
      if (node.localName == 'br') {
        return const TextSpan(text: '\n');
      }

      if (node.localName == 'img') {
        final src = node.attributes['src'];
        if (src == null || src.isEmpty) return const TextSpan();
        return WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: HtmlImageEmbed(
              src: src,
              widthAttr: node.attributes['width'],
              linkUrl: activeLinkUrl,
            ),
          ),
        );
      }

      var currentStyle = parentStyle;
      if (node.localName == 'b' || node.localName == 'strong') {
        currentStyle = currentStyle.copyWith(fontWeight: FontWeight.bold);
      } else if (node.localName == 'i' || node.localName == 'em') {
        currentStyle = currentStyle.copyWith(fontStyle: FontStyle.italic);
      } else if (node.localName == 'del' ||
          node.localName == 's' ||
          node.localName == 'strike') {
        currentStyle = currentStyle.copyWith(
          decoration: TextDecoration.lineThrough,
        );
      } else if (node.localName == 'u') {
        currentStyle = currentStyle.copyWith(
          decoration: TextDecoration.underline,
        );
      } else if (node.localName == 'code') {
        currentStyle = currentStyle.copyWith(
          fontFamily: 'monospace',
          backgroundColor: hoverBgColor,
          color: textPrimary,
        );
      }

      var currentRecognizer = recognizer;
      var nextLinkUrl = activeLinkUrl;
      String? anchorHref;
      if (node.localName == 'a') {
        final href = node.attributes['href'];
        if (href != null && href.isNotEmpty) {
          anchorHref = href;
          currentRecognizer = _createLinkRecognizer(context, href);
          currentStyle = currentStyle.copyWith(color: borderColor);
          nextLinkUrl = href;
        }
      }

      if (node.localName == 'span' &&
          node.classes.contains('markdown_spoiler')) {
        trimHtmlDomWhitespace(node);
        final spoilerStyle = currentStyle.copyWith(
          fontSize: fontLarge(context),
        );
        final childrenSpans = node.nodes
            .map(
              (child) => buildInlineSpan(
                context,
                child,
                spoilerStyle,
                recognizer: currentRecognizer,
                activeLinkUrl: nextLinkUrl,
                preserveNewlines: preserveNewlines,
                preserveWhitespace: preserveWhitespace,
                allowBlockCards: false,
              ),
            )
            .toList();

        return WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: HtmlInlineSpoiler(
            childrenSpans: childrenSpans,
            style: currentStyle,
            revealedStyle: spoilerStyle,
          ),
        );
      }

      final childrenSpans = node.nodes
          .map(
            (child) => buildInlineSpan(
              context,
              child,
              currentStyle,
              recognizer: currentRecognizer,
              activeLinkUrl: nextLinkUrl,
              preserveNewlines: preserveNewlines,
              preserveWhitespace: preserveWhitespace,
              allowBlockCards: allowBlockCards,
            ),
          )
          .toList();
      final textSpan = TextSpan(
        children: childrenSpans,
        style: currentStyle,
        recognizer: currentRecognizer,
      );

      if (anchorHref != null) {
        final hasEmbeddedMedia = node.querySelector('img, video') != null;
        final hasLineBreak =
            node.querySelector('br') != null || node.text.trim().contains('\n');
        if (!hasEmbeddedMedia && !hasLineBreak) {
          return _maybeWrapAnilistCandidate(
            rawUrl: anchorHref,
            visibleLabel: node.text,
            inlineFallback: textSpan,
            allowBlockCards: allowBlockCards && recognizer == null,
          );
        }
      }

      return textSpan;
    }

    return const TextSpan();
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/utils/anilist_url_parser.dart';
import 'package:goodanime/utils/markdown/markdown.dart';

void main() {
  group('HtmlPreprocessor', () {
    test('unpacks accidental code blocks with invalid language chars', () {
      const input =
          '<pre><code class="language-**Fall 2023**">'
          '&lt;span class=&#039;markdown_spoiler&#039;&gt;&lt;span&gt;hidden&lt;/span&gt;&lt;/span&gt;'
          '</code></pre>';
      final unpacked = HtmlPreprocessor.unpackAccidentalCodeBlocks(input);
      expect(unpacked.contains('<pre'), isFalse);
      expect(unpacked.contains('**Fall 2023**'), isTrue);
      expect(
        unpacked.contains(
          "<span class='markdown_spoiler'><span>hidden</span></span>",
        ),
        isTrue,
      );
    });

    test('unpacks unlabelled pre/code when AniList HTML markup is inside', () {
      const input = '<pre><code>&lt;center&gt;hi&lt;/center&gt;</code></pre>';
      final unpacked = HtmlPreprocessor.unpackAccidentalCodeBlocks(input);
      expect(unpacked, equals('<center>hi</center>'));
    });

    test('preserves legitimate language and plain pre/code blocks', () {
      const dartCode =
          '<pre><code class="language-dart">print(1);</code></pre>';
      const plainCode = '<pre><code>git status</code></pre>';
      expect(HtmlPreprocessor.unpackAccidentalCodeBlocks(dartCode), dartCode);
      expect(HtmlPreprocessor.unpackAccidentalCodeBlocks(plainCode), plainCode);
    });

    test('decodes named, decimal, and hex entities in a single pass', () {
      const input =
          '&amp;lt; &lt;&gt;&quot;&#039;&apos;&nbsp;&lpar;&rpar;&excl;&tilde;&ndash;&mdash;&hellip; &#129300; &#x1f914;';
      expect(
        HtmlPreprocessor.decodeEntities(input),
        equals("&lt; <>\"''\u00A0()!~\u2013\u2014\u2026 \u{1F914} \u{1F914}"),
      );
    });

    test('upgrades http image URLs case-insensitively', () {
      expect(
        HtmlPreprocessor.upgradeImageUrl('http://example.com/a.png'),
        equals('https://example.com/a.png'),
      );
      expect(
        HtmlPreprocessor.upgradeImageUrl('HTTP://example.com/a.png'),
        equals('https://example.com/a.png'),
      );
      expect(
        HtmlPreprocessor.upgradeImageUrl('https://example.com/a.png'),
        equals('https://example.com/a.png'),
      );
    });
  });

  group('BlockParser.parseHtml', () {
    test(
      'parses inline formatting, nested HTML code quirk, and colored anchor',
      () {
        final doc = BlockParser.parseHtml(
          '<p><b>b</b> <i>i</i> <u>u</u> <del>s</del> '
          '<code><b>nested</b> *literal*</code> <a>colored</a></p>',
        );
        expect(
          doc.blocks,
          equals([
            const MdParagraphBlock([
              MdFormattedInline(MdFormatStyle.bold, [MdTextInline('b')]),
              MdTextInline(' '),
              MdFormattedInline(MdFormatStyle.italic, [MdTextInline('i')]),
              MdTextInline(' '),
              MdFormattedInline(MdFormatStyle.underline, [MdTextInline('u')]),
              MdTextInline(' '),
              MdFormattedInline(MdFormatStyle.strikethrough, [
                MdTextInline('s'),
              ]),
              MdTextInline(' '),
              MdFormattedInline(MdFormatStyle.code, [
                MdFormattedInline(MdFormatStyle.bold, [MdTextInline('nested')]),
                MdTextInline(' *literal*'),
              ]),
              MdTextInline(' '),
              MdFormattedInline(MdFormatStyle.colored, [
                MdTextInline('colored'),
              ]),
            ]),
          ]),
        );
      },
    );

    test('keeps HTML @mentions inline while promoting entity links', () {
      final doc = BlockParser.parseHtml(
        '<p><a href="https://anilist.co/user/foo">@foo</a></p>'
        '<p><a href="https://anilist.co/anime/1">https://anilist.co/anime/1</a></p>'
        '<p><a href="https://anilist.co/manga/2">Manga Title</a></p>',
      );
      expect(
        doc.blocks,
        equals([
          const MdParagraphBlock([
            MdLinkInline('https://anilist.co/user/foo', [MdTextInline('@foo')]),
          ]),
          const MdAnilistCardBlock(
            AnilistRouteTarget(type: AnilistEntityType.anime, id: 1),
            'https://anilist.co/anime/1',
          ),
          const MdAnilistCardBlock(
            AnilistRouteTarget(type: AnilistEntityType.manga, id: 2),
            'https://anilist.co/manga/2',
            fallbackLabel: 'Manga Title',
          ),
        ]),
      );
    });

    test(
      'parses HTML images, linked images, image groups, youtube, and video',
      () {
        final doc = BlockParser.parseHtml(
          '<p><img src="http://a.com/1.png" width="150" alt="one"> '
          '<a href="https://example.com"><img src="http://a.com/2.png"></a></p>'
          '<div class="youtube" id="abc123"></div>'
          '<video><source src="https://a.com/v.webm"></video>',
        );
        expect(
          doc.blocks,
          equals([
            const MdImageGroupBlock([
              MdImageBlock('https://a.com/1.png', widthAttr: '150', alt: 'one'),
              MdImageBlock(
                'https://a.com/2.png',
                linkUrl: 'https://example.com',
              ),
            ]),
            const MdYoutubeBlock('abc123'),
            const MdVideoBlock('https://a.com/v.webm'),
          ]),
        );
      },
    );

    test(
      'parses center, align attributes, lists with start, quotes, hr, and pre',
      () {
        final doc = BlockParser.parseHtml(
          '<center>centered</center>'
          '<p align="right">right</p>'
          '<div align="justify">justify</div>'
          '<ol start="6"><li>six<ul><li>nested</li></ul></li></ol>'
          '<blockquote><p>quoted</p></blockquote>'
          '<hr>'
          '<pre><code class="language-dart">\nfinal a = 1;\n</code></pre>',
        );
        expect(
          doc.blocks,
          equals([
            const MdAlignBlock(MdTextAlign.center, [
              MdParagraphBlock([MdTextInline('centered')]),
            ]),
            const MdAlignBlock(MdTextAlign.right, [
              MdParagraphBlock([MdTextInline('right')]),
            ]),
            const MdAlignBlock(MdTextAlign.justify, [
              MdParagraphBlock([MdTextInline('justify')]),
            ]),
            const MdListBlock(true, start: 6, [
              MdListItem([
                MdParagraphBlock([MdTextInline('six')]),
                MdListBlock(false, [
                  MdListItem([
                    MdParagraphBlock([MdTextInline('nested')]),
                  ]),
                ]),
              ]),
            ]),
            const MdBlockquoteBlock([
              MdParagraphBlock([MdTextInline('quoted')]),
            ]),
            const MdThematicBreakBlock(),
            const MdCodeBlock('final a = 1;', language: 'dart'),
          ]),
        );
      },
    );

    test(
      'respects preserveNewlines option for HTML text nodes and br tags',
      () {
        final collapsed = BlockParser.parseHtml('<p>a\nb<br>c</p>');
        final preserved = BlockParser.parseHtml(
          '<p>a\nb<br>c</p>',
          preserveNewlines: true,
        );
        expect(
          collapsed.blocks,
          equals([
            const MdParagraphBlock([
              MdTextInline('a b'),
              MdLineBreakInline(),
              MdTextInline('c'),
            ]),
          ]),
        );
        expect(
          preserved.blocks,
          equals([
            const MdParagraphBlock([
              MdTextInline('a'),
              MdLineBreakInline(),
              MdTextInline('b'),
              MdLineBreakInline(),
              MdTextInline('c'),
            ]),
          ]),
        );
      },
    );
  });
}

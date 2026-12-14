import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/utils/anilist_url_parser.dart';
import 'package:goodanime/utils/markdown/markdown.dart';

void main() {
  group('Inline Markdown formatting and escaping', () {
    test('parses bold, italic, underline, strikethrough, and combinables', () {
      final doc = BlockParser.parseMarkdown(
        '**bold** __bold2__ *italic* _italic2_ ~~strike~~ ~~**hello** _world_~~ _**both**_ ***triple*** <u>under</u> <a>colored</a>',
      );
      expect(doc.blocks, hasLength(1));
      final para = doc.blocks.first as MdParagraphBlock;
      expect(
        para.inlines,
        equals([
          const MdFormattedInline(MdFormatStyle.bold, [MdTextInline('bold')]),
          const MdTextInline(' '),
          const MdFormattedInline(MdFormatStyle.bold, [MdTextInline('bold2')]),
          const MdTextInline(' '),
          const MdFormattedInline(MdFormatStyle.italic, [
            MdTextInline('italic'),
          ]),
          const MdTextInline(' '),
          const MdFormattedInline(MdFormatStyle.italic, [
            MdTextInline('italic2'),
          ]),
          const MdTextInline(' '),
          const MdFormattedInline(MdFormatStyle.strikethrough, [
            MdTextInline('strike'),
          ]),
          const MdTextInline(' '),
          const MdFormattedInline(MdFormatStyle.strikethrough, [
            MdFormattedInline(MdFormatStyle.bold, [MdTextInline('hello')]),
            MdTextInline(' '),
            MdFormattedInline(MdFormatStyle.italic, [MdTextInline('world')]),
          ]),
          const MdTextInline(' '),
          const MdFormattedInline(MdFormatStyle.italic, [
            MdFormattedInline(MdFormatStyle.bold, [MdTextInline('both')]),
          ]),
          const MdTextInline(' '),
          const MdFormattedInline(MdFormatStyle.bold, [
            MdFormattedInline(MdFormatStyle.italic, [MdTextInline('triple')]),
          ]),
          const MdTextInline(' '),
          const MdFormattedInline(MdFormatStyle.underline, [
            MdTextInline('under'),
          ]),
          const MdTextInline(' '),
          const MdFormattedInline(MdFormatStyle.colored, [
            MdTextInline('colored'),
          ]),
        ]),
      );
    });

    test('guards underscores inside words and filenames', () {
      final doc = BlockParser.parseMarkdown(
        'my_var_name and a_b_c.png and _real_italic_',
      );
      final para = doc.blocks.first as MdParagraphBlock;
      expect(
        para.inlines,
        equals([
          const MdTextInline('my_var_name and a_b_c.png and '),
          const MdFormattedInline(MdFormatStyle.italic, [
            MdTextInline('real_italic'),
          ]),
        ]),
      );
    });

    test('parses single and double backtick inline code', () {
      final doc = BlockParser.parseMarkdown(
        'Use ``code with `tick` inside`` and `simple *not italic*`',
      );
      final para = doc.blocks.first as MdParagraphBlock;
      expect(
        para.inlines,
        equals([
          const MdTextInline('Use '),
          const MdFormattedInline(MdFormatStyle.code, [
            MdTextInline('code with `tick` inside'),
          ]),
          const MdTextInline(' and '),
          const MdFormattedInline(MdFormatStyle.code, [
            MdTextInline('simple *not italic*'),
          ]),
        ]),
      );
    });

    test('supports backslash escapes', () {
      final doc = BlockParser.parseMarkdown(
        r'\*not italic\* \_not\_ \~~not~~ \\ \[a\]\(b\) \<x\> \! \#',
      );
      final para = doc.blocks.first as MdParagraphBlock;
      expect(
        para.inlines,
        equals([
          const MdTextInline(r'*not italic* _not_ ~~not~~ \ [a](b) <x> ! #'),
        ]),
      );
    });

    test('converts single newlines to MdLineBreakInline when preserved', () {
      final doc = BlockParser.parseMarkdown('line 1\nline 2');
      final para = doc.blocks.first as MdParagraphBlock;
      expect(
        para.inlines,
        equals([
          const MdTextInline('line 1'),
          const MdLineBreakInline(),
          const MdTextInline('line 2'),
        ]),
      );
    });
  });

  group('Links, autolinks, mentions, and entity cards', () {
    test('parses markdown links, angle autolinks, and balanced bare URLs', () {
      final doc = BlockParser.parseMarkdown(
        '[Wiki](https://en.wikipedia.org/wiki/Saber_(Fate/stay_night)) <https://example.com> https://example.com/a_(b).',
      );
      final para = doc.blocks.first as MdParagraphBlock;
      expect(
        para.inlines,
        equals([
          const MdLinkInline(
            'https://en.wikipedia.org/wiki/Saber_(Fate/stay_night)',
            [MdTextInline('Wiki')],
          ),
          const MdTextInline(' '),
          const MdLinkInline('https://example.com', [
            MdTextInline('https://example.com'),
          ]),
          const MdTextInline(' '),
          const MdLinkInline('https://example.com/a_(b)', [
            MdTextInline('https://example.com/a_(b)'),
          ]),
          const MdTextInline('.'),
        ]),
      );
    });

    test('keeps @mentions inline even when alone on a line', () {
      final doc = BlockParser.parseMarkdown('@AniUser\nHello @Friend!');
      expect(doc.blocks, hasLength(1));
      final para = doc.blocks.first as MdParagraphBlock;
      expect(
        para.inlines,
        equals([
          const MdLinkInline('https://anilist.co/user/AniUser/', [
            MdTextInline('@AniUser'),
          ]),
          const MdLineBreakInline(),
          const MdTextInline('Hello '),
          const MdLinkInline('https://anilist.co/user/Friend/', [
            MdTextInline('@Friend'),
          ]),
          const MdTextInline('!'),
        ]),
      );
    });

    test('promotes bare and standalone AniList entity links', () {
      final doc = BlockParser.parseMarkdown(
        'Watch https://anilist.co/anime/154587 today\n'
        '[Frieren](https://anilist.co/anime/154587)\n'
        'I love [Frieren](https://anilist.co/anime/154587) a lot\n'
        'https://anilist.co/activity/999',
      );
      expect(
        doc.blocks,
        equals([
          const MdParagraphBlock([MdTextInline('Watch')]),
          const MdAnilistCardBlock(
            AnilistRouteTarget(type: AnilistEntityType.anime, id: 154587),
            'https://anilist.co/anime/154587',
          ),
          const MdParagraphBlock([MdTextInline('today')]),
          const MdAnilistCardBlock(
            AnilistRouteTarget(type: AnilistEntityType.anime, id: 154587),
            'https://anilist.co/anime/154587',
            fallbackLabel: 'Frieren',
          ),
          const MdParagraphBlock([
            MdTextInline('I love '),
            MdLinkInline('https://anilist.co/anime/154587', [
              MdTextInline('Frieren'),
            ]),
            MdTextInline(' a lot'),
            MdLineBreakInline(),
            MdLinkInline('https://anilist.co/activity/999', [
              MdTextInline('https://anilist.co/activity/999'),
            ]),
          ]),
        ]),
      );
    });
  });

  group('Images and media embeds', () {
    test('parses image variants, upgrades http, and groups adjacent images', () {
      final doc = BlockParser.parseMarkdown(
        'img150(http://a.com/1.png) [ img50%(http://a.com/2.png) ](https://target.com)\n'
        '[![alt](http://a.com/3.png)](https://target2.com)',
      );
      expect(
        doc.blocks,
        equals([
          const MdImageGroupBlock([
            MdImageBlock('https://a.com/1.png', widthAttr: '150'),
            MdImageBlock(
              'https://a.com/2.png',
              widthAttr: '50%',
              linkUrl: 'https://target.com',
            ),
            MdImageBlock(
              'https://a.com/3.png',
              alt: 'alt',
              linkUrl: 'https://target2.com',
            ),
          ]),
        ]),
      );
    });

    test('parses youtube and webm embeds', () {
      final doc = BlockParser.parseMarkdown(
        'youtube(dQw4w9WgXcQ)\nwebm(https://files.catbox.moe/test.webm)',
      );
      expect(
        doc.blocks,
        equals([
          const MdYoutubeBlock('dQw4w9WgXcQ'),
          const MdVideoBlock('https://files.catbox.moe/test.webm'),
        ]),
      );
    });
  });

  group('Block elements', () {
    test('parses alignment blocks with ~~~ and HTML align tags', () {
      final doc = BlockParser.parseMarkdown(
        '~~~single~~~\n\n~~~\nline 1\nline 2\n~~~\n\n'
        '<p align="right">right</p>\n<div align="justify">just</div>',
      );
      expect(
        doc.blocks,
        equals([
          const MdAlignBlock(MdTextAlign.center, [
            MdParagraphBlock([MdTextInline('single')]),
          ]),
          const MdAlignBlock(MdTextAlign.center, [
            MdParagraphBlock([
              MdTextInline('line 1'),
              MdLineBreakInline(),
              MdTextInline('line 2'),
            ]),
          ]),
          const MdAlignBlock(MdTextAlign.right, [
            MdParagraphBlock([MdTextInline('right')]),
          ]),
          const MdAlignBlock(MdTextAlign.justify, [
            MdParagraphBlock([MdTextInline('just')]),
          ]),
        ]),
      );
    });

    test('parses ATX headings, Setext headings, and horizontal rules', () {
      final doc = BlockParser.parseMarkdown(
        '# H1\n###### H6\n\nSetext One\n==\n\nSetext Two\n--\n\n---\n***\n- - -',
      );
      expect(
        doc.blocks,
        equals([
          const MdHeadingBlock(1, [MdTextInline('H1')]),
          const MdHeadingBlock(6, [MdTextInline('H6')]),
          const MdHeadingBlock(1, [MdTextInline('Setext One')]),
          const MdHeadingBlock(2, [MdTextInline('Setext Two')]),
          const MdThematicBreakBlock(),
          const MdThematicBreakBlock(),
          const MdThematicBreakBlock(),
        ]),
      );
    });

    test('parses nested mixed lists and custom ordered start', () {
      final doc = BlockParser.parseMarkdown(
        '- top 1\n'
        '  1. sub ordered\n'
        '  * sub unordered\n'
        '+ top 2\n\n'
        '6. sixth\n'
        '7. seventh',
      );
      expect(
        doc.blocks,
        equals([
          const MdListBlock(false, [
            MdListItem([
              MdParagraphBlock([MdTextInline('top 1')]),
              MdListBlock(true, [
                MdListItem([
                  MdParagraphBlock([MdTextInline('sub ordered')]),
                ]),
              ]),
              MdListBlock(false, [
                MdListItem([
                  MdParagraphBlock([MdTextInline('sub unordered')]),
                ]),
              ]),
            ]),
            MdListItem([
              MdParagraphBlock([MdTextInline('top 2')]),
            ]),
          ]),
          const MdListBlock(true, start: 6, [
            MdListItem([
              MdParagraphBlock([MdTextInline('sixth')]),
            ]),
            MdListItem([
              MdParagraphBlock([MdTextInline('seventh')]),
            ]),
          ]),
        ]),
      );
    });

    test('parses nested blockquotes and fenced or indented code blocks', () {
      final doc = BlockParser.parseMarkdown(
        '> outer\n>> inner\n\n```dart\nfinal x = 1;\n```\n\n    indented\n    code',
      );
      expect(
        doc.blocks,
        equals([
          const MdBlockquoteBlock([
            MdParagraphBlock([MdTextInline('outer')]),
            MdBlockquoteBlock([
              MdParagraphBlock([MdTextInline('inner')]),
            ]),
          ]),
          const MdCodeBlock('final x = 1;', language: 'dart'),
          const MdCodeBlock('indented\ncode'),
        ]),
      );
    });
  });

  group('Real-world AniList Markdown edge cases', () {
    test(
      'parses multiline inline-delimited ~~~ blocks and ignores unclosed ~~~',
      () {
        final doc = BlockParser.parseMarkdown(
          '~~~based off personal enjoyment\n'
          '100 - absolutely my favorites\n'
          '<=50 Absolutely horrible. ~~~\n\n'
          '~~~ ~!img600(https://example.com/a.png)\n'
          '!~ ~~~\n\n'
          '~~~unclosed\n\n'
          'Next paragraph',
        );
        expect(
          doc.blocks,
          equals([
            const MdAlignBlock(MdTextAlign.center, [
              MdParagraphBlock([
                MdTextInline('based off personal enjoyment'),
                MdLineBreakInline(),
                MdTextInline('100 - absolutely my favorites'),
                MdLineBreakInline(),
                MdTextInline('<=50 Absolutely horrible.'),
              ]),
            ]),
            const MdAlignBlock(MdTextAlign.center, [
              MdSpoilerBlock([
                MdImageBlock('https://example.com/a.png', widthAttr: '600'),
              ]),
            ]),
            const MdParagraphBlock([MdTextInline('~~~unclosed')]),
            const MdParagraphBlock([MdTextInline('Next paragraph')]),
          ]),
        );
      },
    );

    test('centers ATX headings wrapped in ~~~...~~~', () {
      final doc = BlockParser.parseMarkdown('# ~~~**Year End Review**~~~');
      expect(
        doc.blocks,
        equals([
          const MdAlignBlock(MdTextAlign.center, [
            MdHeadingBlock(1, [
              MdFormattedInline(MdFormatStyle.bold, [
                MdTextInline('Year End Review'),
              ]),
            ]),
          ]),
        ]),
      );
    });

    test(
      'supports no-space ATX headings with delimiters and triple emphasis, while ignoring hashtags',
      () {
        final doc = BlockParser.parseMarkdown(
          '>#####___This review is spoiler-free.___\n\n'
          '#####*(Note: spoiler-free)*\n\n'
          '***bold and italic*** ___snake_inside___ ~~***strike both***~~\n\n'
          '#1 and #anime',
        );
        expect(
          doc.blocks,
          equals([
            const MdBlockquoteBlock([
              MdHeadingBlock(5, [
                MdFormattedInline(MdFormatStyle.bold, [
                  MdFormattedInline(MdFormatStyle.italic, [
                    MdTextInline('This review is spoiler-free.'),
                  ]),
                ]),
              ]),
            ]),
            const MdHeadingBlock(5, [
              MdFormattedInline(MdFormatStyle.italic, [
                MdTextInline('(Note: spoiler-free)'),
              ]),
            ]),
            const MdParagraphBlock([
              MdFormattedInline(MdFormatStyle.bold, [
                MdFormattedInline(MdFormatStyle.italic, [
                  MdTextInline('bold and italic'),
                ]),
              ]),
              MdTextInline(' '),
              MdFormattedInline(MdFormatStyle.bold, [
                MdFormattedInline(MdFormatStyle.italic, [
                  MdTextInline('snake_inside'),
                ]),
              ]),
              MdTextInline(' '),
              MdFormattedInline(MdFormatStyle.strikethrough, [
                MdFormattedInline(MdFormatStyle.bold, [
                  MdFormattedInline(MdFormatStyle.italic, [
                    MdTextInline('strike both'),
                  ]),
                ]),
              ]),
            ]),
            const MdParagraphBlock([MdTextInline('#1 and #anime')]),
          ]),
        );
      },
    );

    test(
      'parses same-line <hr>, mixed HTML blocks, and media/spoiler HTML in Markdown mode',
      () {
        final doc = BlockParser.parseMarkdown(
          '<hr><p align="justify">Have you ever...</p>\n'
          '~~~<p align="justify"><h1>**Title**</h1></p>~~~\n'
          '<div class="youtube" id="xyz"></div>\n'
          '<video src="https://example.com/v.webm"></video>\n'
          '<span class="markdown_spoiler"><span>https://anilist.co/anime/1</span></span>\n'
          '<div class="markdown_spoiler">div spoiler</div>\n'
          '<div rel="spoiler">rel spoiler</div>',
        );
        expect(
          doc.blocks,
          equals([
            const MdThematicBreakBlock(),
            const MdAlignBlock(MdTextAlign.justify, [
              MdParagraphBlock([MdTextInline('Have you ever...')]),
            ]),
            const MdAlignBlock(MdTextAlign.center, [
              MdAlignBlock(MdTextAlign.justify, [
                MdHeadingBlock(1, [
                  MdFormattedInline(MdFormatStyle.bold, [
                    MdTextInline('Title'),
                  ]),
                ]),
              ]),
            ]),
            const MdYoutubeBlock('xyz'),
            const MdVideoBlock('https://example.com/v.webm'),
            const MdSpoilerBlock([
              MdAnilistCardBlock(
                AnilistRouteTarget(type: AnilistEntityType.anime, id: 1),
                'https://anilist.co/anime/1',
              ),
            ]),
            const MdSpoilerBlock([
              MdParagraphBlock([MdTextInline('div spoiler')]),
            ]),
            const MdSpoilerBlock([
              MdParagraphBlock([MdTextInline('rel spoiler')]),
            ]),
          ]),
        );
      },
    );

    test('deduplicates newline + <br> combinations in Markdown paragraphs', () {
      final d1 = BlockParser.parseMarkdown(
        'Summary text.\n<br><br>\n(Source: Crunchyroll)',
      );
      expect(
        d1.blocks,
        equals([
          const MdParagraphBlock([
            MdTextInline('Summary text.'),
            MdLineBreakInline(),
            MdLineBreakInline(),
            MdTextInline('(Source: Crunchyroll)'),
          ]),
        ]),
      );

      final d2 = BlockParser.parseMarkdown('Line 1<br>Line 2');
      expect(
        d2.blocks,
        equals([
          const MdParagraphBlock([
            MdTextInline('Line 1'),
            MdLineBreakInline(),
            MdTextInline('Line 2'),
          ]),
        ]),
      );

      final d3 = BlockParser.parseMarkdown('Line 1<br><br>Line 2');
      expect(
        d3.blocks,
        equals([
          const MdParagraphBlock([
            MdTextInline('Line 1'),
            MdLineBreakInline(),
            MdLineBreakInline(),
            MdTextInline('Line 2'),
          ]),
        ]),
      );
    });

    test('recovers mistyped crossing ~~~ and ~!...!~ delimiters', () {
      final doc = BlockParser.parseMarkdown(
        '~~~ ~!img600(https://example.com/a.png)~~~!~',
      );
      expect(
        doc.blocks,
        equals([
          const MdAlignBlock(MdTextAlign.center, [
            MdSpoilerBlock([
              MdImageBlock('https://example.com/a.png', widthAttr: '600'),
            ]),
          ]),
        ]),
      );
    });
  });
}

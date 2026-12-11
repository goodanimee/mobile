import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/utils/anilist_url_parser.dart';
import 'package:goodanime/utils/markdown/markdown.dart';

void main() {
  group('Spoiler promotion and arbitrary nesting', () {
    test('keeps pure single-line spoilers as MdInlineSpoiler', () {
      final mdDoc = BlockParser.parseMarkdown('This is ~!secret!~ text');
      expect(
        mdDoc.blocks,
        equals([
          const MdParagraphBlock([
            MdTextInline('This is '),
            MdInlineSpoiler([MdTextInline('secret')]),
            MdTextInline(' text'),
          ]),
        ]),
      );

      final htmlDoc = BlockParser.parseHtml(
        '<p>This is <span class="markdown_spoiler"><span>secret</span></span> text</p>',
      );
      expect(htmlDoc.blocks, equals(mdDoc.blocks));
    });

    test('keeps @mention inside spoiler as MdInlineSpoiler', () {
      final doc = BlockParser.parseMarkdown('Hello ~!@user1!~');
      expect(
        doc.blocks,
        equals([
          const MdParagraphBlock([
            MdTextInline('Hello '),
            MdInlineSpoiler([
              MdLinkInline('https://anilist.co/user/user1/', [
                MdTextInline('@user1'),
              ]),
            ]),
          ]),
        ]),
      );
    });

    test(
      'splits mid-sentence spoiler containing entity card in Markdown and HTML',
      () {
        const card = MdAnilistCardBlock(
          AnilistRouteTarget(type: AnilistEntityType.anime, id: 154587),
          'https://anilist.co/anime/154587',
        );
        final expected = [
          const MdParagraphBlock([MdTextInline('Loved')]),
          const MdSpoilerBlock([card]),
          const MdParagraphBlock([MdTextInline('so much')]),
        ];

        final mdDoc = BlockParser.parseMarkdown(
          'Loved ~!https://anilist.co/anime/154587!~ so much',
        );
        expect(mdDoc.blocks, equals(expected));

        final htmlDoc = BlockParser.parseHtml(
          '<p>Loved <span class="markdown_spoiler"><span><a href="https://anilist.co/anime/154587">https://anilist.co/anime/154587</a></span></span> so much</p>',
        );
        expect(htmlDoc.blocks, equals(expected));
      },
    );

    test('parses nested spoilers with balanced scanner', () {
      final doc = BlockParser.parseMarkdown(
        '~!outer ~!inner https://anilist.co/anime/1!~ !~',
      );
      expect(
        doc.blocks,
        equals([
          const MdSpoilerBlock([
            MdParagraphBlock([MdTextInline('outer')]),
            MdSpoilerBlock([
              MdParagraphBlock([MdTextInline('inner')]),
              MdAnilistCardBlock(
                AnilistRouteTarget(type: AnilistEntityType.anime, id: 1),
                'https://anilist.co/anime/1',
              ),
            ]),
          ]),
        ]),
      );
    });

    test('promotes multiline spoilers and block HTML spoiler variants', () {
      final mdDoc = BlockParser.parseMarkdown('~!line 1\nline 2!~');
      expect(
        mdDoc.blocks,
        equals([
          const MdSpoilerBlock([
            MdParagraphBlock([
              MdTextInline('line 1'),
              MdLineBreakInline(),
              MdTextInline('line 2'),
            ]),
          ]),
        ]),
      );

      final relDoc = BlockParser.parseHtml('<div rel="spoiler">hidden</div>');
      expect(
        relDoc.blocks,
        equals([
          const MdSpoilerBlock([
            MdParagraphBlock([MdTextInline('hidden')]),
          ]),
        ]),
      );

      final divClassDoc = BlockParser.parseHtml(
        '<div class="markdown_spoiler">hidden</div>',
      );
      expect(divClassDoc.blocks, equals(relDoc.blocks));
    });

    test(
      'supports spoilers and cards inside blockquotes, alignment, and lists',
      () {
        final doc = BlockParser.parseMarkdown(
          '> ~!https://anilist.co/anime/1!~\n\n'
          '~~~\n~!https://anilist.co/manga/2!~\n~~~\n\n'
          '- item\n  ~!https://anilist.co/character/3!~',
        );
        expect(
          doc.blocks,
          equals([
            const MdBlockquoteBlock([
              MdSpoilerBlock([
                MdAnilistCardBlock(
                  AnilistRouteTarget(type: AnilistEntityType.anime, id: 1),
                  'https://anilist.co/anime/1',
                ),
              ]),
            ]),
            const MdAlignBlock(MdTextAlign.center, [
              MdSpoilerBlock([
                MdAnilistCardBlock(
                  AnilistRouteTarget(type: AnilistEntityType.manga, id: 2),
                  'https://anilist.co/manga/2',
                ),
              ]),
            ]),
            const MdListBlock(false, [
              MdListItem([
                MdParagraphBlock([MdTextInline('item')]),
                MdSpoilerBlock([
                  MdAnilistCardBlock(
                    AnilistRouteTarget(
                      type: AnilistEntityType.character,
                      id: 3,
                    ),
                    'https://anilist.co/character/3',
                  ),
                ]),
              ]),
            ]),
          ]),
        );
      },
    );

    test(
      'treats unclosed spoiler opener as literal text without swallowing paragraphs',
      () {
        final doc = BlockParser.parseMarkdown('~!unclosed\n\nnext paragraph');
        expect(
          doc.blocks,
          equals([
            const MdParagraphBlock([MdTextInline('~!unclosed')]),
            const MdParagraphBlock([MdTextInline('next paragraph')]),
          ]),
        );
      },
    );
  });
}

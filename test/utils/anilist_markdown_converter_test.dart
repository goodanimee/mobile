import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/utils/anilist_markdown_converter.dart';

void main() {
  group('AnilistMarkdownConverter.toHtml', () {
    test('returns empty string for blank input', () {
      expect(AnilistMarkdownConverter.toHtml('   \n\t '), '');
    });

    test('escapes unsafe HTML while preserving safe underline tags', () {
      final html = AnilistMarkdownConverter.toHtml(
        '<u>Underlined</u> & <script>alert(1)</script>',
      );
      expect(
        html,
        '<p><u>Underlined</u> &amp; &lt;script&gt;alert(1)&lt;/script&gt;</p>',
      );
    });

    test('converts headings, bold, italics, strikethrough, and center', () {
      final html = AnilistMarkdownConverter.toHtml(
        '# Title\n'
        '## Subtitle\n'
        '__bold__ **also** _italic_ *em* ~~gone~~\n'
        '~~~centered text~~~',
      );
      expect(html, contains('<h1>Title</h1>'));
      expect(html, contains('<h2>Subtitle</h2>'));
      expect(html, contains('<strong>bold</strong>'));
      expect(html, contains('<strong>also</strong>'));
      expect(html, contains('<em>italic</em>'));
      expect(html, contains('<em>em</em>'));
      expect(html, contains('<del>gone</del>'));
      expect(html, contains('<center>centered text</center>'));
    });

    test('converts inline and multiline spoilers', () {
      final inlineHtml = AnilistMarkdownConverter.toHtml(
        'Watch ~!the ending!~',
      );
      expect(
        inlineHtml,
        '<p>Watch <span class="markdown_spoiler"><span>the ending</span></span></p>',
      );

      final blockHtml = AnilistMarkdownConverter.toHtml(
        '~!\nLine one\nLine two\n!~',
      );
      expect(
        blockHtml,
        '<div class="markdown_spoiler"><p>Line one<br>Line two</p></div>',
      );
    });

    test('converts blockquotes, ordered lists, and unordered lists', () {
      final html = AnilistMarkdownConverter.toHtml(
        '> First quote\n'
        '> Second quote\n\n'
        '1. One\n'
        '2. Two\n\n'
        '- Alpha\n'
        '* Beta',
      );
      expect(
        html,
        contains('<blockquote><p>First quote<br>Second quote</p></blockquote>'),
      );
      expect(html, contains('<ol><li>One</li><li>Two</li></ol>'));
      expect(html, contains('<ul><li>Alpha</li><li>Beta</li></ul>'));
    });

    test(
      'protects inline code and fenced code blocks from markdown parsing',
      () {
        final html = AnilistMarkdownConverter.toHtml(
          'Use ``__raw__`` and `<b>tag</b>`\n\n'
          '```dart\n'
          'final x = "**not bold**";\n'
          '```',
        );
        expect(html, contains('<code>__raw__</code>'));
        expect(html, contains('<code>&lt;b&gt;tag&lt;/b&gt;</code>'));
        expect(
          html,
          contains('<pre><code>final x = "**not bold**";\n</code></pre>'),
        );
      },
    );

    test(
      'converts links, images, youtube, webm, and preserves AniList URLs',
      () {
        final html = AnilistMarkdownConverter.toHtml(
          '[AniList](https://anilist.co/anime/21)\n'
          '![poster](https://img.example.com/a.jpg)\n'
          'img220(https://img.example.com/b.png)\n'
          'youtube(dQw4w9WgXcQ)\n'
          'webm(https://video.example.com/clip.webm)\n'
          'https://anilist.co/character/1_2',
        );
        expect(
          html,
          contains('<a href="https://anilist.co/anime/21">AniList</a>'),
        );
        expect(
          html,
          contains('<img src="https://img.example.com/a.jpg" alt="poster">'),
        );
        expect(
          html,
          contains('<img src="https://img.example.com/b.png" width="220">'),
        );
        expect(html, contains('<div class="youtube" id="dQw4w9WgXcQ"></div>'));
        expect(
          html,
          contains(
            '<video><source src="https://video.example.com/clip.webm"></video>',
          ),
        );
        expect(html, contains('https://anilist.co/character/1_2'));
        expect(html, isNot(contains('<em>')));
      },
    );
  });
}

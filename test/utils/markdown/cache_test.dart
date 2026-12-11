import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/utils/markdown/markdown.dart';

void main() {
  group('MdDocumentCache', () {
    test(
      'returns identical cached instance on hit and differentiates flags',
      () {
        final cache = MdDocumentCache(maxEntries: 10);
        var parseCount = 0;

        final a = cache.getOrParse(
          'hello',
          isMarkdown: true,
          preserveNewlines: true,
          parse: () {
            parseCount++;
            return BlockParser.parseMarkdown('hello');
          },
        );
        final b = cache.getOrParse(
          'hello',
          isMarkdown: true,
          preserveNewlines: true,
          parse: () {
            parseCount++;
            return BlockParser.parseMarkdown('hello');
          },
        );
        final c = cache.getOrParse(
          'hello',
          isMarkdown: false,
          preserveNewlines: true,
          parse: () {
            parseCount++;
            return BlockParser.parseHtml('hello', preserveNewlines: true);
          },
        );
        final d = cache.getOrParse(
          'hello',
          isMarkdown: false,
          preserveNewlines: false,
          parse: () {
            parseCount++;
            return BlockParser.parseHtml('hello');
          },
        );

        expect(identical(a, b), isTrue);
        expect(identical(a, c), isFalse);
        expect(identical(c, d), isFalse);
        expect(parseCount, equals(3));
        expect(cache.length, equals(3));
      },
    );

    test('evicts least-recently-used entry when exceeding maxEntries', () {
      final cache = MdDocumentCache(maxEntries: 2);
      var parses = 0;

      MdDocument fetch(String s) => cache.getOrParse(
        s,
        isMarkdown: true,
        preserveNewlines: true,
        parse: () {
          parses++;
          return BlockParser.parseMarkdown(s);
        },
      );

      final first = fetch('one');
      fetch('two');
      expect(identical(fetch('one'), first), isTrue);
      expect(parses, equals(2));

      fetch('three');
      expect(cache.length, equals(2));
      expect(parses, equals(3));

      expect(identical(fetch('one'), first), isTrue);
      expect(parses, equals(3));

      fetch('two');
      expect(parses, equals(4));
    });

    test('clear resets cache entries', () {
      final cache = MdDocumentCache();
      cache.getOrParse(
        'x',
        isMarkdown: true,
        preserveNewlines: true,
        parse: () => const MdDocument([]),
      );
      expect(cache.length, equals(1));
      cache.clear();
      expect(cache.length, equals(0));
    });
  });

  group('AnilistMarkdown facade', () {
    test('caches parseHtml and parseMarkdown unless useCache is false', () {
      AnilistMarkdown.clearCache();
      final m1 = AnilistMarkdown.parseMarkdown('**hi**');
      final m2 = AnilistMarkdown.parseMarkdown('**hi**');
      final m3 = AnilistMarkdown.parseMarkdown('**hi**', useCache: false);
      expect(identical(m1, m2), isTrue);
      expect(identical(m1, m3), isFalse);
      expect(m1, equals(m3));

      final h1 = AnilistMarkdown.parseHtml('<p>hi</p>');
      final h2 = AnilistMarkdown.parseHtml('<p>hi</p>');
      expect(identical(h1, h2), isTrue);
    });
  });
}

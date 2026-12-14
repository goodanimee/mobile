import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/utils/markdown/markdown_editor_helper.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('MarkdownHelperAction order', () {
    test('matches exact left-to-right specification', () {
      expect(MarkdownHelperAction.values, const <MarkdownHelperAction>[
        MarkdownHelperAction.bold,
        MarkdownHelperAction.italic,
        MarkdownHelperAction.underline,
        MarkdownHelperAction.strikethrough,
        MarkdownHelperAction.spoiler,
        MarkdownHelperAction.heading,
        MarkdownHelperAction.link,
        MarkdownHelperAction.image,
        MarkdownHelperAction.youtube,
        MarkdownHelperAction.video,
        MarkdownHelperAction.orderedList,
        MarkdownHelperAction.unorderedList,
        MarkdownHelperAction.justify,
        MarkdownHelperAction.blockquote,
        MarkdownHelperAction.inlineCode,
      ]);
    });
  });

  group('MarkdownEditorHelper.applyHelper', () {
    test('wraps selected text for inline and block wrappers', () {
      const initial = TextEditingValue(
        text: 'hello world',
        selection: TextSelection(baseOffset: 6, extentOffset: 11),
      );

      final bold = MarkdownEditorHelper.applyHelper(
        initial,
        MarkdownHelperAction.bold,
      );
      expect(bold.text, 'hello __world__');
      expect(bold.selection.textInside(bold.text), 'world');

      final italic = MarkdownEditorHelper.applyHelper(
        initial,
        MarkdownHelperAction.italic,
      );
      expect(italic.text, 'hello _world_');

      final underline = MarkdownEditorHelper.applyHelper(
        initial,
        MarkdownHelperAction.underline,
      );
      expect(underline.text, 'hello <u>world</u>');

      final strike = MarkdownEditorHelper.applyHelper(
        initial,
        MarkdownHelperAction.strikethrough,
      );
      expect(strike.text, 'hello ~~world~~');

      final spoiler = MarkdownEditorHelper.applyHelper(
        initial,
        MarkdownHelperAction.spoiler,
      );
      expect(spoiler.text, 'hello ~!world!~');

      final justify = MarkdownEditorHelper.applyHelper(
        initial,
        MarkdownHelperAction.justify,
      );
      expect(justify.text, 'hello ~~~world~~~');

      final code = MarkdownEditorHelper.applyHelper(
        initial,
        MarkdownHelperAction.inlineCode,
      );
      expect(code.text, 'hello ``world``');
      expect(code.selection.textInside(code.text), 'world');
    });

    test('places collapsed cursor inside empty wrappers', () {
      const empty = TextEditingValue(
        text: 'ab',
        selection: TextSelection.collapsed(offset: 1),
      );
      final res = MarkdownEditorHelper.applyHelper(
        empty,
        MarkdownHelperAction.inlineCode,
      );
      expect(res.text, 'a````b');
      expect(res.selection, const TextSelection.collapsed(offset: 3));
    });

    test(
      'prefixes multi-line selections for heading, lists, and blockquote',
      () {
        const multiline = TextEditingValue(
          text: 'first\nsecond\nthird',
          selection: TextSelection(baseOffset: 2, extentOffset: 10),
        );

        final heading = MarkdownEditorHelper.applyHelper(
          multiline,
          MarkdownHelperAction.heading,
        );
        expect(heading.text, '# first\n# second\nthird');

        final ordered = MarkdownEditorHelper.applyHelper(
          multiline,
          MarkdownHelperAction.orderedList,
        );
        expect(ordered.text, '1. first\n2. second\nthird');

        final unordered = MarkdownEditorHelper.applyHelper(
          multiline,
          MarkdownHelperAction.unorderedList,
        );
        expect(unordered.text, '- first\n- second\nthird');

        final quote = MarkdownEditorHelper.applyHelper(
          multiline,
          MarkdownHelperAction.blockquote,
        );
        expect(quote.text, '> first\n> second\nthird');
      },
    );

    test('applies link, image, youtube, and video helpers', () {
      const textSel = TextEditingValue(
        text: 'click here',
        selection: TextSelection(baseOffset: 0, extentOffset: 10),
      );
      final linkFromText = MarkdownEditorHelper.applyHelper(
        textSel,
        MarkdownHelperAction.link,
      );
      expect(linkFromText.text, '[click here](link)');
      expect(linkFromText.selection.textInside(linkFromText.text), 'link');

      const urlSel = TextEditingValue(
        text: 'https://anilist.co',
        selection: TextSelection(baseOffset: 0, extentOffset: 18),
      );
      final linkFromUrl = MarkdownEditorHelper.applyHelper(
        urlSel,
        MarkdownHelperAction.link,
      );
      expect(linkFromUrl.text, '[display text](https://anilist.co)');
      expect(
        linkFromUrl.selection.textInside(linkFromUrl.text),
        'display text',
      );

      final image = MarkdownEditorHelper.applyHelper(
        const TextEditingValue(selection: TextSelection.collapsed(offset: 0)),
        MarkdownHelperAction.image,
      );
      expect(image.text, '![alternate text](link to image)');
      expect(image.selection.textInside(image.text), 'link to image');

      final youtube = MarkdownEditorHelper.applyHelper(
        const TextEditingValue(
          text: 'abc123',
          selection: TextSelection(baseOffset: 0, extentOffset: 6),
        ),
        MarkdownHelperAction.youtube,
      );
      expect(youtube.text, 'youtube(abc123)');
      expect(youtube.selection.textInside(youtube.text), 'abc123');

      final video = MarkdownEditorHelper.applyHelper(
        const TextEditingValue(selection: TextSelection.collapsed(offset: 0)),
        MarkdownHelperAction.video,
      );
      expect(video.text, 'webm()');
      expect(video.selection, const TextSelection.collapsed(offset: 5));
    });
  });

  group('MarkdownEditorHelper.insertAtCursor', () {
    test('adds spaces only when adjacent to non-whitespace characters', () {
      const middle = TextEditingValue(
        text: 'Watchthis',
        selection: TextSelection.collapsed(offset: 5),
      );
      final spaced = MarkdownEditorHelper.insertAtCursor(
        middle,
        'https://anilist.co/anime/21',
      );
      expect(spaced.text, 'Watch https://anilist.co/anime/21 this');
      expect(spaced.selection.baseOffset, spaced.text.length - 4);

      const padded = TextEditingValue(
        text: 'Watch  now',
        selection: TextSelection.collapsed(offset: 6),
      );
      final clean = MarkdownEditorHelper.insertAtCursor(
        padded,
        'https://anilist.co/anime/21',
      );
      expect(clean.text, 'Watch https://anilist.co/anime/21 now');
    });
  });
}

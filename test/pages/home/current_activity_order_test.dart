import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/components/cards/cards.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/pages/home/widgets/current_activity_section.dart';
import 'package:material_ui/material_ui.dart' hide Title;

MediaListEntryWithMedia _entry({
  required int id,
  required String title,
  required MediaListStatus status,
  required int updatedAt,
  double score = 7,
}) {
  return MediaListEntryWithMedia(
    id: id,
    status: status,
    progress: 3,
    score: score,
    repeat: status == MediaListStatus.repeating ? 1 : 0,
    progressVolumes: 0,
    updatedAt: updatedAt,
    media: MediaMin(
      id: id,
      type: 'ANIME',
      title: Title(
        english: title,
        native: title,
        romaji: title,
        userPreferred: title,
      ),
      averageScore: 80,
      coverImage: const CoverImage(
        medium: '',
        large: '',
        extraLarge: '',
        color: '#000000',
      ),
      episodes: 12,
      chapters: 0,
      volumes: 0,
      format: 'TV',
      isAdult: false,
      isFavourite: false,
      siteUrl: 'https://anilist.co/anime/$id',
    ),
  );
}

List<String> _renderedCardTitles(WidgetTester tester) {
  return tester
      .widgetList<MediaCard>(find.byType(MediaCard))
      .map((c) => c.title)
      .toList();
}

void main() {
  testWidgets(
    'CurrentActivitySection orders entries by updatedAt descending including repeating ahead of older current',
    (tester) async {
      final entries = [
        _entry(
          id: 1,
          title: 'Older Current',
          status: MediaListStatus.current,
          updatedAt: 1000,
          score: 10,
        ),
        _entry(
          id: 2,
          title: 'Newest Repeating',
          status: MediaListStatus.repeating,
          updatedAt: 3000,
          score: 5,
        ),
        _entry(
          id: 3,
          title: 'Middle Current',
          status: MediaListStatus.current,
          updatedAt: 2000,
          score: 8,
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 1200,
              child: CurrentActivitySection(entriesOverride: entries),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(_renderedCardTitles(tester), [
        'Newest Repeating',
        'Middle Current',
        'Older Current',
      ]);
    },
  );

  testWidgets(
    'CurrentActivitySection tie-breaks equal updatedAt by current before repeating, score desc, then title asc',
    (tester) async {
      tester.view.physicalSize = const Size(1600, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final entries = [
        _entry(
          id: 1,
          title: 'Alpha Repeat',
          status: MediaListStatus.repeating,
          updatedAt: 5000,
          score: 10,
        ),
        _entry(
          id: 2,
          title: 'Zeta Current',
          status: MediaListStatus.current,
          updatedAt: 5000,
        ),
        _entry(
          id: 3,
          title: 'Beta Current',
          status: MediaListStatus.current,
          updatedAt: 5000,
        ),
        _entry(
          id: 4,
          title: 'High Score Current',
          status: MediaListStatus.current,
          updatedAt: 5000,
          score: 9,
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 1600,
              child: CurrentActivitySection(entriesOverride: entries),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final collected = <String>[];
      for (final title in _renderedCardTitles(tester)) {
        if (!collected.contains(title)) collected.add(title);
      }
      await tester.drag(find.byType(ListView), const Offset(-1200, 0));
      await tester.pumpAndSettle();
      for (final title in _renderedCardTitles(tester)) {
        if (!collected.contains(title)) collected.add(title);
      }

      expect(collected, [
        'High Score Current',
        'Beta Current',
        'Zeta Current',
        'Alpha Repeat',
      ]);
    },
  );
}

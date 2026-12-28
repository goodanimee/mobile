import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/pages/media_list/widgets/grid_view.dart';
import 'package:goodanime/pages/media_list/widgets/list_view.dart';
import 'package:goodanime/pages/profile/user_media_list_page.dart';
import 'package:goodanime/theme/theme.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart' hide Title;
import 'package:shared_preferences/shared_preferences.dart';

MediaMin _makeMedia(int id) {
  return MediaMin(
    id: id,
    type: 'ANIME',
    title: Title(
      english: 'Anime $id',
      native: 'Anime $id',
      romaji: 'Anime $id',
      userPreferred: 'Anime $id',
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
  );
}

List<MediaList> _sampleLists() {
  return [
    MediaList(
      name: 'Watching',
      status: MediaListStatus.current,
      entries: List.generate(
        20,
        (i) => MediaListEntryWithMedia(
          id: i + 1,
          status: MediaListStatus.current,
          progress: 3,
          score: 8,
          repeat: 0,
          progressVolumes: 0,
          media: _makeMedia(100 + i),
        ),
      ),
    ),
    MediaList(
      name: 'Completed',
      status: MediaListStatus.completed,
      entries: [
        MediaListEntryWithMedia(
          id: 99,
          status: MediaListStatus.completed,
          progress: 12,
          score: 9,
          repeat: 0,
          progressVolumes: 0,
          media: _makeMedia(299),
        ),
      ],
    ),
  ];
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'UserMediaListPage toggles grid and list modes mid-animation without ScrollController conflicts',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: UserMediaListPage(
            userId: 1,
            username: 'Tester',
            mediaType: 'ANIME',
            fetchLists: (_, _) async => _sampleLists(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(MediaListGridView), findsOneWidget);
      expect(find.byType(MediaListView), findsNothing);

      await tester.tap(find.byIcon(LucideIcons.list));
      await tester.pump();
      await tester.pump(kAnimStandard ~/ 2);

      expect(find.byType(MediaListGridView), findsOneWidget);
      expect(find.byType(MediaListView), findsOneWidget);
      final gridFadeOut = tester.widget<FadeTransition>(
        find
            .ancestor(
              of: find.byType(MediaListGridView),
              matching: find.byType(FadeTransition),
            )
            .first,
      );
      final listFadeIn = tester.widget<FadeTransition>(
        find
            .ancestor(
              of: find.byType(MediaListView),
              matching: find.byType(FadeTransition),
            )
            .first,
      );
      expect(gridFadeOut.opacity.value, equals(0.0));
      expect(listFadeIn.opacity.value, greaterThan(0.0));
      expect(listFadeIn.opacity.value, lessThan(1.0));
      expect(tester.takeException(), isNull);

      await tester.pumpAndSettle();
      expect(find.byType(MediaListGridView), findsNothing);
      expect(find.byType(MediaListView), findsOneWidget);

      await tester.tap(find.byIcon(LucideIcons.grid2X2));
      await tester.pump();
      await tester.pump(kAnimStandard ~/ 2);

      expect(find.byType(MediaListGridView), findsOneWidget);
      expect(find.byType(MediaListView), findsOneWidget);
      final listFadeOut = tester.widget<FadeTransition>(
        find
            .ancestor(
              of: find.byType(MediaListView),
              matching: find.byType(FadeTransition),
            )
            .first,
      );
      final gridFadeIn = tester.widget<FadeTransition>(
        find
            .ancestor(
              of: find.byType(MediaListGridView),
              matching: find.byType(FadeTransition),
            )
            .first,
      );
      expect(listFadeOut.opacity.value, equals(0.0));
      expect(gridFadeIn.opacity.value, greaterThan(0.0));
      expect(gridFadeIn.opacity.value, lessThan(1.0));
      expect(tester.takeException(), isNull);

      await tester.pumpAndSettle();
      expect(find.byType(MediaListGridView), findsOneWidget);
      expect(find.byType(MediaListView), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'UserMediaListPage handles rapid grid -> list -> grid toggles and section scroll-to-top safely',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: UserMediaListPage(
            userId: 1,
            username: 'Tester',
            mediaType: 'ANIME',
            fetchLists: (_, _) async => _sampleLists(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.drag(find.byType(MediaListGridView), const Offset(0, -200));
      await tester.pump();

      await tester.tap(
        find.ancestor(
          of: find.byIcon(LucideIcons.list),
          matching: find.byType(AppFab),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      expect(find.byType(MediaListGridView), findsOneWidget);
      expect(find.byType(MediaListView), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(
        find.ancestor(
          of: find.byIcon(LucideIcons.grid2X2),
          matching: find.byType(AppFab),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
      expect(find.byType(MediaListGridView), findsOneWidget);
      expect(find.byType(MediaListView), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpAndSettle();
      expect(find.byType(MediaListGridView), findsOneWidget);
      expect(find.byType(MediaListView), findsNothing);

      await tester.tap(find.byIcon(LucideIcons.menu));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(LucideIcons.badgeCheck));
      await tester.pumpAndSettle();

      expect(find.text('Completed'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

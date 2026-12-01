import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/api/ffi_core.dart';
import 'package:goodanime/components/error_view.dart';
import 'package:goodanime/models/common.dart';
import 'package:goodanime/models/media.dart';
import 'package:goodanime/models/media_min.dart';
import 'package:goodanime/models/media_staff.dart';
import 'package:goodanime/models/media_studio.dart';
import 'package:goodanime/pages/characters/page.dart';
import 'package:goodanime/pages/media/page.dart';
import 'package:goodanime/pages/staff/page.dart';
import 'package:goodanime/pages/studio/page.dart';
import 'package:goodanime/utils/app_navigation.dart';
import 'package:material_ui/material_ui.dart' hide Title;
import 'package:shared_preferences/shared_preferences.dart';

Media _buildMedia(int id, String title) {
  return Media(
    id: id,
    title: Title(
      english: title,
      native: title,
      romaji: title,
      userPreferred: title,
    ),
    averageScore: 88,
    coverImage: const CoverImage(
      medium: '',
      large: '',
      extraLarge: '',
      color: '#32668C',
    ),
    episodes: 12,
    chapters: 0,
    volumes: 0,
    format: 'TV',
    isAdult: false,
    isFavourite: false,
    siteUrl: 'https://anilist.co/anime/$id',
    type: 'ANIME',
    bannerImage: '',
    status: 'FINISHED',
    season: 'SPRING',
    popularity: 1000,
    description: '',
    genres: const <String>['Action'],
    synonyms: const <String>[],
    studios: const [],
    tags: const [],
    externalLinks: const [],
    streamingEpisodes: const [],
    rankings: const [],
  );
}

MediaMin _buildMediaMin(int id, String title) {
  return MediaMin(
    id: id,
    type: 'ANIME',
    title: Title(
      english: title,
      native: title,
      romaji: title,
      userPreferred: title,
    ),
    averageScore: 85,
    coverImage: const CoverImage(
      medium: '',
      large: '',
      extraLarge: '',
      color: '#32668C',
    ),
    episodes: 12,
    chapters: 0,
    volumes: 0,
    format: 'TV',
    isAdult: false,
    isFavourite: false,
    siteUrl: 'https://anilist.co/anime/$id',
    startYear: 2025,
  );
}

/// Widget tests for detail-page rate-limit handling.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    AppNavigation.resetToastThrottles();
  });

  tearDown(AppNavigation.resetToastThrottles);

  Future<void> pumpPushedPage(WidgetTester tester, Widget page) async {
    await tester.pumpWidget(
      MaterialApp(
        scaffoldMessengerKey: AppNavigation.scaffoldMessengerKey,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () {
                Navigator.of(
                  context,
                ).push<void>(MaterialPageRoute<void>(builder: (_) => page));
              },
              child: const Text('Open Detail'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open Detail'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'MediaPage cold-miss 429 pops back and shows delayed-load toast',
    (tester) async {
      await pumpPushedPage(
        tester,
        MediaPage(
          mediaId: 101,
          fetchMediaOverride: (id, {forceRefresh = false}) async {
            throw const RateLimitException(45);
          },
        ),
      );

      expect(find.text('Open Detail'), findsOneWidget);
      expect(find.byType(AppErrorView), findsNothing);
      expect(find.text('This might take longer than expected'), findsOneWidget);
    },
  );

  testWidgets(
    'MediaPage keeps existing content and shows rate-limit toast when refresh hits 429',
    (tester) async {
      var calls = 0;

      await pumpPushedPage(
        tester,
        MediaPage(
          mediaId: 101,
          fetchMediaOverride: (id, {forceRefresh = false}) async {
            calls++;
            if (calls == 1) return _buildMedia(id, 'Loaded Show');
            throw const RateLimitException(60);
          },
        ),
      );

      expect(find.text('Loaded Show'), findsWidgets);

      await tester.fling(
        find.byType(CustomScrollView).first,
        const Offset(0, 400),
        1000,
      );
      await tester.pumpAndSettle();

      expect(find.text('Loaded Show'), findsWidgets);
      expect(find.byType(AppErrorView), findsNothing);
      expect(find.text('Too many requests to AniList'), findsOneWidget);
    },
  );

  testWidgets(
    'CharacterPage, StaffPage, and StudioPage pop back on cold-miss 429',
    (tester) async {
      await pumpPushedPage(
        tester,
        CharacterPage(
          characterId: 7,
          fetchCharacterOverride: (_, _) async =>
              throw const RateLimitException(30),
        ),
      );
      expect(find.text('Open Detail'), findsOneWidget);
      expect(find.text('This might take longer than expected'), findsOneWidget);

      AppNavigation.resetToastThrottles();

      await pumpPushedPage(
        tester,
        StaffPage(
          staff: const StaffMin(id: 9),
          fetchStaffOverride: (_, _, _) async =>
              throw const RateLimitException(30),
        ),
      );
      expect(find.text('Open Detail'), findsOneWidget);
      expect(find.text('This might take longer than expected'), findsOneWidget);

      AppNavigation.resetToastThrottles();

      await pumpPushedPage(
        tester,
        StudioPage(
          studioId: 11,
          fetchStudioOverride: (_, _) async =>
              throw const RateLimitException(30),
        ),
      );
      expect(find.text('Open Detail'), findsOneWidget);
      expect(find.text('This might take longer than expected'), findsOneWidget);
    },
  );

  testWidgets(
    'StudioPage keeps cached studio list and shows rate-limit toast when pagination hits 429',
    (tester) async {
      var calls = 0;

      await pumpPushedPage(
        tester,
        StudioPage(
          studioId: 11,
          fetchStudioOverride: (id, page) async {
            calls++;
            if (calls == 1) {
              return Studio(
                id: id,
                name: 'Kyoto Animation',
                favourites: 5000,
                isFavourite: false,
                media: StudioMediaConnection(
                  pageInfo: const PageInfo(hasNextPage: true, currentPage: 1),
                  nodes: List<MediaMin>.generate(
                    12,
                    (i) => _buildMediaMin(100 + i, 'KyoAni Work #$i'),
                  ),
                ),
              );
            }
            throw const RateLimitException(60);
          },
        ),
      );

      expect(find.text('Kyoto Animation'), findsOneWidget);
      expect(find.text('KyoAni Work #0'), findsOneWidget);

      await tester.drag(find.byType(ListView), const Offset(0, -2500));
      await tester.pumpAndSettle();

      expect(find.text('Kyoto Animation'), findsOneWidget);
      expect(find.byType(AppErrorView), findsNothing);
      expect(find.text('Too many requests to AniList'), findsOneWidget);
    },
  );
}

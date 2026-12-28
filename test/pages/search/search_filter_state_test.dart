import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/pages/search/page.dart';
import 'package:goodanime/pages/search/utils/search_filter_state.dart';
import 'package:goodanime/proto/api.pb.dart';
import 'package:goodanime/proto/media_min.pb.dart' as pb_media;
import 'package:goodanime/services/app_settings_service.dart';
import 'package:goodanime/services/search_service.dart';
import 'package:material_ui/material_ui.dart';

MediaMin _fakeMedia(int id, String title) {
  return MediaMin.fromProto(
    pb_media.MediaMin(
      id: id,
      type: 'ANIME',
      title: pb_media.Title(userPreferred: title),
    ),
  );
}

void main() {
  setUp(AppSettingsService.resetForTesting);
  tearDown(AppSettingsService.resetForTesting);

  group('SearchFilterState', () {
    test('hasActiveFilters tracks each filter field accurately', () {
      final state = SearchFilterState();
      expect(state.hasActiveFilters, isFalse);

      state.onList = true;
      expect(state.hasActiveFilters, isTrue);
      state.resetFilters();
      expect(state.hasActiveFilters, isFalse);

      state.formats['TV'] = true;
      expect(state.hasActiveFilters, isTrue);
      state.resetFilters();

      state.status = 'RELEASING';
      expect(state.hasActiveFilters, isTrue);
      state.resetFilters();

      state.season = 'SPRING';
      expect(state.hasActiveFilters, isTrue);
      state.resetFilters();

      state.startYearMin = 2020;
      expect(state.hasActiveFilters, isTrue);
      state.resetFilters();

      state.countMax = 24;
      expect(state.hasActiveFilters, isTrue);
      state.resetFilters();

      state.durationMin = 20;
      expect(state.hasActiveFilters, isTrue);
      state.resetFilters();

      state.scoreMin = 7.5;
      expect(state.hasActiveFilters, isTrue);
      state.resetFilters();

      state.isAdult = true;
      expect(state.hasActiveFilters, isTrue);
      state.resetFilters();
      expect(state.isAdult, isFalse);
      expect(state.hasActiveFilters, isFalse);

      state.isAdult = null;
      expect(state.hasActiveFilters, isTrue);
      state.resetFilters();
      expect(state.isAdult, isFalse);
      expect(state.hasActiveFilters, isFalse);

      final defaultNullState = SearchFilterState(
        defaultIsAdult: null,
        isAdult: null,
      );
      expect(defaultNullState.hasActiveFilters, isFalse);
      defaultNullState.isAdult = false;
      expect(defaultNullState.hasActiveFilters, isTrue);
      defaultNullState.resetFilters();
      expect(defaultNullState.isAdult, isNull);
      expect(defaultNullState.hasActiveFilters, isFalse);

      state.isBirthday = true;
      expect(state.hasActiveFilters, isTrue);
      state.resetFilters();

      state.genres['Action'] = true;
      expect(state.hasActiveFilters, isTrue);
      state.resetFilters();

      state.tags[42] = false;
      expect(state.hasActiveFilters, isTrue);
      state.resetFilters();

      state.minTagPercentage = 40;
      expect(state.hasActiveFilters, isTrue);
      state.resetFilters();
      expect(state.hasActiveFilters, isFalse);
    });

    test(
      'resetFilters clears all filter values while preserving type and sort',
      () {
        final state = SearchFilterState(
          searchType: 'MANGA',
          sortBy: 'score_desc',
          onList: false,
          status: 'FINISHED',
          season: 'WINTER',
          startYearMin: 2015,
          startYearMax: 2022,
          countMin: 10,
          countMax: 100,
          durationMin: 2,
          durationMax: 12,
          scoreMin: 6.0,
          scoreMax: 9.5,
          isAdult: true,
          isBirthday: true,
          genres: {'Action': true, 'Horror': false},
          tags: {1: true, 2: false},
          minTagPercentage: 55,
        );
        state.formats['MANGA'] = true;

        state.resetFilters();

        expect(state.searchType, 'MANGA');
        expect(state.sortBy, 'score_desc');
        expect(state.hasActiveFilters, isFalse);
        expect(state.formats.values.every((v) => v == null), isTrue);
        expect(state.genres.values.every((v) => v == null), isTrue);
        expect(state.tags.values.every((v) => v == null), isTrue);
        expect(state.minTagPercentage, 18);
      },
    );

    test(
      'setScoreRange and setYearRange normalize full-span defaults to null',
      () {
        final state = SearchFilterState();
        final maxYear = DateTime.now().year + 1;

        state.setScoreRange(7.0, 9.0);
        expect(state.scoreMin, 7.0);
        expect(state.scoreMax, 9.0);

        state.setScoreRange(0.0, 10.0);
        expect(state.scoreMin, isNull);
        expect(state.scoreMax, isNull);

        state.setYearRange(2018, 2023);
        expect(state.startYearMin, 2018);
        expect(state.startYearMax, 2023);

        state.setYearRange(1917, maxYear, maxLimit: maxYear);
        expect(state.startYearMin, isNull);
        expect(state.startYearMax, isNull);
      },
    );

    test('switchSearchType clears season and type-specific filters', () {
      final state = SearchFilterState(
        season: 'SPRING',
        countMin: 12,
        countMax: 24,
        durationMin: 20,
        durationMax: 30,
        isBirthday: true,
        sortBy: 'score_desc',
      );
      state.formats['TV'] = true;

      state.switchSearchType('MANGA');

      expect(state.searchType, 'MANGA');
      expect(state.season, isNull);
      expect(state.countMin, isNull);
      expect(state.countMax, isNull);
      expect(state.durationMin, isNull);
      expect(state.durationMax, isNull);
      expect(state.formats.values.every((v) => v == null), isTrue);
      expect(state.isBirthday, isNull);
      expect(state.sortBy, 'search_match');
    });
  });

  group('SearchPage pagination generation guard', () {
    testWidgets(
      'ignores stale _loadMore response after a newer search starts',
      (tester) async {
        final page2Started = Completer<void>();
        final page2Completer = Completer<SearchResult>();
        final page1Initial = [
          for (int i = 1; i <= 12; i++) _fakeMedia(i, 'Initial Show $i'),
        ];

        Future<SearchResult> fakeSearch(FetchMediaSearchRequest req) async {
          if (req.page == 2) {
            if (!page2Started.isCompleted) {
              page2Started.complete();
            }
            return page2Completer.future;
          }
          if (req.query == 'frieren') {
            return SearchResult(
              media: [_fakeMedia(999, 'Frieren Fresh')],
              pageInfo: const PageInfo(currentPage: 1, hasNextPage: false),
            );
          }
          return SearchResult(
            media: page1Initial,
            pageInfo: const PageInfo(currentPage: 1, hasNextPage: true),
          );
        }

        await tester.pumpWidget(
          MaterialApp(
            home: SearchPage(
              fetchGenresOverride: () async => const [],
              fetchTagsOverride: () async => const [],
              searchMediaOverride: fakeSearch,
              onSelectEntityUrl: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Initial Show 1'), findsOneWidget);

        final pageScrollView = find.byWidgetPredicate(
          (w) =>
              w is SingleChildScrollView && w.scrollDirection == Axis.vertical,
        );
        await tester.drag(pageScrollView, const Offset(0, -3000));
        await tester.pump();
        await tester.pump();
        await page2Started.future;

        await tester.enterText(find.byType(TextField).first, 'frieren');
        await tester.pump(const Duration(milliseconds: 550));
        await tester.pumpAndSettle();

        expect(find.text('Frieren Fresh'), findsOneWidget);
        expect(find.text('Initial Show 1'), findsNothing);

        page2Completer.complete(
          SearchResult(
            media: [_fakeMedia(500, 'Stale Page 2 Show')],
            pageInfo: const PageInfo(currentPage: 2, hasNextPage: false),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Frieren Fresh'), findsOneWidget);
        expect(find.text('Stale Page 2 Show'), findsNothing);
      },
    );
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/models/discovery/discovery.dart';

void main() {
  group('TopChartsFilter', () {
    test(
      'switching to manga clears anime format and coerces thisSeason to allTime',
      () {
        const filter = TopChartsFilter(
          format: TopChartsFormat.ova,
          timePeriod: TopChartsTimePeriod.thisSeason,
        );

        final switched = filter.withMediaType(TopChartsMediaType.manga);
        expect(switched.mediaType, TopChartsMediaType.manga);
        expect(switched.format, isNull);
        expect(switched.timePeriod, TopChartsTimePeriod.allTime);

        expect(
          TopChartsTimePeriod.forMediaType(TopChartsMediaType.anime),
          const <TopChartsTimePeriod>[
            TopChartsTimePeriod.allTime,
            TopChartsTimePeriod.thisYear,
            TopChartsTimePeriod.thisSeason,
          ],
        );
        expect(
          TopChartsTimePeriod.forMediaType(TopChartsMediaType.manga),
          const <TopChartsTimePeriod>[
            TopChartsTimePeriod.allTime,
            TopChartsTimePeriod.thisYear,
          ],
        );

        expect(switched.withFormat(TopChartsFormat.movie).format, isNull);
        expect(
          switched.withTimePeriod(TopChartsTimePeriod.thisSeason).timePeriod,
          TopChartsTimePeriod.allTime,
        );
      },
    );

    test(
      'toSearchRequest sets exact parameters for each filter configuration',
      () {
        final fixedDate = DateTime.utc(2026, 5, 10, 12);

        final allTimeReq = const TopChartsFilter().toSearchRequest(
          page: 1,
          now: fixedDate,
        );
        expect(allTimeReq.page, 1);
        expect(allTimeReq.type, 'ANIME');
        expect(allTimeReq.isAdult, isFalse);
        expect(allTimeReq.sort, const <String>[
          'SCORE_DESC',
          'POPULARITY_DESC',
        ]);
        expect(allTimeReq.hasFormat(), isFalse);
        expect(allTimeReq.hasStartDate(), isFalse);
        expect(allTimeReq.hasSeason(), isFalse);

        final yearReq = const TopChartsFilter()
            .withMediaType(TopChartsMediaType.manga)
            .withFormat(TopChartsFormat.manga)
            .withTimePeriod(TopChartsTimePeriod.thisYear)
            .toSearchRequest(page: 2, now: fixedDate);
        expect(yearReq.page, 2);
        expect(yearReq.type, 'MANGA');
        expect(yearReq.format, 'MANGA');
        expect(yearReq.isAdult, isFalse);
        expect(yearReq.sort, const <String>['SCORE_DESC', 'POPULARITY_DESC']);
        expect(yearReq.startDate, 2026);
        expect(yearReq.hasSeason(), isFalse);

        final seasonReq = const TopChartsFilter()
            .withFormat(TopChartsFormat.tvShort)
            .withTimePeriod(TopChartsTimePeriod.thisSeason)
            .toSearchRequest(page: 3, now: fixedDate);
        expect(seasonReq.page, 3);
        expect(seasonReq.type, 'ANIME');
        expect(seasonReq.format, 'TV_SHORT');
        expect(seasonReq.isAdult, isFalse);
        expect(seasonReq.sort, const <String>['SCORE_DESC', 'POPULARITY_DESC']);
        expect(seasonReq.season, 'SPRING');
        expect(seasonReq.startDate, 2026);
      },
    );
  });
}

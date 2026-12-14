import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/utils/season_utils.dart';

void main() {
  group('SeasonUtils', () {
    test('maps all 12 months to the expected current and next season', () {
      const expectations =
          <int, ({AnimeSeason current, AnimeSeason next, int nextYear})>{
            1: (
              current: AnimeSeason.winter,
              next: AnimeSeason.spring,
              nextYear: 2026,
            ),
            2: (
              current: AnimeSeason.winter,
              next: AnimeSeason.spring,
              nextYear: 2026,
            ),
            3: (
              current: AnimeSeason.winter,
              next: AnimeSeason.spring,
              nextYear: 2026,
            ),
            4: (
              current: AnimeSeason.spring,
              next: AnimeSeason.summer,
              nextYear: 2026,
            ),
            5: (
              current: AnimeSeason.spring,
              next: AnimeSeason.summer,
              nextYear: 2026,
            ),
            6: (
              current: AnimeSeason.spring,
              next: AnimeSeason.summer,
              nextYear: 2026,
            ),
            7: (
              current: AnimeSeason.summer,
              next: AnimeSeason.fall,
              nextYear: 2026,
            ),
            8: (
              current: AnimeSeason.summer,
              next: AnimeSeason.fall,
              nextYear: 2026,
            ),
            9: (
              current: AnimeSeason.summer,
              next: AnimeSeason.fall,
              nextYear: 2026,
            ),
            10: (
              current: AnimeSeason.fall,
              next: AnimeSeason.winter,
              nextYear: 2027,
            ),
            11: (
              current: AnimeSeason.fall,
              next: AnimeSeason.winter,
              nextYear: 2027,
            ),
            12: (
              current: AnimeSeason.fall,
              next: AnimeSeason.winter,
              nextYear: 2027,
            ),
          };

      for (final entry in expectations.entries) {
        final date = DateTime.utc(2026, entry.key, 15);
        final current = SeasonUtils.currentSeason(date);
        final next = SeasonUtils.nextSeason(date);

        expect(
          current,
          SeasonYear(season: entry.value.current, year: 2026),
          reason: 'Unexpected current season for month ${entry.key}',
        );
        expect(
          next,
          SeasonYear(season: entry.value.next, year: entry.value.nextYear),
          reason: 'Unexpected next season for month ${entry.key}',
        );
      }
    });
  });
}

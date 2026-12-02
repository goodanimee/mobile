import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/proto/common.pb.dart' as pb;

void main() {
  group('FuzzyDate', () {
    test('toDateTime returns null when year is missing or non-positive', () {
      expect(const FuzzyDate().toDateTime(), isNull);
      expect(const FuzzyDate(year: 0, month: 5, day: 10).toDateTime(), isNull);
      expect(const FuzzyDate(month: 5, day: 10).toDateTime(), isNull);
    });

    test('toDateTime defaults and clamps month/day cleanly', () {
      expect(
        const FuzzyDate(year: 2024, month: 5, day: 15).toDateTime(),
        DateTime(2024, 5, 15),
      );
      expect(const FuzzyDate(year: 2024).toDateTime(), DateTime(2024));
      expect(
        const FuzzyDate(year: 2024, month: 15, day: 40).toDateTime(),
        DateTime(2024, 12, 31),
      );
      expect(
        const FuzzyDate(year: 2023, month: 2, day: 31).toDateTime(),
        DateTime(2023, 2, 28),
      );
    });

    test('formatDisplayDate matches month/day/year rules', () {
      expect(
        const FuzzyDate(year: 2001, month: 5, day: 15).formatDisplayDate(),
        'May 15, 2001',
      );
      expect(const FuzzyDate(month: 5, day: 15).formatDisplayDate(), 'May 15');
      expect(const FuzzyDate(year: 2001).formatDisplayDate(), '2001');
      expect(const FuzzyDate(month: 5).formatDisplayDate(), isNull);
      expect(const FuzzyDate().formatDisplayDate(), isNull);
    });
  });

  group('PageInfo.fromProto', () {
    test('defaults missing or non-positive currentPage to 1', () {
      final fromNull = PageInfo.fromProto(null);
      expect(fromNull.currentPage, 1);
      expect(fromNull.hasNextPage, isFalse);

      final fromZero = PageInfo.fromProto(
        pb.PageInfo(currentPage: 0, hasNextPage: true),
      );
      expect(fromZero.currentPage, 1);
      expect(fromZero.hasNextPage, isTrue);

      final fromValid = PageInfo.fromProto(
        pb.PageInfo(currentPage: 3, hasNextPage: true),
      );
      expect(fromValid.currentPage, 3);
      expect(fromValid.hasNextPage, isTrue);
    });
  });

  group('MediaListStatus', () {
    test('fromString is case-insensitive and falls back to current', () {
      expect(MediaListStatus.fromString('CURRENT'), MediaListStatus.current);
      expect(MediaListStatus.fromString('planning'), MediaListStatus.planning);
      expect(
        MediaListStatus.fromString('Completed'),
        MediaListStatus.completed,
      );
      expect(MediaListStatus.fromString('DROPPED'), MediaListStatus.dropped);
      expect(MediaListStatus.fromString('paused'), MediaListStatus.paused);
      expect(
        MediaListStatus.fromString('REPEATING'),
        MediaListStatus.repeating,
      );
      expect(MediaListStatus.fromString('unknown'), MediaListStatus.current);
    });

    test('sectionStatus maps repeating to current and keeps others', () {
      expect(MediaListStatus.repeating.sectionStatus, MediaListStatus.current);
      expect(MediaListStatus.current.sectionStatus, MediaListStatus.current);
      expect(MediaListStatus.planning.sectionStatus, MediaListStatus.planning);
      expect(
        MediaListStatus.completed.sectionStatus,
        MediaListStatus.completed,
      );
      expect(MediaListStatus.paused.sectionStatus, MediaListStatus.paused);
      expect(MediaListStatus.dropped.sectionStatus, MediaListStatus.dropped);
    });
  });
}

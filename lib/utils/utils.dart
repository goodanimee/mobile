import 'package:goodanime/models/common/common.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Utilities for working with colors
class ColorUtils {
  /// Parses [hexString] to a [Color], returning `null` when missing or invalid.
  static Color? tryFromHex(String? hexString) {
    if (hexString == null || hexString.isEmpty) return null;

    try {
      final hex = hexString.replaceAll('#', '');
      if (hex.length == 6) {
        return Color(int.parse('FF$hex', radix: 16));
      } else if (hex.length == 8) {
        return Color(int.parse(hex, radix: 16));
      }
    } catch (_) {}

    return null;
  }

  /// Parse hex color string to Color
  static Color fromHex(String? hexString, {Color fallback = Colors.grey}) =>
      tryFromHex(hexString) ?? fallback;
}

/// Utilities for working with strings
class StringUtils {
  /// Language name to short abbreviation
  static String getLanguageAbbreviation(String? language) {
    if (language == null) return 'Link';

    final l = language.toLowerCase();
    if (l.contains('japanese')) return 'JP';
    if (l.contains('english')) return 'EN';
    if (l.contains('chinese')) return 'CN';
    if (l.contains('korean')) return 'KR';
    if (l.contains('spanish')) return 'ES';
    if (l.contains('french')) return 'FR';
    if (l.contains('german')) return 'DE';
    if (l.contains('italian')) return 'IT';
    if (l.contains('portuguese')) return 'PT';

    return 'Link';
  }

  /// Capitalize text
  static String capitalize(String text) {
    if (text.isEmpty) return text;
    return text
        .split(' ')
        .map((word) {
          if (word.isEmpty) return word;
          return word[0].toUpperCase() + word.substring(1).toLowerCase();
        })
        .join(' ');
  }

  /// Format duration to human-readable airing string
  static String formatAiringDuration(int remainingSeconds) {
    final duration = Duration(seconds: remainingSeconds);
    if (duration.inDays >= 1) {
      return '${duration.inDays} ${pluralize(duration.inDays, "day", "days")}';
    } else if (duration.inHours >= 1) {
      return '${duration.inHours} ${pluralize(duration.inHours, "hour", "hours")}';
    } else {
      return 'an hour';
    }
  }

  /// Format numbers compactly (e.g. 4312 -> 4.3k, 1104299 -> 1.1m)
  static String formatCompactNumber(int number) {
    return NumberFormat.compact().format(number).toLowerCase();
  }

  /// Returns the correct singular or plural form of a word based on the [count].
  static String pluralize(int count, String singular, String plural) {
    return Intl.plural(count, one: singular, other: plural);
  }
}

/// Utilities for sorting media list entries and comparing fuzzy dates.
class MediaListSortUtils {
  /// Sorts [entries] in-place according to [sortType] and [isAscending].
  static void sortEntries(
    List<MediaListEntryWithMedia> entries, {
    required String sortType,
    required bool isAscending,
  }) {
    switch (sortType) {
      case 'title':
        entries.sort((a, b) {
          final tA = a.media.title.userPreferred.trim().toLowerCase();
          final tB = b.media.title.userPreferred.trim().toLowerCase();
          if (tA.isEmpty && tB.isEmpty) return 0;
          if (tA.isEmpty) return -1;
          if (tB.isEmpty) return 1;
          return isAscending ? tA.compareTo(tB) : tB.compareTo(tA);
        });
        break;
      case 'score':
        entries.sort((a, b) {
          final scoreA = a.score;
          final scoreB = b.score;
          final hasScoreA = scoreA > 0;
          final hasScoreB = scoreB > 0;

          if (hasScoreA && hasScoreB) {
            return isAscending
                ? scoreA.compareTo(scoreB)
                : scoreB.compareTo(scoreA);
          }
          if (hasScoreA) return -1;
          if (hasScoreB) return 1;

          final commA = a.media.averageScore;
          final commB = b.media.averageScore;
          return isAscending ? commA.compareTo(commB) : commB.compareTo(commA);
        });
        break;
      case 'progress':
        entries.sort((a, b) {
          return isAscending
              ? a.progress.compareTo(b.progress)
              : b.progress.compareTo(a.progress);
        });
        break;
      case 'release_date':
        entries.sort((a, b) {
          return _compareNullablePositive(
            a.media.startYear,
            b.media.startYear,
            ascending: isAscending,
          );
        });
        break;
      case 'started_date':
        entries.sort((a, b) {
          return compareFuzzyDates(
            a.startedAt,
            b.startedAt,
            ascending: isAscending,
          );
        });
        break;
      case 'completed_date':
        entries.sort((a, b) {
          return compareFuzzyDates(
            a.completedAt,
            b.completedAt,
            ascending: isAscending,
          );
        });
        break;
    }
  }

  static int _compareNullablePositive(
    int? a,
    int? b, {
    required bool ascending,
  }) {
    final normA = (a != null && a > 0) ? a : null;
    final normB = (b != null && b > 0) ? b : null;
    if (normA == null && normB == null) return 0;
    if (normA == null) return 1;
    if (normB == null) return -1;
    return ascending ? normA.compareTo(normB) : normB.compareTo(normA);
  }

  /// Compares two [FuzzyDate] instances with null/zero components sorted last.
  static int compareFuzzyDates(
    FuzzyDate? a,
    FuzzyDate? b, {
    required bool ascending,
  }) {
    if (a == null && b == null) return 0;
    if (a == null) return 1;
    if (b == null) return -1;

    final yearCmp = _compareNullablePositive(
      a.year,
      b.year,
      ascending: ascending,
    );
    if (yearCmp != 0) return yearCmp;
    if (a.year == null || a.year! <= 0) return 0;

    final monthCmp = _compareNullablePositive(
      a.month,
      b.month,
      ascending: ascending,
    );
    if (monthCmp != 0) return monthCmp;
    if (a.month == null || a.month! <= 0) return 0;

    return _compareNullablePositive(a.day, b.day, ascending: ascending);
  }
}

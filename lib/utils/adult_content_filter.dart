import 'package:goodanime/models/activity/activity.dart';

/// Returns whether [genre] is the AniList adult-only genre (`Hentai`).
bool isAdultGenre(String genre) => genre.trim().toLowerCase() == 'hentai';

/// Filters filmography [items] when [displayAdult] is disabled and the first page has SFW entries.
List<T> filterFilmographyByAdult<T>(
  List<T> items, {
  required bool displayAdult,
  required bool hasNonAdultOnFirstPage,
  required bool Function(T item) isAdult,
}) {
  if (displayAdult || !hasNonAdultOnFirstPage) {
    return items;
  }
  return items.where((item) => !isAdult(item)).toList();
}

/// Returns whether [activity] should be shown for the active [displayAdult] setting.
bool isActivityVisibleForAdultSetting(
  UserActivity activity, {
  required bool displayAdult,
  int? viewerId,
  bool isSelfProfile = false,
}) {
  if (displayAdult || activity.media?.isAdult != true) {
    return true;
  }
  return isSelfProfile || (viewerId != null && activity.user?.id == viewerId);
}

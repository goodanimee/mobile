/// Parsing and formatting helpers for app settings preferences.
library;

final RegExp _timezoneOffsetPattern = RegExp(r'^([+-]?)(\d{1,2}):(\d{2})$');

/// Sentinel value indicating the device's current UTC offset should be used.
const String deviceTimezoneValue = 'device';

/// Minutes in two weeks (maximum fixed merge interval before "always").
const int activityMergeTimeTwoWeeksMinutes = 20160;

/// Minutes value sent to AniList representing "always" merge activities.
const int activityMergeTimeAlwaysMinutes = 29160;

/// Sentinel string value representing "always" merge activities.
const String activityMergeTimeAlwaysValue = 'always';

/// Formats [offset] as `'+HH:MM'` or `'-HH:MM'`.
String formatTimezoneOffsetValue(Duration offset) {
  final totalMinutes = offset.inMinutes;
  final sign = totalMinutes < 0 ? '-' : '+';
  final absMinutes = totalMinutes.abs();
  final hours = (absMinutes ~/ 60).toString().padLeft(2, '0');
  final minutes = (absMinutes % 60).toString().padLeft(2, '0');
  return '$sign$hours:$minutes';
}

/// Normalizes a raw AniList timezone string to `'+/-HH:MM'`, or `null` if invalid.
String? normalizeTimezoneFromAnilist(String? raw) {
  if (raw == null) return null;
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;
  final match = _timezoneOffsetPattern.firstMatch(trimmed);
  if (match == null) return null;
  final rawSign = match.group(1)!;
  final hours = int.parse(match.group(2)!);
  final minutes = int.parse(match.group(3)!);
  if (hours > 14 || minutes >= 60 || (hours == 14 && minutes > 0)) {
    return null;
  }
  final paddedHours = hours.toString().padLeft(2, '0');
  final paddedMinutes = minutes.toString().padLeft(2, '0');
  if (hours == 0 && minutes == 0) {
    return '+00:00';
  }
  final sign = rawSign == '-' ? '-' : '+';
  return '$sign$paddedHours:$paddedMinutes';
}

/// Converts a local timezone setting value to AniList `-?HH:MM` format.
String? timezoneToAnilistValue(
  String value, {
  required Duration resolvedDeviceOffset,
}) {
  final candidate = value == deviceTimezoneValue
      ? formatTimezoneOffsetValue(resolvedDeviceOffset)
      : value;
  final normalized = normalizeTimezoneFromAnilist(candidate);
  if (normalized == null) return null;
  if (normalized.startsWith('+')) {
    return normalized.substring(1);
  }
  return normalized;
}

/// Normalizes AniList activity merge time in [minutes] to a local option value.
String normalizeActivityMergeTimeFromMinutes(int minutes) {
  if (minutes <= 0) return '0';
  if (minutes > activityMergeTimeTwoWeeksMinutes) {
    return activityMergeTimeAlwaysValue;
  }
  return minutes.toString();
}

/// Converts a local activity merge time option value to AniList minutes.
int? activityMergeTimeToAnilistMinutes(String value) {
  final trimmed = value.trim();
  if (trimmed == activityMergeTimeAlwaysValue) {
    return activityMergeTimeAlwaysMinutes;
  }
  final parsed = int.tryParse(trimmed);
  if (parsed == null || parsed < 0) return null;
  return parsed;
}

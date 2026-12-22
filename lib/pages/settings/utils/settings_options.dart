import '../widgets/settings_ui_widgets.dart';

/// Selectable activity merge time options for settings.
const List<SettingsPickerOption> activityMergeTimeOptions = [
  (value: '0', label: 'Never', subtitle: null),
  (value: '30', label: '30 minutes', subtitle: null),
  (value: '60', label: '1 hour', subtitle: null),
  (value: '120', label: '2 hours', subtitle: null),
  (value: '180', label: '3 hours', subtitle: null),
  (value: '360', label: '6 hours', subtitle: null),
  (value: '720', label: '12 hours', subtitle: null),
  (value: '1440', label: '1 day', subtitle: null),
  (value: '2880', label: '2 days', subtitle: null),
  (value: '4320', label: '3 days', subtitle: null),
  (value: '10080', label: '1 week', subtitle: null),
  (value: '20160', label: '2 weeks', subtitle: null),
  (value: 'always', label: 'Always', subtitle: null),
];

/// Selectable default launch tab options for settings.
const List<SettingsPickerOption> defaultLaunchTabOptions = [
  (value: 'resume', label: 'Resume Last', subtitle: null),
  (value: 'home', label: 'Home', subtitle: null),
  (value: 'anime', label: 'Anime List', subtitle: null),
  (value: 'manga', label: 'Manga List', subtitle: null),
  (value: 'search', label: 'Search', subtitle: null),
  (value: 'profile', label: 'Profile', subtitle: null),
];

/// Selectable timezone options for settings.
const List<SettingsPickerOption> timezoneOptions = [
  (
    value: 'device',
    label: 'Use Device Timezone',
    subtitle: 'Follow your system clock offset automatically',
  ),
  (
    value: '-12:00',
    label: 'UTC-12:00 (IDLW)',
    subtitle: 'Baker Island, Howland Island',
  ),
  (value: '-11:00', label: 'UTC-11:00 (SST)', subtitle: 'American Samoa, Niue'),
  (value: '-10:00', label: 'UTC-10:00 (HST)', subtitle: 'Hawaii, Honolulu'),
  (value: '-09:00', label: 'UTC-09:00 (AKST)', subtitle: 'Alaska, Anchorage'),
  (
    value: '-08:00',
    label: 'UTC-08:00 (PST)',
    subtitle: 'Pacific Time - Los Angeles, Vancouver',
  ),
  (
    value: '-07:00',
    label: 'UTC-07:00 (MST)',
    subtitle: 'Mountain Time - Denver, Phoenix',
  ),
  (
    value: '-06:00',
    label: 'UTC-06:00 (CST)',
    subtitle: 'Central Time - Chicago, Mexico City',
  ),
  (
    value: '-05:00',
    label: 'UTC-05:00 (EST)',
    subtitle: 'Eastern Time - New York, Toronto',
  ),
  (
    value: '-04:00',
    label: 'UTC-04:00 (AST)',
    subtitle: 'Atlantic Time - Halifax, Santiago',
  ),
  (
    value: '-03:30',
    label: 'UTC-03:30 (NST)',
    subtitle: "Newfoundland - St. John's",
  ),
  (
    value: '-03:00',
    label: 'UTC-03:00 (BRT/ART)',
    subtitle: 'Sao Paulo, Buenos Aires',
  ),
  (
    value: '-02:00',
    label: 'UTC-02:00 (GST)',
    subtitle: 'South Georgia, Fernando de Noronha',
  ),
  (value: '-01:00', label: 'UTC-01:00 (AZOT)', subtitle: 'Azores, Cape Verde'),
  (
    value: '+00:00',
    label: 'UTC+00:00 (UTC/GMT)',
    subtitle: 'London, Dublin, Lisbon',
  ),
  (
    value: '+01:00',
    label: 'UTC+01:00 (CET)',
    subtitle: 'Central European - Paris, Berlin, Madrid',
  ),
  (
    value: '+02:00',
    label: 'UTC+02:00 (EET)',
    subtitle: 'Eastern European - Athens, Cairo, Johannesburg',
  ),
  (
    value: '+03:00',
    label: 'UTC+03:00 (MSK/AST)',
    subtitle: 'Moscow, Istanbul, Riyadh',
  ),
  (
    value: '+03:30',
    label: 'UTC+03:30 (IRST)',
    subtitle: 'Iran Standard Time - Tehran',
  ),
  (
    value: '+04:00',
    label: 'UTC+04:00 (GST)',
    subtitle: 'Gulf Standard Time - Dubai, Baku',
  ),
  (
    value: '+04:30',
    label: 'UTC+04:30 (AFT)',
    subtitle: 'Afghanistan Time - Kabul',
  ),
  (
    value: '+05:00',
    label: 'UTC+05:00 (PKT)',
    subtitle: 'Pakistan Standard Time - Karachi, Tashkent',
  ),
  (
    value: '+05:30',
    label: 'UTC+05:30 (IST)',
    subtitle: 'India Standard Time - Mumbai, New Delhi',
  ),
  (
    value: '+05:45',
    label: 'UTC+05:45 (NPT)',
    subtitle: 'Nepal Time - Kathmandu',
  ),
  (
    value: '+06:00',
    label: 'UTC+06:00 (BST)',
    subtitle: 'Bangladesh Standard Time - Dhaka, Almaty',
  ),
  (
    value: '+06:30',
    label: 'UTC+06:30 (MMT)',
    subtitle: 'Myanmar Time - Yangon',
  ),
  (
    value: '+07:00',
    label: 'UTC+07:00 (ICT)',
    subtitle: 'Indochina Time - Bangkok, Jakarta, Hanoi',
  ),
  (
    value: '+08:00',
    label: 'UTC+08:00 (CST/SGT)',
    subtitle: 'Beijing, Singapore, Manila, Perth',
  ),
  (
    value: '+09:00',
    label: 'UTC+09:00 (JST/KST)',
    subtitle: 'Japan & Korea - Tokyo, Seoul',
  ),
  (
    value: '+09:30',
    label: 'UTC+09:30 (ACST)',
    subtitle: 'Australian Central - Adelaide, Darwin',
  ),
  (
    value: '+10:00',
    label: 'UTC+10:00 (AEST)',
    subtitle: 'Australian Eastern - Sydney, Melbourne',
  ),
  (
    value: '+11:00',
    label: 'UTC+11:00 (SBT)',
    subtitle: 'Solomon Islands, Noumea',
  ),
  (
    value: '+12:00',
    label: 'UTC+12:00 (NZST)',
    subtitle: 'New Zealand - Auckland, Fiji',
  ),
  (value: '+13:00', label: 'UTC+13:00 (TOT)', subtitle: 'Tonga, Samoa'),
  (
    value: '+14:00',
    label: 'UTC+14:00 (LINT)',
    subtitle: 'Line Islands - Kiritimati',
  ),
];

/// Returns the display label for an activity merge time option value.
String formatActivityMergeTimeLabel(String value) {
  for (final option in activityMergeTimeOptions) {
    if (option.value == value) return option.label;
  }
  final parsed = int.tryParse(value);
  if (parsed != null && parsed > 0) {
    return parsed == 1 ? '1 minute' : '$parsed minutes';
  }
  return value;
}

/// Returns the display label for a timezone option value.
String formatTimezoneLabel(String value) {
  for (final option in timezoneOptions) {
    if (option.value == value) return option.label;
  }
  if (value.startsWith('+') || value.startsWith('-')) {
    return 'UTC$value';
  }
  return value;
}

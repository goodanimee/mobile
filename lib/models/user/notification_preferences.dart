import 'dart:convert';

/// Descriptor for a single AniList notification preference toggle.
typedef NotificationOptionDescriptor = ({String type, String label});

/// Grouped AniList notification preference category.
typedef NotificationPreferenceGroup = ({
  String title,
  String subtitle,
  List<NotificationOptionDescriptor> items,
});

/// Ordered notification preference groups covering all 21 non-Airing AniList types.
const List<NotificationPreferenceGroup> anilistNotificationPreferenceGroups = [
  (
    title: 'Activity',
    subtitle: 'Messages, replies, mentions, and likes',
    items: [
      (type: 'ACTIVITY_MESSAGE', label: 'Activity Messages'),
      (type: 'ACTIVITY_REPLY', label: 'Activity Replies'),
      (type: 'ACTIVITY_REPLY_SUBSCRIBED', label: 'Subscribed Activity Replies'),
      (type: 'ACTIVITY_MENTION', label: 'Activity Mentions'),
      (type: 'ACTIVITY_LIKE', label: 'Activity Likes'),
      (type: 'ACTIVITY_REPLY_LIKE', label: 'Activity Reply Likes'),
    ],
  ),
  (
    title: 'Social',
    subtitle: 'Followers and follow requests',
    items: [
      (type: 'FOLLOWING', label: 'New Followers'),
      (type: 'FOLLOW_REQUEST', label: 'Follow Requests'),
      (type: 'FOLLOW_REQUEST_ACCEPTED', label: 'Follow Request Accepted'),
    ],
  ),
  (
    title: 'Media',
    subtitle: 'Related additions, edits, merges, and deletions',
    items: [
      (type: 'RELATED_MEDIA_ADDITION', label: 'Related Media Additions'),
      (type: 'MEDIA_DATA_CHANGE', label: 'Media Data Changes'),
      (type: 'MEDIA_MERGE', label: 'Media Merges'),
      (type: 'MEDIA_DELETION', label: 'Media Deletions'),
    ],
  ),
  (
    title: 'Forum',
    subtitle: 'Thread mentions, replies, and likes',
    items: [
      (type: 'THREAD_COMMENT_MENTION', label: 'Thread Comment Mentions'),
      (type: 'THREAD_SUBSCRIBED', label: 'Subscribed Threads'),
      (type: 'THREAD_COMMENT_REPLY', label: 'Thread Comment Replies'),
      (type: 'THREAD_LIKE', label: 'Thread Likes'),
      (type: 'THREAD_COMMENT_LIKE', label: 'Thread Comment Likes'),
    ],
  ),
  (
    title: 'Submissions',
    subtitle: 'Status updates for your submissions',
    items: [
      (type: 'MEDIA_SUBMISSION_UPDATE', label: 'Media Submission Updates'),
      (type: 'STAFF_SUBMISSION_UPDATE', label: 'Staff Submission Updates'),
      (
        type: 'CHARACTER_SUBMISSION_UPDATE',
        label: 'Character Submission Updates',
      ),
    ],
  ),
];

/// Creates a default notification preference map with all 21 types enabled.
Map<String, bool> defaultNotificationPreferences() {
  return Map<String, bool>.unmodifiable(<String, bool>{
    for (final group in anilistNotificationPreferenceGroups)
      for (final item in group.items) item.type: true,
  });
}

/// Immutable state for airing episodes and all 21 AniList notification types.
class NotificationPreferencesState {
  /// All 21 known non-Airing AniList notification type keys.
  static const Set<String> knownTypes = <String>{
    'ACTIVITY_MESSAGE',
    'ACTIVITY_REPLY',
    'ACTIVITY_REPLY_SUBSCRIBED',
    'ACTIVITY_MENTION',
    'ACTIVITY_LIKE',
    'ACTIVITY_REPLY_LIKE',
    'FOLLOWING',
    'FOLLOW_REQUEST',
    'FOLLOW_REQUEST_ACCEPTED',
    'RELATED_MEDIA_ADDITION',
    'MEDIA_DATA_CHANGE',
    'MEDIA_MERGE',
    'MEDIA_DELETION',
    'THREAD_COMMENT_MENTION',
    'THREAD_SUBSCRIBED',
    'THREAD_COMMENT_REPLY',
    'THREAD_LIKE',
    'THREAD_COMMENT_LIKE',
    'MEDIA_SUBMISSION_UPDATE',
    'STAFF_SUBMISSION_UPDATE',
    'CHARACTER_SUBMISSION_UPDATE',
  };

  /// Whether airing episode notifications are enabled.
  final bool airingNotifications;

  /// Unmodifiable map of non-Airing AniList notification type keys to enabled states.
  final Map<String, bool> options;

  /// Creates a notification preferences state.
  const NotificationPreferencesState({
    required this.airingNotifications,
    required this.options,
  });

  /// Creates the default state with airing and all 21 notification types enabled.
  factory NotificationPreferencesState.defaults() =>
      NotificationPreferencesState(
        airingNotifications: true,
        options: defaultNotificationPreferences(),
      );

  /// Creates a normalized state from AniList viewer option values.
  factory NotificationPreferencesState.fromAnilistOptions({
    bool? airingNotifications,
    Map<String, bool>? options,
  }) => NotificationPreferencesState(
    airingNotifications: airingNotifications ?? true,
    options: normalizeOptions(options),
  );

  /// Normalizes [raw] into an unmodifiable map covering all 21 known types in canonical order.
  static Map<String, bool> normalizeOptions(Map<String, bool>? raw) {
    return Map<String, bool>.unmodifiable(<String, bool>{
      for (final group in anilistNotificationPreferenceGroups)
        for (final item in group.items) item.type: raw?[item.type] ?? true,
    });
  }

  /// Encodes normalized notification options as a JSON object string.
  static String encodeOptionsJson(Map<String, bool> options) {
    return jsonEncode(normalizeOptions(options));
  }

  /// Decodes a JSON object string into a normalized map, or `null` if invalid.
  static Map<String, bool>? decodeOptionsJson(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final parsed = <String, bool>{};
      for (final entry in decoded.entries) {
        final key = entry.key;
        final value = entry.value;
        if (key is String && value is bool && knownTypes.contains(key)) {
          parsed[key] = value;
        }
      }
      return normalizeOptions(parsed);
    } catch (_) {
      return null;
    }
  }

  /// Compares two option maps across all 21 known types, defaulting missing entries to `true`.
  static bool optionsEqual(Map<String, bool> a, Map<String, bool> b) {
    for (final group in anilistNotificationPreferenceGroups) {
      for (final item in group.items) {
        if ((a[item.type] ?? true) != (b[item.type] ?? true)) {
          return false;
        }
      }
    }
    return true;
  }

  /// Number of currently enabled notification toggles including airing episodes.
  int get enabledCount =>
      (airingNotifications ? 1 : 0) + options.values.where((v) => v).length;

  /// Total number of notification toggles including airing episodes.
  int get totalCount => 1 + options.length;

  /// Whether at least one sub-option in [group] is enabled.
  bool isGroupEnabled(NotificationPreferenceGroup group) =>
      group.items.any((item) => options[item.type] ?? true);

  /// Returns a copy of this state with the provided fields replaced.
  NotificationPreferencesState copyWith({
    bool? airingNotifications,
    Map<String, bool>? options,
  }) {
    return NotificationPreferencesState(
      airingNotifications: airingNotifications ?? this.airingNotifications,
      options: options != null ? normalizeOptions(options) : this.options,
    );
  }
}

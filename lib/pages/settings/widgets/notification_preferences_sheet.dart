import 'package:goodanime/components/settings/settings.dart';
import 'package:material_ui/material_ui.dart';

import 'settings_ui_widgets.dart';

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
  return <String, bool>{
    for (final group in anilistNotificationPreferenceGroups)
      for (final item in group.items) item.type: true,
  };
}

/// Immutable state for airing episodes and all 21 AniList notification types.
class NotificationPreferencesState {
  /// Whether airing episode notifications are enabled.
  final bool airingNotifications;

  /// Map of non-Airing AniList notification type keys to enabled states.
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
      options: options ?? this.options,
    );
  }
}

/// Draggable bottom sheet displaying grouped AniList notification toggles.
class NotificationPreferencesSheet extends StatefulWidget {
  /// Initial notification preferences state.
  final NotificationPreferencesState initialState;

  /// Callback invoked whenever a toggle changes.
  final ValueChanged<NotificationPreferencesState>? onChanged;

  /// Creates a notification preferences bottom sheet.
  const NotificationPreferencesSheet({
    super.key,
    required this.initialState,
    this.onChanged,
  });

  /// Displays the notification preferences modal bottom sheet.
  static Future<void> show(
    BuildContext context, {
    required NotificationPreferencesState initialState,
    ValueChanged<NotificationPreferencesState>? onChanged,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => NotificationPreferencesSheet(
        initialState: initialState,
        onChanged: onChanged,
      ),
    );
  }

  @override
  State<NotificationPreferencesSheet> createState() =>
      _NotificationPreferencesSheetState();
}

class _NotificationPreferencesSheetState
    extends State<NotificationPreferencesSheet> {
  late NotificationPreferencesState _state;

  @override
  void initState() {
    super.initState();
    _state = NotificationPreferencesState(
      airingNotifications: widget.initialState.airingNotifications,
      options: Map<String, bool>.unmodifiable(widget.initialState.options),
    );
  }

  void _updateState(NotificationPreferencesState next) {
    setState(() => _state = next);
    widget.onChanged?.call(next);
  }

  void _toggleAiring(bool value) {
    _updateState(_state.copyWith(airingNotifications: value));
  }

  void _toggleGroup(NotificationPreferenceGroup group, bool value) {
    final nextOptions = Map<String, bool>.from(_state.options);
    for (final item in group.items) {
      nextOptions[item.type] = value;
    }
    _updateState(
      _state.copyWith(options: Map<String, bool>.unmodifiable(nextOptions)),
    );
  }

  void _toggleType(String type, bool value) {
    final nextOptions = Map<String, bool>.from(_state.options)..[type] = value;
    _updateState(
      _state.copyWith(options: Map<String, bool>.unmodifiable(nextOptions)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom + 20;

    return SettingsModalSheetShell(
      title: 'Notification Preferences',
      syncsWithAnilist: true,
      initialChildSize: 0.78,
      bodyBuilder: (context, scrollController) {
        return ListView(
          controller: scrollController,
          padding: EdgeInsets.fromLTRB(20, 16, 20, bottomPadding),
          children: [
            SettingsCard(
              child: SettingsSwitchRow(
                title: 'Airing Episodes',
                subtitle: 'Get notified when a show you are watching airs',
                value: _state.airingNotifications,
                onChanged: _toggleAiring,
              ),
            ),
            for (final group in anilistNotificationPreferenceGroups) ...[
              const SizedBox(height: 12),
              SettingsCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SettingsSwitchRow(
                      title: group.title,
                      subtitle: group.subtitle,
                      value: _state.isGroupEnabled(group),
                      onChanged: (value) => _toggleGroup(group, value),
                    ),
                    const SettingsTreeGap(height: 12.0, topInset: 4.0),
                    for (var i = 0; i < group.items.length; i++) ...[
                      if (i > 0) const SettingsTreeGap(height: 4.0),
                      SettingsTreeSubSwitchRow(
                        title: group.items[i].label,
                        value: _state.options[group.items[i].type] ?? true,
                        onChanged: (value) =>
                            _toggleType(group.items[i].type, value),
                        isLast: i == group.items.length - 1,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

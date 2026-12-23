import 'dart:async';

import 'package:goodanime/components/settings/settings.dart';
import 'package:goodanime/models/user/user.dart';
import 'package:material_ui/material_ui.dart';

import '../../../services/app_settings_service.dart';
import '../../../services/auth_service.dart';
import '../../../services/notification_poll_service.dart';
import '../../../theme/theme.dart';
import 'settings_ui_widgets.dart';

/// Draggable bottom sheet displaying push and grouped AniList notification toggles.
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
      backgroundColor: transparentColor,
      builder: (_) => NotificationPreferencesSheet(
        initialState: initialState,
        onChanged: onChanged,
      ),
    );
  }

  /// Creates the mutable state for [NotificationPreferencesSheet].
  @override
  State<NotificationPreferencesSheet> createState() =>
      _NotificationPreferencesSheetState();
}

class _NotificationPreferencesSheetState
    extends State<NotificationPreferencesSheet> {
  late NotificationPreferencesState _state;
  bool _isUpdatingPushNotifications = false;

  /// Initializes the local editable notification preferences state.
  @override
  void initState() {
    super.initState();
    _state = NotificationPreferencesState.fromAnilistOptions(
      airingNotifications: widget.initialState.airingNotifications,
      options: widget.initialState.options,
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
    _updateState(_state.copyWith(options: nextOptions));
  }

  void _toggleType(String type, bool value) {
    final nextOptions = Map<String, bool>.from(_state.options)..[type] = value;
    _updateState(_state.copyWith(options: nextOptions));
  }

  Future<void> _handlePushNotificationsChanged(bool value) async {
    if (_isUpdatingPushNotifications) return;
    _isUpdatingPushNotifications = true;
    try {
      final isAuthenticated = await AuthService.getRawToken() != null;
      await NotificationPollService.setPushNotificationsEnabled(
        value,
        isAuthenticated: isAuthenticated,
      );
    } finally {
      _isUpdatingPushNotifications = false;
    }
  }

  /// Builds the notification preferences bottom sheet.
  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom + 20;

    return SettingsModalSheetShell(
      title: 'Notification Preferences',
      initialChildSize: 0.78,
      bodyBuilder: (context, scrollController) {
        return ListView(
          controller: scrollController,
          padding: EdgeInsets.fromLTRB(
            kPageHorizontalPadding,
            16,
            kPageHorizontalPadding,
            bottomPadding,
          ),
          children: [
            ValueListenableBuilder<bool>(
              valueListenable: AppSettingsService.pushNotificationsEnabled,
              builder: (context, pushEnabled, _) {
                return SettingsCard(
                  child: SettingsSwitchRow(
                    title: 'Push Notifications',
                    subtitle: 'Alert in the background every 30 minutes',
                    value: pushEnabled,
                    onChanged: (value) =>
                        unawaited(_handlePushNotificationsChanged(value)),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            SettingsCard(
              child: SettingsSwitchRow(
                title: 'Airing Episodes',
                subtitle: 'Get notified when a show you are watching airs',
                syncsWithAnilist: true,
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
                      syncsWithAnilist: true,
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

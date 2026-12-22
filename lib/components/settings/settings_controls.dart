import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';
import 'anilist_sync_icon.dart';

/// Title header for a setting item with an optional AniList sync indicator.
class SettingsTitleHeader extends StatelessWidget {
  /// Display title for the setting.
  final String title;

  /// Whether the setting syncs with the user's AniList account.
  final bool syncsWithAnilist;

  /// Optional text line height override.
  final double? lineHeight;

  /// Creates a settings title header.
  const SettingsTitleHeader({
    super.key,
    required this.title,
    this.syncsWithAnilist = false,
    this.lineHeight,
  });

  /// Builds the settings title header.
  @override
  Widget build(BuildContext context) {
    final titleWidget = Text(
      title,
      style: TextStyle(
        color: textPrimary,
        fontSize: fontMedium(context),
        fontWeight: FontWeight.w600,
        height: lineHeight,
      ),
    );
    if (!syncsWithAnilist) {
      return titleWidget;
    }
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      runSpacing: 2,
      children: [titleWidget, const AnilistSyncIcon()],
    );
  }
}

/// Theme-matched switch control for settings toggles.
class SettingsSwitch extends StatelessWidget {
  /// Current toggle state.
  final bool value;

  /// Callback invoked when the toggle state changes.
  final ValueChanged<bool> onChanged;

  /// Creates a themed settings switch.
  const SettingsSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  /// Builds the themed settings switch.
  @override
  Widget build(BuildContext context) {
    return Switch(
      value: value,
      onChanged: onChanged,
      activeThumbColor: textPrimary,
      activeTrackColor: borderColor,
      inactiveThumbColor: textMuted,
      inactiveTrackColor: bgColor,
      trackOutlineColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.selected)) {
          return borderColor;
        }
        return cardBorderColor;
      }),
    );
  }
}

/// Title and optional subtitle column used in switch and action settings rows.
class SettingsSwitchTextColumn extends StatelessWidget {
  /// Setting title.
  final String title;

  /// Optional secondary description or summary line.
  final String? subtitle;

  /// Whether the setting syncs with the user's AniList account.
  final bool syncsWithAnilist;

  /// Creates a switch text column.
  const SettingsSwitchTextColumn({
    super.key,
    required this.title,
    this.subtitle,
    this.syncsWithAnilist = false,
  });

  /// Builds the switch text column.
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsTitleHeader(
          title: title,
          syncsWithAnilist: syncsWithAnilist,
          lineHeight: 1.25,
        ),
        if (subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            style: TextStyle(color: textMuted, fontSize: fontSmall(context)),
          ),
        ],
      ],
    );
  }
}

/// Horizontal row pairing descriptive text with a [SettingsSwitch].
class SettingsSwitchRow extends StatelessWidget {
  /// Setting title.
  final String title;

  /// Optional descriptive subtitle.
  final String? subtitle;

  /// Whether the setting syncs with the user's AniList account.
  final bool syncsWithAnilist;

  /// Current toggle state.
  final bool value;

  /// Callback invoked when the switch is toggled.
  final ValueChanged<bool> onChanged;

  /// Creates a settings switch row.
  const SettingsSwitchRow({
    super.key,
    required this.title,
    this.subtitle,
    this.syncsWithAnilist = false,
    required this.value,
    required this.onChanged,
  });

  /// Builds the settings switch row.
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SettingsSwitchTextColumn(
            title: title,
            subtitle: subtitle,
            syncsWithAnilist: syncsWithAnilist,
          ),
        ),
        const SizedBox(width: 12),
        SettingsSwitch(value: value, onChanged: onChanged),
      ],
    );
  }
}

/// Full-width red-tinted sign out button for settings surfaces.
class SettingsSignOutButton extends StatelessWidget {
  /// Callback invoked when tapped.
  final VoidCallback onTap;

  /// Creates a sign out button.
  const SettingsSignOutButton({super.key, required this.onTap});

  /// Builds the sign out button.
  @override
  Widget build(BuildContext context) {
    return Material(
      color: dangerColor.withValues(alpha: 0.14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: dangerColor.withValues(alpha: 0.35)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(LucideIcons.logOut, color: dangerColor, size: 18),
              const SizedBox(width: 10),
              Text(
                'Sign Out',
                style: TextStyle(
                  color: dangerColor,
                  fontSize: fontMedium(context),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

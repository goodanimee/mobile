import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/settings/settings.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/theme.dart';

/// Option descriptor for [SettingsOptionPickerSheet].
typedef SettingsPickerOption = ({String value, String label, String? subtitle});

/// Section heading grouping related cards on the settings page.
class SettingsSectionHeader extends StatelessWidget {
  /// Section title text.
  final String title;

  /// Creates a settings section header.
  const SettingsSectionHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 2, bottom: 10),
      child: Text(
        title,
        style: TextStyle(
          color: textSecondary,
          fontSize: fontMedium(context),
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

/// Tappable settings card displaying title, summary or subtitle, and trailing widget.
class SettingsActionCard extends StatelessWidget {
  /// Setting title.
  final String title;

  /// Optional descriptive subtitle shown beneath [title].
  final String? subtitle;

  /// Optional active summary value displayed when [subtitle] is omitted or alongside it.
  final String? valueText;

  /// Whether the setting syncs with the user's AniList account.
  final bool syncsWithAnilist;

  /// Callback invoked when the card is tapped.
  final VoidCallback? onTap;

  /// Optional custom trailing widget replacing the default chevron.
  final Widget? trailing;

  /// Creates a tappable settings action card.
  const SettingsActionCard({
    super.key,
    required this.title,
    this.subtitle,
    this.valueText,
    this.syncsWithAnilist = false,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final secondaryText = (subtitle != null && subtitle!.isNotEmpty)
        ? subtitle
        : valueText;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SettingsCard(
        child: Row(
          children: [
            Expanded(
              child: SettingsSwitchTextColumn(
                title: title,
                subtitle: secondaryText,
                syncsWithAnilist: syncsWithAnilist,
              ),
            ),
            if (subtitle != null &&
                subtitle!.isNotEmpty &&
                valueText != null &&
                valueText!.isNotEmpty) ...[
              const SizedBox(width: 8),
              Text(
                valueText!,
                style: TextStyle(
                  color: textSecondary,
                  fontSize: fontSmall(context),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            const SizedBox(width: 12),
            trailing ??
                const Icon(
                  LucideIcons.chevronRight,
                  size: 18,
                  color: textMuted,
                ),
          ],
        ),
      ),
    );
  }
}

/// Standalone settings card containing a single switch row.
class SettingsSwitchCard extends StatelessWidget {
  /// Setting title.
  final String title;

  /// Descriptive subtitle beneath the title.
  final String subtitle;

  /// Whether the setting syncs with the user's AniList account.
  final bool syncsWithAnilist;

  /// Current toggle state.
  final bool value;

  /// Callback invoked when the switch is toggled.
  final ValueChanged<bool> onChanged;

  /// Creates a standalone settings switch card.
  const SettingsSwitchCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.syncsWithAnilist = false,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SettingsCard(
      child: SettingsSwitchRow(
        title: title,
        subtitle: subtitle,
        syncsWithAnilist: syncsWithAnilist,
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}

/// Bordered action button used inside settings cards.
class SettingsOutlineButton extends StatelessWidget {
  /// Button text label.
  final String label;

  /// Optional leading icon.
  final IconData? icon;

  /// Whether to highlight the button with accent border and tint.
  final bool accent;

  /// Callback invoked when the button is tapped.
  final VoidCallback? onTap;

  /// Creates a bordered settings action button.
  const SettingsOutlineButton({
    super.key,
    required this.label,
    this.icon,
    this.accent = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: accent ? borderColor.withValues(alpha: 0.18) : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: accent ? borderColor : cardBorderColor),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 14,
                  color: accent ? textPrimary : textSecondary,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  color: textPrimary,
                  fontSize: fontSmall(context),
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

/// Shared draggable modal bottom sheet container for settings sub-sheets.
class SettingsModalSheetShell extends StatefulWidget {
  /// Primary title displayed in the sheet header.
  final String title;

  /// Optional subtitle displayed beneath [title].
  final String? subtitle;

  /// Whether to display [AnilistSyncIcon] next to [title].
  final bool syncsWithAnilist;

  /// Initial fractional height of the sheet.
  final double initialChildSize;

  /// Minimum fractional height of the sheet.
  final double minChildSize;

  /// Maximum fractional height of the sheet.
  final double maxChildSize;

  /// Builder creating the scrollable content bound to [scrollController].
  final Widget Function(BuildContext context, ScrollController scrollController)
  bodyBuilder;

  /// Creates a draggable settings modal sheet shell.
  const SettingsModalSheetShell({
    super.key,
    required this.title,
    this.subtitle,
    this.syncsWithAnilist = false,
    this.initialChildSize = 0.65,
    this.minChildSize = 0.4,
    this.maxChildSize = 0.92,
    required this.bodyBuilder,
  });

  @override
  State<SettingsModalSheetShell> createState() =>
      _SettingsModalSheetShellState();
}

class _SettingsModalSheetShellState extends State<SettingsModalSheetShell> {
  late final DraggableScrollableController _sheetController;

  @override
  void initState() {
    super.initState();
    _sheetController = DraggableScrollableController();
  }

  @override
  void dispose() {
    _sheetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final header = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 4),
          child: Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 6,
                runSpacing: 4,
                children: [
                  Text(
                    widget.title,
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: fontLarge(context),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (widget.syncsWithAnilist) const AnilistSyncIcon(),
                ],
              ),
              if (widget.subtitle != null && widget.subtitle!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  widget.subtitle!,
                  style: TextStyle(
                    color: textMuted,
                    fontSize: fontSmall(context),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );

    return DraggableScrollableSheet(
      controller: _sheetController,
      initialChildSize: widget.initialChildSize,
      minChildSize: widget.minChildSize,
      maxChildSize: widget.maxChildSize,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: surfaceElevated,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: cardBorderColor),
          ),
          child: Column(
            children: [
              BottomSheetDragHeader(
                controller: _sheetController,
                minChildSize: widget.minChildSize,
                maxChildSize: widget.maxChildSize,
                child: header,
              ),
              const Divider(height: 1, color: cardBorderColor),
              Expanded(child: widget.bodyBuilder(context, scrollController)),
            ],
          ),
        );
      },
    );
  }
}

/// Modal bottom sheet allowing selection of a single option value.
class SettingsOptionPickerSheet extends StatelessWidget {
  /// Sheet title.
  final String title;

  /// Optional subtitle beneath the title.
  final String? subtitle;

  /// Whether the setting syncs with AniList.
  final bool syncsWithAnilist;

  /// Available selectable options.
  final List<SettingsPickerOption> options;

  /// Currently selected option value.
  final String selectedValue;

  /// Creates an option picker sheet.
  const SettingsOptionPickerSheet({
    super.key,
    required this.title,
    this.subtitle,
    this.syncsWithAnilist = false,
    required this.options,
    required this.selectedValue,
  });

  /// Displays the option picker sheet and returns the chosen value, if any.
  static Future<String?> show(
    BuildContext context, {
    required String title,
    String? subtitle,
    bool syncsWithAnilist = false,
    required List<SettingsPickerOption> options,
    required String selectedValue,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SettingsOptionPickerSheet(
        title: title,
        subtitle: subtitle,
        syncsWithAnilist: syncsWithAnilist,
        options: options,
        selectedValue: selectedValue,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom + 20;
    return SettingsModalSheetShell(
      title: title,
      subtitle: subtitle,
      syncsWithAnilist: syncsWithAnilist,
      initialChildSize: 0.6,
      bodyBuilder: (context, scrollController) {
        return ListView.separated(
          controller: scrollController,
          padding: EdgeInsets.fromLTRB(20, 16, 20, bottomPadding),
          itemCount: options.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final option = options[index];
            final isSelected = option.value == selectedValue;
            return Material(
              color: isSelected ? borderColor.withValues(alpha: 0.16) : bgColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: isSelected ? borderColor : cardBorderColor,
                ),
              ),
              child: InkWell(
                onTap: () => Navigator.of(context).pop(option.value),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              option.label,
                              style: TextStyle(
                                color: textPrimary,
                                fontSize: fontMedium(context),
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                              ),
                            ),
                            if (option.subtitle != null &&
                                option.subtitle!.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                option.subtitle!,
                                style: TextStyle(
                                  color: textMuted,
                                  fontSize: fontSmall(context),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (isSelected)
                        const Icon(
                          LucideIcons.check,
                          size: 18,
                          color: borderColor,
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

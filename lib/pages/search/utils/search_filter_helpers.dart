import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/theme.dart';

/// Visual styling and badge metadata for a tri-state search filter button.
class TriStateButtonSummary {
  /// Displayed button label.
  final String label;

  /// Button border color.
  final Color borderColor;

  /// Button background color.
  final Color backgroundColor;

  /// Optional leading icon.
  final IconData? icon;

  /// Leading icon color.
  final Color iconColor;

  /// Optional trailing badge widget.
  final Widget? badge;

  /// Creates a tri-state button summary.
  const TriStateButtonSummary({
    required this.label,
    required this.borderColor,
    required this.backgroundColor,
    required this.icon,
    required this.iconColor,
    required this.badge,
  });
}

/// Visual styling for a range or single-select filter button.
class FilterButtonVisuals {
  /// Button border color.
  final Color borderColor;

  /// Button background color.
  final Color backgroundColor;

  /// Leading icon color.
  final Color iconColor;

  /// Creates filter button visuals.
  const FilterButtonVisuals({
    required this.borderColor,
    required this.backgroundColor,
    required this.iconColor,
  });
}

/// Returns the next state in the tri-state filter cycle (`null -> true -> false -> null`).
bool? nextTriState(bool? current) {
  if (current == null) return true;
  if (current) return false;
  return null;
}

/// Formats an enum key for display by replacing underscores with spaces.
String formatFilterEnumLabel(String value) => value.replaceAll('_', ' ');

/// Returns the Lucide icon associated with a media [format].
IconData mediaFormatIcon(String format) {
  switch (format.toUpperCase()) {
    case 'TV':
    case 'TV_SHORT':
      return LucideIcons.monitor;
    case 'MOVIE':
      return LucideIcons.clapperboard;
    case 'SPECIAL':
      return LucideIcons.ticket;
    case 'OVA':
      return LucideIcons.disc;
    case 'ONA':
      return LucideIcons.globe;
    case 'MUSIC':
      return LucideIcons.music;
    case 'MANGA':
      return LucideIcons.bookImage;
    case 'NOVEL':
      return LucideIcons.book;
    case 'ONE_SHOT':
      return LucideIcons.fileText;
    default:
      return LucideIcons.monitor;
  }
}

/// Returns the Lucide icon associated with a media release [status].
IconData mediaStatusIcon(String status) {
  switch (status.toUpperCase()) {
    case 'FINISHED':
      return LucideIcons.badgeCheck;
    case 'RELEASING':
      return LucideIcons.activity;
    case 'NOT_YET_RELEASED':
      return LucideIcons.calendar;
    case 'CANCELLED':
      return LucideIcons.badgeX;
    case 'HIATUS':
      return LucideIcons.circlePause;
    default:
      return LucideIcons.badgeCheck;
  }
}

/// Returns the Lucide icon associated with a release [season].
IconData mediaSeasonIcon(String season) {
  switch (season.toUpperCase()) {
    case 'WINTER':
      return LucideIcons.snowflake;
    case 'SPRING':
      return LucideIcons.sprout;
    case 'SUMMER':
      return LucideIcons.sun;
    case 'FALL':
      return LucideIcons.leaf;
    default:
      return LucideIcons.calendar;
  }
}

/// Formats a scalar slider value as decimal or rounded integer text.
String formatRangeScalar(double value, {required bool isDecimal}) {
  return isDecimal ? value.toStringAsFixed(1) : value.round().toString();
}

/// Formats an integer `[min, max]` range label, falling back to [defaultLabel].
String formatIntRangeLabel(int? min, int? max, String defaultLabel) {
  if (min == null && max == null) return defaultLabel;
  if (min == max) return '$min';
  return '$min - $max';
}

/// Formats a decimal `[min, max]` range label, falling back to [defaultLabel].
String formatDoubleRangeLabel(
  double? min,
  double? max,
  String defaultLabel, {
  int fractionDigits = 1,
}) {
  if (min == null && max == null) return defaultLabel;
  final minStr = min!.toStringAsFixed(fractionDigits);
  final maxStr = max!.toStringAsFixed(fractionDigits);
  if (min == max) return minStr;
  return '$minStr - $maxStr';
}

/// Computes button border, background, and icon colors for active/open filter buttons.
FilterButtonVisuals filterButtonVisuals({
  required bool isActive,
  required bool isOpen,
}) {
  if (!isActive) {
    return FilterButtonVisuals(
      borderColor: isOpen ? borderColor : cardBorderColor,
      backgroundColor: Colors.transparent,
      iconColor: textSecondary,
    );
  }
  return FilterButtonVisuals(
    borderColor: borderColor,
    backgroundColor: borderColor.withValues(alpha: 0.15),
    iconColor: borderColor,
  );
}

/// Builds a badge showing included/excluded counts for tri-state filters.
Widget buildTriStateCountBadge({
  required int trueCount,
  required int falseCount,
}) {
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (trueCount > 0) _buildCountPill(trueCount, paletteGreen),
      if (trueCount > 0 && falseCount > 0) const SizedBox(width: 4.0),
      if (falseCount > 0) _buildCountPill(falseCount, paletteRed),
    ],
  );
}

Widget _buildCountPill(int count, Color color) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 5.0, vertical: 1.0),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(10.0),
    ),
    child: Text(
      '$count',
      style: const TextStyle(
        color: textPrimary,
        fontSize: 10.0,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}

/// Summarizes tri-state [entries] into button label, colors, icon, and badge.
TriStateButtonSummary summarizeTriStateEntries<K>({
  required Iterable<MapEntry<K, bool?>> entries,
  required String defaultLabel,
  required String Function(K key) singleLabelBuilder,
  IconData? Function(K key, bool state)? singleIconBuilder,
  Widget? emptyBadge,
  bool isOpen = false,
}) {
  int trueCount = 0;
  int falseCount = 0;
  K? singleSelectedKey;
  bool? singleSelectedState;

  for (final entry in entries) {
    final value = entry.value;
    if (value != null) {
      if (value) {
        trueCount++;
      } else {
        falseCount++;
      }
      singleSelectedKey = entry.key;
      singleSelectedState = value;
    }
  }

  final total = trueCount + falseCount;
  if (total == 0) {
    return TriStateButtonSummary(
      label: defaultLabel,
      borderColor: isOpen ? borderColor : cardBorderColor,
      backgroundColor: Colors.transparent,
      icon: null,
      iconColor: Colors.transparent,
      badge: emptyBadge,
    );
  }

  if (total == 1) {
    final key = singleSelectedKey as K;
    final state = singleSelectedState!;
    final accent = state ? paletteGreen : paletteRed;
    final fallbackIcon = state ? LucideIcons.circleCheck : LucideIcons.circleX;
    return TriStateButtonSummary(
      label: singleLabelBuilder(key),
      borderColor: isOpen ? borderColor : accent,
      backgroundColor: accent.withValues(alpha: 0.15),
      icon: singleIconBuilder?.call(key, state) ?? fallbackIcon,
      iconColor: accent,
      badge: null,
    );
  }

  return TriStateButtonSummary(
    label: defaultLabel,
    borderColor: borderColor,
    backgroundColor: Colors.transparent,
    icon: null,
    iconColor: Colors.transparent,
    badge: buildTriStateCountBadge(
      trueCount: trueCount,
      falseCount: falseCount,
    ),
  );
}

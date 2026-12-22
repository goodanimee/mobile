import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';

/// iOS-style dark segmented control for selecting between discrete options.
class SettingsSegmentedControl<T> extends StatelessWidget {
  /// Ordered list of selectable option values and labels.
  final List<({T value, String label})> options;

  /// Currently active option value, or `null` when no option is selected.
  final T? selectedValue;

  /// Background color of the segmented control track.
  final Color backgroundColor;

  /// Callback invoked when the user taps an option.
  final ValueChanged<T> onChanged;

  /// Creates a segmented control.
  const SettingsSegmentedControl({
    super.key,
    required this.options,
    required this.selectedValue,
    required this.onChanged,
    this.backgroundColor = surfaceElevated,
  });

  /// Builds the segmented control.
  @override
  Widget build(BuildContext context) {
    return Container(
      height:
          MediaQuery.textScalerOf(context).scale(1.0).clamp(0.85, 1.35) * 40.0,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cardBorderColor),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final selectedIndex = selectedValue == null
              ? -1
              : options.indexWhere((o) => o.value == selectedValue);
          final hasSelection = selectedIndex >= 0;
          final thumbAlignmentX = options.length > 1
              ? -1.0 +
                    (2.0 * selectedIndex.clamp(0, options.length - 1)) /
                        (options.length - 1)
              : 0.0;
          final thumbWidth = options.isNotEmpty
              ? constraints.maxWidth / options.length
              : 0.0;

          return Stack(
            children: [
              if (options.isNotEmpty && hasSelection)
                AnimatedAlign(
                  duration: kAnimFast,
                  curve: kCurveSymmetric,
                  alignment: Alignment(thumbAlignmentX, 0),
                  child: Container(
                    width: thumbWidth,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      color: borderColor.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: borderColor),
                    ),
                  ),
                ),
              Row(
                children: options.map((option) {
                  final isSelected =
                      hasSelection && option.value == selectedValue;
                  return Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onChanged(option.value),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              option.label,
                              maxLines: 1,
                              softWrap: false,
                              style: TextStyle(
                                color: isSelected
                                    ? textPrimary
                                    : (hasSelection
                                          ? textMuted
                                          : textSecondary),
                                fontSize: fontBody(context),
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          );
        },
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';

/// iOS-style dark segmented control for selecting between discrete options.
class SettingsSegmentedControl<T> extends StatelessWidget {
  /// Ordered list of selectable option values and labels.
  final List<({T value, String label})> options;

  /// Currently active option value.
  final T selectedValue;

  /// Callback invoked when the user taps an option.
  final ValueChanged<T> onChanged;

  /// Creates a segmented control.
  const SettingsSegmentedControl({
    super.key,
    required this.options,
    required this.selectedValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cardBorderColor),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final selectedIndex = options.indexWhere(
            (o) => o.value == selectedValue,
          );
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
              if (options.isNotEmpty)
                AnimatedAlign(
                  duration: kAnimFast,
                  curve: kCurveSymmetric,
                  alignment: Alignment(thumbAlignmentX, 0),
                  child: Container(
                    width: thumbWidth,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      color: pressBgColor,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                    ),
                  ),
                ),
              Row(
                children: options.map((option) {
                  final isSelected = option.value == selectedValue;
                  return Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onChanged(option.value),
                      child: Center(
                        child: Text(
                          option.label,
                          style: TextStyle(
                            color: isSelected ? textPrimary : textMuted,
                            fontSize: fontBody(context),
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w500,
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

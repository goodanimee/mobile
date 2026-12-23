import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';

/// Rounded square stepper button shared by counter and score editors.
class StepperIconButton extends StatelessWidget {
  /// Icon rendered inside the button.
  final IconData icon;

  /// Whether the button accepts taps and displays active styling.
  final bool enabled;

  /// Callback triggered when tapped while [enabled] is `true`.
  final VoidCallback? onTap;

  /// Square width and height of the button.
  final double size;

  /// Size of [icon] inside the button.
  final double iconSize;

  /// Creates a [StepperIconButton].
  const StepperIconButton({
    super.key,
    required this.icon,
    this.enabled = true,
    required this.onTap,
    this.size = 36.0,
    this.iconSize = 18.0,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: kAnimFast,
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: enabled
              ? textPrimary.withValues(alpha: 0.03)
              : transparentColor,
          border: Border.all(
            color: enabled
                ? textPrimary.withValues(alpha: 0.06)
                : textPrimary.withValues(alpha: 0.01),
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: Icon(
            icon,
            color: enabled ? textPrimary : textPrimary.withValues(alpha: 0.24),
            size: iconSize,
          ),
        ),
      ),
    );
  }
}

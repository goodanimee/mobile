import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';

/// Empty state message with an optional leading icon.
class AppEmptyState extends StatelessWidget {
  /// Message shown to explain the empty state.
  final String message;

  /// Optional icon rendered above [message].
  final IconData? icon;

  /// Size of [icon] when shown.
  final double iconSize;

  /// Outer padding around the centered column.
  final EdgeInsetsGeometry padding;

  /// Font size for [message].
  final double? fontSize;

  /// Creates an empty state placeholder.
  const AppEmptyState({
    super.key,
    required this.message,
    this.icon,
    this.iconSize = 40,
    this.padding = const EdgeInsets.symmetric(vertical: 48),
    this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: iconSize,
                color: textHint.withValues(alpha: 0.4),
              ),
              const SizedBox(height: 12),
            ],
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textMuted,
                fontSize: fontSize ?? fontBody(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

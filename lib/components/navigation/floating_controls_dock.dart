import 'package:material_ui/material_ui.dart';

import '../../services/app_settings_service.dart';

/// Anchors floating action and navigation controls according to handedness.
class FloatingControlsDock extends StatelessWidget {
  /// Default horizontal edge inset applied to anchored controls.
  static const double defaultHorizontalInset = 20.0;

  /// Default bottom edge inset applied to anchored controls.
  static const double defaultBottomInset = 24.0;

  /// Column children displayed in the floating dock.
  final List<Widget> children;

  /// Bottom inset from the parent stack edge.
  final double bottom;

  /// Horizontal inset from the active left or right stack edge.
  final double horizontalInset;

  /// Creates a handedness-aware dock for floating controls inside a [Stack].
  const FloatingControlsDock({
    super.key,
    required this.children,
    this.bottom = defaultBottomInset,
    this.horizontalInset = defaultHorizontalInset,
  });

  /// Builds the handedness-aware floating dock container.
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<HandednessMode>(
      valueListenable: AppSettingsService.handedness,
      builder: (context, handedness, _) {
        final isLeft = handedness == HandednessMode.left;

        return Padding(
          padding: EdgeInsets.only(
            bottom: bottom + MediaQuery.of(context).padding.bottom,
            left: isLeft ? horizontalInset : 0,
            right: isLeft ? 0 : horizontalInset,
          ),
          child: Align(
            alignment: isLeft ? Alignment.bottomLeft : Alignment.bottomRight,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: isLeft
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.end,
              children: children,
            ),
          ),
        );
      },
    );
  }
}

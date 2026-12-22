import 'dart:ui';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../services/app_settings_service.dart';
import '../../theme/theme.dart';
import 'floating_controls_dock.dart';

/// Full-screen overlay rendered while dragging the menu FAB to switch handedness.
class FabDragOverlay extends StatelessWidget {
  /// Global screen center of the dragged floating action button.
  final Offset center;

  /// Width and height of the floating action button.
  final double fabSize;

  /// Size of the menu icon inside the dragged button.
  final double iconSize;

  /// Bottom inset where the dock preview slot is positioned.
  final double bottomInset;

  /// Horizontal inset from the screen edge for the dock preview slot.
  final double horizontalInset;

  /// Target handedness side currently highlighted by the drag position.
  final HandednessMode targetMode;

  /// Creates a floating action button drag overlay.
  const FabDragOverlay({
    super.key,
    required this.center,
    required this.fabSize,
    required this.iconSize,
    required this.bottomInset,
    this.horizontalInset = FloatingControlsDock.defaultHorizontalInset,
    required this.targetMode,
  });

  /// Builds the floating drag preview overlay.
  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.0, end: 1.0),
        duration: kAnimFast,
        curve: kCurveEnter,
        builder: (context, t, _) {
          return Stack(
            children: [
              Positioned.fill(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 5.0 * t, sigmaY: 5.0 * t),
                  child: Container(
                    color: shadowColor.withValues(alpha: 0.35 * t),
                  ),
                ),
              ),
              Positioned(
                bottom: bottomInset,
                left: targetMode == HandednessMode.left
                    ? horizontalInset
                    : null,
                right: targetMode == HandednessMode.right
                    ? horizontalInset
                    : null,
                child: Container(
                  width: fabSize,
                  height: fabSize,
                  decoration: BoxDecoration(
                    color: borderColor.withValues(alpha: 0.14 * t),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: borderColor.withValues(alpha: 0.65 * t),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: center.dx - fabSize / 2,
                top: center.dy - fabSize / 2 - (10.0 * t),
                child: Transform.scale(
                  scale: 1.0 + 0.14 * t,
                  child: Container(
                    width: fabSize,
                    height: fabSize,
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderColor, width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: shadowColor.withValues(alpha: 0.55 * t),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Icon(
                        LucideIcons.menu,
                        color: textPrimary,
                        size: iconSize,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

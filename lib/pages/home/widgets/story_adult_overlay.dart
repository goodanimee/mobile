import 'dart:ui';

import 'package:goodanime/components/common/common.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/theme.dart';

/// Blur and reveal gate shown over 18+ adult media stories until revealed.
class StoryAdultOverlay extends StatelessWidget {
  /// Underlying story content to blur while gated.
  final Widget child;

  /// Callback invoked when the user taps the reveal button.
  final VoidCallback onReveal;

  /// Creates an adult-content overlay for a story.
  const StoryAdultOverlay({
    super.key,
    required this.child,
    required this.onReveal,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        IgnorePointer(
          child: ClipRect(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: child,
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: ColoredBox(color: bgColor.withValues(alpha: 0.55)),
          ),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: surfaceBackgroundDark,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: cardBorderColor),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  LucideIcons.eyeOff,
                  color: adultBadge,
                  size: getResponsiveSize(context, 32),
                ),
                const SizedBox(height: 10),
                const AdultBadge(),
                const SizedBox(height: 12),
                Text(
                  'Sensitive Content',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: fontLarge(context),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'This story contains 18+ adult media. Tap below to reveal.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: textSecondary,
                    fontSize: fontSmall(context),
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 18),
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: onReveal,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: surfaceBackground,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: cardBorderColor),
                      ),
                      child: Text(
                        'Show Content',
                        style: TextStyle(
                          color: textPrimary,
                          fontSize: fontBody(context),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

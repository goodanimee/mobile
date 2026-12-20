import 'package:goodanime/components/common/common.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/theme.dart';

/// Floating action button to switch voice acting language
class CharacterLanguageFab extends StatelessWidget {
  /// Whether the FAB is currently visible
  final bool isVisible;

  /// Callback when the FAB is tapped
  final VoidCallback onTap;

  /// Creates a character language floating action button
  const CharacterLanguageFab({
    super.key,
    required this.isVisible,
    required this.onTap,
  });

  /// Builds the character language floating action button.
  @override
  Widget build(BuildContext context) {
    final double iconSize = scaledIconSize(context, 22.0);

    return AnimatedSize(
      duration: kAnimStandard,
      curve: kCurveSymmetric,
      child: AnimatedScale(
        scale: isVisible ? 1.0 : 0.0,
        duration: kAnimStandard,
        curve: kCurveSymmetric,
        child: AnimatedOpacity(
          opacity: isVisible ? 1.0 : 0.0,
          duration: kAnimFast,
          curve: kCurveSymmetric,
          child: isVisible
              ? Padding(
                  padding: EdgeInsets.only(bottom: scaledNavGap(context)),
                  child: AppFab(
                    onTap: onTap,
                    tooltip: 'Change language',
                    child: Icon(
                      LucideIcons.globe,
                      color: textPrimary,
                      size: iconSize,
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ),
    );
  }
}

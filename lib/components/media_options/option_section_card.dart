import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';

/// Shared elevated section card wrapper for media list entry option controls.
class OptionSectionCard extends StatelessWidget {
  /// Section header label rendered in uppercase muted typography.
  final String title;

  /// Section body content rendered below the header.
  final Widget child;

  /// Outer padding around the card container.
  final EdgeInsetsGeometry outerPadding;

  /// Inner padding inside the card container.
  final EdgeInsetsGeometry innerPadding;

  /// Optional explicit font size for the section header label.
  final double? titleFontSize;

  /// Vertical spacing between the header label and [child].
  final double titleSpacing;

  /// Vertical sizing behavior for the inner column.
  final MainAxisSize mainAxisSize;

  /// Creates an [OptionSectionCard].
  const OptionSectionCard({
    super.key,
    required this.title,
    required this.child,
    this.outerPadding = const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
    this.innerPadding = const EdgeInsets.all(16),
    this.titleFontSize,
    this.titleSpacing = 12,
    this.mainAxisSize = MainAxisSize.max,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      width: double.infinity,
      padding: innerPadding,
      decoration: BoxDecoration(
        color: surfaceElevated,
        border: Border.all(color: cardBorderColor),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: mainAxisSize,
        children: [
          Text(
            title.toUpperCase(),
            style: TextStyle(
              color: textMuted,
              fontSize: titleFontSize ?? 11.0,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.8,
            ),
          ),
          SizedBox(height: titleSpacing),
          child,
        ],
      ),
    );

    if (outerPadding == EdgeInsets.zero) {
      return card;
    }
    return Padding(padding: outerPadding, child: card);
  }
}

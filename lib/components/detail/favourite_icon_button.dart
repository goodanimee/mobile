import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';
import '../common/common.dart';

/// Heart icon button with loading spinner support for detail headers.
class FavouriteIconButton extends StatelessWidget {
  /// Whether the item is marked as favourite.
  final bool isFavourite;

  /// Whether the favourite request is currently in progress.
  final bool isLoading;

  /// Callback invoked when the button is tapped.
  final VoidCallback? onTap;

  /// Icon and spinner size.
  final double size;

  /// Color used when [isFavourite] is true.
  final Color? activeColor;

  /// Color used when [isFavourite] is false.
  final Color? inactiveColor;

  /// Color of the loading indicator.
  final Color loadingColor;

  /// Padding inside the loading indicator container.
  final EdgeInsetsGeometry loadingPadding;

  /// Optional wrapper around the icon or spinner content.
  final Widget Function(BuildContext context, Widget child)? wrapper;

  /// Creates a favourite icon button.
  const FavouriteIconButton({
    super.key,
    required this.isFavourite,
    required this.isLoading,
    required this.onTap,
    this.size = 24,
    this.activeColor,
    this.inactiveColor,
    this.loadingColor = textPrimary,
    this.loadingPadding = EdgeInsets.zero,
    this.wrapper,
  });

  /// Builds the favourite icon or loading indicator.
  @override
  Widget build(BuildContext context) {
    final content = isLoading
        ? SizedBox(
            width: size,
            height: size,
            child: Padding(
              padding: loadingPadding,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: loadingColor,
              ),
            ),
          )
        : LucideHeartIcon(
            isFilled: isFavourite,
            size: size,
            color: isFavourite
                ? (activeColor ?? favouriteActiveColor)
                : (inactiveColor ?? textPrimary),
          );

    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: wrapper != null ? wrapper!(context, content) : content,
    );
  }
}

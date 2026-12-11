import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';

/// Floating sort menu overlay dropdown with self-contained expand animation.
class SortMenuOverlay extends StatefulWidget {
  /// Whether the menu is currently visible.
  final bool visible;

  /// Available sort options.
  final List<({String type, String label})> options;

  /// Active sort option type.
  final String activeSortType;

  /// Optional sort direction map for arrow indicators.
  final Map<String, bool>? sortDirections;

  /// Callback when a sort option is selected.
  final ValueChanged<String> onSelected;

  /// Callback to dismiss or toggle the menu.
  final VoidCallback onDismiss;

  /// Top offset positioning.
  final double? topOffset;

  /// Right offset positioning.
  final double? rightOffset;

  /// Creates a sort menu overlay.
  const SortMenuOverlay({
    super.key,
    required this.visible,
    required this.options,
    required this.activeSortType,
    this.sortDirections,
    required this.onSelected,
    required this.onDismiss,
    this.topOffset,
    this.rightOffset,
  });

  @override
  State<SortMenuOverlay> createState() => _SortMenuOverlayState();
}

class _SortMenuOverlayState extends State<SortMenuOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _sizeAnimation;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: kAnimStandard);
    _sizeAnimation = CurvedAnimation(
      parent: _controller,
      curve: kCurveSymmetric,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.5, 1.0, curve: Curves.easeIn),
    );
    if (widget.visible) {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(SortMenuOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible != oldWidget.visible) {
      if (widget.visible) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final itemHeight = getResponsiveSize(context, 48.0);
    final totalHeight = widget.options.length * itemHeight;
    final menuWidth = getResponsiveSize(context, 160.0);
    final top = widget.topOffset ?? getResponsiveSize(context, 56.0);
    final right = widget.rightOffset ?? getResponsiveSize(context, 16.0);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        if (!widget.visible && _controller.isDismissed) {
          return const SizedBox.shrink();
        }

        return Stack(
          children: [
            if (widget.visible)
              GestureDetector(
                onTap: widget.onDismiss,
                behavior: HitTestBehavior.opaque,
                child: const SizedBox.expand(),
              ),
            Positioned(
              top: top,
              right: right,
              child: Container(
                width: menuWidth,
                height: totalHeight * _sizeAnimation.value,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: cardBorderColor),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.5),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Opacity(
                    opacity: _fadeAnimation.value,
                    child: OverflowBox(
                      minWidth: menuWidth,
                      maxWidth: menuWidth,
                      minHeight: totalHeight,
                      maxHeight: totalHeight,
                      alignment: Alignment.topCenter,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: widget.options.map((opt) {
                          final isActive = widget.activeSortType == opt.type;
                          final isAscending =
                              widget.sortDirections?[opt.type] ?? false;

                          return GestureDetector(
                            onTap: () => widget.onSelected(opt.type),
                            behavior: HitTestBehavior.opaque,
                            child: Container(
                              width: double.infinity,
                              height: itemHeight,
                              color: isActive
                                  ? hoverBgColor
                                  : Colors.transparent,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              alignment: Alignment.centerLeft,
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      opt.label,
                                      style: TextStyle(
                                        color: isActive
                                            ? borderColor
                                            : textPrimary,
                                        fontSize: fontBody(context),
                                        fontWeight: isActive
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                  if (isActive)
                                    Icon(
                                      widget.sortDirections != null
                                          ? (isAscending
                                                ? LucideIcons.arrowUp
                                                : LucideIcons.arrowDown)
                                          : LucideIcons.check,
                                      size: getResponsiveSize(context, 16.0),
                                      color: borderColor,
                                    ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

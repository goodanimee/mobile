import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';

/// Provides a [DraggableScrollableController] and size bounds to descendant sheets.
class BottomSheetControllerScope extends InheritedWidget {
  /// Scrollable sheet controller managed by the enclosing modal wrapper.
  final DraggableScrollableController controller;

  /// Minimum fractional height of the sheet.
  final double minChildSize;

  /// Maximum fractional height of the sheet.
  final double maxChildSize;

  /// Creates a scope supplying [controller] and bounds to descendants.
  const BottomSheetControllerScope({
    super.key,
    required this.controller,
    required this.minChildSize,
    required this.maxChildSize,
    required super.child,
  });

  /// Returns the nearest ancestor [BottomSheetControllerScope], if any.
  static BottomSheetControllerScope? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<BottomSheetControllerScope>();
  }

  @override
  bool updateShouldNotify(BottomSheetControllerScope oldWidget) {
    return controller != oldWidget.controller ||
        minChildSize != oldWidget.minChildSize ||
        maxChildSize != oldWidget.maxChildSize;
  }
}

/// Drag-to-resize and swipe-to-dismiss header wrapper for draggable bottom sheets.
class BottomSheetDragHeader extends StatefulWidget {
  /// Controller for the enclosing [DraggableScrollableSheet].
  final DraggableScrollableController controller;

  /// Minimum fractional height of the sheet.
  final double minChildSize;

  /// Maximum fractional height of the sheet.
  final double maxChildSize;

  /// Header or drag handle widget rendered inside the gesture detector.
  final Widget child;

  /// Creates a draggable bottom-sheet header wrapper.
  const BottomSheetDragHeader({
    super.key,
    required this.controller,
    required this.minChildSize,
    required this.maxChildSize,
    required this.child,
  });

  @override
  State<BottomSheetDragHeader> createState() => _BottomSheetDragHeaderState();
}

class _BottomSheetDragHeaderState extends State<BottomSheetDragHeader> {
  double _overscrollDown = 0.0;

  void _handleDragUpdate(DragUpdateDetails details) {
    if (!widget.controller.isAttached) return;
    final screenHeight = MediaQuery.of(context).size.height;
    if (screenHeight <= 0) return;
    final dy = details.primaryDelta ?? 0.0;
    final nextSize = widget.controller.size - (dy / screenHeight);
    if (nextSize < widget.minChildSize && dy > 0) {
      _overscrollDown += dy;
      widget.controller.jumpTo(widget.minChildSize);
    } else {
      if (dy < 0) _overscrollDown = 0.0;
      widget.controller.jumpTo(
        nextSize.clamp(widget.minChildSize, widget.maxChildSize),
      );
    }
  }

  void _handleDragEnd(DragEndDetails details) {
    if (!widget.controller.isAttached) return;
    final velocity = details.primaryVelocity ?? 0.0;
    if (velocity > 500 || _overscrollDown > 48.0) {
      Navigator.of(context).pop();
    } else if (velocity < -500) {
      unawaited(
        widget.controller.animateTo(
          widget.maxChildSize,
          duration: kAnimFast,
          curve: Curves.easeOut,
        ),
      );
    }
    _overscrollDown = 0.0;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragStart: (_) => _overscrollDown = 0.0,
      onVerticalDragUpdate: _handleDragUpdate,
      onVerticalDragEnd: _handleDragEnd,
      onVerticalDragCancel: () => _overscrollDown = 0.0,
      child: widget.child,
    );
  }
}

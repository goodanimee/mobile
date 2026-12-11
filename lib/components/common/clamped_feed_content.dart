import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';

/// Container that measures child content once and clamps height if exceeding [maxHeight].
class ClampedFeedContent extends SingleChildRenderObjectWidget {
  /// Maximum allowed vertical height before clamping.
  final double maxHeight;

  /// Whether clamping is enabled.
  final bool enabled;

  /// Background color used for the bottom fade gradient when clamped.
  final Color fadeColor;

  /// Callback fired when overflow state transitions.
  final ValueChanged<bool>? onOverflowChanged;

  /// Creates a clamped feed content container.
  const ClampedFeedContent({
    super.key,
    required Widget super.child,
    this.maxHeight = 240.0,
    this.enabled = true,
    this.fadeColor = hoverBgColor,
    this.onOverflowChanged,
  });

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderClampedFeedContent(
      maxHeight: maxHeight,
      enabled: enabled,
      fadeColor: fadeColor,
      onOverflowChanged: onOverflowChanged,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderObject renderObject,
  ) {
    final box = renderObject as _RenderClampedFeedContent;
    box
      ..maxHeight = maxHeight
      ..enabled = enabled
      ..fadeColor = fadeColor
      ..onOverflowChanged = onOverflowChanged;
  }
}

class _RenderClampedFeedContent extends RenderProxyBox {
  double _maxHeight;
  bool _enabled;
  Color _fadeColor;
  ValueChanged<bool>? _onOverflowChanged;
  bool _isOverflowing = false;
  bool? _lastScheduledOverflow;
  Paint? _fadePaint;
  Rect? _cachedFadeRect;
  Color? _cachedFadeColor;

  _RenderClampedFeedContent({
    required double maxHeight,
    required bool enabled,
    required Color fadeColor,
    required ValueChanged<bool>? onOverflowChanged,
  }) : _maxHeight = maxHeight,
       _enabled = enabled,
       _fadeColor = fadeColor,
       _onOverflowChanged = onOverflowChanged;

  set maxHeight(double value) {
    if (_maxHeight == value) return;
    _maxHeight = value;
    markNeedsLayout();
  }

  set enabled(bool value) {
    if (_enabled == value) return;
    _enabled = value;
    markNeedsLayout();
  }

  set fadeColor(Color value) {
    if (_fadeColor == value) return;
    _fadeColor = value;
    _fadePaint = null;
    markNeedsPaint();
  }

  set onOverflowChanged(ValueChanged<bool>? value) {
    _onOverflowChanged = value;
  }

  @override
  void performLayout() {
    final childNode = child;
    if (childNode == null) {
      size = constraints.smallest;
      _updateOverflow(false);
      return;
    }

    if (!_enabled) {
      childNode.layout(constraints, parentUsesSize: true);
      size = childNode.size;
      _updateOverflow(false);
      return;
    }

    childNode.layout(
      constraints.copyWith(minHeight: 0, maxHeight: double.infinity),
      parentUsesSize: true,
    );
    final overflows = childNode.size.height > _maxHeight;
    final clampedHeight = overflows ? _maxHeight : childNode.size.height;
    size = constraints.constrain(Size(childNode.size.width, clampedHeight));
    _updateOverflow(overflows);
  }

  void _updateOverflow(bool overflows) {
    if (_isOverflowing == overflows) return;
    _isOverflowing = overflows;
    markNeedsPaint();
    final callback = _onOverflowChanged;
    if (callback != null && _lastScheduledOverflow != overflows) {
      _lastScheduledOverflow = overflows;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (attached) {
          _onOverflowChanged?.call(overflows);
        }
      });
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final childNode = child;
    if (childNode == null) return;

    if (!_enabled || !_isOverflowing) {
      context.paintChild(childNode, offset);
      return;
    }

    context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      (ctx, off) => ctx.paintChild(childNode, off),
    );

    final fadeHeight = size.height < 56.0 ? size.height : 56.0;
    if (fadeHeight <= 0) return;

    final fadeRect = Rect.fromLTWH(
      offset.dx,
      offset.dy + size.height - fadeHeight,
      size.width,
      fadeHeight,
    );

    if (_fadePaint == null ||
        _cachedFadeRect != fadeRect ||
        _cachedFadeColor != _fadeColor) {
      _cachedFadeRect = fadeRect;
      _cachedFadeColor = _fadeColor;
      _fadePaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_fadeColor.withValues(alpha: 0.0), _fadeColor],
        ).createShader(fadeRect);
    }

    context.canvas.drawRect(fadeRect, _fadePaint!);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    if (_enabled &&
        _isOverflowing &&
        !(Offset.zero & size).contains(position)) {
      return false;
    }
    return super.hitTestChildren(result, position: position);
  }
}

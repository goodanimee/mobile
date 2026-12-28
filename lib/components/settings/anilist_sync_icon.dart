import 'dart:async';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:goodanime/components/common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';

/// Tappable AniList icon with a frosted tooltip indicating account sync.
class AnilistSyncIcon extends StatefulWidget {
  /// Creates an AniList sync icon.
  const AnilistSyncIcon({super.key});

  /// Creates state for the AniList sync icon.
  @override
  State<AnilistSyncIcon> createState() => _AnilistSyncIconState();
}

class _AnilistSyncIconState extends State<AnilistSyncIcon>
    with SingleTickerProviderStateMixin {
  final OverlayPortalController _overlayController = OverlayPortalController();
  final Object _tapRegionGroupId = Object();
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: kAnimFast,
  );
  late final CurvedAnimation _animation = CurvedAnimation(
    parent: _controller,
    curve: kCurveEnter,
    reverseCurve: kCurveExit,
  );
  Timer? _dismissTimer;
  Rect _anchorRect = Rect.zero;
  Size _screenSize = Size.zero;
  bool _isVisible = false;
  int _transitionGen = 0;

  /// Cancels the tooltip auto-dismiss timer and disposes the animation controller.
  @override
  void dispose() {
    _dismissTimer?.cancel();
    _animation.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _hideTooltip() {
    _dismissTimer?.cancel();
    _dismissTimer = null;
    if (!_isVisible) return;
    _isVisible = false;
    final gen = ++_transitionGen;
    _controller.reverse().whenComplete(() {
      if (mounted && gen == _transitionGen && _overlayController.isShowing) {
        _overlayController.hide();
      }
    });
  }

  void _toggleTooltip() {
    if (_isVisible) {
      _hideTooltip();
      return;
    }
    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) {
      return;
    }
    final topLeft = renderObject.localToGlobal(Offset.zero);
    _anchorRect = topLeft & renderObject.size;
    _screenSize = MediaQuery.sizeOf(context);
    _isVisible = true;
    _transitionGen++;
    if (!_overlayController.isShowing) {
      _overlayController.show();
    }
    unawaited(_controller.forward());
    _dismissTimer?.cancel();
    _dismissTimer = Timer(kAnimTooltipHold, _hideTooltip);
  }

  Widget _buildTooltipOverlay(BuildContext context) {
    return CustomSingleChildLayout(
      delegate: _TooltipPositionDelegate(
        anchorRect: _anchorRect,
        screenSize: _screenSize,
      ),
      child: TapRegion(
        groupId: _tapRegionGroupId,
        onTapOutside: (_) => _hideTooltip(),
        child: _buildTooltipBubble(context),
      ),
    );
  }

  Widget _buildTooltipBubble(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, _) {
        final v = _animation.value;
        return Transform.scale(
          scale: 0.94 + (0.06 * v),
          child: MatteGlassSurface(
            opacity: v,
            borderRadius: BorderRadius.circular(10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Text(
              'This setting syncs with your Anilist account',
              style: TextStyle(
                color: textPrimary.withValues(alpha: v),
                fontSize: fontSmall(context),
                fontWeight: FontWeight.w500,
                decoration: TextDecoration.none,
              ),
            ),
          ),
        );
      },
    );
  }

  /// Builds the AniList sync icon and tooltip portal.
  @override
  Widget build(BuildContext context) {
    return OverlayPortal(
      controller: _overlayController,
      overlayChildBuilder: _buildTooltipOverlay,
      child: TapRegion(
        groupId: _tapRegionGroupId,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _toggleTooltip,
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: SvgPicture.asset(
              'assets/anilist-svgrepo-com.svg',
              width: 14,
              height: 14,
              colorFilter: const ColorFilter.mode(borderColor, BlendMode.srcIn),
            ),
          ),
        ),
      ),
    );
  }
}

class _TooltipPositionDelegate extends SingleChildLayoutDelegate {
  final Rect anchorRect;
  final Size screenSize;

  const _TooltipPositionDelegate({
    required this.anchorRect,
    required this.screenSize,
  });

  static const double _horizontalMargin = 16.0;
  static const double _verticalMargin = 16.0;
  static const double _anchorGap = 8.0;

  /// Constrains tooltip width to fit within screen margins.
  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final availableWidth =
        (screenSize.width > 0 ? screenSize.width : constraints.maxWidth) -
        (_horizontalMargin * 2);
    return BoxConstraints(
      maxWidth: availableWidth.clamp(0.0, constraints.maxWidth),
    );
  }

  /// Computes the tooltip offset relative to the anchor icon.
  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final effectiveWidth = screenSize.width > 0 ? screenSize.width : size.width;
    final effectiveHeight = screenSize.height > 0
        ? screenSize.height
        : size.height;
    final minX = _horizontalMargin;
    final maxX = (effectiveWidth - _horizontalMargin - childSize.width).clamp(
      minX,
      effectiveWidth,
    );
    final dx = (anchorRect.center.dx - (childSize.width / 2)).clamp(minX, maxX);

    final aboveY = anchorRect.top - childSize.height - _anchorGap;
    final belowY = anchorRect.bottom + _anchorGap;
    final double dy;
    if (aboveY >= _verticalMargin) {
      dy = aboveY;
    } else if (belowY + childSize.height <= effectiveHeight - _verticalMargin) {
      dy = belowY;
    } else {
      final maxY = (effectiveHeight - _verticalMargin - childSize.height).clamp(
        _verticalMargin,
        effectiveHeight,
      );
      dy = aboveY.clamp(_verticalMargin, maxY);
    }

    return Offset(dx, dy);
  }

  /// Returns true when the anchor rect or screen size changes.
  @override
  bool shouldRelayout(_TooltipPositionDelegate oldDelegate) =>
      oldDelegate.anchorRect != anchorRect ||
      oldDelegate.screenSize != screenSize;
}

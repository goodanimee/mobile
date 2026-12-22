import 'dart:async';
import 'dart:ui';

import 'package:flutter_svg/flutter_svg.dart';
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

class _AnilistSyncIconState extends State<AnilistSyncIcon> {
  final OverlayPortalController _overlayController = OverlayPortalController();
  final Object _tapRegionGroupId = Object();
  Timer? _dismissTimer;
  Rect _anchorRect = Rect.zero;
  Size _screenSize = Size.zero;

  /// Cancels the tooltip auto-dismiss timer.
  @override
  void dispose() {
    _dismissTimer?.cancel();
    super.dispose();
  }

  void _hideTooltip() {
    _dismissTimer?.cancel();
    _dismissTimer = null;
    if (_overlayController.isShowing) {
      _overlayController.hide();
    }
  }

  void _toggleTooltip() {
    if (_overlayController.isShowing) {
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
    _overlayController.show();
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
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: bgColor.withValues(alpha: 0.78),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: cardBorderColor),
          ),
          child: Text(
            'This setting syncs with your Anilist account',
            style: TextStyle(
              color: textPrimary,
              fontSize: fontSmall(context),
              fontWeight: FontWeight.w500,
              decoration: TextDecoration.none,
            ),
          ),
        ),
      ),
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

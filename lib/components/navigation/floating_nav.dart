import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/custom_lists/custom_lists.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../services/app_settings_service.dart';
import '../../services/custom_list_service.dart';
import '../../services/media_list_controller.dart';
import '../../services/notification_service.dart';
import '../../theme/theme.dart';
import '../../utils/app_navigation.dart';
import 'fab_drag_overlay.dart';
import 'floating_controls_dock.dart';
import 'floating_nav_bars.dart';

export 'floating_nav_bars.dart' show QuickNavSection;

const _navBarWidth = 360.0;
const _duration = kAnimStandard;

/// A floating navigation bar with menu and view toggles.
class FloatingNav extends StatefulWidget {
  /// Index of the currently selected navigation item.
  final int selectedIndex;

  /// Callback when a navigation item is tapped.
  final void Function(int index) onTap;

  /// Optional quick navigation sections.
  final List<QuickNavSection>? quickNavSections;

  /// Current grid mode state.
  final bool? isGridMode;

  /// Callback to toggle grid mode.
  final VoidCallback? onToggleGridMode;

  /// Callback when expansion state changes.
  final void Function(bool expanded)? onExpandChanged;

  /// Media type ('ANIME' or 'MANGA') if custom list management is enabled on this tab.
  final String? mediaType;

  /// Custom lists to display in the custom lists panel (for other users).
  final List<String>? customLists;

  /// Currently selected custom list name (for other users).
  final String? activeCustomList;

  /// Callback when a custom list is selected.
  final void Function(String name)? onSelectCustomList;

  /// Whether custom list create and delete management controls are enabled.
  final bool showCustomListManagement;

  /// Whether the notifications button appears when the menu is expanded.
  final bool showNotificationsFab;

  /// Optional callback invoked instead of default notifications route navigation.
  final VoidCallback? onOpenNotifications;

  /// Creates a floating navigation bar.
  const FloatingNav({
    super.key,
    required this.selectedIndex,
    required this.onTap,
    this.quickNavSections,
    this.isGridMode,
    this.onToggleGridMode,
    this.onExpandChanged,
    this.mediaType,
    this.customLists,
    this.activeCustomList,
    this.onSelectCustomList,
    this.showCustomListManagement = true,
    this.showNotificationsFab = true,
    this.onOpenNotifications,
  });

  /// Creates the mutable state for [FloatingNav].
  @override
  State<FloatingNav> createState() => _FloatingNavState();
}

class _FloatingNavState extends State<FloatingNav>
    with SingleTickerProviderStateMixin {
  final GlobalKey _fabKey = GlobalKey();
  OverlayEntry? _dragOverlayEntry;
  bool _isDraggingFab = false;
  Offset _dragCenter = Offset.zero;
  Offset _dragGrabOffset = Offset.zero;
  double _dragBottomInset = 24.0;
  HandednessMode _dragTargetMode = HandednessMode.right;
  bool _expanded = false;
  bool _localPanelOpen = false;
  late final AnimationController _controller;
  late final CurvedAnimation _widthFactor;
  late final CurvedAnimation _iconsFade;

  bool get _isPanelOpen => widget.customLists != null
      ? _localPanelOpen
      : CustomListService.instance.isPanelOpen;

  void _setPanelOpen(bool open) {
    if (widget.customLists != null) {
      if (_localPanelOpen != open) {
        setState(() => _localPanelOpen = open);
      }
    } else {
      CustomListService.instance.setPanelOpen(open);
    }
  }

  void _togglePanel() {
    _setPanelOpen(!_isPanelOpen);
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _duration);
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.dismissed) {
        if (_isPanelOpen) {
          _setPanelOpen(false);
        }
      }
    });
    _widthFactor = CurvedAnimation(parent: _controller, curve: kCurveSymmetric);
    _iconsFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.5, 1.0, curve: kCurveExit),
    );
    CustomListService.instance.addListener(_onCustomListServiceChanged);
  }

  void _onCustomListServiceChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _removeDragOverlay();
    CustomListService.instance.removeListener(_onCustomListServiceChanged);
    _widthFactor.dispose();
    _iconsFade.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _removeDragOverlay() {
    _dragOverlayEntry?.remove();
    _dragOverlayEntry = null;
  }

  void _onFabLongPressStart(LongPressStartDetails details) {
    if (_expanded) {
      _toggle();
    }
    final screenSize = MediaQuery.of(context).size;
    final fabSize = scaledFabSize(context);
    final renderObject = _fabKey.currentContext?.findRenderObject();
    final Offset initialCenter;
    if (renderObject is RenderBox && renderObject.hasSize) {
      final fabTopLeft = renderObject.localToGlobal(Offset.zero);
      initialCenter =
          fabTopLeft +
          Offset(renderObject.size.width / 2, renderObject.size.height / 2);
      _dragBottomInset =
          (screenSize.height - (fabTopLeft.dy + renderObject.size.height))
              .clamp(24.0, screenSize.height);
    } else {
      initialCenter = details.globalPosition;
      _dragBottomInset = 24.0;
    }

    _dragGrabOffset = details.globalPosition - initialCenter;
    _dragCenter = initialCenter;
    _dragTargetMode = initialCenter.dx < screenSize.width / 2
        ? HandednessMode.left
        : HandednessMode.right;

    unawaited(HapticFeedback.mediumImpact());
    setState(() => _isDraggingFab = true);

    _removeDragOverlay();
    _dragOverlayEntry = OverlayEntry(
      builder: (_) => FabDragOverlay(
        center: _dragCenter,
        fabSize: fabSize,
        iconSize: scaledIconSize(context, 22.0),
        bottomInset: _dragBottomInset,
        targetMode: _dragTargetMode,
      ),
    );
    Overlay.of(context, rootOverlay: true).insert(_dragOverlayEntry!);
  }

  void _onFabLongPressMoveUpdate(LongPressMoveUpdateDetails details) {
    if (!_isDraggingFab) return;
    final screenSize = MediaQuery.of(context).size;
    final halfFab = scaledFabSize(context) / 2;
    final rawCenter = details.globalPosition - _dragGrabOffset;
    _dragCenter = Offset(
      rawCenter.dx.clamp(
        halfFab,
        (screenSize.width - halfFab).clamp(halfFab, double.infinity),
      ),
      rawCenter.dy.clamp(
        halfFab,
        (screenSize.height - halfFab).clamp(halfFab, double.infinity),
      ),
    );
    final nextMode = _dragCenter.dx < screenSize.width / 2
        ? HandednessMode.left
        : HandednessMode.right;
    if (nextMode != _dragTargetMode) {
      _dragTargetMode = nextMode;
      unawaited(HapticFeedback.selectionClick());
    }
    _dragOverlayEntry?.markNeedsBuild();
  }

  void _onFabLongPressEnd(LongPressEndDetails details) {
    if (!_isDraggingFab) return;
    final targetMode = _dragTargetMode;
    _removeDragOverlay();
    setState(() => _isDraggingFab = false);
    unawaited(AppSettingsService.setHandedness(targetMode));
  }

  void _onFabLongPressCancel() {
    _removeDragOverlay();
    if (mounted && _isDraggingFab) {
      setState(() => _isDraggingFab = false);
    }
  }

  void _toggle() {
    setState(() => _expanded = !_expanded);
    if (_expanded) {
      if (widget.mediaType != null) {
        final isCustomListActive = widget.customLists != null
            ? widget.activeCustomList != null
            : MediaListController.forType(widget.mediaType!).activeCustomList !=
                  null;
        if (isCustomListActive) {
          _setPanelOpen(true);
        }
      }
      _controller.forward();
    } else {
      _controller.reverse();
    }
    widget.onExpandChanged?.call(_expanded);
  }

  double _getNavBarTargetWidth() {
    final screenWidth = MediaQuery.of(context).size.width;
    final fabSize = scaledFabSize(context);
    final gap = scaledNavGap(context);
    final maxRowWidth =
        screenWidth - FloatingControlsDock.defaultHorizontalInset * 2;
    final maxAvailableNavWidth = math.max(180.0, maxRowWidth - fabSize - gap);
    final preferredWidth = (screenWidth < 486.0)
        ? (_navBarWidth * (screenWidth / 486.0)).clamp(200.0, _navBarWidth)
        : _navBarWidth;
    return math.min(preferredWidth, maxAvailableNavWidth);
  }

  double _getQuickNavTotalHeight() {
    final sections = widget.quickNavSections ?? [];
    final double fabSize = scaledFabSize(context);
    final bool showCustomListButton = widget.mediaType != null;
    final double dividerHeight = showCustomListButton ? 9.0 : 0.0;
    final double extraButtonHeight = showCustomListButton ? fabSize : 0.0;
    return sections.length.toDouble() * fabSize +
        dividerHeight +
        extraButtonHeight;
  }

  /// Builds the floating navigation control and animated menus.
  @override
  Widget build(BuildContext context) {
    final double gap = scaledNavGap(context);
    final navBarWidth = _getNavBarTargetWidth();
    final quickNavHeight = _getQuickNavTotalHeight();

    return RepaintBoundary(
      child: ValueListenableBuilder<HandednessMode>(
        valueListenable: AppSettingsService.handedness,
        builder: (context, handedness, _) {
          final isLeft = handedness == HandednessMode.left;

          return AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final hasQuickNav =
                  widget.quickNavSections != null &&
                  widget.quickNavSections!.isNotEmpty;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: isLeft
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.end,
                children: [
                  if (_widthFactor.value == 0.0 &&
                      widget.onToggleGridMode != null) ...[
                    _buildViewToggleFab(),
                    SizedBox(height: gap),
                  ],
                  if (_widthFactor.value > 0.0 && hasQuickNav) ...[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      textDirection: isLeft
                          ? TextDirection.ltr
                          : TextDirection.rtl,
                      children: [
                        FloatingQuickNavBar(
                          sections: widget.quickNavSections!,
                          totalHeight: quickNavHeight,
                          widthFactor: _widthFactor.value,
                          iconsFade: _iconsFade.value,
                          mediaType: widget.mediaType,
                          customLists: widget.customLists,
                          activeCustomList: widget.activeCustomList,
                          isPanelOpen: _isPanelOpen,
                          onTogglePanel: _togglePanel,
                          onCloseMenu: _toggle,
                        ),
                        AnimatedSwitcher(
                          duration: kAnimStandard,
                          switchInCurve: kCurveEnter,
                          switchOutCurve: kCurveExit,
                          transitionBuilder: (child, animation) =>
                              FadeTransition(
                                opacity: animation,
                                child: SizeTransition(
                                  sizeFactor: animation,
                                  axis: Axis.horizontal,
                                  alignment: isLeft
                                      ? Alignment.topLeft
                                      : Alignment.topRight,
                                  child: child,
                                ),
                              ),
                          child: (widget.mediaType != null && _isPanelOpen)
                              ? Padding(
                                  padding: EdgeInsets.only(
                                    left: isLeft ? gap : 0,
                                    right: isLeft ? 0 : gap,
                                  ),
                                  child: SizedBox(
                                    width: navBarWidth * _widthFactor.value,
                                    height: quickNavHeight * _widthFactor.value,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(16),
                                      child: FadeTransition(
                                        opacity: _iconsFade,
                                        child: OverflowBox(
                                          minWidth: navBarWidth,
                                          maxWidth: navBarWidth,
                                          minHeight: quickNavHeight,
                                          maxHeight: quickNavHeight,
                                          alignment: isLeft
                                              ? Alignment.bottomLeft
                                              : Alignment.bottomRight,
                                          child: Directionality(
                                            textDirection: TextDirection.ltr,
                                            child: CustomListPanel(
                                              mediaType: widget.mediaType!,
                                              width: navBarWidth,
                                              height: quickNavHeight,
                                              showManagementControls: widget
                                                  .showCustomListManagement,
                                              customLists: widget.customLists,
                                              activeCustomList:
                                                  widget.activeCustomList,
                                              onSelectList: (name) {
                                                if (widget.onSelectCustomList !=
                                                    null) {
                                                  widget.onSelectCustomList!(
                                                    name,
                                                  );
                                                } else {
                                                  MediaListController.forType(
                                                    widget.mediaType!,
                                                  ).setActiveCustomList(name);
                                                }
                                                _toggle();
                                              },
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                    SizedBox(height: gap),
                  ],
                  if (_widthFactor.value > 0.0 &&
                      widget.showNotificationsFab) ...[
                    Align(
                      alignment: isLeft
                          ? Alignment.bottomLeft
                          : Alignment.bottomRight,
                      widthFactor: 1.0,
                      heightFactor: _widthFactor.value,
                      child: Transform.scale(
                        scale: _widthFactor.value,
                        alignment: isLeft
                            ? Alignment.bottomLeft
                            : Alignment.bottomRight,
                        child: FadeTransition(
                          opacity: _iconsFade,
                          child: _buildNotificationsFab(),
                        ),
                      ),
                    ),
                    SizedBox(height: gap * _widthFactor.value),
                  ],
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    textDirection: isLeft
                        ? TextDirection.ltr
                        : TextDirection.rtl,
                    children: [
                      _buildFab(),
                      if (_widthFactor.value > 0.0) ...[
                        SizedBox(width: gap),
                        FloatingNavBar(
                          selectedIndex: widget.selectedIndex,
                          targetWidth: navBarWidth,
                          widthFactor: _widthFactor.value,
                          iconsFade: _iconsFade.value,
                          isLeft: isLeft,
                          onSelectItem: (index) {
                            widget.onTap(index);
                            _toggle();
                          },
                        ),
                      ],
                    ],
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildFab() {
    final double iconSize = scaledIconSize(context, 22.0);
    return GestureDetector(
      key: _fabKey,
      onLongPressStart: _onFabLongPressStart,
      onLongPressMoveUpdate: _onFabLongPressMoveUpdate,
      onLongPressEnd: _onFabLongPressEnd,
      onLongPressCancel: _onFabLongPressCancel,
      child: Opacity(
        opacity: _isDraggingFab ? 0.0 : 1.0,
        child: AppFab(
          onTap: _toggle,
          child: AnimatedSwitcher(
            duration: kAnimFast,
            transitionBuilder: (child, anim) =>
                ScaleTransition(scale: anim, child: child),
            child: Icon(
              _expanded ? LucideIcons.x : LucideIcons.menu,
              key: ValueKey(_expanded),
              color: textPrimary,
              size: iconSize,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationsFab() {
    final double fabSize = scaledFabSize(context);
    final double iconSize = scaledIconSize(context, 22.0);
    final double scale = controlScale(context);
    final double badgeInset = 4.0 * scale;
    final double minBadgeSize = 16.0 * scale;
    final double maxBadgeWidth = math.max(
      minBadgeSize,
      fabSize - 2.0 - badgeInset * 2,
    );
    return ValueListenableBuilder<int>(
      valueListenable: NotificationService.unreadCount,
      builder: (context, count, _) {
        return AppFab(
          tooltip: 'Notifications',
          onTap: () {
            _toggle();
            if (widget.onOpenNotifications != null) {
              widget.onOpenNotifications!();
            } else {
              unawaited(AppNavigation.toNotifications(context));
            }
          },
          child: SizedBox.expand(
            child: Stack(
              children: [
                Center(
                  child: Icon(
                    LucideIcons.bell,
                    color: textPrimary,
                    size: iconSize,
                  ),
                ),
                if (count > 0)
                  Positioned(
                    top: badgeInset,
                    right: badgeInset,
                    child: IgnorePointer(
                      child: Container(
                        constraints: BoxConstraints(
                          minWidth: minBadgeSize,
                          maxWidth: maxBadgeWidth,
                          minHeight: minBadgeSize,
                        ),
                        alignment: Alignment.center,
                        padding: EdgeInsets.symmetric(horizontal: 3.5 * scale),
                        decoration: BoxDecoration(
                          color: paletteRed,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: bgColor, width: 1.5),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            count > 99 ? '99+' : '$count',
                            maxLines: 1,
                            softWrap: false,
                            textScaler: TextScaler.linear(scale),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: textPrimary,
                              fontSize: fontMini(context),
                              fontWeight: FontWeight.bold,
                              height: 1.0,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildViewToggleFab() {
    final isGrid = widget.isGridMode ?? false;
    final double iconSize = scaledIconSize(context, 22.0);
    return AppFab(
      onTap: widget.onToggleGridMode,
      child: AnimatedSwitcher(
        duration: kAnimFast,
        transitionBuilder: (child, anim) =>
            ScaleTransition(scale: anim, child: child),
        child: Icon(
          isGrid ? LucideIcons.list : LucideIcons.grid2X2,
          key: ValueKey(isGrid),
          color: textPrimary,
          size: iconSize,
        ),
      ),
    );
  }
}

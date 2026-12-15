import 'dart:async';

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

/// Represents a section in the quick navigation menu
class QuickNavSection {
  /// Icon for the section
  final IconData icon;

  /// Label for the section
  final String label;

  /// Callback when the section is tapped
  final VoidCallback onTap;

  /// Whether the section is currently active
  final bool isSelected;

  /// Creates a quick nav section
  const QuickNavSection({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isSelected = false,
  });

  /// Builds quick navigation sections from tab definitions
  static List<QuickNavSection> fromTabs({
    required List<({IconData icon, String label})> tabs,
    required int selectedIndex,
    required void Function(int index) onSelect,
    ScrollController? scrollController,
  }) {
    return List.generate(tabs.length, (index) {
      final tab = tabs[index];
      return QuickNavSection(
        icon: tab.icon,
        label: tab.label,
        isSelected: selectedIndex == index,
        onTap: () {
          onSelect(index);
          scrollController?.animateTo(
            0,
            duration: kAnimStandard,
            curve: kCurveEnter,
          );
        },
      );
    });
  }
}

const _navItems = [
  (icon: LucideIcons.house, label: 'Home'),
  (icon: LucideIcons.tv, label: 'Anime'),
  (icon: LucideIcons.library, label: 'Manga'),
  (icon: LucideIcons.search, label: 'Search'),
  (icon: LucideIcons.circleUser, label: 'Profile'),
];

const _fabSize = 52.0;
const _navBarWidth = 360.0;
const _gap = 8.0;
const _duration = kAnimStandard;

final _boxDecoration = BoxDecoration(
  color: bgColor,
  borderRadius: BorderRadius.circular(16),
  border: Border.all(color: cardBorderColor),
);

/// A floating navigation bar with menu and view toggles
class FloatingNav extends StatefulWidget {
  /// Index of the currently selected navigation item
  final int selectedIndex;

  /// Callback when a navigation item is tapped
  final void Function(int index) onTap;

  /// Optional quick navigation sections
  final List<QuickNavSection>? quickNavSections;

  /// Current grid mode state
  final bool? isGridMode;

  /// Callback to toggle grid mode
  final VoidCallback? onToggleGridMode;

  /// Callback when expansion state changes
  final void Function(bool expanded)? onExpandChanged;

  /// Media type ('ANIME' or 'MANGA') if custom list management is enabled on this tab
  final String? mediaType;

  /// Custom lists to display in the custom lists panel (for other users)
  final List<String>? customLists;

  /// Currently selected custom list name (for other users)
  final String? activeCustomList;

  /// Callback when a custom list is selected
  final void Function(String name)? onSelectCustomList;

  /// Whether custom list create and delete management controls are enabled
  final bool showCustomListManagement;

  /// Whether the notifications button appears when the menu is expanded.
  final bool showNotificationsFab;

  /// Optional callback invoked instead of default notifications route navigation.
  final VoidCallback? onOpenNotifications;

  /// Creates a floating navigation bar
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

  @override
  State<FloatingNav> createState() => _FloatingNavState();
}

/// State for FloatingNav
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
  late final Animation<double> _widthFactor;
  late final Animation<double> _iconsFade;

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
      curve: const Interval(0.5, 1.0, curve: Curves.easeIn),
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
    final fabSize = getResponsiveSize(context, _fabSize);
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
        iconSize: getResponsiveSize(context, 22.0),
        bottomInset: _dragBottomInset,
        targetMode: _dragTargetMode,
      ),
    );
    Overlay.of(context, rootOverlay: true).insert(_dragOverlayEntry!);
  }

  void _onFabLongPressMoveUpdate(LongPressMoveUpdateDetails details) {
    if (!_isDraggingFab) return;
    final screenSize = MediaQuery.of(context).size;
    final halfFab = getResponsiveSize(context, _fabSize) / 2;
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

  /// Toggles the expansion state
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
    return (screenWidth < 486.0)
        ? (_navBarWidth * (screenWidth / 486.0)).clamp(200.0, _navBarWidth)
        : _navBarWidth;
  }

  double _getQuickNavTotalHeight() {
    final sections = widget.quickNavSections ?? [];
    final double fabSize = getResponsiveSize(context, _fabSize);
    final bool showCustomListButton = widget.mediaType != null;
    final double dividerHeight = showCustomListButton ? 9.0 : 0.0;
    final double extraButtonHeight = showCustomListButton ? fabSize : 0.0;
    return sections.length.toDouble() * fabSize +
        dividerHeight +
        extraButtonHeight;
  }

  @override
  Widget build(BuildContext context) {
    final double gap = getResponsiveSize(context, _gap);
    final navBarWidth = _getNavBarTargetWidth();
    final quickNavHeight = _getQuickNavTotalHeight();

    return ValueListenableBuilder<HandednessMode>(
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
                      _buildQuickNavBar(),
                      AnimatedSwitcher(
                        duration: kAnimStandard,
                        switchInCurve: kCurveEnter,
                        switchOutCurve: kCurveExit,
                        transitionBuilder: (child, animation) => FadeTransition(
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
                                    child: Opacity(
                                      opacity: _iconsFade.value,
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
                                            showManagementControls:
                                                widget.showCustomListManagement,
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
                    heightFactor: _widthFactor.value,
                    child: Transform.scale(
                      scale: _widthFactor.value,
                      alignment: isLeft
                          ? Alignment.bottomLeft
                          : Alignment.bottomRight,
                      child: Opacity(
                        opacity: _iconsFade.value,
                        child: _buildNotificationsFab(),
                      ),
                    ),
                  ),
                  SizedBox(height: gap * _widthFactor.value),
                ],
                Row(
                  mainAxisSize: MainAxisSize.min,
                  textDirection: isLeft ? TextDirection.ltr : TextDirection.rtl,
                  children: [
                    _buildFab(),
                    if (_widthFactor.value > 0.0) ...[
                      SizedBox(width: gap),
                      _buildNavBar(isLeft: isLeft),
                    ],
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }

  /// Builds the main floating action button
  Widget _buildFab() {
    final double iconSize = getResponsiveSize(context, 22.0);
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
              color: Colors.white,
              size: iconSize,
            ),
          ),
        ),
      ),
    );
  }

  /// Builds the notifications floating action button with unread badge.
  Widget _buildNotificationsFab() {
    final double iconSize = getResponsiveSize(context, 22.0);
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
                    color: Colors.white,
                    size: iconSize,
                  ),
                ),
                if (count > 0)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: IgnorePointer(
                      child: Container(
                        constraints: const BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: paletteRed,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: bgColor, width: 1.5),
                        ),
                        child: Text(
                          count > 99 ? '99+' : '$count',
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
              ],
            ),
          ),
        );
      },
    );
  }

  /// Builds the view toggle floating action button
  Widget _buildViewToggleFab() {
    final isGrid = widget.isGridMode ?? false;
    final double iconSize = getResponsiveSize(context, 22.0);
    return AppFab(
      onTap: widget.onToggleGridMode,
      child: AnimatedSwitcher(
        duration: kAnimFast,
        transitionBuilder: (child, anim) =>
            ScaleTransition(scale: anim, child: child),
        child: Icon(
          isGrid ? LucideIcons.list : LucideIcons.grid2X2,
          key: ValueKey(isGrid),
          color: Colors.white,
          size: iconSize,
        ),
      ),
    );
  }

  /// Builds the expanded horizontal navigation bar
  Widget _buildNavBar({required bool isLeft}) {
    final targetWidth = _getNavBarTargetWidth();
    final double fabSize = getResponsiveSize(context, _fabSize);
    final double iconSize = getResponsiveSize(context, 22.0);

    return Container(
      width: targetWidth * _widthFactor.value,
      height: fabSize,
      decoration: _boxDecoration,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Opacity(
          opacity: _iconsFade.value,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: OverflowBox(
              minWidth: targetWidth,
              maxWidth: targetWidth,
              alignment: isLeft ? Alignment.centerRight : Alignment.centerLeft,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(_navItems.length, (i) {
                  final item = _navItems[i];
                  final selected = widget.selectedIndex == i;
                  return Tooltip(
                    message: item.label,
                    child: GestureDetector(
                      onTap: () {
                        widget.onTap(i);
                        _toggle();
                      },
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 8,
                        ),
                        child: Icon(
                          item.icon,
                          size: iconSize,
                          color: selected
                              ? borderColor
                              : Colors.white.withValues(alpha: 0.55),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Builds the vertical quick navigation bar
  Widget _buildQuickNavBar() {
    final sections = widget.quickNavSections!;
    final double fabSize = getResponsiveSize(context, _fabSize);
    final bool showCustomListButton = widget.mediaType != null;
    final double totalHeight = _getQuickNavTotalHeight();
    final double iconSize = getResponsiveSize(context, 20.0);

    return Container(
      width: fabSize,
      height: totalHeight * _widthFactor.value,
      decoration: _boxDecoration,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Opacity(
          opacity: _iconsFade.value,
          child: OverflowBox(
            minHeight: totalHeight,
            maxHeight: totalHeight,
            alignment: Alignment.topCenter,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ...sections.map((section) {
                  return Tooltip(
                    message: section.label,
                    child: GestureDetector(
                      onTap: () {
                        section.onTap();
                        _toggle();
                      },
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 8,
                        ),
                        child: Icon(
                          section.icon,
                          size: iconSize,
                          color: section.isSelected
                              ? borderColor
                              : Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    ),
                  );
                }),
                if (showCustomListButton) ...[
                  Container(
                    height: 1,
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    color: cardBorderColor,
                  ),
                  Tooltip(
                    message: 'Custom Lists',
                    child: GestureDetector(
                      onTap: _togglePanel,
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 8,
                        ),
                        child: widget.customLists != null
                            ? Icon(
                                LucideIcons.folderCog,
                                size: iconSize,
                                color:
                                    (_isPanelOpen ||
                                        widget.activeCustomList != null)
                                    ? borderColor
                                    : Colors.white.withValues(alpha: 0.8),
                              )
                            : ListenableBuilder(
                                listenable: MediaListController.forType(
                                  widget.mediaType!,
                                ),
                                builder: (context, _) {
                                  final isCustomListActive =
                                      MediaListController.forType(
                                        widget.mediaType!,
                                      ).activeCustomList !=
                                      null;
                                  return Icon(
                                    LucideIcons.folderCog,
                                    size: iconSize,
                                    color: (_isPanelOpen || isCustomListActive)
                                        ? borderColor
                                        : Colors.white.withValues(alpha: 0.8),
                                  );
                                },
                              ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

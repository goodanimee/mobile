import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../services/floating_notification_service.dart';
import '../../theme/theme.dart';
import '../navigation/floating_controls_dock.dart';
import 'floating_notification_bar.dart';

class _BannerEntry {
  final int hostToken;
  final FloatingBannerItem item;
  final AnimationController controller;
  Timer? timer;
  Offset dragOffset = Offset.zero;
  Axis? dragAxis;
  bool isExiting = false;
  bool dismissedFromService = false;
  int lastActiveIndex;
  double exitHorizontalSign = 0;

  _BannerEntry({
    required this.hostToken,
    required this.item,
    required this.controller,
    required this.lastActiveIndex,
  });
}

/// Root overlay host that renders animated top banners and bottom pill toasts.
class FloatingNotificationHost extends StatefulWidget {
  /// Underlying application subtree.
  final Widget child;

  /// Creates a root floating notification host.
  const FloatingNotificationHost({super.key, required this.child});

  /// Convenience builder for [MaterialApp.builder].
  static Widget builder(BuildContext context, Widget? child) {
    return FloatingNotificationHost(child: child ?? const SizedBox.shrink());
  }

  /// Creates state for [FloatingNotificationHost].
  @override
  State<FloatingNotificationHost> createState() =>
      _FloatingNotificationHostState();
}

class _FloatingNotificationHostState extends State<FloatingNotificationHost>
    with TickerProviderStateMixin {
  late final AnimationController _toastAnimController;
  FloatingToastItem? _displayedToast;
  Timer? _toastTimer;
  double _toastDragOffset = 0;
  bool _toastExiting = false;

  int _nextHostToken = 0;
  final Map<FloatingBannerItem, _BannerEntry> _bannerEntries =
      Map<FloatingBannerItem, _BannerEntry>.identity();

  /// Initializes toast animation controllers and service listeners.
  @override
  void initState() {
    super.initState();
    _toastAnimController = AnimationController(
      vsync: this,
      duration: kAnimStandard,
      reverseDuration: kAnimFast,
    );
    FloatingNotificationService.toastState.addListener(_onToastStateChanged);
    FloatingNotificationService.banners.addListener(_onBannersChanged);
    _syncToastState();
    _syncBanners();
  }

  /// Removes listeners, cancels timers, and disposes animation controllers.
  @override
  void dispose() {
    FloatingNotificationService.toastState.removeListener(_onToastStateChanged);
    FloatingNotificationService.banners.removeListener(_onBannersChanged);
    _toastTimer?.cancel();
    _toastTimer = null;
    _toastAnimController.dispose();
    for (final entry in _bannerEntries.values) {
      entry.timer?.cancel();
      entry.timer = null;
      entry.controller.dispose();
    }
    _bannerEntries.clear();
    super.dispose();
  }

  void _onToastStateChanged() {
    if (!mounted) return;
    setState(_syncToastState);
  }

  void _syncToastState() {
    final next = FloatingNotificationService.toastState.value.current;
    if (next == null) {
      _toastTimer?.cancel();
      _toastTimer = null;
      final exitingToast = _displayedToast;
      if (exitingToast != null) {
        if (_toastAnimController.value == 0.0) {
          _displayedToast = null;
          _toastExiting = false;
          _toastDragOffset = 0;
        } else if (!_toastExiting) {
          _toastExiting = true;
          _toastAnimController.reverse().whenComplete(() {
            if (!mounted) return;
            if (identical(_displayedToast, exitingToast) && _toastExiting) {
              setState(() {
                _displayedToast = null;
                _toastExiting = false;
                _toastDragOffset = 0;
              });
            }
          });
        }
      }
      return;
    }

    if (identical(_displayedToast, next) && !_toastExiting) {
      return;
    }

    _toastTimer?.cancel();
    _toastExiting = false;
    _toastDragOffset = 0;
    _displayedToast = next;
    _toastAnimController.forward(from: 0.0);
    _startToastTimer(next);
  }

  void _startToastTimer(FloatingToastItem item) {
    _toastTimer?.cancel();
    if (!mounted || _toastExiting || !identical(_displayedToast, item)) return;
    _toastTimer = Timer(item.duration, () {
      _beginToastExit(item);
    });
  }

  void _beginToastExit(FloatingToastItem item) {
    if (!mounted) return;
    if (!identical(_displayedToast, item) || _toastExiting) return;

    _toastTimer?.cancel();
    _toastTimer = null;
    _toastExiting = true;

    if (_toastAnimController.value == 0.0) {
      setState(() {
        _displayedToast = null;
        _toastExiting = false;
        _toastDragOffset = 0;
      });
      if (identical(
        FloatingNotificationService.toastState.value.current,
        item,
      )) {
        FloatingNotificationService.dismissToast(item.id);
      }
      return;
    }

    _toastAnimController.reverse().whenComplete(() {
      if (!mounted) return;
      if (identical(_displayedToast, item) && _toastExiting) {
        setState(() {
          _displayedToast = null;
          _toastExiting = false;
          _toastDragOffset = 0;
        });
      }
      if (identical(
        FloatingNotificationService.toastState.value.current,
        item,
      )) {
        FloatingNotificationService.dismissToast(item.id);
      }
    });
  }

  void _onBannersChanged() {
    if (!mounted) return;
    setState(_syncBanners);
  }

  void _syncBanners() {
    final activeList = FloatingNotificationService.banners.value;
    final activeItems = Set<FloatingBannerItem>.identity()..addAll(activeList);

    for (var i = 0; i < activeList.length; i++) {
      final item = activeList[i];
      final existing = _bannerEntries[item];
      if (existing != null) {
        final previousIndex = existing.lastActiveIndex;
        existing.lastActiveIndex = i;
        if (i == 0) {
          if (previousIndex != 0 && !existing.isExiting) {
            _startBannerTimer(existing);
          }
        } else {
          existing.timer?.cancel();
          existing.timer = null;
          existing.dragOffset = Offset.zero;
          existing.dragAxis = null;
        }
        continue;
      }

      final controller = AnimationController(
        vsync: this,
        duration: kAnimStandard,
        reverseDuration: kAnimFast,
      );
      final entry = _BannerEntry(
        hostToken: ++_nextHostToken,
        item: item,
        controller: controller,
        lastActiveIndex: i,
      );
      _bannerEntries[item] = entry;
      controller.forward(from: 0.0);
      if (i == 0) {
        _startBannerTimer(entry);
      }
    }

    final removedItems = _bannerEntries.keys
        .where((item) => !activeItems.contains(item))
        .toList();
    for (final item in removedItems) {
      final entry = _bannerEntries[item];
      if (entry == null) continue;
      entry.dismissedFromService = true;
      entry.timer?.cancel();
      entry.timer = null;
      if (!entry.isExiting) {
        _beginBannerExit(entry, fromService: true);
      }
    }
  }

  bool _isActiveFrontBanner(_BannerEntry entry) {
    final activeList = FloatingNotificationService.banners.value;
    return !entry.isExiting &&
        identical(_bannerEntries[entry.item], entry) &&
        activeList.isNotEmpty &&
        identical(activeList.first, entry.item);
  }

  void _startBannerTimer(_BannerEntry entry) {
    entry.timer?.cancel();
    if (!mounted || !_isActiveFrontBanner(entry)) {
      return;
    }
    entry.timer = Timer(entry.item.duration, () {
      _beginBannerExit(entry);
    });
  }

  void _beginBannerExit(_BannerEntry entry, {bool fromService = false}) {
    if (!mounted) return;
    if (!identical(_bannerEntries[entry.item], entry) || entry.isExiting) {
      return;
    }

    entry.isExiting = true;
    entry.timer?.cancel();
    entry.timer = null;
    if (fromService) {
      entry.dismissedFromService = true;
    }

    void finish({required bool notifyTree}) {
      if (identical(_bannerEntries[entry.item], entry)) {
        _bannerEntries.remove(entry.item);
        entry.timer?.cancel();
        entry.timer = null;
        entry.controller.dispose();
      }
      if (!entry.dismissedFromService &&
          FloatingNotificationService.banners.value.any(
            (b) => identical(b, entry.item),
          )) {
        FloatingNotificationService.dismissBanner(entry.item.id);
      }
      if (notifyTree && mounted) {
        setState(() {});
      }
    }

    if (entry.controller.value == 0.0) {
      finish(notifyTree: !fromService);
      return;
    }

    entry.controller.reverse().whenComplete(() {
      if (!mounted) return;
      finish(notifyTree: true);
    });
  }

  Widget _buildBottomToastSlot(BuildContext context) {
    final toast = _displayedToast;
    if (toast == null) return const SizedBox.shrink();

    final state = FloatingNotificationService.toastState.value;
    final queuedCount = identical(state.current, toast) ? state.queuedCount : 0;

    return Positioned(
      bottom:
          FloatingControlsDock.defaultBottomInset + scaledFabSize(context) + 12,
      left: kPageHorizontalPadding,
      right: kPageHorizontalPadding,
      child: Center(
        child: IgnorePointer(
          ignoring: _toastExiting,
          child: GestureDetector(
            onVerticalDragStart: (_) {
              if (_toastExiting || !identical(_displayedToast, toast)) return;
              _toastTimer?.cancel();
            },
            onVerticalDragUpdate: (details) {
              if (_toastExiting || !identical(_displayedToast, toast)) return;
              setState(() {
                _toastDragOffset = math.max(
                  0.0,
                  _toastDragOffset + details.delta.dy,
                );
              });
            },
            onVerticalDragCancel: () {
              if (_toastExiting || !identical(_displayedToast, toast)) return;
              setState(() {
                _toastDragOffset = 0;
              });
              _startToastTimer(toast);
            },
            onVerticalDragEnd: (details) {
              if (_toastExiting || !identical(_displayedToast, toast)) return;
              final velocity = details.primaryVelocity ?? 0;
              if (_toastDragOffset > 28 || velocity > 250) {
                _beginToastExit(toast);
              } else {
                setState(() {
                  _toastDragOffset = 0;
                });
                _startToastTimer(toast);
              }
            },
            child: AnimatedBuilder(
              animation: _toastAnimController,
              builder: (context, _) {
                final raw = _toastAnimController.value;
                final t = (_toastExiting ? kCurveExit : kCurveEnter).transform(
                  raw,
                );
                final effectiveOpacity = t.clamp(0.0, 1.0);
                final slideFactor = _toastExiting ? 0.25 : 0.35;
                final slideOffset = Offset(0, (1.0 - t) * slideFactor);
                final scale = _toastExiting ? 1.0 : (0.94 + 0.06 * t);
                return Transform.translate(
                  offset: Offset(0, _toastDragOffset),
                  child: FractionalTranslation(
                    translation: slideOffset,
                    child: Transform.scale(
                      scale: scale,
                      child: FloatingBottomToastStack(
                        key: _toastExiting
                            ? ValueKey('floating_toast_exiting_${toast.id}')
                            : ValueKey('floating_toast_${toast.id}'),
                        opacity: effectiveOpacity,
                        toast: FloatingBottomToast(
                          message: toast.message,
                          tone: toast.tone,
                          opacity: effectiveOpacity,
                        ),
                        queuedCount: queuedCount,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBannerDeck(BuildContext context) {
    if (_bannerEntries.isEmpty) return const SizedBox.shrink();

    final activeList = FloatingNotificationService.banners.value;
    final activeIndexByItem = Map<FloatingBannerItem, int>.identity();
    for (var i = 0; i < activeList.length; i++) {
      activeIndexByItem[activeList[i]] = i;
    }

    final sortedEntries = _bannerEntries.values.toList()
      ..sort((a, b) {
        final indexA = activeIndexByItem[a.item] ?? a.lastActiveIndex;
        final indexB = activeIndexByItem[b.item] ?? b.lastActiveIndex;
        final cmp = indexB.compareTo(indexA);
        if (cmp != 0) return cmp;
        if (a.isExiting == b.isExiting) {
          return a.hostToken.compareTo(b.hostToken);
        }
        return a.isExiting ? -1 : 1;
      });

    return Positioned(
      top: 10,
      left: kPageHorizontalPadding,
      right: kPageHorizontalPadding,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (final entry in sortedEntries)
            _buildBannerItem(
              entry,
              activeIndexByItem[entry.item] ?? entry.lastActiveIndex,
              isFront: activeIndexByItem[entry.item] == 0 && !entry.isExiting,
            ),
        ],
      ),
    );
  }

  Widget _buildBannerItem(
    _BannerEntry entry,
    int activeIndex, {
    required bool isFront,
  }) {
    final targetOffsetY = switch (activeIndex) {
      0 => 0.0,
      1 => 10.0,
      _ => 20.0,
    };
    final targetScale = switch (activeIndex) {
      0 => 1.0,
      1 => 0.95,
      _ => 0.90,
    };
    final targetOpacity = switch (activeIndex) {
      0 => 1.0,
      1 => 0.78,
      2 => 0.56,
      _ => 0.0,
    };

    final item = entry.item;
    final layerKey = entry.isExiting
        ? ValueKey('floating_banner_layer_exiting_${entry.hostToken}')
        : ValueKey('floating_banner_layer_${item.id}');
    final cardKey = entry.isExiting
        ? ValueKey('floating_banner_exiting_${entry.hostToken}')
        : ValueKey('floating_banner_${item.id}');

    return IgnorePointer(
      key: layerKey,
      ignoring: !isFront,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: targetOffsetY),
        duration: kAnimStandard,
        curve: kCurveEnter,
        builder: (context, offsetY, child) {
          return Transform.translate(offset: Offset(0, offsetY), child: child);
        },
        child: AnimatedScale(
          scale: targetScale,
          duration: kAnimStandard,
          curve: kCurveEnter,
          alignment: Alignment.topCenter,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: targetOpacity),
            duration: kAnimStandard,
            curve: kCurveEnter,
            builder: (context, deckOpacity, _) {
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  if (entry.isExiting) return;
                  _beginBannerExit(entry);
                  item.onTap?.call();
                },
                onPanStart: (_) {
                  if (!_isActiveFrontBanner(entry)) return;
                  entry.timer?.cancel();
                  entry.dragAxis = null;
                },
                onPanUpdate: (details) {
                  if (!_isActiveFrontBanner(entry)) return;
                  setState(() {
                    entry.dragAxis ??=
                        details.delta.dx.abs() >= details.delta.dy.abs()
                        ? Axis.horizontal
                        : Axis.vertical;
                    if (entry.dragAxis == Axis.horizontal) {
                      entry.dragOffset = Offset(
                        entry.dragOffset.dx + details.delta.dx,
                        0,
                      );
                    } else {
                      entry.dragOffset = Offset(
                        0,
                        math.min(0.0, entry.dragOffset.dy + details.delta.dy),
                      );
                    }
                  });
                },
                onPanCancel: () {
                  if (!_isActiveFrontBanner(entry)) return;
                  setState(() {
                    entry.dragOffset = Offset.zero;
                    entry.dragAxis = null;
                  });
                  _startBannerTimer(entry);
                },
                onPanEnd: (details) {
                  if (!_isActiveFrontBanner(entry)) return;
                  final vx = details.velocity.pixelsPerSecond.dx;
                  final vy = details.velocity.pixelsPerSecond.dy;
                  final dismissVertical =
                      entry.dragAxis == Axis.vertical &&
                      (entry.dragOffset.dy < -24 || vy < -250);
                  final dismissHorizontal =
                      entry.dragAxis == Axis.horizontal &&
                      (entry.dragOffset.dx.abs() > 64 || vx.abs() > 300);

                  if (dismissVertical) {
                    entry.exitHorizontalSign = 0;
                    _beginBannerExit(entry);
                  } else if (dismissHorizontal) {
                    entry.exitHorizontalSign = entry.dragOffset.dx >= 0
                        ? 1
                        : -1;
                    _beginBannerExit(entry);
                  } else {
                    setState(() {
                      entry.dragOffset = Offset.zero;
                      entry.dragAxis = null;
                    });
                    _startBannerTimer(entry);
                  }
                },
                child: AnimatedBuilder(
                  animation: entry.controller,
                  builder: (context, _) {
                    final raw = entry.controller.value;
                    final t = (entry.isExiting ? kCurveExit : kCurveEnter)
                        .transform(raw);
                    final isHorizontalExit =
                        entry.isExiting && entry.exitHorizontalSign != 0;
                    final slideOffset = isHorizontalExit
                        ? Offset((1.0 - t) * entry.exitHorizontalSign * 0.9, 0)
                        : Offset(
                            0,
                            (1.0 - t) * (entry.isExiting ? -0.8 : -1.0),
                          );
                    final effectiveOpacity = (deckOpacity * t).clamp(0.0, 1.0);
                    return Transform.translate(
                      offset: entry.dragOffset,
                      child: FractionalTranslation(
                        translation: slideOffset,
                        child: FloatingTopNotification(
                          key: cardKey,
                          title: item.title,
                          body: item.body,
                          timestamp: item.timestamp,
                          icon: item.icon,
                          accentColor: item.accentColor,
                          imageUrl: item.imageUrl,
                          isCircularImage: item.isCircularImage,
                          opacity: effectiveOpacity,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// Builds the application child beneath the floating notification overlay.
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        Positioned.fill(
          child: SafeArea(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                _buildTopBannerDeck(context),
                _buildBottomToastSlot(context),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

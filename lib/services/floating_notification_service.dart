import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'diagnostics/diagnostics.dart';

/// Semantic tone for floating bottom pill toasts.
enum FloatingToastTone {
  /// Neutral informational message.
  info,

  /// Positive confirmation message.
  success,

  /// Cautionary or rate-limit warning message.
  warning,

  /// Failure or error message.
  error,
}

/// Immutable data payload for a floating bottom pill toast.
@immutable
class FloatingToastItem {
  /// Unique sequential identifier for this toast.
  final int id;

  /// Message displayed inside the toast pill.
  final String message;

  /// Visual tone selecting default icon and accent tint.
  final FloatingToastTone tone;

  /// Auto-dismiss display duration.
  final Duration duration;

  /// Creates an immutable floating toast item.
  const FloatingToastItem({
    required this.id,
    required this.message,
    required this.tone,
    required this.duration,
  });
}

/// Immutable snapshot of the active toast and FIFO waiting queue.
@immutable
class FloatingToastState {
  /// Currently visible toast, or null when idle.
  final FloatingToastItem? current;

  /// Queued toasts waiting behind [current] in FIFO order.
  final List<FloatingToastItem> queue;

  /// Creates an immutable floating toast queue snapshot.
  const FloatingToastState({
    this.current,
    this.queue = const <FloatingToastItem>[],
  });

  /// Number of toasts waiting behind [current].
  int get queuedCount => queue.length;

  /// Whether a toast is currently active.
  bool get hasToast => current != null;
}

/// Immutable data payload for a floating top notification banner.
@immutable
class FloatingBannerItem {
  /// Unique sequential identifier for this banner.
  final int id;

  /// Headline text displayed in the banner.
  final String title;

  /// Body message displayed beneath [title].
  final String body;

  /// Optional compact timestamp label shown beside [title].
  final String? timestamp;

  /// Icon shown inside the leading badge.
  final IconData icon;

  /// Optional accent color for the leading icon and badge border.
  final Color? accentColor;

  /// Optional right-side thumbnail image URL.
  final String? imageUrl;

  /// Whether [imageUrl] should be clipped as a circle instead of a portrait card.
  final bool isCircularImage;

  /// Auto-dismiss display duration.
  final Duration duration;

  /// Optional callback invoked when the front banner is tapped.
  final VoidCallback? onTap;

  /// Creates an immutable floating banner item.
  const FloatingBannerItem({
    required this.id,
    required this.title,
    required this.body,
    this.timestamp,
    this.icon = LucideIcons.bell,
    this.accentColor,
    this.imageUrl,
    this.isCircularImage = false,
    required this.duration,
    this.onTap,
  });
}

/// Root state controller for floating bottom toasts and top notification banners.
class FloatingNotificationService {
  /// Maximum number of stacked banners kept visible at once.
  static const int maxVisibleBanners = 5;

  /// Current active bottom toast and FIFO queue state.
  static final ValueNotifier<FloatingToastState> toastState =
      ValueNotifier<FloatingToastState>(const FloatingToastState());

  /// Currently visible top banners ordered newest-first.
  static final ValueNotifier<List<FloatingBannerItem>> banners =
      ValueNotifier<List<FloatingBannerItem>>(const <FloatingBannerItem>[]);

  static int _nextId = 0;

  /// Enqueues or immediately shows a bottom pill toast and returns its ID.
  static int showToast(
    String message, {
    FloatingToastTone tone = FloatingToastTone.info,
    Duration? duration,
  }) {
    final id = ++_nextId;
    if (tone == FloatingToastTone.error || tone == FloatingToastTone.warning) {
      LogService.log(
        level: tone == FloatingToastTone.error ? LogLevel.error : LogLevel.warn,
        category: LogCategory.error,
        event: 'ui_toast',
        error: message,
        data: {'tone': tone.name},
      );
    }
    final resolvedDuration =
        duration ??
        (tone == FloatingToastTone.error ? kAnimToastLongHold : kAnimToastHold);
    final item = FloatingToastItem(
      id: id,
      message: message,
      tone: tone,
      duration: resolvedDuration,
    );

    final state = toastState.value;
    if (state.current == null) {
      toastState.value = FloatingToastState(current: item);
    } else {
      toastState.value = FloatingToastState(
        current: state.current,
        queue: List<FloatingToastItem>.unmodifiable(<FloatingToastItem>[
          ...state.queue,
          item,
        ]),
      );
    }
    return id;
  }

  /// Dismisses the toast matching [id] and promotes the next queued toast if active.
  static void dismissToast(int id) {
    final state = toastState.value;
    final current = state.current;
    if (current == null) return;

    if (current.id == id) {
      if (state.queue.isEmpty) {
        toastState.value = const FloatingToastState();
      } else {
        final next = state.queue.first;
        final remaining = List<FloatingToastItem>.unmodifiable(
          state.queue.skip(1),
        );
        toastState.value = FloatingToastState(current: next, queue: remaining);
      }
      return;
    }

    final filtered = state.queue.where((item) => item.id != id).toList();
    if (filtered.length != state.queue.length) {
      toastState.value = FloatingToastState(
        current: current,
        queue: List<FloatingToastItem>.unmodifiable(filtered),
      );
    }
  }

  /// Dismisses the currently active bottom toast if present.
  static void dismissCurrentToast() {
    final current = toastState.value.current;
    if (current != null) {
      dismissToast(current.id);
    }
  }

  /// Shows a top notification banner at index 0 and drops oldest beyond [maxVisibleBanners].
  static int showBanner({
    required String title,
    required String body,
    String? timestamp,
    IconData icon = LucideIcons.bell,
    Color? accentColor,
    String? imageUrl,
    bool isCircularImage = false,
    Duration? duration,
    VoidCallback? onTap,
  }) {
    final id = ++_nextId;
    final item = FloatingBannerItem(
      id: id,
      title: title,
      body: body,
      timestamp: timestamp,
      icon: icon,
      accentColor: accentColor,
      imageUrl: imageUrl,
      isCircularImage: isCircularImage,
      duration: duration ?? kAnimBannerHold,
      onTap: onTap,
    );

    final updated = <FloatingBannerItem>[item, ...banners.value];
    if (updated.length > maxVisibleBanners) {
      updated.removeRange(maxVisibleBanners, updated.length);
    }
    banners.value = List<FloatingBannerItem>.unmodifiable(updated);
    return id;
  }

  /// Dismisses the top notification banner matching [id].
  static void dismissBanner(int id) {
    final current = banners.value;
    final filtered = current.where((item) => item.id != id).toList();
    if (filtered.length != current.length) {
      banners.value = List<FloatingBannerItem>.unmodifiable(filtered);
    }
  }

  /// Clears the active toast and all queued toasts.
  static void clearToasts() {
    toastState.value = const FloatingToastState();
  }

  /// Clears all visible top notification banners.
  static void clearBanners() {
    banners.value = const <FloatingBannerItem>[];
  }

  /// Clears all toasts and notification banners.
  static void clearAll() {
    clearToasts();
    clearBanners();
  }

  /// Clears all notifications and resets the sequential ID counter for tests.
  @visibleForTesting
  static void resetForTesting() {
    clearAll();
    _nextId = 0;
  }
}

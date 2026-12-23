import 'package:flutter/animation.dart';

/// Fast animation duration for micro-interactions
const kAnimFast = Duration(milliseconds: 150);

/// Standard animation duration for content transitions
const kAnimStandard = Duration(milliseconds: 300);

/// Animation duration for skeleton shimmer cycles
const kAnimShimmer = Duration(milliseconds: 1500);

/// Duration before informational tooltips auto-dismiss
const kAnimTooltipHold = Duration(seconds: 3);

/// Duration before standard bottom toasts auto-dismiss
const kAnimToastHold = Duration(seconds: 3);

/// Duration before error bottom toasts auto-dismiss
const kAnimToastLongHold = Duration(seconds: 4);

/// Duration before top notification banners auto-dismiss
const kAnimBannerHold = Duration(seconds: 4);

/// Cooldown duration between identical throttled toasts
const kAnimToastCooldown = Duration(seconds: 4);

/// Interval between automated notification checks
const kAnimNotificationPollInterval = Duration(minutes: 30);

/// Debounce delay before executing live search queries
const kAnimSearchDebounce = Duration(milliseconds: 500);

/// Easing curve for entering transitions
const kCurveEnter = Curves.easeOutCubic;

/// Easing curve for exiting transitions
const kCurveExit = Curves.easeInCubic;

/// Easing curve for symmetric expansions and state transitions
const kCurveSymmetric = Curves.easeInOut;

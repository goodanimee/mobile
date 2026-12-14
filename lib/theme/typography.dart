import 'package:flutter/widgets.dart';

const double _fontMiniBase = 11.0;
const double _fontSmallBase = 12.0;
const double _fontBodyBase = 13.5;
const double _fontMediumBase = 15.0;
const double _fontLargeBase = 16.0;
const double _fontTitleBase = 18.0;

/// Returns a responsive size based on screen width.
double getResponsiveSize(BuildContext context, double baseSize) {
  final width = MediaQuery.of(context).size.width;
  final scaleFactor = (width / 486.0).clamp(0.8, 1.0);
  return baseSize * scaleFactor;
}

/// Scaled size for mini text.
double fontMini(BuildContext context) =>
    getResponsiveSize(context, _fontMiniBase);

/// Scaled size for small text.
double fontSmall(BuildContext context) =>
    getResponsiveSize(context, _fontSmallBase);

/// Scaled size for body text.
double fontBody(BuildContext context) =>
    getResponsiveSize(context, _fontBodyBase);

/// Scaled size for medium text.
double fontMedium(BuildContext context) =>
    getResponsiveSize(context, _fontMediumBase);

/// Scaled size for large text.
double fontLarge(BuildContext context) =>
    getResponsiveSize(context, _fontLargeBase);

/// Scaled size for title text.
double fontTitle(BuildContext context) =>
    getResponsiveSize(context, _fontTitleBase);

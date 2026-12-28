import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Standard horizontal outer padding for page content and carousels.
const double kPageHorizontalPadding = 16.0;

/// Minimum height for compact page top bars.
const double kTopBarMinHeight = 56.0;

/// Standard spacing between vertical poster grid tiles.
const double kPosterGridSpacing = 8.0;

/// Standard vertical gap between horizontal list cards.
const double kHorizontalCardVerticalGap = 6.0;

/// Gap between the cover card and progress pill in Continue cards.
const double kContinueProgressGap = 6.0;

/// Base font size for micro text.
const double fontSizeMicro = 10.0;

/// Base font size for mini text.
const double fontSizeMini = 11.0;

/// Base font size for compact metadata text.
const double fontSizeCompact = 11.5;

/// Base font size for small text.
const double fontSizeSmall = 12.0;

/// Base font size for caption and badge text.
const double fontSizeCaption = 13.0;

/// Base font size for body text.
const double fontSizeBody = 13.5;

/// Base font size for paragraph text.
const double fontSizeParagraph = 14.0;

/// Base font size for medium text.
const double fontSizeMedium = 15.0;

/// Base font size for large text.
const double fontSizeLarge = 16.0;

/// Base font size for title text.
const double fontSizeTitle = 18.0;

/// Base font size for heading text.
const double fontSizeHeading = 20.0;

/// Base font size for display text.
const double fontSizeDisplay = 24.0;

/// Returns a responsive size based on screen width.
double getResponsiveSize(BuildContext context, double baseSize) {
  final width = MediaQuery.of(context).size.width;
  final scaleFactor = (width / 486.0).clamp(0.8, 1.0);
  return baseSize * scaleFactor;
}

/// Scaled size for micro text.
double fontMicro(BuildContext context) =>
    getResponsiveSize(context, fontSizeMicro);

/// Scaled size for mini text.
double fontMini(BuildContext context) =>
    getResponsiveSize(context, fontSizeMini);

/// Scaled size for compact metadata text.
double fontCompact(BuildContext context) =>
    getResponsiveSize(context, fontSizeCompact);

/// Scaled size for small text.
double fontSmall(BuildContext context) =>
    getResponsiveSize(context, fontSizeSmall);

/// Scaled size for caption and badge text.
double fontCaption(BuildContext context) =>
    getResponsiveSize(context, fontSizeCaption);

/// Scaled size for body text.
double fontBody(BuildContext context) =>
    getResponsiveSize(context, fontSizeBody);

/// Scaled size for paragraph text.
double fontParagraph(BuildContext context) =>
    getResponsiveSize(context, fontSizeParagraph);

/// Scaled size for medium text.
double fontMedium(BuildContext context) =>
    getResponsiveSize(context, fontSizeMedium);

/// Scaled size for large text.
double fontLarge(BuildContext context) =>
    getResponsiveSize(context, fontSizeLarge);

/// Scaled size for title text.
double fontTitle(BuildContext context) =>
    getResponsiveSize(context, fontSizeTitle);

/// Scaled size for heading text.
double fontHeading(BuildContext context) =>
    getResponsiveSize(context, fontSizeHeading);

/// Scaled size for display text.
double fontDisplay(BuildContext context) =>
    getResponsiveSize(context, fontSizeDisplay);

/// Returns the active display scale multiplier clamped to [minScale]..[maxScale].
double displayScale(
  BuildContext context, {
  double minScale = 0.80,
  double maxScale = 1.60,
}) {
  return MediaQuery.textScalerOf(
    context,
  ).scale(1.0).clamp(minScale, maxScale).toDouble();
}

/// Returns the gentle scale multiplier applied to FABs and key navigation icons.
double controlScale(BuildContext context) =>
    displayScale(context, minScale: 0.90, maxScale: 1.25);

/// Returns a scaled floating action button dimension for [baseSize].
double scaledFabSize(BuildContext context, [double baseSize = 52.0]) =>
    getResponsiveSize(context, baseSize) * controlScale(context);

/// Returns a scaled icon dimension for [baseSize] on FABs and key navigation actions.
double scaledIconSize(BuildContext context, double baseSize) =>
    getResponsiveSize(context, baseSize) * controlScale(context);

/// Returns a scaled gap between floating navigation controls that tightens at larger sizes.
double scaledNavGap(BuildContext context, [double baseGap = 8.0]) {
  final scale = controlScale(context);
  final compression = 1.0 - (scale - 1.0).clamp(0.0, 0.25) * 1.2;
  return math.max(4.0, getResponsiveSize(context, baseGap) * compression);
}

/// Returns a scaled carousel card width constrained by [availableWidth].
double scaledCarouselCardWidth(
  BuildContext context, {
  required double baseWidth,
  required double availableWidth,
  double minWidth = 240.0,
  double? maxWidth,
  double minScale = 0.90,
  double maxScale = 1.25,
  double fallbackWidth = 280.0,
}) {
  if (availableWidth <= 0) return fallbackWidth;
  final effectiveMax = maxWidth ?? (baseWidth * maxScale).roundToDouble();
  final targetWidth =
      (baseWidth *
              displayScale(context, minScale: minScale, maxScale: maxScale))
          .clamp(minWidth, effectiveMax);
  return availableWidth < targetWidth ? availableWidth : targetWidth;
}

double _peekingCarouselWidth(
  double availableWidth,
  double maxCardWidth, {
  required bool hasMultiCols,
}) {
  if (availableWidth <= 0) return 280.0;
  if (!hasMultiCols) return maxCardWidth;
  return math.min(
    availableWidth,
    (availableWidth * 0.85).clamp(240.0, maxCardWidth),
  );
}

/// Returns the scaled card width for horizontal relation card carousels.
double relationCarouselCardWidth(
  BuildContext context,
  double availableWidth, {
  bool hasMultiCols = true,
}) {
  final maxCardWidth = scaledCarouselCardWidth(
    context,
    baseWidth: 320.0,
    availableWidth: availableWidth,
    minWidth: 288.0,
    maxWidth: 400.0,
  );
  return _peekingCarouselWidth(
    availableWidth,
    maxCardWidth,
    hasMultiCols: hasMultiCols,
  );
}

/// Returns the scaled card width for horizontal entity card carousels.
double entityCarouselCardWidth(
  BuildContext context,
  double availableWidth, {
  bool hasMultiCols = true,
}) {
  final maxCardWidth = scaledCarouselCardWidth(
    context,
    baseWidth: 280.0,
    availableWidth: availableWidth,
    maxWidth: 360.0,
    maxScale: 1.30,
  );
  return _peekingCarouselWidth(
    availableWidth,
    maxCardWidth,
    hasMultiCols: hasMultiCols,
  );
}

/// Returns the number of grid columns for poster grids at [scale].
int posterGridCrossAxisCount(double scale) {
  if (scale >= 1.35) return 2;
  if (scale <= 0.85) return 4;
  return 3;
}

/// Returns the tile width-to-height aspect ratio for poster grids at [scale].
double posterGridAspectRatio(double scale) =>
    (scale >= 1.15 && scale < 1.35) ? 0.66 : 0.7;

/// Returns the unified poster card size matching the media list grid density.
Size posterCardSize(BuildContext context) {
  final scale = displayScale(context);
  final cols = posterGridCrossAxisCount(scale);
  final aspectRatio = posterGridAspectRatio(scale);
  final screenWidth = MediaQuery.sizeOf(context).width;
  final availableWidth = math.max(
    0.0,
    screenWidth - kPageHorizontalPadding * 2,
  );
  final width = (availableWidth - (cols - 1) * kPosterGridSpacing) / cols;
  return Size(width, width / aspectRatio);
}

/// Returns the scaled card size for discovery poster carousels.
Size discoveryCardSize(BuildContext context) => posterCardSize(context);

/// Returns the scaled height of the Continue progress pill bar.
double continueProgressBarHeight(BuildContext context) =>
    getResponsiveSize(context, 32) *
    displayScale(context, minScale: 0.90, maxScale: 1.35);

/// Returns the scaled card size for continue-watching carousel items.
Size continueCardSize(BuildContext context) {
  final poster = posterCardSize(context);
  return Size(
    poster.width,
    poster.height + kContinueProgressGap + continueProgressBarHeight(context),
  );
}

/// Returns the unified height for horizontal media and list cards.
double horizontalMediaCardHeight(BuildContext context) {
  final scaler = MediaQuery.textScalerOf(context);
  final titleHeight = scaler.scale(fontSizeTitle) * 1.25 * 2;
  final nativeHeight = scaler.scale(fontSizeMedium) * 1.25;
  final subtitleHeight = scaler.scale(fontSizeSmall) * 1.25;
  return (titleHeight + nativeHeight + subtitleHeight + 31.25).clamp(
    88.0,
    220.0,
  );
}

/// Returns the unified cover image width for horizontal media and list cards.
double horizontalMediaCardImageWidth(
  BuildContext context, {
  bool isDual = false,
}) {
  final maxScale = isDual ? 1.05 : 1.25;
  return (85.0 * displayScale(context, minScale: 0.85, maxScale: maxScale))
      .roundToDouble();
}

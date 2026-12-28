import 'package:material_ui/material_ui.dart';

export 'animations.dart';
export 'typography.dart';

/// Primary brand red
const paletteRed = Color(0xFF963E3C);

const _paletteRedDark = Color(0xFF702E2D);
const _paletteYellow = Color(0xFF9C8C3A);
const _paletteYellowDark = Color(0xFF756A2B);

/// Primary brand green
const paletteGreen = Color(0xFF417545);

const _paletteGreenDark = Color(0xFF315434);

/// Primary brand blue
const paletteBlue = Color(0xFF32668C);

/// Dark variant of brand blue
const paletteBlueDark = Color(0xFF234A66);

/// Primary brand purple
const palettePurple = Color(0xFF6B3473);

/// Dark variant of brand purple
const palettePurpleDark = Color(0xFF4C2552);

/// Primary brand gray
const paletteGray = Color(0xFF6B7280);

/// Dark variant of brand gray
const paletteGrayDark = Color(0xFF4B5563);

/// Main background color
const bgColor = Color(0xFF111111);

/// Primary accent color
const borderColor = paletteBlue;

/// Default card border color
const cardBorderColor = Color(0xFF2C2C2C);

/// Background color for hover states
const hoverBgColor = Color(0xFF1A1A1A);

/// Background color for pressed states
const pressBgColor = Color(0xFF252525);

/// Default shadow color
const shadowColor = Colors.black;

/// Default text color
const textPrimary = Colors.white;

/// Secondary text color
const textSecondary = Colors.white70;

/// Muted text color
const textMuted = Colors.white54;

/// Hint text color
const textHint = Colors.white30;

/// Title text color
const textTitle = Colors.white60;

/// Elevated surface background
const Color surfaceElevated = Color(0xFF161616);

/// General surface background
const surfaceBackground = Colors.black38;

/// Darker surface background
const surfaceBackgroundDark = Colors.black54;

/// Deepest surface background
const surfaceBackgroundDeep = Colors.black87;

/// Neutral light color
const neutralLight = Color(0xFFEEEEEE);

/// Visualization red
const scoreRed = paletteRed;

/// Dark visualization red
const scoreRedDark = _paletteRedDark;

/// Visualization yellow
const scoreYellow = _paletteYellow;

/// Dark visualization yellow
const scoreYellowDark = _paletteYellowDark;

/// Visualization green
const scoreGreen = paletteGreen;

/// Dark visualization green
const scoreGreenDark = _paletteGreenDark;

/// Visualization blue
const scoreBlue = paletteBlue;

/// Dark visualization blue
const scoreBlueDark = paletteBlueDark;

/// Visualization purple
const scorePurple = palettePurple;

/// Dark visualization purple
const scorePurpleDark = palettePurpleDark;

/// Color for score stars
const scoreStar = Colors.amber;

/// Color for heart icons
const heartIcon = Colors.pinkAccent;

/// Color for adult badges
const adultBadge = Colors.redAccent;

/// Color for destructive actions and error states
const dangerColor = Colors.redAccent;

/// Base fill color for loading skeletons
const skeletonBase = Color(0xFF1E1E1E);

/// Highlight color for loading skeleton shimmer
const skeletonHighlight = Color(0xFF282828);

/// Highlight color for spoiler tags and labels
final spoilerColor = Color.lerp(Colors.white, Colors.redAccent, 0.25)!;

/// Color for watching status
const statusWatching = paletteGreen;

/// Dark variant for watching status
const statusWatchingDark = _paletteGreenDark;

/// Color for completed status
const statusCompleted = paletteBlue;

/// Dark variant for completed status
const statusCompletedDark = paletteBlueDark;

/// Color for paused status
const statusPaused = _paletteYellow;

/// Dark variant for paused status
const statusPausedDark = _paletteYellowDark;

/// Color for dropped status
const statusDropped = paletteRed;

/// Dark variant for dropped status
const statusDroppedDark = _paletteRedDark;

/// Color for planning status
const statusPlanning = palettePurple;

/// Dark variant for planning status
const statusPlanningDark = palettePurpleDark;

/// Color for other statuses
const statusOther = Color(0xFF4F4F4F);

/// Dark variant for other statuses
const statusOtherDark = Color(0xFF383838);

/// Standard yellow gradient for stars
const goldGradient = [_paletteYellow, _paletteYellowDark];

/// Standard red gradient for hearts
const loveGradient = [paletteRed, _paletteRedDark];

/// Standard shadow style for cards
const cardShadow = BoxShadow(color: Color(0x80000000), blurRadius: 4.0);

/// Translucent fill color for glass cards
const cardGlassFill = Color.fromRGBO(255, 255, 255, 0.03);

/// Translucent border color for glass cards
const cardGlassBorder = Colors.white12;

/// Blur sigma for floating matte glass overlays
const double matteGlassBlurSigma = 16.0;

/// Fill alpha for floating matte glass overlays
const double matteGlassFillAlpha = 0.74;

/// Shadow alpha for floating matte glass overlays
const double matteGlassShadowAlpha = 0.45;

/// Shadow blur radius for floating matte glass overlays
const double matteGlassShadowBlur = 18.0;

/// Subtle text color for secondary native names
const textSubtle = Colors.white38;

/// Gold rank badge color
const rankGold = Color(0xFFFACC15);

/// Silver rank badge color
const rankSilver = Color(0xFFE2E8F0);

/// Bronze rank badge color
const rankBronze = Color(0xFFFB923C);

/// Translucent fill color for the stories see-all button
const storySeeAllFill = Color.fromRGBO(255, 255, 255, 0.06);

/// Translucent border color for the stories see-all button
const storySeeAllBorder = Color.fromRGBO(255, 255, 255, 0.16);

/// Highlighted link text color
final linkAccentColor = Color.lerp(paletteBlue, textPrimary, 0.35)!;

/// Active favourite heart icon color
const favouriteActiveColor = Color(0xFFFF1744);

/// Fully transparent color
const transparentColor = Colors.transparent;

/// Chart color for completed media status
const chartStatusCompleted = Color(0xFF22C55E);

/// Chart color for planning media status
const chartStatusPlanning = Color(0xFFEAB308);

/// Chart color for paused media status
const chartStatusPaused = Color(0xFFF97316);

/// Chart color for dropped media status
const chartStatusDropped = Color(0xFFEF4444);

/// Chart color for repeating media status
const chartStatusRepeating = Color(0xFFA855F7);

/// Chart color for unspecified media status
const chartStatusOther = Color(0xFF94A3B8);

/// Chart color for TV format
const chartFormatTv = Color(0xFF3B82F6);

/// Chart color for TV short format
const chartFormatTvShort = Color(0xFF60A5FA);

/// Chart color for movie format
const chartFormatMovie = Color(0xFFEC4899);

/// Chart color for special format
const chartFormatSpecial = Color(0xFF8B5CF6);

/// Chart color for OVA format
const chartFormatOva = Color(0xFF06B6D4);

/// Chart color for ONA format
const chartFormatOna = Color(0xFF14B8A6);

/// Chart color for music format
const chartFormatMusic = Color(0xFFF43F5E);

/// Chart color for manga format
const chartFormatManga = Color(0xFF10B981);

/// Chart color for novel format
const chartFormatNovel = Color(0xFFF59E0B);

/// Chart color for one-shot format
const chartFormatOneShot = Color(0xFF6366F1);

/// Chart color for unspecified media format
const chartFormatOther = Color(0xFF64748B);

/// Start gradient color for winter season badge
const seasonWinterStart = Color(0xFFE0F2FE);

/// End gradient color for winter season badge
const seasonWinterEnd = Color(0xFF2563EB);

/// Border color for winter season and year badges
const seasonWinterBorder = Color(0xFF93C5FD);

/// Icon color for winter season and year badges
const seasonWinterIcon = Color(0xFFBAE6FD);

/// Start gradient color for spring season badge
const seasonSpringStart = Color(0xFF2D6A4F);

/// Border color for spring season badge
const seasonSpringBorder = Color(0xFFF9A8D4);

/// Icon color for spring season badge
const seasonSpringIcon = Color(0xFFFBCFE8);

/// Border color for summer season badge
const seasonSummerBorder = Color(0xFF4ADE80);

/// Icon color for summer season badge
const seasonSummerIcon = Color(0xFFFDE047);

/// Start gradient color for fall season badge
const seasonFallStart = Color(0xFFEA580C);

/// End gradient color for fall season badge
const seasonFallEnd = Color(0xFFD97706);

/// Icon color for fall season badge
const seasonFallIcon = Color(0xFFFDBA74);

/// Brand color for YouTube trailer badges.
const brandYouTube = Color(0xFFFF0000);

/// Brand color for Crunchyroll streaming badges.
const brandCrunchyroll = Color(0xFFF47521);

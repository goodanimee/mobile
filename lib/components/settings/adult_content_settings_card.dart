import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../services/app_settings_service.dart';
import '../../theme/theme.dart';
import 'anilist_sync_icon.dart';
import 'settings_card.dart';

/// Card displaying the 18+ adult content toggle and optional granular sub-settings.
class AdultContentSettingsCard extends StatelessWidget {
  /// Whether to show the expandable tree of granular 18+ sub-options.
  final bool showSubOptions;

  /// Creates an adult content settings card.
  const AdultContentSettingsCard({super.key, this.showSubOptions = true});

  static final Listenable _adultSettingsListenable = Listenable.merge([
    AppSettingsService.displayAdultContent,
    AppSettingsService.includeAdultContentInSearch,
    AppSettingsService.displayAdultActivities,
    AppSettingsService.includeAdultContentInDiscover,
  ]);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: showSubOptions
          ? _adultSettingsListenable
          : AppSettingsService.displayAdultContent,
      builder: (context, _) {
        final displayAdult = AppSettingsService.displayAdultContent.value;
        return SettingsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SettingsSwitchRow(
                title: 'Show 18+ Content',
                subtitle: 'Enable adult anime and manga across the app',
                syncsWithAnilist: true,
                value: displayAdult,
                onChanged: (value) =>
                    unawaited(AppSettingsService.setDisplayAdultContent(value)),
              ),
              if (showSubOptions)
                AnimatedSize(
                  duration: kAnimFast,
                  curve: kCurveSymmetric,
                  alignment: Alignment.topCenter,
                  child: displayAdult
                      ? Column(
                          children: [
                            _buildTreeGap(20.0, topInset: 4.0),
                            _buildSubSwitchRow(
                              context,
                              title: 'Include in Search by Default',
                              subtitle:
                                  'Show 18+ results without toggling the Adult filter',
                              syncsWithAnilist: true,
                              value: AppSettingsService
                                  .includeAdultContentInSearch
                                  .value,
                              onChanged: (value) => unawaited(
                                AppSettingsService.setIncludeAdultContentInSearch(
                                  value,
                                ),
                              ),
                              isLast: false,
                            ),
                            _buildTreeGap(12.0),
                            _buildSubSwitchRow(
                              context,
                              title: "Show Others' 18+ Activities",
                              subtitle:
                                  "Show other users' adult updates in feeds and stories",
                              syncsWithAnilist: true,
                              value: AppSettingsService
                                  .displayAdultActivities
                                  .value,
                              onChanged: (value) => unawaited(
                                AppSettingsService.setDisplayAdultActivities(
                                  value,
                                ),
                              ),
                              isLast: false,
                            ),
                            _buildTreeGap(12.0),
                            _buildSubSwitchRow(
                              context,
                              title: 'Include in Discover & Top Charts',
                              subtitle:
                                  'Allow 18+ media in Home Discover and Top Charts',
                              value: AppSettingsService
                                  .includeAdultContentInDiscover
                                  .value,
                              onChanged: (value) => unawaited(
                                AppSettingsService.setIncludeAdultContentInDiscover(
                                  value,
                                ),
                              ),
                              isLast: true,
                            ),
                          ],
                        )
                      : const SizedBox.shrink(),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTreeGap(double height, {double topInset = 0.0}) {
    return SizedBox(
      height: height,
      child: Row(
        children: [
          SizedBox(
            width: 26.0,
            height: double.infinity,
            child: CustomPaint(painter: _TreeStemPainter(topInset: topInset)),
          ),
          const Expanded(child: SizedBox.shrink()),
        ],
      ),
    );
  }

  Widget _buildSubSwitchRow(
    BuildContext context, {
    required String title,
    required String subtitle,
    bool syncsWithAnilist = false,
    required bool value,
    required ValueChanged<bool> onChanged,
    required bool isLast,
  }) {
    final firstLineCenterY =
        (MediaQuery.textScalerOf(context).scale(fontMedium(context)) * 1.25) /
        2;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: const [
                      SizedBox(
                        width: 26.0,
                        child: CustomPaint(painter: _TreeStemPainter()),
                      ),
                    ],
                  ),
                ),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: 26.0,
                        child: CustomPaint(
                          painter: _TreeBranchPainter(
                            isLast: isLast,
                            branchY: firstLineCenterY,
                          ),
                        ),
                      ),
                      Expanded(
                        child: _buildSwitchTextColumn(
                          context,
                          title: title,
                          subtitle: subtitle,
                          syncsWithAnilist: syncsWithAnilist,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: 26.0,
                        child: isLast
                            ? null
                            : const CustomPaint(painter: _TreeStemPainter()),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Center(
            child: _buildSettingsSwitch(value: value, onChanged: onChanged),
          ),
        ],
      ),
    );
  }
}

Widget _buildSwitchTextColumn(
  BuildContext context, {
  required String title,
  required String subtitle,
  bool syncsWithAnilist = false,
}) {
  final titleWidget = Text(
    title,
    style: TextStyle(
      color: textPrimary,
      fontSize: fontMedium(context),
      fontWeight: FontWeight.w600,
      height: 1.25,
    ),
  );

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (!syncsWithAnilist)
        titleWidget
      else
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 6,
          runSpacing: 2,
          children: [titleWidget, const AnilistSyncIcon()],
        ),
      const SizedBox(height: 2),
      Text(
        subtitle,
        style: TextStyle(color: textMuted, fontSize: fontSmall(context)),
      ),
    ],
  );
}

Widget _buildSettingsSwitch({
  required bool value,
  required ValueChanged<bool> onChanged,
}) {
  return Switch(
    value: value,
    onChanged: onChanged,
    activeThumbColor: textPrimary,
    activeTrackColor: borderColor,
    inactiveThumbColor: textMuted,
    inactiveTrackColor: bgColor,
    trackOutlineColor: WidgetStateProperty.resolveWith<Color?>((states) {
      if (states.contains(WidgetState.selected)) {
        return borderColor;
      }
      return cardBorderColor;
    }),
  );
}

class _SettingsSwitchRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool syncsWithAnilist;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsSwitchRow({
    required this.title,
    required this.subtitle,
    this.syncsWithAnilist = false,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildSwitchTextColumn(
            context,
            title: title,
            subtitle: subtitle,
            syncsWithAnilist: syncsWithAnilist,
          ),
        ),
        const SizedBox(width: 12),
        _buildSettingsSwitch(value: value, onChanged: onChanged),
      ],
    );
  }
}

/// Returns the branch Y offset when [painter] is a tree branch painter.
@visibleForTesting
double? treeBranchYForTesting(CustomPainter? painter) =>
    painter is _TreeBranchPainter ? painter.branchY : null;

Paint _treeConnectorPaint() {
  return Paint()
    ..color = Color.alphaBlend(textMuted.withValues(alpha: 0.45), bgColor)
    ..strokeWidth = 1.5
    ..strokeCap = StrokeCap.butt
    ..style = PaintingStyle.stroke;
}

class _TreeStemPainter extends CustomPainter {
  final double topInset;

  const _TreeStemPainter({this.topInset = 0.0});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.height <= 0) return;
    const x = 8.0;
    final paint = _treeConnectorPaint();
    canvas.drawLine(
      Offset(x, topInset > 0 ? topInset : -0.5),
      Offset(x, size.height + 0.5),
      paint,
    );
  }

  @override
  bool shouldRepaint(_TreeStemPainter oldDelegate) =>
      oldDelegate.topInset != topInset;
}

class _TreeBranchPainter extends CustomPainter {
  final bool isLast;
  final double branchY;

  const _TreeBranchPainter({required this.isLast, required this.branchY});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.height <= 0) return;
    const x = 8.0;
    const maxRadius = 9.0;
    const endX = 21.0;
    final radius = branchY.clamp(0.0, maxRadius);
    final arcStartY = branchY - radius;
    final paint = _treeConnectorPaint();

    if (isLast) {
      final path = Path()
        ..moveTo(x, -0.5)
        ..lineTo(x, arcStartY)
        ..arcToPoint(
          Offset(x + radius, branchY),
          radius: Radius.circular(radius),
          clockwise: false,
        )
        ..lineTo(endX, branchY);
      canvas.drawPath(path, paint);
      return;
    }

    final stemPath = Path()
      ..moveTo(x, -0.5)
      ..lineTo(x, size.height + 0.5);
    final branchPath = Path()
      ..moveTo(x, arcStartY)
      ..arcToPoint(
        Offset(x + radius, branchY),
        radius: Radius.circular(radius),
        clockwise: false,
      )
      ..lineTo(endX, branchY);
    canvas.drawPath(stemPath, paint);
    canvas.drawPath(branchPath, paint);
  }

  @override
  bool shouldRepaint(_TreeBranchPainter oldDelegate) =>
      oldDelegate.isLast != isLast || oldDelegate.branchY != branchY;
}

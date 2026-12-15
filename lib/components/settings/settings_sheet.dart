import 'dart:async';

import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/feedback/feedback.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../api/ffi_core.dart';
import '../../services/app_settings_service.dart';
import '../../services/user_service.dart';
import '../../theme/theme.dart';
import '../../utils/app_navigation.dart';
import 'settings_segmented_control.dart';

/// Modal bottom sheet displaying application settings and sign-out action.
class SettingsBottomSheet extends StatelessWidget {
  /// Callback invoked after the user confirms sign out.
  final VoidCallback onSignOut;

  /// Optional scroll controller provided by the parent scrollable sheet.
  final ScrollController? scrollController;

  /// Optional sheet controller enabling drag-handle resizing.
  final DraggableScrollableController? sheetController;

  /// Creates a settings bottom sheet.
  const SettingsBottomSheet({
    super.key,
    required this.onSignOut,
    this.scrollController,
    this.sheetController,
  });

  static final Listenable _adultSettingsListenable = Listenable.merge([
    AppSettingsService.displayAdultContent,
    AppSettingsService.includeAdultContentInSearch,
    AppSettingsService.displayAdultActivities,
    AppSettingsService.includeAdultContentInDiscover,
  ]);

  /// Displays the settings modal bottom sheet.
  static Future<void> show(
    BuildContext context, {
    required VoidCallback onSignOut,
  }) async {
    final initialTitleLanguage = AppSettingsService.titleLanguage.value;
    final initialStaffNameLanguage = AppSettingsService.staffNameLanguage.value;
    final initialDisplayAdultContent =
        AppSettingsService.displayAdultContent.value;
    final initialIncludeAdultInSearch =
        AppSettingsService.includeAdultContentInSearch.value;
    final initialDisplayAdultActivities =
        AppSettingsService.displayAdultActivities.value;
    var didSignOut = false;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _SettingsSheetModal(
        onSignOut: () {
          didSignOut = true;
          onSignOut();
        },
      ),
    );
    if (didSignOut) return;
    final currentTitleLanguage = AppSettingsService.titleLanguage.value;
    final currentStaffNameLanguage = AppSettingsService.staffNameLanguage.value;
    final currentDisplayAdultContent =
        AppSettingsService.displayAdultContent.value;
    final currentIncludeAdultInSearch =
        AppSettingsService.includeAdultContentInSearch.value;
    final currentDisplayAdultActivities =
        AppSettingsService.displayAdultActivities.value;
    final changedTitle = currentTitleLanguage != initialTitleLanguage
        ? currentTitleLanguage
        : null;
    final changedStaff = currentStaffNameLanguage != initialStaffNameLanguage
        ? currentStaffNameLanguage
        : null;
    final changedAdult =
        currentDisplayAdultContent != initialDisplayAdultContent
        ? currentDisplayAdultContent
        : null;
    final changedAdultSearch =
        currentIncludeAdultInSearch != initialIncludeAdultInSearch
        ? currentIncludeAdultInSearch
        : null;
    final changedAdultActivities =
        currentDisplayAdultActivities != initialDisplayAdultActivities
        ? currentDisplayAdultActivities
        : null;
    if (changedTitle != null ||
        changedStaff != null ||
        changedAdult != null ||
        changedAdultSearch != null ||
        changedAdultActivities != null) {
      unawaited(
        _syncUserOptions(
          titleLanguage: changedTitle,
          staffNameLanguage: changedStaff,
          displayAdultContent: changedAdult,
          includeAdultContentInSearch: changedAdultSearch,
          displayAdultActivities: changedAdultActivities,
        ),
      );
    }
  }

  static Future<void> _syncUserOptions({
    TitleLanguage? titleLanguage,
    StaffNameLanguage? staffNameLanguage,
    bool? displayAdultContent,
    bool? includeAdultContentInSearch,
    bool? displayAdultActivities,
  }) async {
    try {
      await UserService.updateUserOptions(
        titleLanguage: titleLanguage,
        staffNameLanguage: staffNameLanguage,
        displayAdultContent: displayAdultContent,
        includeAdultContentInSearch: includeAdultContentInSearch,
        displayAdultActivities: displayAdultActivities,
      );
    } on RateLimitException {
      AppNavigation.showRateLimitToast();
    } catch (_) {}
  }

  Future<void> _handleSignOutTap(BuildContext context) async {
    final confirmed = await showAppConfirmationDialog(
      context,
      title: 'Sign Out',
      message: 'Are you sure you want to sign out?',
      confirmLabel: 'Sign Out',
    );
    if (!confirmed || !context.mounted) return;

    Navigator.of(context).pop();
    onSignOut();
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom + 20;
    final header = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 4),
          child: Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Row(
            children: [
              Text(
                'App Settings',
                style: TextStyle(
                  color: textPrimary,
                  fontSize: fontLarge(context),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: surfaceElevated,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24.0)),
        border: Border.all(color: cardBorderColor),
      ),
      child: Column(
        children: [
          if (sheetController != null)
            BottomSheetDragHeader(
              controller: sheetController!,
              minChildSize: 0.4,
              maxChildSize: 0.92,
              child: header,
            )
          else
            header,
          const Divider(height: 1, color: cardBorderColor),
          Expanded(
            child: ListView(
              controller: scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                ValueListenableBuilder<HandednessMode>(
                  valueListenable: AppSettingsService.handedness,
                  builder: (context, handedness, _) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Button position',
                          style: TextStyle(
                            color: textPrimary,
                            fontSize: fontMedium(context),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SettingsSegmentedControl<HandednessMode>(
                          options: const [
                            (value: HandednessMode.left, label: 'Left'),
                            (value: HandednessMode.right, label: 'Right'),
                          ],
                          selectedValue: handedness,
                          onChanged: (selected) => unawaited(
                            AppSettingsService.setHandedness(selected),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),
                ValueListenableBuilder<TitleLanguage>(
                  valueListenable: AppSettingsService.titleLanguage,
                  builder: (context, titleLanguage, _) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Media Title Language',
                          style: TextStyle(
                            color: textPrimary,
                            fontSize: fontMedium(context),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SettingsSegmentedControl<TitleLanguage>(
                          options: const [
                            (value: TitleLanguage.native, label: 'Native'),
                            (value: TitleLanguage.romaji, label: 'Romaji'),
                            (value: TitleLanguage.english, label: 'English'),
                          ],
                          selectedValue: titleLanguage,
                          onChanged: (selected) => unawaited(
                            AppSettingsService.setTitleLanguage(selected),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),
                ValueListenableBuilder<StaffNameLanguage>(
                  valueListenable: AppSettingsService.staffNameLanguage,
                  builder: (context, staffNameLanguage, _) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Staff & Character Names',
                          style: TextStyle(
                            color: textPrimary,
                            fontSize: fontMedium(context),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SettingsSegmentedControl<StaffNameLanguage>(
                          options: const [
                            (value: StaffNameLanguage.native, label: 'Native'),
                            (value: StaffNameLanguage.romaji, label: 'Romaji'),
                            (
                              value: StaffNameLanguage.romajiWestern,
                              label: 'Western',
                            ),
                          ],
                          selectedValue: staffNameLanguage,
                          onChanged: (selected) => unawaited(
                            AppSettingsService.setStaffNameLanguage(selected),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),
                AnimatedBuilder(
                  animation: _adultSettingsListenable,
                  builder: (context, _) {
                    final displayAdult =
                        AppSettingsService.displayAdultContent.value;
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: cardBorderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _SettingsSwitchRow(
                            title: 'Show 18+ Content',
                            subtitle:
                                'Enable adult anime and manga across the app',
                            value: displayAdult,
                            onChanged: (value) => unawaited(
                              AppSettingsService.setDisplayAdultContent(value),
                            ),
                          ),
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
                                        title:
                                            'Include in Discover & Top Charts',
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
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, 12, 20, bottomPadding),
            child: Material(
              color: Colors.redAccent.withValues(alpha: 0.14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: Colors.redAccent.withValues(alpha: 0.35),
                ),
              ),
              child: InkWell(
                onTap: () => _handleSignOutTap(context),
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        LucideIcons.logOut,
                        color: Colors.redAccent,
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Sign Out',
                        style: TextStyle(
                          color: Colors.redAccent,
                          fontSize: fontMedium(context),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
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
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: TextStyle(
          color: textPrimary,
          fontSize: fontMedium(context),
          fontWeight: FontWeight.w600,
          height: 1.25,
        ),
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
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsSwitchRow({
    required this.title,
    required this.subtitle,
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

class _SettingsSheetModal extends StatefulWidget {
  final VoidCallback onSignOut;

  const _SettingsSheetModal({required this.onSignOut});

  @override
  State<_SettingsSheetModal> createState() => _SettingsSheetModalState();
}

class _SettingsSheetModalState extends State<_SettingsSheetModal> {
  late final DraggableScrollableController _sheetController;

  @override
  void initState() {
    super.initState();
    _sheetController = DraggableScrollableController();
  }

  @override
  void dispose() {
    _sheetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      controller: _sheetController,
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollController) => SettingsBottomSheet(
        onSignOut: widget.onSignOut,
        scrollController: scrollController,
        sheetController: _sheetController,
      ),
    );
  }
}

import 'dart:async';

import 'package:goodanime/components/feedback/feedback.dart';
import 'package:goodanime/models/common/common.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../services/update_service.dart';
import '../../theme/theme.dart';
import 'adult_content_settings_card.dart';
import 'settings_controls.dart';
import 'settings_preference_cards.dart';

/// Modal bottom sheet displaying quick application settings and sign-out action.
class SettingsBottomSheet extends StatefulWidget {
  /// Callback invoked after the user confirms sign out.
  final VoidCallback onSignOut;

  /// Callback invoked when the user opens the full settings page.
  final VoidCallback? onOpenAllSettings;

  /// Optional scroll controller provided by the parent scrollable sheet.
  final ScrollController? scrollController;

  /// Optional sheet controller enabling drag-handle resizing.
  final DraggableScrollableController? sheetController;

  /// Minimum fractional height when enclosed in a draggable sheet.
  final double? minChildSize;

  /// Maximum fractional height when enclosed in a draggable sheet.
  final double? maxChildSize;

  /// Callback invoked with the measured total height required to display all content.
  final ValueChanged<double>? onMeasuredHeight;

  /// Callback invoked before refreshing to flush pending local edits.
  final Future<bool> Function()? onSyncPendingBeforeRefresh;

  /// Callback invoked after AniList-synced settings are refreshed.
  final VoidCallback? onSettingsRefreshed;

  /// Creates a quick settings bottom sheet.
  const SettingsBottomSheet({
    super.key,
    required this.onSignOut,
    this.onOpenAllSettings,
    this.scrollController,
    this.sheetController,
    this.minChildSize,
    this.maxChildSize,
    this.onMeasuredHeight,
    this.onSyncPendingBeforeRefresh,
    this.onSettingsRefreshed,
  });

  /// Displays the quick settings modal bottom sheet.
  static Future<void> show(
    BuildContext context, {
    required VoidCallback onSignOut,
    VoidCallback? onOpenAllSettings,
  }) async {
    var syncSnapshot = AnilistSettingsSyncSnapshot.capture();
    var didSignOut = false;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: transparentColor,
      builder: (context) => _SettingsSheetModal(
        onSignOut: () {
          didSignOut = true;
          onSignOut();
        },
        onOpenAllSettings: onOpenAllSettings,
        onSyncPendingBeforeRefresh: () async {
          if (!syncSnapshot.hasChanges) return true;
          final ok = await syncSnapshot.syncIfChanged();
          if (ok) {
            syncSnapshot = AnilistSettingsSyncSnapshot.capture();
          }
          return ok;
        },
        onSettingsRefreshed: () =>
            syncSnapshot = AnilistSettingsSyncSnapshot.capture(),
      ),
    );
    if (didSignOut) return;
    unawaited(syncSnapshot.syncIfChanged());
  }

  /// Creates state for the quick settings bottom sheet.
  @override
  State<SettingsBottomSheet> createState() => _SettingsBottomSheetState();
}

class _SettingsBottomSheetState extends State<SettingsBottomSheet> {
  final GlobalKey _headerKey = GlobalKey();
  final GlobalKey _contentKey = GlobalKey();
  final GlobalKey _footerKey = GlobalKey();
  String _currentVersion = '';
  bool _isRefreshingSettings = false;
  double? _lastReportedHeight;
  bool _measurementScheduled = false;

  /// Subscribes to update notifications and loads the app version.
  @override
  void initState() {
    super.initState();
    UpdateService.availableUpdate.addListener(_handleHeaderChanged);
    unawaited(_loadCurrentVersion());
  }

  /// Resets cached height measurement when the callback changes.
  @override
  void didUpdateWidget(covariant SettingsBottomSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.onMeasuredHeight != widget.onMeasuredHeight) {
      _lastReportedHeight = null;
    }
  }

  /// Removes the update notification listener.
  @override
  void dispose() {
    UpdateService.availableUpdate.removeListener(_handleHeaderChanged);
    super.dispose();
  }

  void _handleHeaderChanged() {
    if (!mounted) return;
    _scheduleHeightMeasurement();
  }

  Future<void> _loadCurrentVersion() async {
    final version = await UpdateService.getCurrentVersion();
    if (!mounted || version.isEmpty) return;
    setState(() => _currentVersion = version);
  }

  void _scheduleHeightMeasurement() {
    if (widget.onMeasuredHeight == null || _measurementScheduled) return;
    _measurementScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measurementScheduled = false;
      if (!mounted) return;
      final headerBox =
          _headerKey.currentContext?.findRenderObject() as RenderBox?;
      final contentBox =
          _contentKey.currentContext?.findRenderObject() as RenderBox?;
      final footerBox =
          _footerKey.currentContext?.findRenderObject() as RenderBox?;
      if (headerBox == null ||
          contentBox == null ||
          footerBox == null ||
          !headerBox.hasSize ||
          !contentBox.hasSize ||
          !footerBox.hasSize) {
        return;
      }
      final totalHeight =
          headerBox.size.height +
          1.0 +
          contentBox.size.height +
          footerBox.size.height +
          2.0;
      if (totalHeight > 0 &&
          (_lastReportedHeight == null ||
              (totalHeight - _lastReportedHeight!).abs() > 0.5)) {
        _lastReportedHeight = totalHeight;
        widget.onMeasuredHeight?.call(totalHeight);
      }
    });
  }

  Future<void> _handleRefreshSettings() async {
    if (_isRefreshingSettings) return;
    setState(() => _isRefreshingSettings = true);
    if (widget.onSyncPendingBeforeRefresh != null) {
      final synced = await widget.onSyncPendingBeforeRefresh!();
      if (!mounted) return;
      if (!synced) {
        setState(() => _isRefreshingSettings = false);
        return;
      }
    }
    final refreshed = await refreshAnilistSettingsWithFeedback(
      shouldApply: () => mounted,
    );
    if (!mounted) return;
    if (refreshed) {
      widget.onSettingsRefreshed?.call();
    }
    setState(() => _isRefreshingSettings = false);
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
    widget.onSignOut();
  }

  void _handleOpenAllSettings(BuildContext context) {
    Navigator.of(context).pop();
    widget.onOpenAllSettings?.call();
  }

  /// Builds the quick settings bottom sheet.
  @override
  Widget build(BuildContext context) {
    if (widget.onMeasuredHeight != null) {
      _scheduleHeightMeasurement();
    }
    final bottomPadding = MediaQuery.of(context).padding.bottom + 20;
    final header = KeyedSubtree(
      key: _headerKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SettingsDragHandlePill(),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 12, 16),
            child: Row(
              children: [
                Expanded(
                  child: ValueListenableBuilder<ReleaseInfo?>(
                    valueListenable: UpdateService.availableUpdate,
                    builder: (context, release, _) {
                      const headerTextHeightBehavior = TextHeightBehavior(
                        applyHeightToFirstAscent: false,
                        applyHeightToLastDescent: false,
                      );
                      return Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          Text(
                            'Quick Settings',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textHeightBehavior: headerTextHeightBehavior,
                            style: TextStyle(
                              color: textPrimary,
                              fontSize: fontLarge(context),
                              fontWeight: FontWeight.bold,
                              height: 1.0,
                              leadingDistribution: TextLeadingDistribution.even,
                            ),
                          ),
                          if (_currentVersion.isNotEmpty)
                            Text(
                              '(v$_currentVersion)',
                              textHeightBehavior: headerTextHeightBehavior,
                              style: TextStyle(
                                color: textMuted,
                                fontSize: fontSmall(context),
                                fontWeight: FontWeight.w500,
                                height: 1.0,
                                leadingDistribution:
                                    TextLeadingDistribution.even,
                              ),
                            ),
                          if (release != null)
                            Material(
                              color: borderColor.withValues(alpha: 0.18),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
                                side: const BorderSide(color: borderColor),
                              ),
                              child: InkWell(
                                onTap: () => unawaited(
                                  UpdateDialog.show(context, release),
                                ),
                                borderRadius: BorderRadius.circular(999),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 4,
                                  ),
                                  child: Text(
                                    'UPDATE',
                                    textHeightBehavior:
                                        headerTextHeightBehavior,
                                    style: TextStyle(
                                      color: textPrimary,
                                      fontSize: fontMini(context),
                                      fontWeight: FontWeight.w700,
                                      height: 1.0,
                                      leadingDistribution:
                                          TextLeadingDistribution.even,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  tooltip: 'Refresh settings from AniList',
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  icon: _isRefreshingSettings
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: borderColor,
                          ),
                        )
                      : Icon(
                          LucideIcons.refreshCw,
                          size: scaledIconSize(context, 18),
                          color: textSecondary,
                        ),
                  onPressed: _isRefreshingSettings
                      ? null
                      : () => unawaited(_handleRefreshSettings()),
                ),
                const SizedBox(width: 4),
                Material(
                  color: transparentColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: const BorderSide(color: cardBorderColor),
                  ),
                  child: InkWell(
                    onTap: () => _handleOpenAllSettings(context),
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'All Settings',
                            textHeightBehavior: const TextHeightBehavior(
                              applyHeightToFirstAscent: false,
                              applyHeightToLastDescent: false,
                            ),
                            style: TextStyle(
                              color: textPrimary,
                              fontSize: fontMedium(context),
                              fontWeight: FontWeight.w600,
                              height: 1.0,
                              leadingDistribution: TextLeadingDistribution.even,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            LucideIcons.chevronRight,
                            size: 16,
                            color: textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return SettingsSheetFrame(
      header: header,
      sheetController: widget.sheetController,
      minChildSize: widget.minChildSize ?? 0.25,
      maxChildSize: widget.maxChildSize ?? 1.0,
      body: SingleChildScrollView(
        controller: widget.scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          key: _contentKey,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: AbsorbPointer(
            absorbing: _isRefreshingSettings,
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ButtonPositionSettingsCard(),
                SizedBox(height: 12),
                TitleLanguageSettingsCard(),
                SizedBox(height: 12),
                StaffNameLanguageSettingsCard(),
                SizedBox(height: 12),
                AdultContentSettingsCard(showSubOptions: false),
              ],
            ),
          ),
        ),
      ),
      footer: KeyedSubtree(
        key: _footerKey,
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 12, 20, bottomPadding),
          child: SettingsSignOutButton(onTap: () => _handleSignOutTap(context)),
        ),
      ),
    );
  }
}

class _SettingsSheetModal extends StatefulWidget {
  final VoidCallback onSignOut;
  final VoidCallback? onOpenAllSettings;
  final Future<bool> Function()? onSyncPendingBeforeRefresh;
  final VoidCallback? onSettingsRefreshed;

  const _SettingsSheetModal({
    required this.onSignOut,
    this.onOpenAllSettings,
    this.onSyncPendingBeforeRefresh,
    this.onSettingsRefreshed,
  });

  /// Creates state for the settings modal sheet wrapper.
  @override
  State<_SettingsSheetModal> createState() => _SettingsSheetModalState();
}

class _SettingsSheetModalState extends State<_SettingsSheetModal> {
  static const double _fallbackInitialSize = 0.65;

  final double _minChildSize = 0.25;
  final double _maxChildSize = 1.0;

  late final DraggableScrollableController _sheetController;
  double? _measuredHeight;
  double _availableHeight = 0;
  double? _lastAutoSize;
  bool _userDragged = false;
  bool _applyScheduled = false;

  /// Initializes the draggable sheet controller and listener.
  @override
  void initState() {
    super.initState();
    _sheetController = DraggableScrollableController()
      ..addListener(_handleSheetSizeChanged);
  }

  /// Removes the sheet size listener and disposes the controller.
  @override
  void dispose() {
    _sheetController.removeListener(_handleSheetSizeChanged);
    _sheetController.dispose();
    super.dispose();
  }

  void _handleSheetSizeChanged() {
    if (!_sheetController.isAttached || _lastAutoSize == null) return;
    if ((_sheetController.size - _lastAutoSize!).abs() > 0.005) {
      _userDragged = true;
    }
  }

  void _handleMeasuredHeight(double height) {
    _measuredHeight = height;
    _applyFittedSize();
  }

  void _applyFittedSize() {
    if (_userDragged ||
        _measuredHeight == null ||
        _availableHeight <= 0 ||
        !_sheetController.isAttached) {
      return;
    }
    final targetSize = (_measuredHeight! / _availableHeight).clamp(
      _minChildSize,
      _maxChildSize,
    );
    _lastAutoSize = targetSize;
    if ((_sheetController.size - targetSize).abs() > 0.002) {
      _sheetController.jumpTo(targetSize);
    }
  }

  /// Builds the draggable quick settings modal wrapper.
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final nextAvailable = constraints.maxHeight;
        if ((nextAvailable - _availableHeight).abs() > 0.5) {
          _availableHeight = nextAvailable;
          if (!_userDragged && !_applyScheduled) {
            _applyScheduled = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _applyScheduled = false;
              if (!mounted) return;
              _applyFittedSize();
            });
          }
        }
        return DraggableScrollableSheet(
          controller: _sheetController,
          initialChildSize: _fallbackInitialSize,
          minChildSize: _minChildSize,
          maxChildSize: _maxChildSize,
          expand: false,
          builder: (context, scrollController) => SettingsBottomSheet(
            onSignOut: widget.onSignOut,
            onOpenAllSettings: widget.onOpenAllSettings,
            scrollController: scrollController,
            sheetController: _sheetController,
            minChildSize: _minChildSize,
            maxChildSize: _maxChildSize,
            onMeasuredHeight: _handleMeasuredHeight,
            onSyncPendingBeforeRefresh: widget.onSyncPendingBeforeRefresh,
            onSettingsRefreshed: widget.onSettingsRefreshed,
          ),
        );
      },
    );
  }
}

import 'dart:async';
import 'dart:io';

import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/components/settings/settings.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../../../services/diagnostics/diagnostics.dart';
import '../../../services/floating_notification_service.dart';
import '../../../theme/theme.dart';
import '../../../utils/app_navigation.dart';
import 'settings_ui_widgets.dart';

/// Bottom sheet displaying diagnostics log bounds and exporting filtered logs.
class ExportLogsSheet extends StatefulWidget {
  /// Minimum selectable export lookback window in hours.
  static const int minHours = 1;

  /// Maximum selectable export lookback window in hours.
  static const int maxHours = 24;

  /// Quick preset hour options displayed as pills below the slider.
  static const List<int> quickPresetHours = <int>[1, 3, 6, 12, 24];

  /// Optional test override for the staging temporary directory.
  @visibleForTesting
  static Future<Directory> Function()? tempDirectoryProviderOverride;

  /// Creates the diagnostics export sheet.
  const ExportLogsSheet({super.key});

  /// Displays the export logs modal bottom sheet.
  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: transparentColor,
      builder: (_) => const ExportLogsSheet(),
    );
  }

  /// Clears test overrides.
  @visibleForTesting
  static void resetForTesting() {
    tempDirectoryProviderOverride = null;
  }

  /// Creates mutable state for [ExportLogsSheet].
  @override
  State<ExportLogsSheet> createState() => _ExportLogsSheetState();
}

class _ExportLogsSheetState extends State<ExportLogsSheet> {
  static final DateFormat _rangeFormat = DateFormat('MMM d, HH:mm');

  LogBounds? _bounds;
  bool _isLoading = true;
  bool _isExporting = false;
  int _selectedHours = ExportLogsSheet.minHours;

  @override
  void initState() {
    super.initState();
    unawaited(_loadBounds());
  }

  Future<void> _loadBounds() async {
    final bounds = await LogService.getLogBounds();
    if (!mounted) return;
    setState(() {
      _bounds = bounds;
      _isLoading = false;
    });
  }

  Future<void> _handleExport() async {
    final bounds = _bounds;
    if (_isExporting || bounds == null || bounds.isEmpty) return;

    setState(() => _isExporting = true);

    File? tempFile;
    IOSink? sink;
    try {
      final nowUtc = LogService.nowUtc();
      final since = nowUtc.subtract(Duration(hours: _selectedHours));
      final fileName = _exportFileName(nowUtc);
      final tempDir =
          await (ExportLogsSheet.tempDirectoryProviderOverride ??
              getTemporaryDirectory)();
      tempFile = File('${tempDir.path}${Platform.pathSeparator}$fileName');
      sink = tempFile.openWrite();

      final written = await LogService.exportRange(since: since, target: sink);
      await sink.flush();
      await sink.close();
      sink = null;

      if (written == 0) {
        DiagnosticsContext.recordAction(
          'export_logs',
          data: {'hours': _selectedHours, 'outcome': 'empty', 'entryCount': 0},
        );
        if (mounted) {
          setState(() => _isExporting = false);
        }
        AppNavigation.showToast('No logs found in the selected time range');
        return;
      }

      final result = await DiagnosticsExportPlatform.saveToDownloads(
        sourcePath: tempFile.path,
        fileName: fileName,
      );
      DiagnosticsContext.recordAction(
        'export_logs',
        data: {
          'hours': _selectedHours,
          'outcome': 'saved',
          'entryCount': written,
        },
      );
      if (mounted) {
        Navigator.of(context).pop();
      }
      AppNavigation.showToast(
        'Saved logs to ${result.location}',
        tone: FloatingToastTone.success,
      );
    } catch (err, stack) {
      LogService.log(
        level: LogLevel.error,
        category: LogCategory.error,
        event: 'export_logs_failed',
        error: err.toString(),
        data: {'hours': _selectedHours, 'stack': stack.toString()},
      );
      DiagnosticsContext.recordAction(
        'export_logs',
        data: {'hours': _selectedHours, 'outcome': 'failed'},
      );
      if (mounted) {
        setState(() => _isExporting = false);
      }
      AppNavigation.showToast(
        'Failed to export logs',
        tone: FloatingToastTone.error,
      );
    } finally {
      try {
        await sink?.close();
      } catch (_) {}
      try {
        if (tempFile != null && await tempFile.exists()) {
          await tempFile.delete();
        }
      } catch (_) {}
    }
  }

  String _exportFileName(DateTime utc) {
    final y = utc.year.toString().padLeft(4, '0');
    final m = utc.month.toString().padLeft(2, '0');
    final d = utc.day.toString().padLeft(2, '0');
    final hh = utc.hour.toString().padLeft(2, '0');
    final mm = utc.minute.toString().padLeft(2, '0');
    final ss = utc.second.toString().padLeft(2, '0');
    return 'goodanime_logs_$y$m${d}_$hh$mm${ss}Z.jsonl';
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  Widget _buildBoundsSummary(BuildContext context, LogBounds bounds) {
    if (bounds.isEmpty) {
      return SettingsCard(
        child: Text(
          'No diagnostics logs recorded yet.',
          style: TextStyle(color: textMuted, fontSize: fontMedium(context)),
        ),
      );
    }

    final oldest = bounds.oldest?.toLocal();
    final newest = bounds.newest?.toLocal();
    final rangeText = oldest != null && newest != null
        ? '${_rangeFormat.format(oldest)} - ${_rangeFormat.format(newest)}'
        : '-';
    final countText = bounds.entryCount == 1
        ? '1 entry'
        : '${bounds.entryCount} entries';

    return SettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Available range',
                style: TextStyle(
                  color: textSecondary,
                  fontSize: fontMedium(context),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  rangeText,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: fontMedium(context),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  countText,
                  style: TextStyle(
                    color: textMuted,
                    fontSize: fontSmall(context),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Text(
                _formatBytes(bounds.totalBytes),
                style: TextStyle(
                  color: textMuted,
                  fontSize: fontSmall(context),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatHours(int hours) => hours == 1 ? '1 hour' : '$hours hours';

  Widget _buildQuickPresetPill(BuildContext context, int hours) {
    final isSelected = _selectedHours == hours;
    return Material(
      color: isSelected ? borderColor.withValues(alpha: 0.18) : bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: isSelected ? borderColor : cardBorderColor),
      ),
      child: InkWell(
        onTap: _isExporting
            ? null
            : () => setState(() => _selectedHours = hours),
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Text(
            _formatHours(hours),
            style: TextStyle(
              color: isSelected ? textPrimary : textSecondary,
              fontSize: fontSmall(context),
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimeRangeCard(BuildContext context) {
    return SettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Last ${_formatHours(_selectedHours)}',
            style: TextStyle(
              color: textPrimary,
              fontSize: fontMedium(context),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: borderColor,
              inactiveTrackColor: cardBorderColor,
              trackHeight: 2.0,
              thumbColor: borderColor,
              overlayColor: transparentColor,
              overlayShape: SliderComponentShape.noOverlay,
              tickMarkShape: SliderTickMarkShape.noTickMark,
              thumbShape: const CustomSliderThumbShape(),
            ),
            child: Slider(
              min: ExportLogsSheet.minHours.toDouble(),
              max: ExportLogsSheet.maxHours.toDouble(),
              divisions: ExportLogsSheet.maxHours - ExportLogsSheet.minHours,
              value: _selectedHours.toDouble(),
              onChanged: _isExporting
                  ? null
                  : (v) => setState(
                      () => _selectedHours = v.round().clamp(
                        ExportLogsSheet.minHours,
                        ExportLogsSheet.maxHours,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                _formatHours(ExportLogsSheet.minHours),
                style: TextStyle(
                  color: textMuted,
                  fontSize: fontSmall(context),
                ),
              ),
              const Spacer(),
              Text(
                _formatHours(ExportLogsSheet.maxHours),
                style: TextStyle(
                  color: textMuted,
                  fontSize: fontSmall(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final hours in ExportLogsSheet.quickPresetHours)
                _buildQuickPresetPill(context, hours),
            ],
          ),
        ],
      ),
    );
  }

  /// Builds the export logs modal bottom sheet.
  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom + 20;
    final bounds = _bounds;
    final canExport =
        !_isLoading && !_isExporting && bounds != null && !bounds.isEmpty;

    return SettingsModalSheetShell(
      title: 'Export Logs',
      subtitle: 'Save recent diagnostics to Downloads',
      initialChildSize: 0.72,
      minChildSize: 0.5,
      maxChildSize: 0.88,
      bodyBuilder: (context, scrollController) {
        return AnimatedSwitcher(
          duration: kAnimFast,
          switchInCurve: kCurveEnter,
          switchOutCurve: kCurveExit,
          child: (_isLoading || bounds == null)
              ? const Center(
                  key: ValueKey('loading'),
                  child: CircularProgressIndicator(color: borderColor),
                )
              : ListView(
                  key: const ValueKey('content'),
                  controller: scrollController,
                  padding: EdgeInsets.fromLTRB(
                    kPageHorizontalPadding,
                    16,
                    kPageHorizontalPadding,
                    bottomPadding,
                  ),
                  children: [
                    _buildBoundsSummary(context, bounds),
                    const SizedBox(height: 16),
                    const SettingsSectionHeader(title: 'Time range'),
                    _buildTimeRangeCard(context),
                    const SizedBox(height: 20),
                    Material(
                      color: canExport
                          ? borderColor
                          : cardBorderColor.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        onTap: canExport
                            ? () => unawaited(_handleExport())
                            : null,
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                LucideIcons.download,
                                size: 18,
                                color: canExport ? textPrimary : textMuted,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  _isExporting
                                      ? 'Exporting...'
                                      : 'Export to Downloads',
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: canExport ? textPrimary : textMuted,
                                    fontSize: fontMedium(context),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

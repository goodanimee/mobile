import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Metadata describing a diagnostics export saved to device storage.
class DiagnosticsExportResult {
  /// Saved file name.
  final String displayName;

  /// Human-readable saved file location.
  final String location;

  /// Creates a [DiagnosticsExportResult].
  const DiagnosticsExportResult({
    required this.displayName,
    required this.location,
  });
}

/// Platform channel bridge for saving exported diagnostics logs to Downloads.
class DiagnosticsExportPlatform {
  DiagnosticsExportPlatform._();

  static const MethodChannel _channel = MethodChannel(
    'dev.thedrone7.goodanime/diagnostics_export',
  );

  /// Optional test override replacing the native Downloads export call.
  @visibleForTesting
  static Future<DiagnosticsExportResult> Function({
    required String sourcePath,
    required String fileName,
  })?
  saveToDownloadsOverride;

  /// Copies the staged log file at [sourcePath] into Downloads as [fileName].
  static Future<DiagnosticsExportResult> saveToDownloads({
    required String sourcePath,
    required String fileName,
  }) async {
    final override = saveToDownloadsOverride;
    if (override != null) {
      return override(sourcePath: sourcePath, fileName: fileName);
    }

    try {
      final raw = await _channel.invokeMethod<Map<dynamic, dynamic>>(
        'saveToDownloads',
        {'sourcePath': sourcePath, 'fileName': fileName},
      );
      if (raw == null || raw['saved'] != true) {
        throw Exception('Diagnostics export failed');
      }
      final displayName = raw['displayName'];
      final location = raw['location'];
      if (displayName is! String || location is! String) {
        throw Exception('Diagnostics export returned invalid metadata');
      }
      return DiagnosticsExportResult(
        displayName: displayName,
        location: location,
      );
    } on MissingPluginException catch (error) {
      throw Exception('Diagnostics export unavailable: ${error.message}');
    } on PlatformException catch (error) {
      throw Exception(
        'Diagnostics export failed: ${error.message ?? error.code}',
      );
    } on FlutterError catch (error) {
      throw Exception('Diagnostics export failed: ${error.message}');
    }
  }

  /// Clears test overrides.
  @visibleForTesting
  static void resetForTesting() {
    saveToDownloadsOverride = null;
  }
}

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'diagnostics_navigator_observer.dart';
import 'log_entry.dart';
import 'log_sanitizer.dart';

/// Silent rotating JSON Lines disk logger for diagnostic events.
class LogService {
  static const String _dirName = 'diagnostics_logs';

  /// Default maximum size in bytes for a single hourly segment file.
  static const int maxSegmentBytes = 5 * 1024 * 1024;

  /// Default maximum total size in bytes across all segment files.
  static const int maxTotalBytes = 20 * 1024 * 1024;

  /// Rolling retention window applied when pruning expired log entries.
  static const Duration retentionWindow = Duration(hours: 24);

  /// Minimum interval between unforced retention prune passes.
  static const Duration pruneThrottle = Duration(minutes: 5);

  /// Maximum number of queued asynchronous log writes retained in memory.
  static const int maxPendingWrites = 500;

  static const int _totalPruneWriteInterval = 50;
  static const int _totalPruneByteInterval = 64 * 1024;

  static final RegExp _segmentNamePattern = RegExp(
    r'^(?:(fg|bg|native)_)?(\d{4})(\d{2})(\d{2})_(\d{2})\.jsonl$',
  );

  static const Utf8Decoder _utf8Decoder = Utf8Decoder(allowMalformed: true);

  static LogSource _defaultSource = LogSource.foreground;
  static Directory? _resolvedDir;
  static Future<void> _writeChain = Future<void>.value();
  static DateTime? _lastPrunedAt;
  static String? _lastSegmentName;
  static int _writesSincePrune = 0;
  static int _bytesSincePrune = 0;
  static int _pendingWrites = 0;
  static int _droppedPendingCount = 0;
  static final Set<String> _cappedSegments = <String>{};

  /// Optional provider returning metadata prepended to non-empty exports.
  static Future<Map<String, dynamic>> Function()? contextProvider;

  /// Overrides the base documents directory provider for tests.
  @visibleForTesting
  static Future<Directory> Function()? directoryProviderOverride;

  /// Clock source used to timestamp log entries.
  @visibleForTesting
  static DateTime Function() clock = DateTime.now;

  /// Overrides [maxSegmentBytes] for tests.
  @visibleForTesting
  static int? maxSegmentBytesOverride;

  /// Overrides [maxTotalBytes] for tests.
  @visibleForTesting
  static int? maxTotalBytesOverride;

  LogService._();

  /// Default [LogSource] applied when omitted in [log].
  static LogSource get defaultSource => _defaultSource;

  /// Returns the current UTC timestamp from [clock].
  static DateTime nowUtc() => clock().toUtc();

  /// Initializes the default log source, directory, and retention pruning.
  static Future<void> init({LogSource source = LogSource.foreground}) {
    _defaultSource = source;
    return _enqueue(() async {
      final dir = await _resolveLogDir();
      if (dir != null && !await dir.exists()) {
        await dir.create(recursive: true);
      }
      await _pruneExpiredLocked(force: true);
    });
  }

  /// Enqueues a structured diagnostic entry for asynchronous disk append.
  static void log({
    required LogLevel level,
    required LogCategory category,
    required String event,
    LogSource? source,
    String? screen,
    List<String>? breadcrumbs,
    int? durationMs,
    Map<String, dynamic>? data,
    String? error,
  }) {
    try {
      if (_pendingWrites >= maxPendingWrites) {
        _droppedPendingCount++;
        return;
      }

      final effectiveSource = source ?? _defaultSource;
      final entry = _buildEntry(
        level: level,
        category: category,
        event: event,
        source: effectiveSource,
        screen: screen,
        breadcrumbs: breadcrumbs,
        durationMs: durationMs,
        data: data,
        error: error,
      );
      final encoded = entry.toJsonLine();
      _pendingWrites++;
      unawaited(
        _enqueue(() async {
          try {
            await _appendLine(entry.timestamp, effectiveSource, encoded);
          } finally {
            if (_pendingWrites > 0) {
              _pendingWrites--;
            }
          }
        }),
      );
    } catch (_) {}
  }

  /// Appends a structured diagnostic entry synchronously for fatal crashes.
  static void logSync({
    required LogLevel level,
    required LogCategory category,
    required String event,
    LogSource? source,
    String? screen,
    List<String>? breadcrumbs,
    int? durationMs,
    Map<String, dynamic>? data,
    String? error,
  }) {
    try {
      final dir = _resolvedDir;
      if (dir == null) return;
      if (!dir.existsSync()) {
        dir.createSync(recursive: true);
      }

      final effectiveSource = source ?? _defaultSource;
      final entry = _buildEntry(
        level: level,
        category: category,
        event: event,
        source: effectiveSource,
        screen: screen,
        breadcrumbs: breadcrumbs,
        durationMs: durationMs,
        data: data,
        error: error,
      );
      final segmentName = _segmentFileName(entry.timestamp, effectiveSource);
      final file = File('${dir.path}${Platform.pathSeparator}$segmentName');
      final payloadBytes = utf8.encode('${entry.toJsonLine()}\n');
      final segmentCap = _effectiveMaxSegmentBytes;

      if (file.existsSync()) {
        final currentLength = file.lengthSync();
        if (currentLength >= segmentCap ||
            (currentLength > 0 &&
                currentLength + payloadBytes.length > segmentCap)) {
          if (_cappedSegments.add(segmentName)) {
            final sentinel = LogEntry(
              timestamp: entry.timestamp,
              level: LogLevel.warn,
              category: LogCategory.lifecycle,
              source: effectiveSource,
              event: 'segment_cap_reached',
              data: {'segment': segmentName, 'maxBytes': segmentCap},
            );
            file.writeAsBytesSync(
              utf8.encode('${sentinel.toJsonLine()}\n'),
              mode: FileMode.append,
              flush: true,
            );
          }
          return;
        }
      }

      file.writeAsBytesSync(payloadBytes, mode: FileMode.append, flush: true);
    } catch (_) {}
  }

  /// Prunes entries older than [retentionWindow], throttled unless [force] is true.
  static Future<void> pruneExpired({bool force = false}) =>
      _enqueue(() => _pruneExpiredLocked(force: force));

  /// Waits for all queued log writes to finish.
  static Future<void> flush() async {
    try {
      await _writeChain;
    } catch (_) {}
  }

  /// Scans persisted segment files and returns timestamp, count, and size bounds.
  static Future<LogBounds> getLogBounds() {
    return _enqueueResult<LogBounds>(() async {
      await _pruneExpiredLocked(force: true);
      try {
        final dir = await _resolveLogDir();
        if (dir == null || !await dir.exists()) {
          return const LogBounds(entryCount: 0, totalBytes: 0);
        }

        final segments = await _listSortedSegments(dir);
        if (segments.isEmpty) {
          return const LogBounds(entryCount: 0, totalBytes: 0);
        }

        DateTime? oldest;
        DateTime? newest;
        var entryCount = 0;
        var totalBytes = 0;

        for (final file in segments) {
          try {
            totalBytes += await file.length();
            final lines = file
                .openRead()
                .transform(_utf8Decoder)
                .transform(const LineSplitter());
            await for (final line in lines) {
              final entry = LogEntry.tryParse(line);
              if (entry == null) continue;
              entryCount++;
              if (oldest == null || entry.timestamp.isBefore(oldest)) {
                oldest = entry.timestamp;
              }
              if (newest == null || entry.timestamp.isAfter(newest)) {
                newest = entry.timestamp;
              }
            }
          } catch (_) {}
        }

        return LogBounds(
          oldest: oldest,
          newest: newest,
          entryCount: entryCount,
          totalBytes: totalBytes,
        );
      } catch (_) {
        return const LogBounds(entryCount: 0, totalBytes: 0);
      }
    });
  }

  /// Streams JSONL entries with timestamp on or after [since] to [target].
  static Future<int> exportRange({
    required DateTime since,
    required IOSink target,
  }) {
    return _enqueueResult<int>(() async {
      await _pruneExpiredLocked(force: true);
      final sinceUtc = since.toUtc();
      var written = 0;

      try {
        final dir = await _resolveLogDir();
        if (dir == null || !await dir.exists()) {
          return 0;
        }

        final segments = await _listSortedSegments(dir);
        for (final file in segments) {
          final segmentStart = _parseSegmentStartUtc(file);
          if (segmentStart != null) {
            final segmentEnd = segmentStart.add(const Duration(hours: 1));
            if (!segmentEnd.isAfter(sinceUtc)) {
              continue;
            }
          }

          try {
            final lines = file
                .openRead()
                .transform(_utf8Decoder)
                .transform(const LineSplitter());
            await for (final line in lines) {
              final entry = LogEntry.tryParse(line);
              if (entry == null || entry.timestamp.isBefore(sinceUtc)) {
                continue;
              }
              if (written == 0) {
                await _writeExportContextHeader(target);
              }
              target.writeln(line);
              written++;
            }
          } catch (_) {}
        }
      } catch (_) {}

      return written;
    });
  }

  /// Resets internal state and test overrides.
  @visibleForTesting
  static void resetForTesting() {
    _defaultSource = LogSource.foreground;
    _resolvedDir = null;
    _writeChain = Future<void>.value();
    _lastPrunedAt = null;
    _lastSegmentName = null;
    _writesSincePrune = 0;
    _bytesSincePrune = 0;
    _pendingWrites = 0;
    _droppedPendingCount = 0;
    _cappedSegments.clear();
    contextProvider = null;
    directoryProviderOverride = null;
    clock = DateTime.now;
    maxSegmentBytesOverride = null;
    maxTotalBytesOverride = null;
  }

  static LogEntry _buildEntry({
    required LogLevel level,
    required LogCategory category,
    required String event,
    required LogSource source,
    String? screen,
    List<String>? breadcrumbs,
    int? durationMs,
    Map<String, dynamic>? data,
    String? error,
  }) {
    final timestamp = clock().toUtc();
    final resolvedScreen = screen ?? DiagnosticsContext.currentScreen;
    final attachBreadcrumbs = level == LogLevel.warn || level == LogLevel.error;
    final resolvedBreadcrumbs =
        breadcrumbs ?? (attachBreadcrumbs ? _defaultBreadcrumbs() : null);
    return LogEntry(
      timestamp: timestamp,
      level: level,
      category: category,
      source: source,
      event: LogSanitizer.sanitizeString(event),
      screen: resolvedScreen == null
          ? null
          : LogSanitizer.sanitizeString(resolvedScreen),
      breadcrumbs: LogSanitizer.sanitizeStringList(resolvedBreadcrumbs),
      durationMs: durationMs,
      data: LogSanitizer.sanitizeMap(data),
      error: error == null
          ? null
          : LogSanitizer.sanitizeString(
              error,
              maxLength: LogSanitizer.maxErrorLength,
            ),
    );
  }

  static Future<void> _writeExportContextHeader(IOSink target) async {
    final provider = contextProvider;
    if (provider == null) return;
    try {
      final rawContext = await provider();
      if (rawContext.isEmpty) return;
      final entry = LogEntry(
        timestamp: clock().toUtc(),
        level: LogLevel.info,
        category: LogCategory.lifecycle,
        source: _defaultSource,
        event: 'export_context',
        data: LogSanitizer.sanitizeMap(rawContext),
      );
      target.writeln(entry.toJsonLine());
    } catch (_) {}
  }

  static Future<T> _enqueueResult<T>(Future<T> Function() work) {
    final completer = Completer<T>();
    Zone.root.run(() {
      final next = _writeChain.then((_) async {
        try {
          completer.complete(await work());
        } catch (error, stackTrace) {
          completer.completeError(error, stackTrace);
        }
      });
      _writeChain = next.catchError((Object _) {});
    });
    return completer.future;
  }

  static Future<void> _enqueue(Future<void> Function() work) =>
      _enqueueResult(() async {
        try {
          await work();
        } catch (_) {}
      });

  static List<String>? _defaultBreadcrumbs() {
    final crumbs = DiagnosticsContext.recentBreadcrumbs;
    return crumbs.isEmpty ? null : crumbs;
  }

  static int get _effectiveMaxSegmentBytes =>
      maxSegmentBytesOverride ?? maxSegmentBytes;

  static int get _effectiveMaxTotalBytes =>
      maxTotalBytesOverride ?? maxTotalBytes;

  static Future<void> _appendLine(
    DateTime utcTimestamp,
    LogSource source,
    String line,
  ) async {
    try {
      final dir = await _resolveLogDir();
      if (dir == null) return;
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }

      final segmentName = _segmentFileName(utcTimestamp, source);
      final file = File('${dir.path}${Platform.pathSeparator}$segmentName');
      final payloadBytes = utf8.encode('$line\n');
      final segmentCap = _effectiveMaxSegmentBytes;

      if (await file.exists()) {
        final currentLength = await file.length();
        if (currentLength >= segmentCap ||
            (currentLength > 0 &&
                currentLength + payloadBytes.length > segmentCap)) {
          if (_cappedSegments.add(segmentName)) {
            final sentinel = LogEntry(
              timestamp: utcTimestamp,
              level: LogLevel.warn,
              category: LogCategory.lifecycle,
              source: source,
              event: 'segment_cap_reached',
              data: {'segment': segmentName, 'maxBytes': segmentCap},
            );
            await file.writeAsBytes(
              utf8.encode('${sentinel.toJsonLine()}\n'),
              mode: FileMode.append,
              flush: true,
            );
          }
          return;
        }
      }

      if (_droppedPendingCount > 0 && _pendingWrites < maxPendingWrites) {
        final dropped = _droppedPendingCount;
        _droppedPendingCount = 0;
        final droppedEntry = LogEntry(
          timestamp: utcTimestamp,
          level: LogLevel.warn,
          category: LogCategory.lifecycle,
          source: source,
          event: 'logs_dropped',
          data: {'dropped': dropped},
        );
        await file.writeAsBytes(
          utf8.encode('${droppedEntry.toJsonLine()}\n'),
          mode: FileMode.append,
          flush: true,
        );
      }

      await file.writeAsBytes(payloadBytes, mode: FileMode.append, flush: true);

      final rolledOver = _lastSegmentName != segmentName;
      _lastSegmentName = segmentName;
      _writesSincePrune++;
      _bytesSincePrune += payloadBytes.length;

      if (rolledOver ||
          _writesSincePrune >= _totalPruneWriteInterval ||
          _bytesSincePrune >= _totalPruneByteInterval) {
        _writesSincePrune = 0;
        _bytesSincePrune = 0;
        await _pruneTotalSize(dir, _effectiveMaxTotalBytes);
      }
    } catch (_) {}
  }

  static Future<void> _pruneExpiredLocked({required bool force}) async {
    try {
      final nowUtc = clock().toUtc();
      if (!force && _lastPrunedAt != null) {
        final elapsed = nowUtc.difference(_lastPrunedAt!);
        if (!elapsed.isNegative && elapsed < pruneThrottle) {
          return;
        }
      }

      final dir = await _resolveLogDir();
      if (dir == null || !await dir.exists()) {
        _lastPrunedAt = nowUtc;
        return;
      }

      final cutoff = nowUtc.subtract(retentionWindow);
      final segments = await _listSortedSegments(dir);

      for (final file in segments) {
        final segmentStart = _parseSegmentStartUtc(file);
        if (segmentStart == null) continue;
        final segmentEnd = segmentStart.add(const Duration(hours: 1));
        if (!segmentEnd.isAfter(cutoff)) {
          try {
            await file.delete();
            _cappedSegments.remove(_fileName(file));
          } catch (_) {}
        } else if (segmentStart.isBefore(cutoff)) {
          await _trimSegmentBeforeCutoff(file, cutoff);
        }
      }

      _lastPrunedAt = nowUtc;
    } catch (_) {}
  }

  static Future<void> _trimSegmentBeforeCutoff(
    File file,
    DateTime cutoff,
  ) async {
    File? tempFile;
    IOSink? sink;
    try {
      var keptCount = 0;
      tempFile = File(
        '${file.path}.$pid.${DateTime.now().microsecondsSinceEpoch}.tmp',
      );
      sink = tempFile.openWrite();

      final lines = file
          .openRead()
          .transform(_utf8Decoder)
          .transform(const LineSplitter());
      await for (final line in lines) {
        final entry = LogEntry.tryParse(line);
        if (entry == null || entry.timestamp.isBefore(cutoff)) {
          continue;
        }
        sink.writeln(line);
        keptCount++;
      }

      await sink.flush();
      await sink.close();
      sink = null;

      if (keptCount == 0) {
        await tempFile.delete();
        await file.delete();
        _cappedSegments.remove(_fileName(file));
      } else {
        await tempFile.rename(file.path);
      }
    } catch (_) {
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

  static Future<void> _pruneTotalSize(Directory dir, int maxTotal) async {
    try {
      final segments = await _listSortedSegments(dir);
      if (segments.length <= 1) return;

      final sizes = <int>[];
      var totalBytes = 0;
      for (final file in segments) {
        final length = await file.length();
        sizes.add(length);
        totalBytes += length;
      }

      for (var i = 0; i < segments.length && totalBytes > maxTotal; i++) {
        final file = segments[i];
        final name = _fileName(file);
        if (_lastSegmentName != null && name == _lastSegmentName) {
          continue;
        }
        try {
          await file.delete();
          totalBytes -= sizes[i];
          _cappedSegments.remove(name);
        } catch (_) {}
      }
    } catch (_) {}
  }

  static Future<Directory?> _resolveLogDir() async {
    try {
      final override = directoryProviderOverride;
      if (override != null) {
        final base = await override();
        return _resolvedDir = Directory(
          '${base.path}${Platform.pathSeparator}$_dirName',
        );
      }
      if (_resolvedDir != null) return _resolvedDir;
      final base = await getApplicationDocumentsDirectory();
      return _resolvedDir = Directory(
        '${base.path}${Platform.pathSeparator}$_dirName',
      );
    } catch (_) {
      return null;
    }
  }

  static Future<List<File>> _listSortedSegments(Directory dir) async {
    final files = <File>[];
    await for (final entity in dir.list(followLinks: false)) {
      if (entity is File && _segmentNamePattern.hasMatch(_fileName(entity))) {
        files.add(entity);
      }
    }
    files.sort((a, b) {
      final startA = _parseSegmentStartUtc(a);
      final startB = _parseSegmentStartUtc(b);
      if (startA != null && startB != null) {
        final cmp = startA.compareTo(startB);
        if (cmp != 0) return cmp;
      }
      return _fileName(a).compareTo(_fileName(b));
    });
    return files;
  }

  static String _sourcePrefix(LogSource source) {
    switch (source) {
      case LogSource.foreground:
        return 'fg';
      case LogSource.background:
        return 'bg';
      case LogSource.native:
        return 'native';
    }
  }

  static String _segmentFileName(DateTime utc, LogSource source) {
    final y = utc.year.toString().padLeft(4, '0');
    final m = utc.month.toString().padLeft(2, '0');
    final d = utc.day.toString().padLeft(2, '0');
    final h = utc.hour.toString().padLeft(2, '0');
    return '${_sourcePrefix(source)}_$y$m${d}_$h.jsonl';
  }

  static String _fileName(File file) {
    final segments = file.uri.pathSegments;
    return segments.isEmpty ? '' : segments.last;
  }

  static DateTime? _parseSegmentStartUtc(File file) {
    final match = _segmentNamePattern.firstMatch(_fileName(file));
    if (match == null) return null;
    return DateTime.utc(
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
      int.parse(match.group(4)!),
      int.parse(match.group(5)!),
    );
  }
}

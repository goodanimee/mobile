import 'dart:convert';

/// Severity level for a diagnostic log entry.
enum LogLevel {
  /// Verbose diagnostic detail.
  debug,

  /// Informational lifecycle or user event.
  info,

  /// Recoverable unexpected condition.
  warn,

  /// Failure or unhandled exception.
  error,
}

/// Functional category for a diagnostic log entry.
enum LogCategory {
  /// App lifecycle transitions.
  lifecycle,

  /// Navigation route changes.
  route,

  /// User-initiated actions.
  action,

  /// Backend or network requests.
  api,

  /// Error and crash records.
  error,
}

/// Execution context that emitted a diagnostic log entry.
enum LogSource {
  /// Main Flutter UI isolate.
  foreground,

  /// Background worker or task isolate.
  background,

  /// Native platform layer.
  native,
}

/// Immutable structured diagnostic log record.
class LogEntry {
  /// UTC timestamp when the entry was recorded.
  final DateTime timestamp;

  /// Severity level of the entry.
  final LogLevel level;

  /// Category of the entry.
  final LogCategory category;

  /// Execution context that produced the entry.
  final LogSource source;

  /// Short event name.
  final String event;

  /// Active screen name, if known.
  final String? screen;

  /// Recent navigation or action breadcrumbs.
  final List<String>? breadcrumbs;

  /// Operation duration in milliseconds.
  final int? durationMs;

  /// Additional structured metadata.
  final Map<String, dynamic>? data;

  /// Error message or stack summary.
  final String? error;

  /// Creates an immutable [LogEntry].
  const LogEntry({
    required this.timestamp,
    required this.level,
    required this.category,
    required this.source,
    required this.event,
    this.screen,
    this.breadcrumbs,
    this.durationMs,
    this.data,
    this.error,
  });

  /// Encodes this entry as a compact single-line JSON string.
  String toJsonLine() {
    final map = <String, dynamic>{
      'ts': timestamp.toUtc().toIso8601String(),
      'level': level.name,
      'category': category.name,
      'source': source.name,
      'event': event,
    };

    if (screen != null && screen!.isNotEmpty) {
      map['screen'] = screen;
    }
    if (breadcrumbs != null && breadcrumbs!.isNotEmpty) {
      map['breadcrumbs'] = breadcrumbs;
    }
    if (durationMs != null) {
      map['durationMs'] = durationMs;
    }
    if (data != null && data!.isNotEmpty) {
      map['data'] = data;
    }
    if (error != null && error!.isNotEmpty) {
      map['error'] = error;
    }

    return jsonEncode(map);
  }

  /// Parses a single JSONL [line], returning `null` if malformed.
  static LogEntry? tryParse(String line) {
    final trimmed = line.trim();
    if (trimmed.isEmpty) return null;

    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is! Map<String, dynamic>) return null;

      final rawTs = decoded['ts'];
      if (rawTs is! String) return null;
      final parsedTs = DateTime.tryParse(rawTs);
      if (parsedTs == null) return null;

      final level = _parseEnum(LogLevel.values, decoded['level']);
      final category = _parseEnum(LogCategory.values, decoded['category']);
      final source = _parseEnum(LogSource.values, decoded['source']);
      final rawEvent = decoded['event'];
      if (level == null ||
          category == null ||
          source == null ||
          rawEvent is! String ||
          rawEvent.isEmpty) {
        return null;
      }

      final rawScreen = decoded['screen'];
      final screen = rawScreen is String && rawScreen.isNotEmpty
          ? rawScreen
          : null;

      List<String>? breadcrumbs;
      final rawBreadcrumbs = decoded['breadcrumbs'];
      if (rawBreadcrumbs is List) {
        final items = rawBreadcrumbs.whereType<String>().toList();
        if (items.isNotEmpty) {
          breadcrumbs = items;
        }
      }

      final rawDuration = decoded['durationMs'];
      final durationMs = rawDuration is int ? rawDuration : null;

      Map<String, dynamic>? data;
      final rawData = decoded['data'];
      if (rawData is Map) {
        final converted = Map<String, dynamic>.from(rawData);
        if (converted.isNotEmpty) {
          data = converted;
        }
      }

      final rawError = decoded['error'];
      final error = rawError is String && rawError.isNotEmpty ? rawError : null;

      return LogEntry(
        timestamp: parsedTs.toUtc(),
        level: level,
        category: category,
        source: source,
        event: rawEvent,
        screen: screen,
        breadcrumbs: breadcrumbs,
        durationMs: durationMs,
        data: data,
        error: error,
      );
    } catch (_) {
      return null;
    }
  }

  static T? _parseEnum<T extends Enum>(List<T> values, Object? raw) {
    if (raw is! String) return null;
    for (final value in values) {
      if (value.name == raw) return value;
    }
    return null;
  }
}

/// Summary bounds for persisted diagnostic log entries.
class LogBounds {
  /// Timestamp of the earliest valid log entry.
  final DateTime? oldest;

  /// Timestamp of the latest valid log entry.
  final DateTime? newest;

  /// Total number of valid log entries.
  final int entryCount;

  /// Total size of all segment files in bytes.
  final int totalBytes;

  /// Creates an immutable [LogBounds] summary.
  const LogBounds({
    this.oldest,
    this.newest,
    required this.entryCount,
    required this.totalBytes,
  });

  /// Whether no valid log entries exist on disk.
  bool get isEmpty => entryCount == 0;
}

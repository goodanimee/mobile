/// Sanitizes diagnostic log values by redacting secrets and truncating text.
class LogSanitizer {
  /// Maximum allowed length for a general string before truncation.
  static const int maxStringLength = 512;

  /// Maximum allowed length for error message strings before truncation.
  static const int maxErrorLength = 1024;

  /// Maximum allowed length for stack trace strings before truncation.
  static const int maxStackLength = 4096;

  /// Maximum number of elements preserved in a single list value.
  static const int maxListItems = 32;

  /// Maximum number of keys preserved in a single map value.
  static const int maxMapKeys = 64;

  /// Maximum nesting depth allowed when recursively sanitizing containers.
  static const int maxDepth = 6;

  /// Placeholder substituted for redacted sensitive credential values.
  static const String redactedValue = '[REDACTED]';

  /// Placeholder substituted for redacted user-authored text fields.
  static const String redactedTextValue = '[REDACTED_TEXT]';

  static const String _truncationSuffix = '...(truncated)';
  static const String _maxDepthValue = '[max depth]';

  static const Set<String> _sensitiveExactKeys = <String>{
    'authorization',
    'token',
    'access_token',
    'refresh_token',
    'id_token',
    'auth_token',
    'password',
    'secret',
    'client_secret',
    'cookie',
    'set_cookie',
    'api_key',
    'apikey',
  };

  static const List<String> _sensitiveSuffixes = <String>[
    '_token',
    '_secret',
    '_password',
    '_key',
  ];

  static const Set<String> _userContentKeys = <String>{
    'about',
    'notes',
    'message',
    'text',
  };

  static const Set<String> _stackKeys = <String>{
    'stack',
    'stacktrace',
    'stack_trace',
  };

  static final RegExp _bearerPattern = RegExp(
    r'''Bearer\s+[^\s,;)'"]+''',
    caseSensitive: false,
  );
  static final RegExp _urlCredentialParam = RegExp(
    r'\b(access_token|refresh_token|id_token|code|client_secret)=[^&\s#)]+',
    caseSensitive: false,
  );

  LogSanitizer._();

  /// Redacts bearer tokens and credential params, then truncates [value].
  static String sanitizeString(
    String value, {
    int maxLength = maxStringLength,
  }) {
    final redacted = value
        .replaceAll(_bearerPattern, 'Bearer $redactedValue')
        .replaceAllMapped(_urlCredentialParam, (m) => '${m[1]}=$redactedValue');
    if (redacted.length <= maxLength) {
      return redacted;
    }
    return '${redacted.substring(0, maxLength)}$_truncationSuffix';
  }

  /// Sanitizes each string element in [items].
  static List<String>? sanitizeStringList(List<String>? items) {
    if (items == null) return null;
    return items.map(sanitizeString).toList();
  }

  /// Recursively redacts sensitive keys and sanitizes values in [map].
  static Map<String, dynamic>? sanitizeMap(
    Map<String, dynamic>? map, {
    bool redactUserContent = false,
  }) {
    if (map == null) return null;
    return _sanitizeMapInternal(
      map,
      depth: 0,
      redactUserContent: redactUserContent,
    );
  }

  /// Recursively sanitizes an arbitrary metadata [value].
  static dynamic sanitizeValue(
    dynamic value, {
    bool redactUserContent = false,
  }) {
    return _sanitizeValueInternal(
      value,
      depth: 0,
      redactUserContent: redactUserContent,
      maxStringLen: maxStringLength,
    );
  }

  static Map<String, dynamic> _sanitizeMapInternal(
    Map<dynamic, dynamic> map, {
    required int depth,
    required bool redactUserContent,
  }) {
    final sanitized = <String, dynamic>{};
    var count = 0;
    for (final entry in map.entries) {
      if (count >= maxMapKeys) {
        sanitized['_truncatedKeys'] = map.length - maxMapKeys;
        break;
      }
      final key = entry.key.toString();
      final normalized = _normalizeKey(key);
      if (_isSensitiveKey(normalized)) {
        sanitized[key] = redactedValue;
      } else if (redactUserContent && _userContentKeys.contains(normalized)) {
        sanitized[key] = redactedTextValue;
      } else {
        final maxLen = _maxLengthForKey(normalized);
        sanitized[key] = _sanitizeValueInternal(
          entry.value,
          depth: depth + 1,
          redactUserContent: redactUserContent,
          maxStringLen: maxLen,
        );
      }
      count++;
    }
    return sanitized;
  }

  static dynamic _sanitizeValueInternal(
    dynamic value, {
    required int depth,
    required bool redactUserContent,
    required int maxStringLen,
  }) {
    if (value is double && !value.isFinite) {
      return value.toString();
    }
    if (value == null || value is num || value is bool) {
      return value;
    }
    if (value is String) {
      return sanitizeString(value, maxLength: maxStringLen);
    }
    if (depth > maxDepth) {
      return _maxDepthValue;
    }
    if (value is Map) {
      return _sanitizeMapInternal(
        value,
        depth: depth,
        redactUserContent: redactUserContent,
      );
    }
    if (value is List) {
      final result = <dynamic>[];
      final limit = value.length > maxListItems ? maxListItems : value.length;
      for (var i = 0; i < limit; i++) {
        result.add(
          _sanitizeValueInternal(
            value[i],
            depth: depth + 1,
            redactUserContent: redactUserContent,
            maxStringLen: maxStringLength,
          ),
        );
      }
      if (value.length > maxListItems) {
        result.add('...(+${value.length - maxListItems} more)');
      }
      return result;
    }
    return sanitizeString(value.toString(), maxLength: maxStringLen);
  }

  static final RegExp _acronymBoundary = RegExp(r'([A-Z]+)([A-Z][a-z])');
  static final RegExp _camelBoundary = RegExp(r'([a-z0-9])([A-Z])');

  static String _normalizeKey(String key) => key
      .replaceAllMapped(_acronymBoundary, (m) => '${m[1]}_${m[2]}')
      .replaceAllMapped(_camelBoundary, (m) => '${m[1]}_${m[2]}')
      .toLowerCase()
      .replaceAll('-', '_');

  static int _maxLengthForKey(String normalizedKey) {
    if (_stackKeys.contains(normalizedKey)) return maxStackLength;
    if (normalizedKey == 'error') return maxErrorLength;
    return maxStringLength;
  }

  static bool _isSensitiveKey(String normalizedKey) {
    if (_sensitiveExactKeys.contains(normalizedKey)) return true;
    if (normalizedKey == 'request_token') return false;
    for (final suffix in _sensitiveSuffixes) {
      if (normalizedKey.endsWith(suffix)) return true;
    }
    return false;
  }
}

import 'dart:convert';
import 'dart:ffi' as ffi;
import 'dart:io' show Platform;
import 'dart:isolate';
import 'package:ffi/ffi.dart';
import 'package:flutter/foundation.dart';
import 'package:protobuf/protobuf.dart';

import '../services/diagnostics/diagnostics.dart';

/// Native function signature for freeing buffers allocated by the backend
typedef _FreeBufferC = ffi.Void Function(ffi.Pointer<ffi.Uint8> ptr);

/// Dart function signature for freeing buffers allocated by the backend
typedef _FreeBufferDart = void Function(ffi.Pointer<ffi.Uint8> ptr);

/// Native function signature for reading remaining rate-limit quota.
typedef _GetRateLimitRemainingC = ffi.Int32 Function();

/// Dart function signature for reading remaining rate-limit quota.
typedef _GetRateLimitRemainingDart = int Function();

/// Native function signature for draining buffered HTTP telemetry events.
typedef _DrainHttpTelemetryC =
    ffi.Pointer<ffi.Uint8> Function(ffi.Pointer<ffi.Int32> outLen);

/// Dart function signature for draining buffered HTTP telemetry events.
typedef _DrainHttpTelemetryDart =
    ffi.Pointer<ffi.Uint8> Function(ffi.Pointer<ffi.Int32> outLen);

/// Exception thrown when AniList API requests exceed the rate limit.
class RateLimitException implements Exception {
  /// Number of seconds to wait before retrying.
  final int retryAfterSeconds;

  /// User-facing rate-limit error message.
  final String message;

  /// Creates a [RateLimitException] with [retryAfterSeconds] and optional [message].
  const RateLimitException(
    this.retryAfterSeconds, [
    this.message = 'Too many requests to AniList',
  ]);

  /// Returns [message].
  @override
  String toString() => message;
}

/// Core FFI utilities for interacting with the native backend
class FfiCore {
  /// The dynamic library instance for the backend
  static late ffi.DynamicLibrary lib;
  static late _FreeBufferDart _freeBuffer;
  static _GetRateLimitRemainingDart? _getRateLimitRemaining;
  static _DrainHttpTelemetryDart? _drainHttpTelemetry;
  static bool _initialized = false;
  static bool _loggedDrainError = false;
  static final RegExp _rateLimitPattern = RegExp(
    r'RATE_LIMITED:(\d+)',
    caseSensitive: false,
  );

  /// Optional test override for drained Go HTTP telemetry events.
  @visibleForTesting
  static List<Map<String, dynamic>> Function()? drainHttpTelemetryOverride;

  /// Optional test override for reading remaining rate-limit quota.
  @visibleForTesting
  static int Function()? rateLimitRemainingOverride;

  /// Optional test override replacing proto FFI execution in [callProto].
  @visibleForTesting
  static Future<Uint8List> Function(
    String functionName,
    Uint8List requestBytes,
    String token,
  )?
  executeProtoCallOverride;

  /// Optional test override replacing token FFI execution in [callToken].
  @visibleForTesting
  static Future<Uint8List> Function(String functionName, String token)?
  executeTokenCallOverride;

  /// Resets telemetry and call overrides used in tests.
  @visibleForTesting
  static void resetTelemetryOverridesForTesting() {
    drainHttpTelemetryOverride = null;
    rateLimitRemainingOverride = null;
    executeProtoCallOverride = null;
    executeTokenCallOverride = null;
    _loggedDrainError = false;
  }

  /// Throws a [RateLimitException] or [Exception] when [error] is non-empty.
  static void throwIfError(String error, {String? contextPrefix}) {
    if (error.isEmpty) return;
    final match = _rateLimitPattern.firstMatch(error);
    if (match != null) {
      throw RateLimitException(int.tryParse(match.group(1)!) ?? 60);
    }
    final lower = error.toLowerCase();
    if (lower.contains('too many requests') ||
        lower.contains('http error 429')) {
      throw const RateLimitException(60);
    }
    throw Exception(
      contextPrefix != null && contextPrefix.isNotEmpty
          ? '$contextPrefix: $error'
          : error,
    );
  }

  /// Returns the remaining AniList API rate-limit quota, or -1 if unavailable.
  static int getRateLimitRemaining() {
    final override = rateLimitRemainingOverride;
    if (override != null) {
      try {
        return override();
      } catch (_) {
        return -1;
      }
    }
    try {
      init();
      _getRateLimitRemaining ??= lib
          .lookupFunction<_GetRateLimitRemainingC, _GetRateLimitRemainingDart>(
            'GetRateLimitRemaining',
          );
      return _getRateLimitRemaining!();
    } catch (_) {
      return -1;
    }
  }

  /// Drains buffered raw HTTP telemetry events recorded by the Go backend.
  static List<Map<String, dynamic>> drainHttpTelemetry() {
    final override = drainHttpTelemetryOverride;
    if (override != null) {
      try {
        return override();
      } catch (_) {
        return const <Map<String, dynamic>>[];
      }
    }
    try {
      init();
      _drainHttpTelemetry ??= lib
          .lookupFunction<_DrainHttpTelemetryC, _DrainHttpTelemetryDart>(
            'DrainHttpTelemetry',
          );
      final bytes = executeNativeCall(_drainHttpTelemetry!);
      if (bytes.isEmpty) return const <Map<String, dynamic>>[];
      final decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is! List) return const <Map<String, dynamic>>[];
      return decoded
          .whereType<Map<dynamic, dynamic>>()
          .map(Map<String, dynamic>.from)
          .toList(growable: false);
    } catch (err) {
      if (_initialized && !_loggedDrainError) {
        _loggedDrainError = true;
        LogService.log(
          level: LogLevel.warn,
          category: LogCategory.error,
          event: 'telemetry_drain_error',
          error: err.toString(),
        );
      }
      return const <Map<String, dynamic>>[];
    }
  }

  /// Resolves the platform-specific dynamic library path
  static String getLibraryPath() {
    if (Platform.isWindows) {
      return 'backend/libbackend.dll';
    } else if (Platform.isAndroid) {
      return 'libbackend.so';
    } else if (Platform.isLinux) {
      return 'backend/libbackend.so';
    } else if (Platform.isMacOS || Platform.isIOS) {
      return 'backend/libbackend.dylib';
    } else {
      throw UnsupportedError('Unsupported platform');
    }
  }

  /// Initializes the FFI core by loading the dynamic library and setting up function pointers
  static void init() {
    if (_initialized) return;
    lib = ffi.DynamicLibrary.open(getLibraryPath());
    _freeBuffer = lib.lookupFunction<_FreeBufferC, _FreeBufferDart>(
      'FreeBuffer',
    );
    _initialized = true;
  }

  /// Executes a native call that returns a pointer to a byte buffer and its length
  static Uint8List executeNativeCall(
    ffi.Pointer<ffi.Uint8> Function(ffi.Pointer<ffi.Int32> outLen) fn,
  ) {
    init();
    final outLenPtr = calloc<ffi.Int32>();
    try {
      final ptr = fn(outLenPtr);
      final len = outLenPtr.value;
      if (len < 0 || (ptr == ffi.nullptr && len > 0)) {
        throw Exception('Backend returned empty response');
      }

      if (len == 0) {
        if (ptr != ffi.nullptr) {
          _freeBuffer(ptr);
        }
        return Uint8List(0);
      }

      final bytes = Uint8List.fromList(ptr.asTypedList(len));
      _freeBuffer(ptr);
      return bytes;
    } finally {
      calloc.free(outLenPtr);
    }
  }

  /// Executes a proto FFI request, decodes with [decoder], and throws on error.
  static Future<TResp> callProto<TResp>(
    String functionName,
    GeneratedMessage request,
    String token,
    TResp Function(Uint8List bytes) decoder,
    String Function(TResp response) errorOf, {
    String? errorContextPrefix,
  }) {
    Object? requestPayload;
    try {
      requestPayload = request.toProto3Json();
    } catch (_) {}
    return _executeAndLog<TResp>(
      functionName: functionName,
      requestPayload: requestPayload,
      invoke: () {
        final bytes = request.writeToBuffer();
        final override = executeProtoCallOverride;
        return override != null
            ? override(functionName, bytes, token)
            : executeProtoCall(functionName, bytes, token);
      },
      decoder: decoder,
      errorOf: errorOf,
      errorContextPrefix: errorContextPrefix,
    );
  }

  /// Executes a token-only FFI request, decodes with [decoder], and throws on error.
  static Future<TResp> callToken<TResp>(
    String functionName,
    String token,
    TResp Function(Uint8List bytes) decoder,
    String Function(TResp response) errorOf, {
    String? errorContextPrefix,
  }) {
    return _executeAndLog<TResp>(
      functionName: functionName,
      invoke: () {
        final override = executeTokenCallOverride;
        return override != null
            ? override(functionName, token)
            : executeTokenCall(functionName, token);
      },
      decoder: decoder,
      errorOf: errorOf,
      errorContextPrefix: errorContextPrefix,
    );
  }

  static Future<TResp> _executeAndLog<TResp>({
    required String functionName,
    Object? requestPayload,
    required Future<Uint8List> Function() invoke,
    required TResp Function(Uint8List bytes) decoder,
    required String Function(TResp response) errorOf,
    String? errorContextPrefix,
  }) async {
    final sw = Stopwatch()..start();
    int? responseBytes;
    var stage = 'ffi';
    try {
      final bytes = await invoke();
      responseBytes = bytes.length;
      stage = 'decode';
      final response = decoder(bytes);
      stage = 'backend';
      throwIfError(errorOf(response), contextPrefix: errorContextPrefix);
      sw.stop();
      _logApiCall(
        functionName: functionName,
        durationMs: sw.elapsedMilliseconds,
        requestPayload: requestPayload,
        responseBytes: responseBytes,
      );
      return response;
    } catch (error, stack) {
      sw.stop();
      _logApiCall(
        functionName: functionName,
        durationMs: sw.elapsedMilliseconds,
        requestPayload: requestPayload,
        responseBytes: responseBytes,
        error: error,
        errorStage: stage,
        stackTrace: error is RateLimitException ? null : stack,
      );
      rethrow;
    }
  }

  static void _logApiCall({
    required String functionName,
    required int durationMs,
    Object? requestPayload,
    int? responseBytes,
    Object? error,
    String? errorStage,
    StackTrace? stackTrace,
  }) {
    try {
      final httpEvents = drainHttpTelemetry();
      for (final httpEvent in httpEvents) {
        _logHttpEvent(httpEvent);
      }

      final LogLevel level;
      if (error is RateLimitException) {
        level = LogLevel.warn;
      } else if (error != null) {
        level = LogLevel.error;
      } else {
        level = LogLevel.info;
      }

      final data = <String, dynamic>{};
      if (requestPayload != null) {
        final sanitized = requestPayload is Map<String, dynamic>
            ? LogSanitizer.sanitizeMap(requestPayload, redactUserContent: true)
            : LogSanitizer.sanitizeValue(
                requestPayload,
                redactUserContent: true,
              );
        if (sanitized is! Map || sanitized.isNotEmpty) {
          data['request'] = sanitized;
        }
      }
      if (responseBytes != null) {
        data['responseBytes'] = responseBytes;
      }
      if (level != LogLevel.info) {
        final remaining = getRateLimitRemaining();
        if (remaining >= 0) {
          data['rateLimitRemaining'] = remaining;
        }
      }
      if (error is RateLimitException) {
        data['retryAfterSeconds'] = error.retryAfterSeconds;
      }
      if (error != null && errorStage != null) {
        data['errorStage'] = errorStage;
      }
      if (stackTrace != null) {
        data['stack'] = stackTrace.toString();
      }

      LogService.log(
        level: level,
        category: LogCategory.api,
        event: functionName,
        durationMs: durationMs,
        data: data.isEmpty ? null : data,
        error: error?.toString(),
      );
    } catch (_) {}
  }

  static void _logHttpEvent(Map<String, dynamic> event) {
    try {
      final rawOperation = event['operation'];
      final operation = rawOperation is String && rawOperation.isNotEmpty
          ? rawOperation
          : 'anonymous';
      final durationMs = event['durationMs'] is int
          ? event['durationMs'] as int
          : null;
      final httpStatus = event['httpStatus'] is int
          ? event['httpStatus'] as int
          : null;
      final cooldownBlocked = event['cooldownBlocked'] == true;
      final rawGraphqlError = event['graphqlError'];
      final graphqlError =
          rawGraphqlError is String && rawGraphqlError.isNotEmpty
          ? rawGraphqlError
          : null;
      final rawNetworkError = event['networkError'];
      final networkError =
          rawNetworkError is String && rawNetworkError.isNotEmpty
          ? rawNetworkError
          : null;

      final LogLevel level;
      if (operation == 'ffi_panic' ||
          graphqlError != null ||
          networkError != null ||
          (httpStatus != null && httpStatus >= 400 && httpStatus != 429)) {
        level = LogLevel.error;
      } else if (operation == 'telemetry_overflow' ||
          cooldownBlocked ||
          httpStatus == 429) {
        level = LogLevel.warn;
      } else {
        level = LogLevel.info;
      }

      final keys = level == LogLevel.info
          ? const <String>[
              'httpStatus',
              'rateLimitLimit',
              'rateLimitRemaining',
              'rateLimitReset',
              'retryAfter',
            ]
          : const <String>[
              'httpStatus',
              'responseBytes',
              'rateLimitLimit',
              'rateLimitRemaining',
              'rateLimitReset',
              'retryAfter',
              'cooldownBlocked',
              'cooldownSeconds',
              'droppedCount',
            ];

      final data = <String, dynamic>{};
      for (final key in keys) {
        final value = event[key];
        if (value != null && value != '') {
          data[key] = value;
        }
      }

      LogService.log(
        level: level,
        category: LogCategory.api,
        event: 'http:$operation',
        durationMs: durationMs,
        data: data.isEmpty ? null : data,
        error: networkError ?? graphqlError,
      );
    } catch (_) {}
  }

  /// Executes a proto-based request with an auth token in a background isolate
  static Future<Uint8List> executeProtoCall(
    String functionName,
    Uint8List requestBytes,
    String token,
  ) {
    return Isolate.run(() {
      init();
      final fn = lib
          .lookupFunction<
            ffi.Pointer<ffi.Uint8> Function(
              ffi.Pointer<ffi.Uint8>,
              ffi.Int32,
              ffi.Pointer<Utf8>,
              ffi.Pointer<ffi.Int32>,
            ),
            ffi.Pointer<ffi.Uint8> Function(
              ffi.Pointer<ffi.Uint8>,
              int,
              ffi.Pointer<Utf8>,
              ffi.Pointer<ffi.Int32>,
            )
          >(functionName);

      final reqPtr = calloc<ffi.Uint8>(requestBytes.length);
      final tokenPtr = token.toNativeUtf8();
      try {
        reqPtr.asTypedList(requestBytes.length).setAll(0, requestBytes);
        return executeNativeCall(
          (outLenPtr) => fn(reqPtr, requestBytes.length, tokenPtr, outLenPtr),
        );
      } finally {
        calloc.free(reqPtr);
        calloc.free(tokenPtr);
      }
    });
  }

  /// Executes a token-only request in a background isolate
  static Future<Uint8List> executeTokenCall(String functionName, String token) {
    return Isolate.run(() {
      init();
      final fn = lib
          .lookupFunction<
            ffi.Pointer<ffi.Uint8> Function(
              ffi.Pointer<Utf8>,
              ffi.Pointer<ffi.Int32>,
            ),
            ffi.Pointer<ffi.Uint8> Function(
              ffi.Pointer<Utf8>,
              ffi.Pointer<ffi.Int32>,
            )
          >(functionName);

      final tokenPtr = token.toNativeUtf8();
      try {
        return executeNativeCall((outLenPtr) => fn(tokenPtr, outLenPtr));
      } finally {
        calloc.free(tokenPtr);
      }
    });
  }
}

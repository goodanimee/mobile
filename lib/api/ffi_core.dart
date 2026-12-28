import 'dart:async';
import 'dart:convert';
import 'dart:ffi' as ffi;
import 'dart:io' show Platform;
import 'dart:isolate';
import 'package:ffi/ffi.dart';
import 'package:flutter/foundation.dart';
import 'package:protobuf/protobuf.dart';

import '../services/diagnostics/diagnostics.dart';

typedef _ProtoNativeC =
    ffi.Pointer<ffi.Uint8> Function(
      ffi.Pointer<ffi.Uint8>,
      ffi.Int32,
      ffi.Pointer<Utf8>,
      ffi.Pointer<ffi.Int32>,
    );

typedef _ProtoNativeDart =
    ffi.Pointer<ffi.Uint8> Function(
      ffi.Pointer<ffi.Uint8>,
      int,
      ffi.Pointer<Utf8>,
      ffi.Pointer<ffi.Int32>,
    );

typedef _TokenNativeC =
    ffi.Pointer<ffi.Uint8> Function(ffi.Pointer<Utf8>, ffi.Pointer<ffi.Int32>);

typedef _TokenNativeDart =
    ffi.Pointer<ffi.Uint8> Function(ffi.Pointer<Utf8>, ffi.Pointer<ffi.Int32>);

const int _workerPoolSize = 2;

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
  static final List<Future<_FfiWorker>?> _workers =
      List<Future<_FfiWorker>?>.filled(_workerPoolSize, null);
  static int _nextWorkerIndex = 0;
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

  static Future<_FfiWorker> _acquireWorker() {
    final slot = _nextWorkerIndex % _workerPoolSize;
    _nextWorkerIndex++;
    final existing = _workers[slot];
    if (existing != null) return existing;
    late final Future<_FfiWorker> future;
    future =
        _FfiWorker.spawn(
          onExit: () {
            if (identical(_workers[slot], future)) {
              _workers[slot] = null;
            }
          },
        ).catchError((Object err, StackTrace stack) {
          if (identical(_workers[slot], future)) {
            _workers[slot] = null;
          }
          Error.throwWithStackTrace(err, stack);
        });
    _workers[slot] = future;
    return future;
  }

  /// Executes a proto-based request with an auth token in a pooled worker isolate.
  static Future<Uint8List> executeProtoCall(
    String functionName,
    Uint8List requestBytes,
    String token,
  ) async {
    final worker = await _acquireWorker();
    return worker.executeProto(functionName, requestBytes, token);
  }

  /// Executes a token-only request in a pooled worker isolate.
  static Future<Uint8List> executeTokenCall(
    String functionName,
    String token,
  ) async {
    final worker = await _acquireWorker();
    return worker.executeToken(functionName, token);
  }
}

class _FfiWorker {
  final SendPort _sendPort;
  final ReceivePort _responsePort;
  final ReceivePort _exitPort;
  final ReceivePort _errorPort;
  final VoidCallback _onExit;
  final Map<int, Completer<Uint8List>> _pending = <int, Completer<Uint8List>>{};
  late final StreamSubscription<Object?> _responseSub;
  StreamSubscription<Object?>? _exitSub;
  StreamSubscription<Object?>? _errorSub;
  int _nextId = 0;
  bool _closed = false;

  _FfiWorker._({
    required SendPort sendPort,
    required ReceivePort responsePort,
    required ReceivePort exitPort,
    required ReceivePort errorPort,
    required VoidCallback onExit,
  }) : _sendPort = sendPort,
       _responsePort = responsePort,
       _exitPort = exitPort,
       _errorPort = errorPort,
       _onExit = onExit {
    _responseSub = _responsePort.listen(_handleResponse);
  }

  void _attachLifecycleSubscriptions(
    StreamSubscription<Object?> exitSub,
    StreamSubscription<Object?> errorSub,
  ) {
    _exitSub = exitSub;
    _errorSub = errorSub;
  }

  void _handleResponse(Object? message) {
    if (message is! List || message.length != 3) return;
    final id = message[0];
    if (id is! int) return;
    final completer = _pending.remove(id);
    if (completer == null || completer.isCompleted) return;
    if (message[1] == true) {
      final data = message[2] as TransferableTypedData;
      completer.complete(data.materialize().asUint8List());
    } else {
      completer.completeError(Exception(message[2].toString()));
    }
  }

  void _failAll(Object error) {
    if (_closed) return;
    _closed = true;
    unawaited(_responseSub.cancel());
    unawaited(_exitSub?.cancel());
    unawaited(_errorSub?.cancel());
    _responsePort.close();
    _exitPort.close();
    _errorPort.close();
    _onExit();
    final pending = _pending.values.toList(growable: false);
    _pending.clear();
    for (final completer in pending) {
      if (!completer.isCompleted) {
        completer.completeError(error);
      }
    }
  }

  static Object _parseIsolateError(Object? rawError) {
    if (rawError is List && rawError.isNotEmpty) {
      return StateError('FFI worker isolate error: ${rawError[0]}');
    }
    return StateError('FFI worker isolate error: $rawError');
  }

  static Future<_FfiWorker> spawn({required VoidCallback onExit}) async {
    final initPort = ReceivePort();
    final responsePort = ReceivePort();
    final exitPort = ReceivePort();
    final errorPort = ReceivePort();
    final bootstrap = Completer<_FfiWorker>();
    _FfiWorker? worker;
    late final StreamSubscription<Object?> initSub;
    late final StreamSubscription<Object?> exitSub;
    late final StreamSubscription<Object?> errorSub;

    void failBootstrap(Object error) {
      if (bootstrap.isCompleted) return;
      unawaited(initSub.cancel());
      unawaited(exitSub.cancel());
      unawaited(errorSub.cancel());
      initPort.close();
      responsePort.close();
      exitPort.close();
      errorPort.close();
      bootstrap.completeError(error);
    }

    initSub = initPort.listen((Object? response) {
      if (bootstrap.isCompleted) return;
      if (response is List && response.length == 2 && response[0] == true) {
        final sendPort = response[1] as SendPort;
        unawaited(initSub.cancel());
        initPort.close();
        final created = _FfiWorker._(
          sendPort: sendPort,
          responsePort: responsePort,
          exitPort: exitPort,
          errorPort: errorPort,
          onExit: onExit,
        ).._attachLifecycleSubscriptions(exitSub, errorSub);
        worker = created;
        bootstrap.complete(created);
        return;
      }
      final errorMessage = response is List && response.length == 2
          ? response[1].toString()
          : 'Failed to initialize FFI worker isolate';
      failBootstrap(Exception(errorMessage));
    });

    exitSub = exitPort.listen((_) {
      final active = worker;
      if (active != null) {
        active._failAll(StateError('FFI worker isolate exited unexpectedly'));
      } else {
        failBootstrap(StateError('FFI worker isolate exited during startup'));
      }
    });

    errorSub = errorPort.listen((Object? rawError) {
      final error = _parseIsolateError(rawError);
      final active = worker;
      if (active != null) {
        active._failAll(error);
      } else {
        failBootstrap(error);
      }
    });

    try {
      await Isolate.spawn<List<Object?>>(
        _workerMain,
        [initPort.sendPort, responsePort.sendPort],
        onExit: exitPort.sendPort,
        onError: errorPort.sendPort,
      );
    } catch (err, stack) {
      if (!bootstrap.isCompleted) {
        unawaited(initSub.cancel());
        unawaited(exitSub.cancel());
        unawaited(errorSub.cancel());
        initPort.close();
        responsePort.close();
        exitPort.close();
        errorPort.close();
        bootstrap.completeError(err, stack);
      }
    }

    return bootstrap.future;
  }

  Future<Uint8List> executeProto(
    String functionName,
    Uint8List requestBytes,
    String token,
  ) {
    final transferable = TransferableTypedData.fromList([requestBytes]);
    return _send([null, 'proto', functionName, transferable, token]);
  }

  Future<Uint8List> executeToken(String functionName, String token) {
    return _send([null, 'token', functionName, token]);
  }

  Future<Uint8List> _send(List<Object?> message) {
    if (_closed) {
      return Future<Uint8List>.error(
        StateError('FFI worker isolate is closed'),
      );
    }
    final id = _nextId++;
    final completer = Completer<Uint8List>();
    _pending[id] = completer;
    message[0] = id;
    try {
      _sendPort.send(message);
    } catch (err, stack) {
      _pending.remove(id);
      completer.completeError(err, stack);
    }
    return completer.future;
  }
}

void _workerMain(List<Object?> bootstrap) {
  final bootstrapPort = bootstrap[0] as SendPort;
  final replyPort = bootstrap[1] as SendPort;

  try {
    FfiCore.init();
  } catch (err) {
    bootstrapPort.send([false, err.toString()]);
    return;
  }

  final protoFns = <String, _ProtoNativeDart>{};
  final tokenFns = <String, _TokenNativeDart>{};
  final commandPort = ReceivePort();
  bootstrapPort.send([true, commandPort.sendPort]);

  commandPort.listen((Object? message) {
    if (message is! List || message.length < 3) return;
    final id = message[0] as int;
    try {
      final kind = message[1] as String;
      final functionName = message[2] as String;
      final Uint8List resultBytes;

      if (kind == 'proto') {
        final transferable = message[3] as TransferableTypedData;
        final token = message[4] as String;
        final requestBytes = transferable.materialize().asUint8List();
        final fn = protoFns.putIfAbsent(
          functionName,
          () => FfiCore.lib.lookupFunction<_ProtoNativeC, _ProtoNativeDart>(
            functionName,
          ),
        );
        final reqPtr = calloc<ffi.Uint8>(requestBytes.length);
        final tokenPtr = token.toNativeUtf8();
        try {
          reqPtr.asTypedList(requestBytes.length).setAll(0, requestBytes);
          resultBytes = FfiCore.executeNativeCall(
            (outLenPtr) => fn(reqPtr, requestBytes.length, tokenPtr, outLenPtr),
          );
        } finally {
          calloc.free(reqPtr);
          calloc.free(tokenPtr);
        }
      } else if (kind == 'token') {
        final token = message[3] as String;
        final fn = tokenFns.putIfAbsent(
          functionName,
          () => FfiCore.lib.lookupFunction<_TokenNativeC, _TokenNativeDart>(
            functionName,
          ),
        );
        final tokenPtr = token.toNativeUtf8();
        try {
          resultBytes = FfiCore.executeNativeCall(
            (outLenPtr) => fn(tokenPtr, outLenPtr),
          );
        } finally {
          calloc.free(tokenPtr);
        }
      } else {
        throw ArgumentError('Unknown FFI command kind: $kind');
      }

      replyPort.send([
        id,
        true,
        TransferableTypedData.fromList([resultBytes]),
      ]);
    } catch (err) {
      replyPort.send([id, false, err.toString()]);
    }
  });
}

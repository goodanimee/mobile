import 'dart:ffi' as ffi;
import 'dart:io' show Platform;
import 'dart:isolate';
import 'dart:typed_data';
import 'package:ffi/ffi.dart';
import 'package:protobuf/protobuf.dart';

/// Native function signature for freeing buffers allocated by the backend
typedef _FreeBufferC = ffi.Void Function(ffi.Pointer<ffi.Uint8> ptr);

/// Dart function signature for freeing buffers allocated by the backend
typedef _FreeBufferDart = void Function(ffi.Pointer<ffi.Uint8> ptr);

/// Native function signature for reading remaining rate-limit quota.
typedef _GetRateLimitRemainingC = ffi.Int32 Function();

/// Dart function signature for reading remaining rate-limit quota.
typedef _GetRateLimitRemainingDart = int Function();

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
  static bool _initialized = false;
  static final RegExp _rateLimitPattern = RegExp(
    r'RATE_LIMITED:(\d+)',
    caseSensitive: false,
  );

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
  }) async {
    final bytes = await executeProtoCall(
      functionName,
      request.writeToBuffer(),
      token,
    );
    return _decodeAndCheck<TResp>(
      bytes,
      decoder,
      errorOf,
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
  }) async {
    final bytes = await executeTokenCall(functionName, token);
    return _decodeAndCheck<TResp>(
      bytes,
      decoder,
      errorOf,
      errorContextPrefix: errorContextPrefix,
    );
  }

  static TResp _decodeAndCheck<TResp>(
    Uint8List bytes,
    TResp Function(Uint8List bytes) decoder,
    String Function(TResp response) errorOf, {
    String? errorContextPrefix,
  }) {
    final response = decoder(bytes);
    throwIfError(errorOf(response), contextPrefix: errorContextPrefix);
    return response;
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

  /// Executes a fetch media list request in a background isolate
  static Future<Uint8List> executeMediaListCall(
    int userId,
    String token,
    String mediaType,
  ) {
    return Isolate.run(() {
      init();
      final fn = lib
          .lookupFunction<
            ffi.Pointer<ffi.Uint8> Function(
              ffi.Int32,
              ffi.Pointer<Utf8>,
              ffi.Pointer<Utf8>,
              ffi.Pointer<ffi.Int32>,
            ),
            ffi.Pointer<ffi.Uint8> Function(
              int,
              ffi.Pointer<Utf8>,
              ffi.Pointer<Utf8>,
              ffi.Pointer<ffi.Int32>,
            )
          >('FetchMediaList');

      final tokenPtr = token.toNativeUtf8();
      final typePtr = mediaType.toNativeUtf8();
      try {
        return executeNativeCall(
          (outLenPtr) => fn(userId, tokenPtr, typePtr, outLenPtr),
        );
      } finally {
        calloc.free(tokenPtr);
        calloc.free(typePtr);
      }
    });
  }
}

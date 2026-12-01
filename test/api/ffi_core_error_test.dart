import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/api/ffi_core.dart';

/// Unit tests for [FfiCore.throwIfError] and [FfiCore.getRateLimitRemaining].
void main() {
  group('FfiCore.throwIfError', () {
    test('does not throw when error is empty', () {
      expect(() => FfiCore.throwIfError(''), returnsNormally);
    });

    test('parses RATE_LIMITED:<seconds> into RateLimitException', () {
      expect(
        () => FfiCore.throwIfError('RATE_LIMITED:42'),
        throwsA(
          isA<RateLimitException>()
              .having((e) => e.retryAfterSeconds, 'retryAfterSeconds', 42)
              .having(
                (e) => e.toString(),
                'toString',
                'Too many requests to AniList',
              ),
        ),
      );

      expect(
        () => FfiCore.throwIfError('rate_limited:15'),
        throwsA(
          isA<RateLimitException>().having(
            (e) => e.retryAfterSeconds,
            'retryAfterSeconds',
            15,
          ),
        ),
      );
    });

    test(
      'classifies Too Many Requests and HTTP error 429 as 60s rate limit',
      () {
        expect(
          () => FfiCore.throwIfError('Too Many Requests'),
          throwsA(
            isA<RateLimitException>().having(
              (e) => e.retryAfterSeconds,
              'retryAfterSeconds',
              60,
            ),
          ),
        );

        expect(
          () => FfiCore.throwIfError('HTTP error 429 from AniList'),
          throwsA(
            isA<RateLimitException>().having(
              (e) => e.retryAfterSeconds,
              'retryAfterSeconds',
              60,
            ),
          ),
        );
      },
    );

    test(
      'throws regular Exception with optional contextPrefix for other errors',
      () {
        expect(
          () => FfiCore.throwIfError('Network timeout'),
          throwsA(
            isA<Exception>().having(
              (e) => e.toString(),
              'toString',
              'Exception: Network timeout',
            ),
          ),
        );

        expect(
          () => FfiCore.throwIfError(
            'Network timeout',
            contextPrefix: 'Error fetching viewer',
          ),
          throwsA(
            isA<Exception>().having(
              (e) => e.toString(),
              'toString',
              'Exception: Error fetching viewer: Network timeout',
            ),
          ),
        );
      },
    );
  });

  group('FfiCore.getRateLimitRemaining', () {
    test('returns -1 gracefully when native library is unavailable', () {
      expect(FfiCore.getRateLimitRemaining(), -1);
    });
  });
}

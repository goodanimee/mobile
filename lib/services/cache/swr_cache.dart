import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:protobuf/protobuf.dart';

import '../auth_service.dart';
import 'cache_policy.dart';
import 'cache_store.dart';
import 'rate_limit.dart';

/// Shared stale-while-revalidate caching helper backed by [CacheStore].
class SwrCache {
  const SwrCache._();

  /// Loads a domain model [TResult] from [CacheStore] or fetches via [fetcher].
  static Future<TResult>
  getOrFetchModel<TProto extends GeneratedMessage, TResult>({
    required CacheNamespace namespace,
    required String key,
    required String singleflightKey,
    required TProto Function(Uint8List bytes) decoder,
    required TResult Function(TProto proto) fromProto,
    required TProto Function(TResult value) toProto,
    required Future<TResult> Function(String token) fetcher,
    bool forceRefresh = false,
    VoidCallback? clearHook,
    void Function(TResult fresh)? onNetworkFetched,
    TResult Function(TResult cached, DateTime updatedAt)? transformCached,
    void Function(TResult fresh)? onBackgroundUpdated,
    void Function(Object error)? onBackgroundError,
  }) {
    return _getOrFetch<TProto, TResult>(
      namespace: namespace,
      key: key,
      singleflightKey: singleflightKey,
      decoder: decoder,
      fromProto: fromProto,
      fetchPair: (token) async {
        final result = await fetcher(token);
        return (result: result, proto: toProto(result));
      },
      forceRefresh: forceRefresh,
      clearHook: clearHook,
      onNetworkFetched: onNetworkFetched,
      transformCached: transformCached,
      onBackgroundUpdated: onBackgroundUpdated,
      onBackgroundError: onBackgroundError,
    );
  }

  /// Loads a mapped [TResult] from a cached or fetched protobuf [TProto].
  static Future<TResult>
  getOrFetchProto<TProto extends GeneratedMessage, TResult>({
    required CacheNamespace namespace,
    required String key,
    required String singleflightKey,
    required TProto Function(Uint8List bytes) decoder,
    required TResult Function(TProto proto) fromProto,
    required Future<TProto> Function(String token) fetcher,
    bool forceRefresh = false,
    VoidCallback? clearHook,
    void Function(TResult fresh)? onBackgroundUpdated,
    void Function(Object error)? onBackgroundError,
  }) {
    return _getOrFetch<TProto, TResult>(
      namespace: namespace,
      key: key,
      singleflightKey: singleflightKey,
      decoder: decoder,
      fromProto: fromProto,
      fetchPair: (token) async {
        final proto = await fetcher(token);
        return (result: fromProto(proto), proto: proto);
      },
      forceRefresh: forceRefresh,
      clearHook: clearHook,
      onBackgroundUpdated: onBackgroundUpdated,
      onBackgroundError: onBackgroundError,
    );
  }

  static Future<TResult> _getOrFetch<TProto extends GeneratedMessage, TResult>({
    required CacheNamespace namespace,
    required String key,
    required String singleflightKey,
    required TProto Function(Uint8List bytes) decoder,
    required TResult Function(TProto proto) fromProto,
    required Future<({TResult result, TProto proto})> Function(String token)
    fetchPair,
    bool forceRefresh = false,
    VoidCallback? clearHook,
    void Function(TResult fresh)? onNetworkFetched,
    TResult Function(TResult cached, DateTime updatedAt)? transformCached,
    void Function(TResult fresh)? onBackgroundUpdated,
    void Function(Object error)? onBackgroundError,
  }) async {
    if (clearHook != null) {
      CacheStore.instance.registerClearHook(clearHook);
    }

    Future<({TResult result, bool isStale})> fetchAndCache() {
      return CacheStore.instance.singleflight(singleflightKey, () async {
        final epoch = CacheStore.instance.clearEpoch;
        final entryVersion = CacheStore.instance.entryVersion(namespace, key);
        final token = await AuthService.getRawToken() ?? '';
        final pair = await fetchPair(token);
        final isStale =
            epoch != CacheStore.instance.clearEpoch ||
            CacheStore.instance.entryVersion(namespace, key) != entryVersion;
        if (!isStale) {
          await CacheStore.instance.writeProto(
            namespace,
            key,
            pair.proto,
            expectedEpoch: epoch,
          );
          onNetworkFetched?.call(pair.result);
        }
        return (result: pair.result, isStale: isStale);
      });
    }

    if (!forceRefresh) {
      final cached = await CacheStore.instance.readProto(
        namespace,
        key,
        decoder,
      );
      if (cached != null) {
        final rawValue = fromProto(cached.value);
        final value = transformCached != null
            ? transformCached(rawValue, cached.updatedAt)
            : rawValue;
        if (!cached.isFresh && RateLimitGuard.canRunBackgroundRefresh()) {
          unawaited(
            fetchAndCache().then((outcome) {
              if (!outcome.isStale) {
                onBackgroundUpdated?.call(outcome.result);
              }
            }, onError: (Object error) => onBackgroundError?.call(error)),
          );
        }
        return value;
      }
    }

    final outcome = await fetchAndCache();
    if (outcome.isStale) {
      final fresher = await CacheStore.instance.readProto(
        namespace,
        key,
        decoder,
      );
      if (fresher != null) {
        return fromProto(fresher.value);
      }
      return (await fetchAndCache()).result;
    }
    return outcome.result;
  }
}

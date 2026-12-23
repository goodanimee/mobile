import 'dart:collection';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:protobuf/protobuf.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../diagnostics/diagnostics.dart';
import 'cache_policy.dart';

class _L1Entry {
  final Uint8List bytes;
  final DateTime updatedAt;

  const _L1Entry(this.bytes, this.updatedAt);
}

/// Unified two-tier L1 memory LRU + L2 binary disk cache with singleflight.
class CacheStore {
  static const String _rootDirName = 'goodanime_cache';
  static const int _headerBytes = 8;

  static const Set<String> _legacyExactKeys = <String>{
    'media_cache_keys',
    'cached_viewer',
    'cached_viewer_at',
    'cached_viewer_profile',
    'cached_anime_lists',
    'cached_manga_lists',
    'seen_story_activity_ids_v1',
    'cached_anime_custom_lists',
    'cached_manga_custom_lists',
  };

  static const List<String> _legacyPrefixes = <String>[
    'media_cache_',
    'cached_media_list_',
  ];

  static const Set<String> _viewerStatePrefsKeys = <String>{
    'cached_viewer',
    'cached_viewer_at',
    'seen_story_activity_ids_v1',
    'cached_anime_custom_lists',
    'cached_manga_custom_lists',
  };

  /// Singleton instance of [CacheStore].
  static final CacheStore instance = CacheStore._();

  CacheStore._();

  final Map<CacheNamespace, LinkedHashMap<String, _L1Entry>> _l1 = {};
  final Map<String, int> _entryVersions = <String, int>{};
  final Map<String, ({Future<dynamic> future})> _inFlight = {};
  final Set<Future<void>> _pendingDiskWrites = <Future<void>>{};
  final Set<VoidCallback> _clearHooks = <VoidCallback>{};
  Directory? _overrideDir;
  Directory? _resolvedDir;
  int _clearEpoch = 0;

  /// Disables L2 disk I/O so widget tests run deterministically in L1 memory.
  @visibleForTesting
  bool disableDiskForTesting = false;

  /// Clock source used for freshness checks and timestamps.
  @visibleForTesting
  DateTime Function() clock = DateTime.now;

  /// Returns the current timestamp from [clock].
  DateTime now() => clock();

  /// Monotonic counter incremented on every [clearAll] call.
  int get clearEpoch => _clearEpoch;

  String _versionKey(CacheNamespace ns, String key) => '${ns.name}:$key';

  /// Returns the monotonic mutation version for [key] in [ns].
  int entryVersion(CacheNamespace ns, String key) =>
      _entryVersions[_versionKey(ns, key)] ?? 0;

  /// Overrides the root cache directory for unit tests.
  @visibleForTesting
  void setCacheDirectoryForTesting(Directory? dir) {
    _overrideDir = dir;
    _resolvedDir = null;
  }

  Future<void> _flushPendingDiskWrites() async {
    while (_pendingDiskWrites.isNotEmpty) {
      await Future.wait(_pendingDiskWrites.toList());
    }
  }

  /// Waits for all in-flight binary disk writes to complete.
  @visibleForTesting
  Future<void> flushForTesting() => _flushPendingDiskWrites();

  /// Clears in-memory state and restores the default clock for tests.
  @visibleForTesting
  void resetForTesting() {
    _l1.clear();
    _entryVersions.clear();
    _inFlight.clear();
    _clearHooks.clear();
    _resolvedDir = null;
    _clearEpoch = 0;
    disableDiskForTesting = false;
    clock = DateTime.now;
  }

  /// Registers a callback invoked during [clearAll] to clear memory caches.
  void registerClearHook(VoidCallback hook) {
    _clearHooks.add(hook);
  }

  /// Reads raw bytes for [key] in [ns] from L1 memory or L2 disk.
  Future<CachedPayload?> readRaw(CacheNamespace ns, String key) async {
    final nsMap = _l1[ns];
    final l1Entry = nsMap?.remove(key);
    if (l1Entry != null) {
      nsMap![key] = l1Entry;
      return CachedPayload(
        bytes: l1Entry.bytes,
        updatedAt: l1Entry.updatedAt,
        isFresh: _isFresh(ns, l1Entry.updatedAt),
      );
    }

    final epoch = _clearEpoch;
    final file = await _fileForKey(ns, key);
    if (file == null || epoch != _clearEpoch || !await file.exists()) {
      return null;
    }

    try {
      final raw = await file.readAsBytes();
      if (epoch != _clearEpoch) return null;
      if (raw.length < _headerBytes) {
        LogService.log(
          level: LogLevel.warn,
          category: LogCategory.error,
          event: 'cache_corrupt',
          data: {'namespace': ns.name, 'bytes': raw.length},
        );
        await _safeDeleteFile(file);
        return null;
      }

      final epochMs = ByteData.sublistView(raw, 0, _headerBytes).getInt64(0);
      final updatedAt = DateTime.fromMillisecondsSinceEpoch(epochMs);
      final payload = Uint8List.sublistView(raw, _headerBytes);

      _putL1(ns, key, _L1Entry(payload, updatedAt));
      return CachedPayload(
        bytes: payload,
        updatedAt: updatedAt,
        isFresh: _isFresh(ns, updatedAt),
      );
    } catch (err) {
      LogService.log(
        level: LogLevel.warn,
        category: LogCategory.error,
        event: 'cache_io_error',
        error: err.toString(),
        data: {'namespace': ns.name, 'op': 'read'},
      );
      await _safeDeleteFile(file);
      return null;
    }
  }

  /// Writes raw [bytes] for [key] in [ns] to L1 memory and L2 binary storage.
  Future<void> writeRaw(
    CacheNamespace ns,
    String key,
    Uint8List bytes, {
    DateTime? now,
    int? expectedEpoch,
  }) {
    final epoch = expectedEpoch ?? _clearEpoch;
    if (epoch != _clearEpoch) return Future<void>.value();

    _entryVersions[_versionKey(ns, key)] = entryVersion(ns, key) + 1;
    final updatedAt = now ?? clock();
    _putL1(ns, key, _L1Entry(bytes, updatedAt));

    late final Future<void> writeFuture;
    writeFuture = _writeDisk(
      ns,
      key,
      bytes,
      updatedAt,
      epoch,
    ).whenComplete(() => _pendingDiskWrites.remove(writeFuture));
    _pendingDiskWrites.add(writeFuture);
    return writeFuture;
  }

  Future<void> _writeDisk(
    CacheNamespace ns,
    String key,
    Uint8List bytes,
    DateTime updatedAt,
    int epoch,
  ) async {
    final dir = await _namespaceDir(ns);
    if (dir == null || epoch != _clearEpoch) return;
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    if (epoch != _clearEpoch) return;

    final encoded = Uint8List(_headerBytes + bytes.length);
    ByteData.sublistView(
      encoded,
      0,
      _headerBytes,
    ).setInt64(0, updatedAt.millisecondsSinceEpoch);
    encoded.setRange(_headerBytes, encoded.length, bytes);

    final file = File(
      '${dir.path}${Platform.pathSeparator}${_hashKey(key)}.bin',
    );
    await file.writeAsBytes(encoded, flush: true);
    if (epoch != _clearEpoch) {
      await _safeDeleteFile(file);
      return;
    }

    await _pruneNamespaceDir(dir, ns.maxEntries * 2, epoch);
  }

  /// Reads and decodes a protobuf message for [key] in [ns].
  Future<CachedRead<T>?> readProto<T extends GeneratedMessage>(
    CacheNamespace ns,
    String key,
    T Function(Uint8List bytes) decoder,
  ) async {
    final payload = await readRaw(ns, key);
    if (payload == null) return null;

    try {
      final value = decoder(payload.bytes);
      return CachedRead<T>(
        value: value,
        updatedAt: payload.updatedAt,
        isFresh: payload.isFresh,
      );
    } catch (err) {
      LogService.log(
        level: LogLevel.warn,
        category: LogCategory.error,
        event: 'cache_corrupt',
        error: err.toString(),
        data: {'namespace': ns.name, 'op': 'decode_proto'},
      );
      await delete(ns, key);
      return null;
    }
  }

  /// Encodes and writes a protobuf [message] for [key] in [ns].
  Future<void> writeProto<T extends GeneratedMessage>(
    CacheNamespace ns,
    String key,
    T message, {
    DateTime? now,
    int? expectedEpoch,
  }) => writeRaw(
    ns,
    key,
    message.writeToBuffer(),
    now: now,
    expectedEpoch: expectedEpoch,
  );

  /// Reads, transforms, and writes a cached protobuf entry if modified.
  Future<TProto?> patchProto<TProto extends GeneratedMessage>(
    CacheNamespace ns,
    String key,
    TProto Function(Uint8List bytes) decoder,
    TProto? Function(TProto current) patcher, {
    bool preserveTimestamp = true,
  }) async {
    final cached = await readProto(ns, key, decoder);
    if (cached == null) return null;

    final current = cached.value;
    final next = patcher(current);
    if (next == null || identical(next, current)) return null;

    await writeProto(
      ns,
      key,
      next,
      now: preserveTimestamp ? cached.updatedAt : null,
    );
    return next;
  }

  /// Deletes the cached entry for [key] in [ns] from L1 and L2.
  Future<void> delete(CacheNamespace ns, String key) async {
    _entryVersions[_versionKey(ns, key)] = entryVersion(ns, key) + 1;
    _l1[ns]?.remove(key);
    final file = await _fileForKey(ns, key);
    if (file != null) {
      await _safeDeleteFile(file);
    }
  }

  /// Coalesces concurrent calls sharing [key] into a single [loader] execution.
  Future<T> singleflight<T>(String key, Future<T> Function() loader) {
    final existing = _inFlight[key];
    if (existing != null) {
      return existing.future.then((value) => value as T);
    }

    final epoch = _clearEpoch;
    final future = () async {
      try {
        return await loader();
      } finally {
        if (epoch == _clearEpoch) {
          _inFlight.remove(key);
        }
      }
    }();

    _inFlight[key] = (future: future);
    return future;
  }

  /// Clears L1 memory, L2 disk directory, hooks, and legacy preference keys.
  Future<void> clearAll({
    Set<CacheNamespace> preserveNamespaces = const <CacheNamespace>{},
  }) async {
    _clearEpoch++;
    if (preserveNamespaces.isEmpty) {
      _l1.clear();
      _entryVersions.clear();
    } else {
      _l1.removeWhere((ns, _) => !preserveNamespaces.contains(ns));
      final preservedPrefixes = preserveNamespaces
          .map((ns) => '${ns.name}:')
          .toList();
      _entryVersions.removeWhere(
        (key, _) => !preservedPrefixes.any(key.startsWith),
      );
    }
    _inFlight.clear();
    for (final hook in _clearHooks.toList()) {
      hook();
    }

    await _flushPendingDiskWrites();

    final root = await _resolveRootDir();
    if (root != null && await root.exists()) {
      if (preserveNamespaces.isEmpty) {
        try {
          await root.delete(recursive: true);
        } catch (_) {}
      } else {
        final preservedNames = preserveNamespaces.map((ns) => ns.name).toSet();
        try {
          for (final entity in await root.list().toList()) {
            final name = entity.uri.pathSegments.lastWhere(
              (s) => s.isNotEmpty,
              orElse: () => '',
            );
            if (!preservedNames.contains(name)) {
              await entity.delete(recursive: true);
            }
          }
        } catch (_) {}
      }
    }

    await _clearLegacyPrefsCaches(
      preserveViewer: preserveNamespaces.contains(CacheNamespace.viewer),
    );
  }

  bool _isFresh(CacheNamespace ns, DateTime updatedAt) =>
      clock().difference(updatedAt) < ns.ttl;

  void _putL1(CacheNamespace ns, String key, _L1Entry entry) {
    final nsMap = _l1.putIfAbsent(ns, LinkedHashMap<String, _L1Entry>.new);
    nsMap.remove(key);
    nsMap[key] = entry;
    while (nsMap.length > ns.maxEntries) {
      nsMap.remove(nsMap.keys.first);
    }
  }

  Future<Directory?> _resolveRootDir() async {
    if (disableDiskForTesting) return null;
    if (_overrideDir != null) {
      return Directory('${_overrideDir!.path}/$_rootDirName');
    }
    if (_resolvedDir != null) return _resolvedDir!;
    try {
      final base = await getApplicationCacheDirectory();
      return _resolvedDir = Directory('${base.path}/$_rootDirName');
    } catch (err) {
      LogService.log(
        level: LogLevel.warn,
        category: LogCategory.error,
        event: 'cache_io_error',
        error: err.toString(),
        data: const {'op': 'resolve_dir'},
      );
      return null;
    }
  }

  Future<Directory?> _namespaceDir(CacheNamespace ns) async {
    final root = await _resolveRootDir();
    return root == null ? null : Directory('${root.path}/${ns.name}');
  }

  Future<File?> _fileForKey(CacheNamespace ns, String key) async {
    final dir = await _namespaceDir(ns);
    return dir == null ? null : File('${dir.path}/${_hashKey(key)}.bin');
  }

  Future<void> _pruneNamespaceDir(Directory dir, int cap, int epoch) async {
    try {
      if (epoch != _clearEpoch || !await dir.exists()) return;
      final files = await dir
          .list()
          .where((e) => e is File && e.path.endsWith('.bin'))
          .cast<File>()
          .toList();
      if (files.length <= cap || epoch != _clearEpoch) return;

      final dated = <({File file, DateTime modified})>[
        for (final file in files)
          (file: file, modified: (await file.stat()).modified),
      ]..sort((a, b) => a.modified.compareTo(b.modified));

      final removeCount = dated.length - cap;
      for (var i = 0; i < removeCount; i++) {
        if (epoch != _clearEpoch) return;
        await _safeDeleteFile(dated[i].file);
      }
    } catch (_) {}
  }

  Future<void> _safeDeleteFile(File file) async {
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }

  Future<void> _clearLegacyPrefsCaches({bool preserveViewer = false}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final key in prefs.getKeys().toList()) {
        if (preserveViewer && _viewerStatePrefsKeys.contains(key)) {
          continue;
        }
        if (_legacyExactKeys.contains(key) ||
            _legacyPrefixes.any(key.startsWith)) {
          await prefs.remove(key);
        }
      }
    } catch (_) {}
  }

  /// Computes a deterministic filesystem-safe hex digest for [bytes].
  static String hashBytes(List<int> bytes) {
    var h1 = 0x811c9dc5;
    var h2 = 0x9e3779b9;
    for (final byte in bytes) {
      h1 ^= byte;
      h1 = (h1 * 0x01000193) & 0xffffffff;
      h2 = ((h2 ^ byte) * 0x85ebca6b) & 0xffffffff;
    }
    return '${h1.toRadixString(16).padLeft(8, '0')}'
        '${h2.toRadixString(16).padLeft(8, '0')}'
        '${bytes.length.toRadixString(16).padLeft(4, '0')}';
  }

  String _hashKey(String key) => hashBytes(utf8.encode(key));
}

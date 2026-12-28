import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';

import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/models/user/user.dart';
import '../../proto/api.pb.dart';
import '../../proto/media.pb.dart' as pb_media;
import '../../proto/media_character.pb.dart' as pb_char;
import '../../proto/media_staff.pb.dart' as pb_staff;
import '../../proto/media_studio.pb.dart' as pb_studio;
import '../../proto/user.pb.dart' as pb_user;
import '../../utils/anilist_url_parser.dart';
import '../media_list_controller.dart';
import '../profile_cache_helpers.dart';
import '../user_service.dart';
import 'cache_policy.dart';
import 'cache_store.dart';
import 'rate_limit.dart';

/// Resolved entity data for an AniList entity link preview card.
sealed class AnilistLinkPreview {
  /// Creates an AniList link preview.
  const AnilistLinkPreview();
}

/// Preview data for an anime or manga entry.
class AnilistMediaPreview extends AnilistLinkPreview {
  /// Resolved media summary.
  final MediaMin media;

  /// Creates a media preview.
  const AnilistMediaPreview(this.media);
}

/// Preview data for a character entry.
class AnilistCharacterPreview extends AnilistLinkPreview {
  /// Resolved character details.
  final Character character;

  /// Creates a character preview.
  const AnilistCharacterPreview(this.character);
}

/// Preview data for a staff entry.
class AnilistStaffPreview extends AnilistLinkPreview {
  /// Resolved staff details.
  final Staff staff;

  /// Creates a staff preview.
  const AnilistStaffPreview(this.staff);
}

/// Preview data for a studio entry.
class AnilistStudioPreview extends AnilistLinkPreview {
  /// Resolved studio details.
  final Studio studio;

  /// Creates a studio preview.
  const AnilistStudioPreview(this.studio);
}

/// Preview data for a user profile entry.
class AnilistUserPreview extends AnilistLinkPreview {
  /// Resolved user profile details.
  final UserProfile profile;

  /// Creates a user profile preview.
  const AnilistUserPreview(this.profile);
}

/// Async resolver signature for fetching an [AnilistLinkPreview].
typedef AnilistPreviewResolver =
    Future<AnilistLinkPreview?> Function(AnilistRouteTarget target);

/// Async batch resolver signature for fetching multiple [AnilistLinkPreview]s at once.
typedef AnilistBatchPreviewResolver =
    Future<Map<AnilistRouteTarget, AnilistLinkPreview>> Function(
      List<AnilistRouteTarget> targets,
    );

/// Two-tier L1 + 24-hour L2 batch cache for resolved AniList entity link previews.
class PreviewCacheService {
  static final VoidCallback _clearHook = clearMemoryCache;

  /// Optional single-target resolver override for widget tests.
  static AnilistPreviewResolver? debugResolverOverride;

  /// Optional batch resolver override for widget tests.
  static AnilistBatchPreviewResolver? debugBatchResolverOverride;

  static const int _maxCacheEntries = 200;
  static const int _maxNotFoundEntries = 200;
  static final LinkedHashMap<AnilistRouteTarget, AnilistLinkPreview> _cache =
      LinkedHashMap<AnilistRouteTarget, AnilistLinkPreview>();
  static final LinkedHashSet<AnilistRouteTarget> _notFoundCache =
      LinkedHashSet<AnilistRouteTarget>();

  static void _putCache(AnilistRouteTarget target, AnilistLinkPreview preview) {
    _cache.remove(target);
    _cache[target] = preview;
    while (_cache.length > _maxCacheEntries) {
      _cache.remove(_cache.keys.first);
    }
  }

  static void _markNotFound(AnilistRouteTarget target) {
    _notFoundCache.remove(target);
    _notFoundCache.add(target);
    while (_notFoundCache.length > _maxNotFoundEntries) {
      _notFoundCache.remove(_notFoundCache.first);
    }
  }

  static final Map<AnilistRouteTarget, ({Future<AnilistLinkPreview?> future})>
  _inFlight = {};
  static final Map<AnilistRouteTarget, Completer<AnilistLinkPreview?>>
  _pendingQueue = {};
  static Timer? _batchTimer;

  /// Clears in-memory preview caches, negative entries, and pending queues.
  static void clearMemoryCache() {
    _batchTimer?.cancel();
    _batchTimer = null;
    _cache.clear();
    _notFoundCache.clear();
    _inFlight.clear();
    for (final completer in _pendingQueue.values) {
      if (!completer.isCompleted) {
        completer.complete(null);
      }
    }
    _pendingQueue.clear();
  }

  /// Returns an L1-cached preview synchronously when available.
  static AnilistLinkPreview? getCachedMemory(AnilistRouteTarget target) {
    if (debugResolverOverride != null) return null;
    final entry = _cache.remove(target);
    if (entry != null) {
      _cache[target] = entry;
    }
    return entry;
  }

  /// Returns the L1-cached user ID for [username], if already resolved.
  static int? cachedUserIdForUsername(String username) {
    final targetName = username.trim().toLowerCase();
    if (targetName.isEmpty) return null;
    for (final entry in _cache.values) {
      if (entry is AnilistUserPreview &&
          entry.profile.name.trim().toLowerCase() == targetName &&
          entry.profile.id > 0) {
        return entry.profile.id;
      }
    }
    return null;
  }

  /// Seeds L1 and L2 preview caches for [target] with [preview].
  static Future<void> seedPreview(
    AnilistRouteTarget target,
    AnilistLinkPreview preview,
  ) async {
    CacheStore.instance.registerClearHook(_clearHook);
    _notFoundCache.remove(target);
    _putCache(target, preview);
    final key = cacheKeyForTarget(target);
    if (key == null) return;
    await CacheStore.instance.writeProto(
      CacheNamespace.linkPreview,
      key,
      _toProtoResponse(preview),
      expectedEpoch: CacheStore.instance.clearEpoch,
    );
  }

  /// Returns true if [target] is cached as missing in L1 memory.
  static bool isKnownNotFound(AnilistRouteTarget target) {
    if (debugResolverOverride != null) return false;
    return _notFoundCache.contains(target);
  }

  /// Returns the deterministic L2 cache key for [target], or null if uncacheable.
  static String? cacheKeyForTarget(AnilistRouteTarget target) {
    return switch (target.type) {
      AnilistEntityType.anime || AnilistEntityType.manga =>
        target.id != null ? 'media:${target.id}' : null,
      AnilistEntityType.character =>
        target.id != null ? 'char:${target.id}' : null,
      AnilistEntityType.staff =>
        target.id != null ? 'staff:${target.id}' : null,
      AnilistEntityType.studio =>
        target.id != null ? 'studio:${target.id}' : null,
      AnilistEntityType.user =>
        target.id != null
            ? 'user_id:${target.id}'
            : (target.username != null && target.username!.trim().isNotEmpty
                  ? 'user_name:${target.username!.trim().toLowerCase()}'
                  : null),
      AnilistEntityType.activity => null,
    };
  }

  /// Resolves [target] via L1 memory, 24-hour L2 disk cache, or batched network lookup.
  static Future<AnilistLinkPreview?> resolve(AnilistRouteTarget target) {
    CacheStore.instance.registerClearHook(_clearHook);

    final override = debugResolverOverride;
    if (override != null) return override(target);

    final cached = getCachedMemory(target);
    if (cached != null) return Future<AnilistLinkPreview?>.value(cached);
    if (_notFoundCache.contains(target)) {
      return Future<AnilistLinkPreview?>.value();
    }

    final existing = _inFlight[target];
    if (existing != null) return existing.future;

    final pending = _pendingQueue[target];
    if (pending != null) return pending.future;

    final future = _resolveWithL2AndBatch(target);
    _inFlight[target] = (future: future);
    return future;
  }

  static Future<AnilistLinkPreview?> _resolveWithL2AndBatch(
    AnilistRouteTarget target,
  ) async {
    final epoch = CacheStore.instance.clearEpoch;
    try {
      final key = cacheKeyForTarget(target);
      if (key != null) {
        final l2 = await CacheStore.instance.readProto(
          CacheNamespace.linkPreview,
          key,
          ResolveAnilistPreviewsResponse.fromBuffer,
        );
        if (epoch != CacheStore.instance.clearEpoch) return null;
        if (l2 != null) {
          final decoded = _decodeSingleTarget(target, l2.value);
          if (decoded != null) {
            _putCache(target, decoded);
            if (!l2.isFresh && RateLimitGuard.canRunBackgroundRefresh()) {
              unawaited(_enqueueBatchLookup(target));
            }
            return decoded;
          }
        }
      }

      final fromDomain = await _lookupDomainCache(target);
      if (epoch != CacheStore.instance.clearEpoch) return null;
      if (fromDomain != null) {
        CacheStore.instance.registerClearHook(_clearHook);
        _putCache(target, fromDomain);
        return fromDomain;
      }

      return await _enqueueBatchLookup(target);
    } finally {
      _inFlight.remove(target);
    }
  }

  static Future<AnilistLinkPreview?> _lookupDomainCache(
    AnilistRouteTarget target,
  ) async {
    switch (target.type) {
      case AnilistEntityType.anime:
      case AnilistEntityType.manga:
        final id = target.id;
        if (id == null || id <= 0) return null;
        final controller = target.type == AnilistEntityType.anime
            ? MediaListController.anime
            : MediaListController.manga;
        final inMemory = controller.findEntryByMediaId(id);
        if (inMemory != null) {
          return AnilistMediaPreview(inMemory.media);
        }
        final cached = await CacheStore.instance.readProto(
          CacheNamespace.mediaDetails,
          'v1:$id',
          pb_media.Media.fromBuffer,
        );
        return cached == null
            ? null
            : AnilistMediaPreview(Media.fromProto(cached.value));
      case AnilistEntityType.character:
        final id = target.id;
        if (id == null || id <= 0) return null;
        final cached = await CacheStore.instance.readProto(
          CacheNamespace.character,
          'v1:$id:1',
          pb_char.Character.fromBuffer,
        );
        return cached == null
            ? null
            : AnilistCharacterPreview(Character.fromProto(cached.value));
      case AnilistEntityType.staff:
        final id = target.id;
        if (id == null || id <= 0) return null;
        final cached = await CacheStore.instance.readProto(
          CacheNamespace.staff,
          'v1:$id:1:1',
          pb_staff.Staff.fromBuffer,
        );
        return cached == null
            ? null
            : AnilistStaffPreview(Staff.fromProto(cached.value));
      case AnilistEntityType.studio:
        final id = target.id;
        if (id == null || id <= 0) return null;
        final cached = await CacheStore.instance.readProto(
          CacheNamespace.studio,
          'v1:$id:1',
          pb_studio.Studio.fromBuffer,
        );
        return cached == null
            ? null
            : AnilistStudioPreview(Studio.fromProto(cached.value));
      case AnilistEntityType.user:
        final resolvedId =
            target.id ?? resolveUserIdForUsername(target.username);
        final hasId = resolvedId != null && resolvedId > 0;
        final trimmedName = target.username?.trim() ?? '';
        if (!hasId && trimmedName.isEmpty) return null;
        final key = profileCacheKey(
          userId: hasId ? resolvedId : null,
          username: hasId ? null : trimmedName,
        );
        final cached = await CacheStore.instance.readProto(
          CacheNamespace.userProfile,
          key,
          pb_user.UserProfile.fromBuffer,
        );
        if (cached == null) return null;
        final profile = UserProfile.fromProto(cached.value);
        registerUsernameAlias(profile.name, profile.id);
        return AnilistUserPreview(profile);
      case AnilistEntityType.activity:
        return null;
    }
  }

  static Future<AnilistLinkPreview?> _enqueueBatchLookup(
    AnilistRouteTarget target,
  ) {
    final pending = _pendingQueue[target];
    if (pending != null) return pending.future;

    final completer = Completer<AnilistLinkPreview?>();
    _pendingQueue[target] = completer;

    _batchTimer ??= Timer(
      const Duration(milliseconds: 60),
      () => unawaited(_flushBatch()),
    );

    return completer.future;
  }

  static Future<void> _flushBatch() async {
    _batchTimer = null;
    if (_pendingQueue.isEmpty) return;

    final epoch = CacheStore.instance.clearEpoch;
    final batchEntries =
        Map<AnilistRouteTarget, Completer<AnilistLinkPreview?>>.of(
          _pendingQueue,
        );
    _pendingQueue.clear();

    final batchTargets = batchEntries.keys.toList(growable: false);
    final batchResolver = debugBatchResolverOverride ?? _fetchRemoteBatch;

    try {
      final resolvedMap = await batchResolver(batchTargets);
      final stillValid = epoch == CacheStore.instance.clearEpoch;
      for (final entry in batchEntries.entries) {
        final target = entry.key;
        final preview = resolvedMap[target];
        if (stillValid) {
          if (preview != null) {
            _putCache(target, preview);
            final key = cacheKeyForTarget(target);
            if (key != null) {
              unawaited(
                CacheStore.instance.writeProto(
                  CacheNamespace.linkPreview,
                  key,
                  _toProtoResponse(preview),
                  expectedEpoch: epoch,
                ),
              );
            }
          } else {
            _markNotFound(target);
          }
        }
        if (!entry.value.isCompleted) {
          entry.value.complete(preview);
        }
      }
    } catch (_) {
      for (final completer in batchEntries.values) {
        if (!completer.isCompleted) {
          completer.complete(null);
        }
      }
    }
  }

  static ResolveAnilistPreviewsResponse _toProtoResponse(
    AnilistLinkPreview preview,
  ) {
    return switch (preview) {
      AnilistMediaPreview(:final media) => ResolveAnilistPreviewsResponse(
        media: [media.toMinProto()],
      ),
      AnilistCharacterPreview(:final character) =>
        ResolveAnilistPreviewsResponse(characters: [character.toProto()]),
      AnilistStaffPreview(:final staff) => ResolveAnilistPreviewsResponse(
        staff: [staff.toProto()],
      ),
      AnilistStudioPreview(:final studio) => ResolveAnilistPreviewsResponse(
        studios: [studio.toProto()],
      ),
      AnilistUserPreview(:final profile) => ResolveAnilistPreviewsResponse(
        users: [profile.toProto()],
      ),
    };
  }

  static AnilistLinkPreview? _decodeSingleTarget(
    AnilistRouteTarget target,
    ResolveAnilistPreviewsResponse response,
  ) {
    return _mapResponseToTargets(<AnilistRouteTarget>[
      target,
    ], response)[target];
  }

  static Future<Map<AnilistRouteTarget, AnilistLinkPreview>> _fetchRemoteBatch(
    List<AnilistRouteTarget> targets,
  ) async {
    final request = ResolveAnilistPreviewsRequest();
    for (final target in targets) {
      switch (target.type) {
        case AnilistEntityType.anime:
        case AnilistEntityType.manga:
          if (target.id != null) request.mediaIds.add(target.id!);
        case AnilistEntityType.character:
          if (target.id != null) request.characterIds.add(target.id!);
        case AnilistEntityType.staff:
          if (target.id != null) request.staffIds.add(target.id!);
        case AnilistEntityType.studio:
          if (target.id != null) request.studioIds.add(target.id!);
        case AnilistEntityType.user:
          if (target.id != null) {
            request.userIds.add(target.id!);
          } else if (target.username != null &&
              target.username!.trim().isNotEmpty) {
            request.usernames.add(target.username!.trim());
          }
        case AnilistEntityType.activity:
          break;
      }
    }

    final response = await UserService.resolveAnilistPreviews(request);
    return _mapResponseToTargets(targets, response);
  }

  static Map<AnilistRouteTarget, AnilistLinkPreview> _mapResponseToTargets(
    List<AnilistRouteTarget> targets,
    ResolveAnilistPreviewsResponse response,
  ) {
    final mediaById = <int, MediaMin>{
      for (final pbMedia in response.media)
        pbMedia.id: MediaMin.fromProto(pbMedia),
    };
    final charById = <int, Character>{
      for (final pbChar in response.characters)
        if (pbChar.hasId()) pbChar.id: Character.fromProto(pbChar),
    };
    final staffById = <int, Staff>{
      for (final pbStaff in response.staff)
        pbStaff.id: Staff.fromProto(pbStaff),
    };
    final studioById = <int, Studio>{
      for (final pbStudio in response.studios)
        pbStudio.id: Studio.fromProto(pbStudio),
    };
    final userById = <int, UserProfile>{};
    final userByLowerName = <String, UserProfile>{};
    for (final pbUser in response.users) {
      final profile = UserProfile.fromProto(pbUser);
      registerUsernameAlias(profile.name, profile.id);
      if (profile.id > 0) {
        userById[profile.id] = profile;
      }
      if (profile.name.isNotEmpty) {
        userByLowerName[profile.name.toLowerCase()] = profile;
      }
    }

    final results = <AnilistRouteTarget, AnilistLinkPreview>{};
    for (final target in targets) {
      final preview = switch (target.type) {
        AnilistEntityType.anime ||
        AnilistEntityType.manga => switch (mediaById[target.id]) {
          final MediaMin m => AnilistMediaPreview(m),
          null => null,
        },
        AnilistEntityType.character => switch (charById[target.id]) {
          final Character c => AnilistCharacterPreview(c),
          null => null,
        },
        AnilistEntityType.staff => switch (staffById[target.id]) {
          final Staff s => AnilistStaffPreview(s),
          null => null,
        },
        AnilistEntityType.studio => switch (studioById[target.id]) {
          final Studio st => AnilistStudioPreview(st),
          null => null,
        },
        AnilistEntityType.user => switch (target.id != null
            ? userById[target.id]
            : userByLowerName[target.username?.trim().toLowerCase() ?? '']) {
          final UserProfile u => AnilistUserPreview(u),
          null => null,
        },
        AnilistEntityType.activity => null,
      };
      if (preview != null) {
        results[target] = preview;
      }
    }
    return results;
  }
}

import '../proto/user.pb.dart' as pb_user;
import 'cache/cache.dart';

final Map<String, int> _usernameAliases = <String, int>{};

/// Clears in-memory username-to-user-ID aliases.
void clearUsernameAliases() {
  _usernameAliases.clear();
}

/// Registers a lowercase [username] to [userId] alias in memory.
void registerUsernameAlias(String? username, int? userId) {
  final trimmed = username?.trim().toLowerCase() ?? '';
  if (trimmed.isEmpty || userId == null || userId <= 0) return;
  CacheStore.instance.registerClearHook(clearUsernameAliases);
  _usernameAliases[trimmed] = userId;
}

/// Returns the cached user ID for [username], if previously observed.
int? resolveUserIdForUsername(String? username) {
  final trimmed = username?.trim().toLowerCase() ?? '';
  if (trimmed.isEmpty) return null;
  return _usernameAliases[trimmed];
}

/// Builds the canonical cache key for a user profile entry.
String profileCacheKey({int? userId, String? username}) {
  if (userId != null && userId > 0) {
    return 'v1:id:$userId';
  }
  return 'v1:name:${username!.trim().toLowerCase()}';
}

/// Patches cached profile entries across both id and username keys.
Future<pb_user.UserProfile?> patchCachedProfile({
  int? userId,
  String? username,
  required pb_user.UserProfile? Function(pb_user.UserProfile current) patcher,
}) async {
  pb_user.UserProfile? patchedById;
  pb_user.UserProfile? currentById;
  if (userId != null && userId > 0) {
    final idKey = profileCacheKey(userId: userId);
    patchedById = await CacheStore.instance.patchProto(
      CacheNamespace.userProfile,
      idKey,
      pb_user.UserProfile.fromBuffer,
      patcher,
    );
    if (patchedById == null && (username == null || username.trim().isEmpty)) {
      final existing = await CacheStore.instance.readProto(
        CacheNamespace.userProfile,
        idKey,
        pb_user.UserProfile.fromBuffer,
      );
      currentById = existing?.value;
    }
  }
  final resolvedName = (username?.trim().isNotEmpty == true)
      ? username!.trim()
      : ((patchedById ?? currentById)?.name.trim() ?? '');
  pb_user.UserProfile? patchedByName;
  pb_user.UserProfile? currentByName;
  if (resolvedName.isNotEmpty) {
    final nameKey = profileCacheKey(username: resolvedName);
    patchedByName = await CacheStore.instance.patchProto(
      CacheNamespace.userProfile,
      nameKey,
      pb_user.UserProfile.fromBuffer,
      patcher,
    );
    if (patchedByName == null && (userId == null || userId <= 0)) {
      final existing = await CacheStore.instance.readProto(
        CacheNamespace.userProfile,
        nameKey,
        pb_user.UserProfile.fromBuffer,
      );
      currentByName = existing?.value;
    }
  }
  final peerId = (patchedByName ?? currentByName)?.id ?? 0;
  if ((userId == null || userId <= 0) && peerId > 0) {
    patchedById = await CacheStore.instance.patchProto(
      CacheNamespace.userProfile,
      profileCacheKey(userId: peerId),
      pb_user.UserProfile.fromBuffer,
      patcher,
    );
  }
  return patchedById ?? patchedByName;
}

/// Patches cached profile entries with the updated [about] bio while preserving timestamps.
Future<void> patchCachedProfileBio({
  required String about,
  int? userId,
  String? username,
}) async {
  await patchCachedProfile(
    userId: userId,
    username: username,
    patcher: (current) {
      if (current.about == about) return null;
      return current.deepCopy()..about = about;
    },
  );
}

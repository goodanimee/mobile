import 'dart:collection';

import 'ast.dart';

/// Bounded LRU cache for parsed [MdDocument] trees.
class MdDocumentCache {
  /// Maximum number of cached documents before least-recently-used eviction.
  final int maxEntries;

  final LinkedHashMap<String, MdDocument> _cache = LinkedHashMap();

  /// Creates an [MdDocumentCache] bounded to [maxEntries].
  MdDocumentCache({this.maxEntries = 256});

  /// Current number of cached documents.
  int get length => _cache.length;

  /// Returns a cached [MdDocument] or parses and stores the result of [parse].
  MdDocument getOrParse(
    String source, {
    required bool isMarkdown,
    required bool preserveNewlines,
    required MdDocument Function() parse,
  }) {
    final key =
        '${isMarkdown ? 'm' : 'h'}:${preserveNewlines ? '1' : '0'}:$source';

    final existing = _cache.remove(key);
    if (existing != null) {
      _cache[key] = existing;
      return existing;
    }

    final parsed = parse();
    if (maxEntries > 0) {
      while (_cache.length >= maxEntries) {
        _cache.remove(_cache.keys.first);
      }
      _cache[key] = parsed;
    }
    return parsed;
  }

  /// Removes all cached documents.
  void clear() => _cache.clear();
}

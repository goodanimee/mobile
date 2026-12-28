import '../../proto/media_list.pb.dart' as pb;
import '../common/common.dart';
import 'media_list_entry.dart';
import 'media_min.dart';

/// Extends MediaListEntry to include the minimal media object
class MediaListEntryWithMedia extends MediaListEntry {
  /// The associated media
  final MediaMin media;

  /// Creates a media list entry with media
  const MediaListEntryWithMedia({
    required super.id,
    super.status,
    required super.progress,
    required super.score,
    required super.repeat,
    required super.progressVolumes,
    super.startedAt,
    super.completedAt,
    super.private,
    super.hiddenFromStatusLists,
    super.customLists,
    super.notes,
    super.updatedAt,
    required this.media,
  });

  /// Creates a media list entry with media from a protobuf object
  factory MediaListEntryWithMedia.fromProto(pb.MediaListEntryWithMedia pbObj) {
    return MediaListEntryWithMedia(
      id: pbObj.entry.id,
      status: pbObj.entry.hasStatus()
          ? MediaListStatus.fromProto(pbObj.entry.status)
          : null,
      progress: pbObj.entry.progress,
      score: pbObj.entry.score,
      repeat: pbObj.entry.repeat,
      progressVolumes: pbObj.entry.progressVolumes,
      startedAt: pbObj.entry.hasStartedAt()
          ? FuzzyDate.fromProtoNullable(pbObj.entry.startedAt)
          : null,
      completedAt: pbObj.entry.hasCompletedAt()
          ? FuzzyDate.fromProtoNullable(pbObj.entry.completedAt)
          : null,
      private: pbObj.entry.private,
      hiddenFromStatusLists: pbObj.entry.hiddenFromStatusLists,
      customLists: List<String>.unmodifiable(pbObj.entry.customLists),
      notes: pbObj.entry.notes,
      updatedAt: pbObj.entry.updatedAt,
      media: MediaMin.fromProto(pbObj.media),
    );
  }

  /// Converts the entry with media to a protobuf object
  @override
  pb.MediaListEntryWithMedia toProto() {
    return pb.MediaListEntryWithMedia(
      entry: toEntryProto(),
      media: media.toMinProto(),
    );
  }

  /// Creates a copy of this object with the given fields replaced
  @override
  MediaListEntryWithMedia copyWith({
    int? id,
    MediaListStatus? status,
    int? progress,
    double? score,
    int? repeat,
    int? progressVolumes,
    FuzzyDate? startedAt,
    FuzzyDate? completedAt,
    bool? private,
    bool? hiddenFromStatusLists,
    List<String>? customLists,
    String? notes,
    int? updatedAt,
    MediaMin? media,
  }) {
    return MediaListEntryWithMedia(
      id: id ?? this.id,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      score: score ?? this.score,
      repeat: repeat ?? this.repeat,
      progressVolumes: progressVolumes ?? this.progressVolumes,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      private: private ?? this.private,
      hiddenFromStatusLists:
          hiddenFromStatusLists ?? this.hiddenFromStatusLists,
      customLists: customLists ?? this.customLists,
      notes: notes ?? this.notes,
      updatedAt: updatedAt ?? this.updatedAt,
      media: media ?? this.media,
    );
  }
}

/// Represents a single media list
class MediaList {
  /// List name
  final String name;

  /// Whether the list is a custom list
  final bool isCustomList;

  /// List status
  final MediaListStatus? status;

  /// List entries
  final List<MediaListEntryWithMedia> entries;

  /// Creates a media list
  const MediaList({
    required this.name,
    this.isCustomList = false,
    this.status,
    required this.entries,
  });

  /// Creates a media list from a protobuf object
  factory MediaList.fromProto(pb.MediaListGroup pbObj) {
    return MediaList(
      name: pbObj.name,
      isCustomList: pbObj.isCustomList,
      status: pbObj.hasStatus()
          ? MediaListStatus.fromProto(pbObj.status)
          : null,
      entries: pbObj.entries.map(MediaListEntryWithMedia.fromProto).toList(),
    );
  }

  /// Converts the media list to a protobuf object
  pb.MediaListGroup toProto() {
    final pbObj = pb.MediaListGroup(
      name: name,
      isCustomList: isCustomList,
      entries: entries.map((e) => e.toProto()),
    );
    if (status != null) pbObj.status = status!.toProto();
    return pbObj;
  }

  /// Creates a copy of this list with the given fields replaced.
  MediaList copyWith({
    String? name,
    bool? isCustomList,
    MediaListStatus? status,
    List<MediaListEntryWithMedia>? entries,
  }) {
    return MediaList(
      name: name ?? this.name,
      isCustomList: isCustomList ?? this.isCustomList,
      status: status ?? this.status,
      entries: entries ?? this.entries,
    );
  }
}

/// Represents a collection of media lists for a user
class MediaListCollection {
  /// Whether more chunks are available
  final bool hasNextChunk;

  /// The media lists
  final List<MediaList> lists;

  /// Creates a media list collection
  const MediaListCollection({required this.hasNextChunk, required this.lists});

  /// Creates a media list collection from a protobuf object
  factory MediaListCollection.fromProto(pb.MediaListCollection pbObj) {
    return MediaListCollection(
      hasNextChunk: pbObj.hasNextChunk,
      lists: pbObj.lists.map(MediaList.fromProto).toList(),
    );
  }

  /// Converts the collection to a protobuf object
  pb.MediaListCollection toProto() {
    return pb.MediaListCollection(
      hasNextChunk: hasNextChunk,
      lists: lists.map((l) => l.toProto()),
    );
  }
}

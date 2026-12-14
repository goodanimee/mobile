import '../../proto/viewer.pb.dart' as pb;

/// Represents a user on the platform
class Viewer {
  /// User ID
  final int id;

  /// Display name
  final String name;

  /// Medium-sized avatar URL
  final String avatarMedium;

  /// Account creation timestamp
  final int createdAt;

  /// The user's anime custom list names
  final List<String> animeCustomLists;

  /// The user's manga custom list names
  final List<String> mangaCustomLists;

  /// Number of unread notifications for the user
  final int unreadNotificationCount;

  /// Creates a viewer
  const Viewer({
    required this.id,
    required this.name,
    required this.avatarMedium,
    required this.createdAt,
    this.animeCustomLists = const [],
    this.mangaCustomLists = const [],
    this.unreadNotificationCount = 0,
  });

  /// Creates a viewer from a protobuf object
  factory Viewer.fromProto(pb.Viewer pbObj) {
    return Viewer(
      id: pbObj.id,
      name: pbObj.name,
      avatarMedium: pbObj.hasAvatar() ? pbObj.avatar.medium : '',
      createdAt: pbObj.createdAt,
      animeCustomLists: List<String>.from(pbObj.animeCustomLists),
      mangaCustomLists: List<String>.from(pbObj.mangaCustomLists),
      unreadNotificationCount: pbObj.unreadNotificationCount,
    );
  }

  /// Converts the viewer to a protobuf object
  pb.Viewer toProto() {
    final pbObj = pb.Viewer(
      id: id,
      name: name,
      createdAt: createdAt,
      animeCustomLists: animeCustomLists,
      mangaCustomLists: mangaCustomLists,
      unreadNotificationCount: unreadNotificationCount,
    );
    if (avatarMedium.isNotEmpty) {
      final avatarPb = pb.ViewerAvatar(medium: avatarMedium);
      pbObj.avatar = avatarPb;
    }
    return pbObj;
  }
}

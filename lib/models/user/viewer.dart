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

  /// The user's preferred media title language
  final String titleLanguage;

  /// The user's preferred staff and character name language
  final String staffNameLanguage;

  /// Whether the user has enabled 18+ adult content on AniList
  final bool displayAdultContent;

  /// Whether 18+ adult content is included in search by default
  final bool includeAdultContentInSearch;

  /// Whether other users' 18+ adult activities are displayed
  final bool displayAdultActivities;

  /// Whether profile messages are restricted to users the viewer follows
  final bool restrictMessagesToFollowing;

  /// The user's account privacy level
  final String privacy;

  /// The user's timezone offset string
  final String timezone;

  /// Minutes within which consecutive activities are merged
  final int? activityMergeTime;

  /// Creates a viewer
  const Viewer({
    required this.id,
    required this.name,
    required this.avatarMedium,
    required this.createdAt,
    this.animeCustomLists = const [],
    this.mangaCustomLists = const [],
    this.unreadNotificationCount = 0,
    this.titleLanguage = '',
    this.staffNameLanguage = '',
    this.displayAdultContent = false,
    this.includeAdultContentInSearch = false,
    this.displayAdultActivities = false,
    this.restrictMessagesToFollowing = false,
    this.privacy = '',
    this.timezone = '',
    this.activityMergeTime,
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
      titleLanguage: pbObj.titleLanguage,
      staffNameLanguage: pbObj.staffNameLanguage,
      displayAdultContent: pbObj.displayAdultContent,
      includeAdultContentInSearch: pbObj.includeAdultContentInSearch,
      displayAdultActivities: pbObj.displayAdultActivities,
      restrictMessagesToFollowing: pbObj.restrictMessagesToFollowing,
      privacy: pbObj.privacy,
      timezone: pbObj.timezone,
      activityMergeTime: pbObj.hasActivityMergeTime()
          ? pbObj.activityMergeTime
          : null,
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
      titleLanguage: titleLanguage,
      staffNameLanguage: staffNameLanguage,
      displayAdultContent: displayAdultContent,
      includeAdultContentInSearch: includeAdultContentInSearch,
      displayAdultActivities: displayAdultActivities,
      restrictMessagesToFollowing: restrictMessagesToFollowing,
      privacy: privacy,
      timezone: timezone,
    );
    if (activityMergeTime != null) {
      pbObj.activityMergeTime = activityMergeTime!;
    }
    if (avatarMedium.isNotEmpty) {
      final avatarPb = pb.ViewerAvatar(medium: avatarMedium);
      pbObj.avatar = avatarPb;
    }
    return pbObj;
  }
}

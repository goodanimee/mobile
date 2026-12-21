import '../../proto/user.pb.dart' as pb;

/// Represents a public AniList user profile.
class UserProfile {
  /// Unique user ID.
  final int id;

  /// User display name.
  final String name;

  /// User bio in Markdown format.
  final String about;

  /// Large avatar image URL.
  final String avatarLarge;

  /// Medium avatar image URL.
  final String avatarMedium;

  /// Profile cover banner image URL.
  final String bannerImage;

  /// Whether the authenticated viewer follows this user.
  final bool isFollowing;

  /// Whether this user follows the authenticated viewer.
  final bool isFollower;

  /// Whether this user restricts profile messages to users they follow.
  final bool restrictMessagesToFollowing;

  /// Account creation epoch timestamp.
  final int createdAt;

  /// Total count of followers.
  final int followersCount;

  /// Total count of followed users.
  final int followingCount;

  /// Total count of anime entries.
  final int animeCount;

  /// Total count of manga entries.
  final int mangaCount;

  /// Creates a user profile.
  const UserProfile({
    required this.id,
    required this.name,
    this.about = '',
    this.avatarLarge = '',
    this.avatarMedium = '',
    this.bannerImage = '',
    this.isFollowing = false,
    this.isFollower = false,
    this.restrictMessagesToFollowing = false,
    this.createdAt = 0,
    this.followersCount = 0,
    this.followingCount = 0,
    this.animeCount = 0,
    this.mangaCount = 0,
  });

  /// Preferred non-empty avatar URL (`avatarLarge -> avatarMedium`).
  String get avatarUrl => avatarLarge.isNotEmpty ? avatarLarge : avatarMedium;

  /// Whether the authenticated viewer can send profile messages to this user.
  bool get canReceiveMessagesFromViewer =>
      !restrictMessagesToFollowing || isFollower;

  /// Creates a user profile from a protobuf object.
  factory UserProfile.fromProto(pb.UserProfile pbObj) {
    return UserProfile(
      id: pbObj.id,
      name: pbObj.name,
      about: pbObj.about,
      avatarLarge: pbObj.hasAvatar() ? pbObj.avatar.large : '',
      avatarMedium: pbObj.hasAvatar() ? pbObj.avatar.medium : '',
      bannerImage: pbObj.bannerImage,
      isFollowing: pbObj.isFollowing,
      isFollower: pbObj.isFollower,
      restrictMessagesToFollowing: pbObj.restrictMessagesToFollowing,
      createdAt: pbObj.createdAt,
      followersCount: pbObj.followersCount,
      followingCount: pbObj.followingCount,
      animeCount: pbObj.animeCount,
      mangaCount: pbObj.mangaCount,
    );
  }

  /// Converts the user profile to its protobuf representation.
  pb.UserProfile toProto() {
    final pbObj = pb.UserProfile(
      id: id,
      name: name,
      about: about,
      bannerImage: bannerImage,
      isFollowing: isFollowing,
      isFollower: isFollower,
      restrictMessagesToFollowing: restrictMessagesToFollowing,
      createdAt: createdAt,
      followersCount: followersCount,
      followingCount: followingCount,
      animeCount: animeCount,
      mangaCount: mangaCount,
    );
    if (avatarLarge.isNotEmpty || avatarMedium.isNotEmpty) {
      pbObj.avatar = pb.UserAvatar(large: avatarLarge, medium: avatarMedium);
    }
    return pbObj;
  }

  /// Creates a copy of this profile with updated fields.
  UserProfile copyWith({
    int? id,
    String? name,
    String? about,
    String? avatarLarge,
    String? avatarMedium,
    String? bannerImage,
    bool? isFollowing,
    bool? isFollower,
    bool? restrictMessagesToFollowing,
    int? createdAt,
    int? followersCount,
    int? followingCount,
    int? animeCount,
    int? mangaCount,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      about: about ?? this.about,
      avatarLarge: avatarLarge ?? this.avatarLarge,
      avatarMedium: avatarMedium ?? this.avatarMedium,
      bannerImage: bannerImage ?? this.bannerImage,
      isFollowing: isFollowing ?? this.isFollowing,
      isFollower: isFollower ?? this.isFollower,
      restrictMessagesToFollowing:
          restrictMessagesToFollowing ?? this.restrictMessagesToFollowing,
      createdAt: createdAt ?? this.createdAt,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
      animeCount: animeCount ?? this.animeCount,
      mangaCount: mangaCount ?? this.mangaCount,
    );
  }
}

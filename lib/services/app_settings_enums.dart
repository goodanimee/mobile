/// Application-wide text and UI display scale preference.
enum DisplaySize {
  /// Compact 80% scale.
  small(0.80),

  /// Default 100% scale.
  normal(1.00),

  /// Large 120% scale.
  large(1.20),

  /// Huge 150% scale.
  huge(1.50);

  /// Multiplier applied to the ambient text scale factor.
  final double scaleFactor;

  const DisplaySize(this.scaleFactor);

  /// Parses a stored string into a [DisplaySize], defaulting to [DisplaySize.normal].
  static DisplaySize fromStorageValue(String? value) {
    if (value == null) return DisplaySize.normal;
    return switch (value.trim().toLowerCase()) {
      'small' => DisplaySize.small,
      'large' => DisplaySize.large,
      'huge' => DisplaySize.huge,
      _ => DisplaySize.normal,
    };
  }
}

/// Handedness layout preference for floating navigation and action buttons.
enum HandednessMode {
  /// Anchors floating controls to the bottom-right corner.
  right,

  /// Anchors floating controls to the bottom-left corner.
  left,
}

/// Preferred display language for media titles.
enum TitleLanguage {
  /// Displays the original native script title.
  native,

  /// Displays the romanized Japanese title.
  romaji,

  /// Displays the localized English title.
  english;

  /// Returns the corresponding AniList UserTitleLanguage enum value.
  String get anilistValue => switch (this) {
    TitleLanguage.native => 'NATIVE',
    TitleLanguage.romaji => 'ROMAJI',
    TitleLanguage.english => 'ENGLISH',
  };

  /// Parses a raw AniList title language string into a [TitleLanguage], or `null`.
  static TitleLanguage? fromAnilistValue(String? raw) {
    if (raw == null) return null;
    return switch (raw.trim().toUpperCase()) {
      'NATIVE' || 'NATIVE_STYLISED' => TitleLanguage.native,
      'ROMAJI' || 'ROMAJI_STYLISED' => TitleLanguage.romaji,
      'ENGLISH' || 'ENGLISH_STYLISED' => TitleLanguage.english,
      _ => null,
    };
  }
}

/// Preferred display language for staff and character names.
enum StaffNameLanguage {
  /// Displays the native script name.
  native,

  /// Displays the romanized name in family-first order.
  romaji,

  /// Displays the romanized name in given-first Western order.
  romajiWestern;

  /// Returns the corresponding AniList UserStaffNameLanguage enum value.
  String get anilistValue => switch (this) {
    StaffNameLanguage.native => 'NATIVE',
    StaffNameLanguage.romaji => 'ROMAJI',
    StaffNameLanguage.romajiWestern => 'ROMAJI_WESTERN',
  };

  /// Parses a raw AniList staff name language string into a [StaffNameLanguage], or `null`.
  static StaffNameLanguage? fromAnilistValue(String? raw) {
    if (raw == null) return null;
    return switch (raw.trim().toUpperCase()) {
      'NATIVE' => StaffNameLanguage.native,
      'ROMAJI' => StaffNameLanguage.romaji,
      'ROMAJI_WESTERN' => StaffNameLanguage.romajiWestern,
      _ => null,
    };
  }
}

/// Account privacy level reported by AniList.
enum AccountPrivacy {
  /// Profile and activity are visible to everyone.
  public('PUBLIC', 'Public'),

  /// Profile is visible only to logged-in users.
  semiPublic('SEMI_PUBLIC', 'Semi-Public'),

  /// Profile is visible only to approved followers.
  private('PRIVATE', 'Private'),

  /// New followers require approval.
  followerRequests('FOLLOWER_REQUESTS', 'Follower Requests');

  /// Corresponding AniList privacy enum value.
  final String anilistValue;

  /// Display label for the privacy level.
  final String label;

  const AccountPrivacy(this.anilistValue, this.label);

  /// Parses a raw AniList privacy string into an [AccountPrivacy], or `null`.
  static AccountPrivacy? fromAnilistValue(String? raw) {
    if (raw == null) return null;
    return switch (raw.trim().toUpperCase()) {
      'PUBLIC' => AccountPrivacy.public,
      'SEMI_PUBLIC' => AccountPrivacy.semiPublic,
      'PRIVATE' => AccountPrivacy.private,
      'FOLLOWER_REQUESTS' => AccountPrivacy.followerRequests,
      _ => null,
    };
  }
}

/// Default top-level tab opened when launching the app.
enum DefaultLaunchTab {
  /// Reopens the last visited tab and sub-tab.
  resume('resume', 'Resume Last', null),

  /// Always opens the Home tab.
  home('home', 'Home', 0),

  /// Always opens the Anime List tab.
  anime('anime', 'Anime List', 1),

  /// Always opens the Manga List tab.
  manga('manga', 'Manga List', 2),

  /// Always opens the Search tab.
  search('search', 'Search', 3),

  /// Always opens the Profile tab.
  profile('profile', 'Profile', 4);

  /// Value persisted in [SharedPreferences].
  final String storageValue;

  /// Display label shown in Settings.
  final String label;

  /// Fixed top-level tab index, or `null` when resuming the last visited tab.
  final int? fixedTabIndex;

  const DefaultLaunchTab(this.storageValue, this.label, this.fixedTabIndex);

  /// Parses a stored string into a [DefaultLaunchTab], defaulting to [DefaultLaunchTab.resume].
  static DefaultLaunchTab fromStorageValue(String? raw) {
    if (raw == null) return DefaultLaunchTab.resume;
    final normalized = raw.trim().toLowerCase();
    for (final value in DefaultLaunchTab.values) {
      if (value.storageValue == normalized) return value;
    }
    return DefaultLaunchTab.resume;
  }
}

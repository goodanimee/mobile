import 'package:protobuf/protobuf.dart';
import '../../proto/media_min.pb.dart' as pb;
import '../../services/app_settings_service.dart';

/// Represents a media cover image
class CoverImage {
  /// Medium-sized image URL
  final String medium;

  /// Large-sized image URL
  final String large;

  /// Extra-large-sized image URL
  final String extraLarge;

  /// Dominant color as a hex string
  final String color;

  /// Creates a cover image
  const CoverImage({
    required this.medium,
    required this.large,
    required this.extraLarge,
    required this.color,
  });

  /// Returns the preferred non-empty cover URL (`large -> medium -> extraLarge`).
  String get preferredUrl {
    if (large.trim().isNotEmpty) return large.trim();
    if (medium.trim().isNotEmpty) return medium.trim();
    if (extraLarge.trim().isNotEmpty) return extraLarge.trim();
    return '';
  }

  /// Creates a cover image from a protobuf object
  factory CoverImage.fromProto(pb.CoverImage pbObj) {
    return CoverImage(
      medium: pbObj.medium,
      large: pbObj.large,
      extraLarge: pbObj.extraLarge,
      color: pbObj.color,
    );
  }

  /// Converts the cover image to a protobuf object
  pb.CoverImage toProto() {
    return pb.CoverImage(
      medium: medium,
      large: large,
      extraLarge: extraLarge,
      color: color,
    );
  }
}

/// Represents the various titles for a media
class Title {
  /// English title
  final String english;

  /// Native title
  final String native;

  /// Romaji title
  final String romaji;

  /// User-preferred title
  final String userPreferred;

  /// Creates a title
  const Title({
    required this.english,
    required this.native,
    required this.romaji,
    required this.userPreferred,
  });

  /// Resolves the preferred non-empty display title for [language].
  String resolveDisplayTitle(TitleLanguage language) {
    final preferred = switch (language) {
      TitleLanguage.native => native,
      TitleLanguage.romaji => romaji,
      TitleLanguage.english => english,
    };
    if (preferred.trim().isNotEmpty) return preferred.trim();
    if (userPreferred.trim().isNotEmpty) return userPreferred.trim();
    if (romaji.trim().isNotEmpty) return romaji.trim();
    if (english.trim().isNotEmpty) return english.trim();
    if (native.trim().isNotEmpty) return native.trim();
    return 'Unknown';
  }

  /// Returns the preferred non-empty title for the active [AppSettingsService.titleLanguage].
  String get displayTitle =>
      resolveDisplayTitle(AppSettingsService.titleLanguage.value);

  /// Resolves the secondary title for [language], or `null` if unavailable or identical to primary.
  String? resolveSecondaryTitle(TitleLanguage language) {
    final primary = resolveDisplayTitle(language);
    final candidate = (language == TitleLanguage.native ? romaji : native)
        .trim();
    if (candidate.isEmpty || candidate.toLowerCase() == primary.toLowerCase()) {
      return null;
    }
    return candidate;
  }

  /// Returns the secondary title for the active [AppSettingsService.titleLanguage], or `null`.
  String? get secondaryTitle =>
      resolveSecondaryTitle(AppSettingsService.titleLanguage.value);

  /// Creates a title from a protobuf object
  factory Title.fromProto(pb.Title pbObj) {
    return Title(
      english: pbObj.english,
      native: pbObj.native,
      romaji: pbObj.romaji,
      userPreferred: pbObj.userPreferred,
    );
  }

  /// Converts the title to a protobuf object
  pb.Title toProto() {
    return pb.Title(
      english: english,
      native: native,
      romaji: romaji,
      userPreferred: userPreferred,
    );
  }
}

/// Represents the minimal media data used in lists and relations
class MediaMin {
  /// Media ID
  final int id;

  /// Media type
  final String type;

  /// Media title
  final Title title;

  /// Average user score
  final int averageScore;

  /// Cover image
  final CoverImage coverImage;

  /// Total episode count
  final int episodes;

  /// Total chapter count
  final int chapters;

  /// Total volume count
  final int volumes;

  /// Media format
  final String format;

  /// Whether the media is adult-only
  final bool isAdult;

  /// Whether the user has favourited this media
  final bool isFavourite;

  /// AniList site URL
  final String siteUrl;

  /// The year the media started airing
  final int? startYear;

  /// Creates a minimal media
  const MediaMin({
    required this.id,
    required this.type,
    required this.title,
    required this.averageScore,
    required this.coverImage,
    required this.episodes,
    required this.chapters,
    required this.volumes,
    required this.format,
    required this.isAdult,
    required this.isFavourite,
    required this.siteUrl,
    this.startYear,
  });

  /// Creates a minimal media from a protobuf object
  factory MediaMin.fromProto(pb.MediaMin pbObj) {
    return MediaMin(
      id: pbObj.id,
      type: pbObj.type,
      title: Title.fromProto(pbObj.title),
      averageScore: pbObj.averageScore,
      coverImage: CoverImage.fromProto(pbObj.coverImage),
      episodes: pbObj.episodes,
      chapters: pbObj.chapters,
      volumes: pbObj.volumes,
      format: pbObj.format,
      isAdult: pbObj.isAdult,
      isFavourite: pbObj.isFavourite,
      siteUrl: pbObj.siteUrl,
      startYear: pbObj.hasStartYear() ? pbObj.startYear : null,
    );
  }

  /// Returns a formatted subtitle with format and episode/chapter counts.
  String get formatSubtitle {
    final trimmedFormat = format.trim();
    var subtitle = trimmedFormat.isNotEmpty
        ? trimmedFormat.replaceAll('_', ' ')
        : type.trim();
    if (type == 'ANIME' && episodes > 0) {
      final unit = episodes == 1 ? 'Episode' : 'Episodes';
      subtitle = subtitle.isNotEmpty
          ? '$subtitle \u00B7 $episodes $unit'
          : '$episodes $unit';
    } else if (type == 'MANGA' && chapters > 0) {
      final unit = chapters == 1 ? 'Chapter' : 'Chapters';
      subtitle = subtitle.isNotEmpty
          ? '$subtitle \u00B7 $chapters $unit'
          : '$chapters $unit';
    }
    return subtitle;
  }

  /// Converts the minimal media fields directly to a [pb.MediaMin] protobuf.
  pb.MediaMin toMinProto() {
    final pbObj = pb.MediaMin(
      id: id,
      type: type,
      title: title.toProto(),
      averageScore: averageScore,
      coverImage: coverImage.toProto(),
      episodes: episodes,
      chapters: chapters,
      volumes: volumes,
      format: format,
      isAdult: isAdult,
      isFavourite: isFavourite,
      siteUrl: siteUrl,
    );
    if (startYear != null) pbObj.startYear = startYear!;
    return pbObj;
  }

  /// Converts the minimal media to a protobuf object
  GeneratedMessage toProto() => toMinProto();

  /// Creates a copy of this object with the given fields replaced
  MediaMin copyWith({
    int? id,
    String? type,
    Title? title,
    int? averageScore,
    CoverImage? coverImage,
    int? episodes,
    int? chapters,
    int? volumes,
    String? format,
    bool? isAdult,
    bool? isFavourite,
    String? siteUrl,
    int? startYear,
  }) {
    return MediaMin(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      averageScore: averageScore ?? this.averageScore,
      coverImage: coverImage ?? this.coverImage,
      episodes: episodes ?? this.episodes,
      chapters: chapters ?? this.chapters,
      volumes: volumes ?? this.volumes,
      format: format ?? this.format,
      isAdult: isAdult ?? this.isAdult,
      isFavourite: isFavourite ?? this.isFavourite,
      siteUrl: siteUrl ?? this.siteUrl,
      startYear: startYear ?? this.startYear,
    );
  }
}

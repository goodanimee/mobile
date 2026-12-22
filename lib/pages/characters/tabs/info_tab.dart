import 'package:goodanime/components/detail/detail.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:material_ui/material_ui.dart';

/// Tab displaying biography and personal details of a character.
class CharacterInfoTab extends StatelessWidget {
  /// The character data.
  final Character character;

  /// Optional fallback minimal character data.
  final CharacterMin? fallbackMin;

  /// Creates a character information tab.
  const CharacterInfoTab({
    super.key,
    required this.character,
    this.fallbackMin,
  });

  @override
  Widget build(BuildContext context) {
    final name =
        character.name?.displayName ??
        fallbackMin?.name?.displayName ??
        'Character';
    final nativeName =
        character.name?.secondaryName ?? fallbackMin?.name?.secondaryName ?? '';
    final imageUrl =
        character.image?.large ??
        character.image?.medium ??
        fallbackMin?.image?.large ??
        fallbackMin?.image?.medium ??
        '';

    final birthday = character.dateOfBirth?.formatDisplayDate();
    final age = character.age != null && character.age!.isNotEmpty
        ? character.age
        : null;
    final gender = character.gender != null && character.gender!.isNotEmpty
        ? character.gender
        : null;
    final bloodType =
        character.bloodType != null && character.bloodType!.isNotEmpty
        ? character.bloodType
        : null;

    final infoRows = <MapEntry<String, String>>[
      if (birthday != null) MapEntry('Birthday', birthday),
      if (age != null) MapEntry('Age', age),
      if (gender != null) MapEntry('Gender', gender),
      if (bloodType != null) MapEntry('Blood Type', bloodType),
    ];

    return PersonProfileInfo(
      name: name,
      nativeName: nativeName,
      imageUrl: imageUrl,
      alternativeNames: character.name?.alternative ?? const [],
      alternativeSpoilerNames: character.name?.alternativeSpoiler ?? const [],
      infoRows: infoRows,
      descriptionHtml: character.description ?? '',
    );
  }
}

import 'package:goodanime/components/detail/detail.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:material_ui/material_ui.dart';

/// Tab displaying biography and personal details of a staff member.
class StaffInfoTab extends StatelessWidget {
  /// The staff data.
  final Staff staff;

  /// Creates a staff information tab.
  const StaffInfoTab({super.key, required this.staff});

  @override
  Widget build(BuildContext context) {
    final name = staff.name?.displayName ?? 'Staff Member';
    final nativeName = staff.name?.secondaryName ?? '';
    final imageUrl = staff.image?.large ?? staff.image?.medium ?? '';

    final birthday = staff.dateOfBirth?.formatDisplayDate();
    final deathday = staff.dateOfDeath?.formatDisplayDate();
    final yearsActive = staff.yearsActive.isNotEmpty
        ? staff.yearsActive.join(' - ')
        : null;
    final age = staff.age?.toString();
    final gender = staff.gender != null && staff.gender!.isNotEmpty
        ? staff.gender
        : null;
    final bloodType = staff.bloodType != null && staff.bloodType!.isNotEmpty
        ? staff.bloodType
        : null;
    final hometown = staff.homeTown != null && staff.homeTown!.isNotEmpty
        ? staff.homeTown
        : null;
    final occupations = staff.primaryOccupations.isNotEmpty
        ? staff.primaryOccupations.join(', ')
        : null;

    final infoRows = <MapEntry<String, String>>[
      if (birthday != null) MapEntry('Birthday', birthday),
      if (deathday != null) MapEntry('Death', deathday),
      if (yearsActive != null) MapEntry('Years Active', yearsActive),
      if (age != null) MapEntry('Age', age),
      if (gender != null) MapEntry('Gender', gender),
      if (bloodType != null) MapEntry('Blood Type', bloodType),
      if (hometown != null) MapEntry('Hometown', hometown),
      if (occupations != null) MapEntry('Occupations', occupations),
    ];

    return PersonProfileInfo(
      name: name,
      nativeName: nativeName,
      imageUrl: imageUrl,
      alternativeNames: staff.name?.alternative ?? const [],
      infoRows: infoRows,
      descriptionHtml: staff.description ?? '',
    );
  }
}

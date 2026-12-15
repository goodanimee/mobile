import '../../services/app_settings_service.dart';

typedef _PersonNameParts = ({
  String western,
  String romajiEastern,
  String native,
  String preferred,
});

_PersonNameParts _extractPersonNameParts({
  required String full,
  String? native,
  String? userPreferred,
  String? first,
  String? middle,
  String? last,
}) {
  final firstT = (first ?? '').trim();
  final middleT = (middle ?? '').trim();
  final lastT = (last ?? '').trim();
  final fullT = full.trim();
  final nativeT = (native ?? '').trim();
  final preferredT = (userPreferred ?? '').trim();

  final western = fullT.isNotEmpty
      ? fullT
      : [firstT, middleT, lastT].where((s) => s.isNotEmpty).join(' ');
  final romajiEastern = (lastT.isNotEmpty && firstT.isNotEmpty)
      ? [lastT, middleT, firstT].where((s) => s.isNotEmpty).join(' ')
      : western;

  return (
    western: western,
    romajiEastern: romajiEastern,
    native: nativeT,
    preferred: preferredT,
  );
}

/// Resolves the primary display name for a character or staff member under [language].
String resolvePersonDisplayName({
  required StaffNameLanguage language,
  required String full,
  String? native,
  String? userPreferred,
  String? first,
  String? middle,
  String? last,
}) {
  final parts = _extractPersonNameParts(
    full: full,
    native: native,
    userPreferred: userPreferred,
    first: first,
    middle: middle,
    last: last,
  );
  final preferredForLanguage = switch (language) {
    StaffNameLanguage.native => parts.native,
    StaffNameLanguage.romaji => parts.romajiEastern,
    StaffNameLanguage.romajiWestern => parts.western,
  };
  if (preferredForLanguage.isNotEmpty) return preferredForLanguage;
  if (parts.preferred.isNotEmpty) return parts.preferred;
  if (parts.western.isNotEmpty) return parts.western;
  if (parts.romajiEastern.isNotEmpty) return parts.romajiEastern;
  if (parts.native.isNotEmpty) return parts.native;
  return 'Unknown';
}

/// Resolves the secondary name for a character or staff member under [language], or `null`.
String? resolvePersonSecondaryName({
  required StaffNameLanguage language,
  required String full,
  String? native,
  String? userPreferred,
  String? first,
  String? middle,
  String? last,
}) {
  final parts = _extractPersonNameParts(
    full: full,
    native: native,
    userPreferred: userPreferred,
    first: first,
    middle: middle,
    last: last,
  );
  final primary = resolvePersonDisplayName(
    language: language,
    full: full,
    native: native,
    userPreferred: userPreferred,
    first: first,
    middle: middle,
    last: last,
  );
  final candidate = language == StaffNameLanguage.native
      ? (parts.romajiEastern.isNotEmpty
            ? parts.romajiEastern
            : (parts.western.isNotEmpty ? parts.western : parts.preferred))
      : parts.native;
  if (candidate.isEmpty || candidate.toLowerCase() == primary.toLowerCase()) {
    return null;
  }
  return candidate;
}

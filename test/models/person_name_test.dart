import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:goodanime/proto/media_character.pb.dart' as pb_char;
import 'package:goodanime/proto/media_staff.pb.dart' as pb_staff;
import 'package:goodanime/services/app_settings_service.dart';

void main() {
  setUp(AppSettingsService.resetForTesting);
  tearDown(AppSettingsService.resetForTesting);

  group('CharacterName resolution', () {
    const fullCharacter = CharacterName(
      full: 'Levi Ackerman',
      native: 'リヴァイ・アッカーマン',
      userPreferred: 'Levi Ackerman',
      first: 'Levi',
      last: 'Ackerman',
      alternative: ['Heichou'],
      alternativeSpoiler: [],
    );

    test('resolves primary name across native, romaji, and romajiWestern', () {
      expect(
        fullCharacter.resolveDisplayName(StaffNameLanguage.native),
        equals('リヴァイ・アッカーマン'),
      );
      expect(
        fullCharacter.resolveDisplayName(StaffNameLanguage.romaji),
        equals('Ackerman Levi'),
      );
      expect(
        fullCharacter.resolveDisplayName(StaffNameLanguage.romajiWestern),
        equals('Levi Ackerman'),
      );
    });

    test('formats 3-part romaji eastern name as last middle first', () {
      const threePart = CharacterName(
        full: 'Edward Elric von Hohenheim',
        native: 'エドワード',
        first: 'Edward',
        middle: 'Elric',
        last: 'Hohenheim',
        alternative: [],
        alternativeSpoiler: [],
      );

      expect(
        threePart.resolveDisplayName(StaffNameLanguage.romaji),
        equals('Hohenheim Elric Edward'),
      );
      expect(
        threePart.resolveDisplayName(StaffNameLanguage.romajiWestern),
        equals('Edward Elric von Hohenheim'),
      );
    });

    test('handles mononyms and empty full with first/middle/last parts', () {
      const mononym = CharacterName(
        full: 'L',
        native: 'エル',
        first: 'L',
        alternative: [],
        alternativeSpoiler: [],
      );
      expect(mononym.resolveDisplayName(StaffNameLanguage.romaji), equals('L'));
      expect(
        mononym.resolveDisplayName(StaffNameLanguage.romajiWestern),
        equals('L'),
      );

      const partsOnly = CharacterName(
        full: '',
        first: 'Shinji',
        last: 'Ikari',
        alternative: [],
        alternativeSpoiler: [],
      );
      expect(
        partsOnly.resolveDisplayName(StaffNameLanguage.romajiWestern),
        equals('Shinji Ikari'),
      );
      expect(
        partsOnly.resolveDisplayName(StaffNameLanguage.romaji),
        equals('Ikari Shinji'),
      );
    });

    test('falls back cleanly for older cached records missing first/last', () {
      const legacyCached = CharacterName(
        full: 'Mikasa Ackerman',
        native: 'ミカサ・アッカーマン',
        userPreferred: 'Mikasa Ackerman',
        alternative: [],
        alternativeSpoiler: [],
      );

      expect(
        legacyCached.resolveDisplayName(StaffNameLanguage.romaji),
        equals('Mikasa Ackerman'),
      );
      expect(
        legacyCached.resolveDisplayName(StaffNameLanguage.romajiWestern),
        equals('Mikasa Ackerman'),
      );
      expect(
        legacyCached.resolveDisplayName(StaffNameLanguage.native),
        equals('ミカサ・アッカーマン'),
      );

      const preferredOnly = CharacterName(
        full: '',
        userPreferred: 'Cached Preferred',
        alternative: [],
        alternativeSpoiler: [],
      );
      expect(
        preferredOnly.resolveDisplayName(StaffNameLanguage.romaji),
        equals('Cached Preferred'),
      );
      expect(
        preferredOnly.resolveDisplayName(StaffNameLanguage.native),
        equals('Cached Preferred'),
      );

      const emptyName = CharacterName(
        full: '   ',
        native: '  ',
        userPreferred: '',
        alternative: [],
        alternativeSpoiler: [],
      );
      expect(
        emptyName.resolveDisplayName(StaffNameLanguage.romajiWestern),
        equals('Unknown'),
      );
    });

    test(
      'resolves secondary names and suppresses empty or identical values',
      () {
        expect(
          fullCharacter.resolveSecondaryName(StaffNameLanguage.romajiWestern),
          equals('リヴァイ・アッカーマン'),
        );
        expect(
          fullCharacter.resolveSecondaryName(StaffNameLanguage.romaji),
          equals('リヴァイ・アッカーマン'),
        );
        expect(
          fullCharacter.resolveSecondaryName(StaffNameLanguage.native),
          equals('Ackerman Levi'),
        );

        const identicalNative = CharacterName(
          full: 'L',
          native: 'l',
          first: 'L',
          alternative: [],
          alternativeSpoiler: [],
        );
        expect(
          identicalNative.resolveSecondaryName(StaffNameLanguage.romajiWestern),
          isNull,
        );
        expect(
          identicalNative.resolveSecondaryName(StaffNameLanguage.native),
          isNull,
        );

        const noNative = CharacterName(
          full: 'Spike Spiegel',
          first: 'Spike',
          last: 'Spiegel',
          alternative: [],
          alternativeSpoiler: [],
        );
        expect(
          noNative.resolveSecondaryName(StaffNameLanguage.romajiWestern),
          isNull,
        );
        expect(
          noNative.resolveSecondaryName(StaffNameLanguage.native),
          equals('Spiegel Spike'),
        );

        const legacyNoNative = CharacterName(
          full: 'Spike Spiegel',
          alternative: [],
          alternativeSpoiler: [],
        );
        expect(
          legacyNoNative.resolveSecondaryName(StaffNameLanguage.native),
          isNull,
        );
      },
    );

    test('reads active AppSettingsService.staffNameLanguage via getters', () {
      AppSettingsService.staffNameLanguage.value = StaffNameLanguage.romaji;
      expect(fullCharacter.displayName, equals('Ackerman Levi'));
      expect(fullCharacter.secondaryName, equals('リヴァイ・アッカーマン'));

      AppSettingsService.staffNameLanguage.value = StaffNameLanguage.native;
      expect(fullCharacter.displayName, equals('リヴァイ・アッカーマン'));
      expect(fullCharacter.secondaryName, equals('Ackerman Levi'));
    });

    test('round-trips first, middle, and last through protobuf', () {
      const model = CharacterName(
        full: 'Edward Elric',
        native: 'エドワード・エルリック',
        userPreferred: 'Edward Elric',
        first: 'Edward',
        middle: 'N.',
        last: 'Elric',
        alternative: ['Fullmetal'],
        alternativeSpoiler: ['Shorty'],
      );

      final roundTripped = CharacterName.fromProto(
        pb_char.CharacterName.fromBuffer(model.toProto().writeToBuffer()),
      );
      expect(roundTripped.full, equals('Edward Elric'));
      expect(roundTripped.native, equals('エドワード・エルリック'));
      expect(roundTripped.userPreferred, equals('Edward Elric'));
      expect(roundTripped.first, equals('Edward'));
      expect(roundTripped.middle, equals('N.'));
      expect(roundTripped.last, equals('Elric'));
    });
  });

  group('StaffName and StaffCharacterName resolution', () {
    const staffName = StaffName(
      full: 'Hiroyuki Sawano',
      native: '澤野弘之',
      userPreferred: 'Hiroyuki Sawano',
      first: 'Hiroyuki',
      last: 'Sawano',
    );

    const staffCharacterName = StaffCharacterName(
      userPreferred: 'Eren Yeager',
      full: 'Eren Yeager',
      native: 'エレン・イェーガー',
      first: 'Eren',
      middle: 'J.',
      last: 'Yeager',
    );

    test('StaffName resolves primary and secondary across all modes', () {
      expect(
        staffName.resolveDisplayName(StaffNameLanguage.native),
        equals('澤野弘之'),
      );
      expect(
        staffName.resolveDisplayName(StaffNameLanguage.romaji),
        equals('Sawano Hiroyuki'),
      );
      expect(
        staffName.resolveDisplayName(StaffNameLanguage.romajiWestern),
        equals('Hiroyuki Sawano'),
      );
      expect(
        staffName.resolveSecondaryName(StaffNameLanguage.native),
        equals('Sawano Hiroyuki'),
      );
      expect(
        staffName.resolveSecondaryName(StaffNameLanguage.romaji),
        equals('澤野弘之'),
      );
    });

    test(
      'StaffCharacterName resolves primary, secondary, and legacy fallback',
      () {
        expect(
          staffCharacterName.resolveDisplayName(StaffNameLanguage.native),
          equals('エレン・イェーガー'),
        );
        expect(
          staffCharacterName.resolveDisplayName(StaffNameLanguage.romaji),
          equals('Yeager J. Eren'),
        );
        expect(
          staffCharacterName.resolveDisplayName(
            StaffNameLanguage.romajiWestern,
          ),
          equals('Eren Yeager'),
        );
        expect(
          staffCharacterName.resolveSecondaryName(StaffNameLanguage.native),
          equals('Yeager J. Eren'),
        );
        expect(
          staffCharacterName.resolveSecondaryName(
            StaffNameLanguage.romajiWestern,
          ),
          equals('エレン・イェーガー'),
        );

        const legacyStaffChar = StaffCharacterName(
          userPreferred: 'Armin Arlert',
        );
        expect(
          legacyStaffChar.resolveDisplayName(StaffNameLanguage.romaji),
          equals('Armin Arlert'),
        );
        expect(
          legacyStaffChar.resolveSecondaryName(StaffNameLanguage.native),
          isNull,
        );
      },
    );

    test('round-trips StaffName and StaffCharacterName through protobuf', () {
      final roundStaff = StaffName.fromProto(
        pb_staff.StaffName.fromBuffer(staffName.toProto().writeToBuffer()),
      );
      expect(roundStaff.first, equals('Hiroyuki'));
      expect(roundStaff.last, equals('Sawano'));
      expect(roundStaff.native, equals('澤野弘之'));

      final roundChar = StaffCharacterName.fromProto(
        pb_staff.StaffCharacterName.fromBuffer(
          staffCharacterName.toProto().writeToBuffer(),
        ),
      );
      expect(roundChar.full, equals('Eren Yeager'));
      expect(roundChar.native, equals('エレン・イェーガー'));
      expect(roundChar.first, equals('Eren'));
      expect(roundChar.middle, equals('J.'));
      expect(roundChar.last, equals('Yeager'));
      expect(roundChar.userPreferred, equals('Eren Yeager'));
    });
  });
}

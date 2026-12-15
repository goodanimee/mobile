import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/services/app_settings_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppSettingsService.resetForTesting();
  });

  tearDown(AppSettingsService.resetForTesting);

  group('AppSettingsService', () {
    test('defaults to right-handed mode', () {
      expect(AppSettingsService.handedness.value, equals(HandednessMode.right));
      expect(AppSettingsService.isLeftHanded, isFalse);
    });

    test(
      'setHandedness updates notifier and persists to SharedPreferences',
      () async {
        await AppSettingsService.setHandedness(HandednessMode.left);

        expect(
          AppSettingsService.handedness.value,
          equals(HandednessMode.left),
        );
        expect(AppSettingsService.isLeftHanded, isTrue);

        final prefs = await SharedPreferences.getInstance();
        expect(
          prefs.getString(AppSettingsService.handednessPrefKey),
          equals('left'),
        );

        await AppSettingsService.setHandedness(HandednessMode.right);
        expect(
          AppSettingsService.handedness.value,
          equals(HandednessMode.right),
        );
        expect(AppSettingsService.isLeftHanded, isFalse);
        expect(
          prefs.getString(AppSettingsService.handednessPrefKey),
          equals('right'),
        );
      },
    );

    test(
      'load restores left and right values from SharedPreferences',
      () async {
        SharedPreferences.setMockInitialValues({
          AppSettingsService.handednessPrefKey: 'left',
        });

        await AppSettingsService.load();
        expect(
          AppSettingsService.handedness.value,
          equals(HandednessMode.left),
        );

        SharedPreferences.setMockInitialValues({
          AppSettingsService.handednessPrefKey: 'right',
        });

        await AppSettingsService.load();
        expect(
          AppSettingsService.handedness.value,
          equals(HandednessMode.right),
        );
      },
    );

    test(
      'load falls back to right-handed mode on invalid stored values',
      () async {
        SharedPreferences.setMockInitialValues({
          AppSettingsService.handednessPrefKey: 'ambidextrous',
        });

        await AppSettingsService.load();
        expect(
          AppSettingsService.handedness.value,
          equals(HandednessMode.right),
        );
        expect(AppSettingsService.isLeftHanded, isFalse);
      },
    );

    test('titleLanguage defaults to romaji', () {
      expect(
        AppSettingsService.titleLanguage.value,
        equals(TitleLanguage.romaji),
      );
    });

    test(
      'TitleLanguage.fromAnilistValue parses standard and stylised values',
      () {
        expect(
          TitleLanguage.fromAnilistValue('NATIVE'),
          equals(TitleLanguage.native),
        );
        expect(
          TitleLanguage.fromAnilistValue('native_stylised'),
          equals(TitleLanguage.native),
        );
        expect(
          TitleLanguage.fromAnilistValue(' ROMAJI '),
          equals(TitleLanguage.romaji),
        );
        expect(
          TitleLanguage.fromAnilistValue('ROMAJI_STYLISED'),
          equals(TitleLanguage.romaji),
        );
        expect(
          TitleLanguage.fromAnilistValue('english'),
          equals(TitleLanguage.english),
        );
        expect(
          TitleLanguage.fromAnilistValue('ENGLISH_STYLISED'),
          equals(TitleLanguage.english),
        );
        expect(TitleLanguage.fromAnilistValue('JAPANESE'), isNull);
        expect(TitleLanguage.fromAnilistValue(''), isNull);
        expect(TitleLanguage.fromAnilistValue(null), isNull);
      },
    );

    test(
      'setTitleLanguage updates notifier and persists to SharedPreferences',
      () async {
        await AppSettingsService.setTitleLanguage(TitleLanguage.english);
        expect(
          AppSettingsService.titleLanguage.value,
          equals(TitleLanguage.english),
        );

        final prefs = await SharedPreferences.getInstance();
        expect(
          prefs.getString(AppSettingsService.titleLanguagePrefKey),
          equals('ENGLISH'),
        );

        await AppSettingsService.setTitleLanguage(TitleLanguage.native);
        expect(
          AppSettingsService.titleLanguage.value,
          equals(TitleLanguage.native),
        );
        expect(
          prefs.getString(AppSettingsService.titleLanguagePrefKey),
          equals('NATIVE'),
        );
      },
    );

    test(
      'load restores persisted title language and falls back to romaji',
      () async {
        SharedPreferences.setMockInitialValues({
          AppSettingsService.titleLanguagePrefKey: 'NATIVE',
        });

        await AppSettingsService.load();
        expect(
          AppSettingsService.titleLanguage.value,
          equals(TitleLanguage.native),
        );

        SharedPreferences.setMockInitialValues({
          AppSettingsService.titleLanguagePrefKey: 'INVALID',
        });

        await AppSettingsService.load();
        expect(
          AppSettingsService.titleLanguage.value,
          equals(TitleLanguage.romaji),
        );
      },
    );

    test(
      'seedTitleLanguageFromViewer respects existing local preference unless fromFreshNetwork is true',
      () async {
        SharedPreferences.setMockInitialValues({
          AppSettingsService.titleLanguagePrefKey: 'ENGLISH',
        });
        await AppSettingsService.load();

        await AppSettingsService.seedTitleLanguageFromViewer('NATIVE');
        expect(
          AppSettingsService.titleLanguage.value,
          equals(TitleLanguage.english),
        );

        await AppSettingsService.seedTitleLanguageFromViewer(
          'NATIVE',
          fromFreshNetwork: true,
        );
        expect(
          AppSettingsService.titleLanguage.value,
          equals(TitleLanguage.native),
        );

        final prefs = await SharedPreferences.getInstance();
        expect(
          prefs.getString(AppSettingsService.titleLanguagePrefKey),
          equals('NATIVE'),
        );
      },
    );

    test(
      'seedTitleLanguageFromViewer seeds when no local preference exists',
      () async {
        await AppSettingsService.seedTitleLanguageFromViewer(
          'ENGLISH_STYLISED',
        );
        expect(
          AppSettingsService.titleLanguage.value,
          equals(TitleLanguage.english),
        );

        final prefs = await SharedPreferences.getInstance();
        expect(
          prefs.getString(AppSettingsService.titleLanguagePrefKey),
          equals('ENGLISH'),
        );
      },
    );
  });
}

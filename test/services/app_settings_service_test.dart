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

    test('staffNameLanguage defaults to romajiWestern', () {
      expect(
        AppSettingsService.staffNameLanguage.value,
        equals(StaffNameLanguage.romajiWestern),
      );
    });

    test(
      'StaffNameLanguage.fromAnilistValue parses valid and invalid values',
      () {
        expect(
          StaffNameLanguage.fromAnilistValue('NATIVE'),
          equals(StaffNameLanguage.native),
        );
        expect(
          StaffNameLanguage.fromAnilistValue(' native '),
          equals(StaffNameLanguage.native),
        );
        expect(
          StaffNameLanguage.fromAnilistValue('ROMAJI'),
          equals(StaffNameLanguage.romaji),
        );
        expect(
          StaffNameLanguage.fromAnilistValue('romaji_western'),
          equals(StaffNameLanguage.romajiWestern),
        );
        expect(StaffNameLanguage.fromAnilistValue('ENGLISH'), isNull);
        expect(StaffNameLanguage.fromAnilistValue(''), isNull);
        expect(StaffNameLanguage.fromAnilistValue(null), isNull);
      },
    );

    test(
      'setStaffNameLanguage updates notifier and persists to SharedPreferences',
      () async {
        await AppSettingsService.setStaffNameLanguage(StaffNameLanguage.romaji);
        expect(
          AppSettingsService.staffNameLanguage.value,
          equals(StaffNameLanguage.romaji),
        );

        final prefs = await SharedPreferences.getInstance();
        expect(
          prefs.getString(AppSettingsService.staffNameLanguagePrefKey),
          equals('ROMAJI'),
        );

        await AppSettingsService.setStaffNameLanguage(StaffNameLanguage.native);
        expect(
          AppSettingsService.staffNameLanguage.value,
          equals(StaffNameLanguage.native),
        );
        expect(
          prefs.getString(AppSettingsService.staffNameLanguagePrefKey),
          equals('NATIVE'),
        );
      },
    );

    test(
      'load restores persisted staff name language and falls back to romajiWestern',
      () async {
        SharedPreferences.setMockInitialValues({
          AppSettingsService.staffNameLanguagePrefKey: 'ROMAJI',
        });

        await AppSettingsService.load();
        expect(
          AppSettingsService.staffNameLanguage.value,
          equals(StaffNameLanguage.romaji),
        );

        SharedPreferences.setMockInitialValues({
          AppSettingsService.staffNameLanguagePrefKey: 'INVALID',
        });

        await AppSettingsService.load();
        expect(
          AppSettingsService.staffNameLanguage.value,
          equals(StaffNameLanguage.romajiWestern),
        );
      },
    );

    test(
      'seedStaffNameLanguageFromViewer respects existing local preference unless fromFreshNetwork is true',
      () async {
        SharedPreferences.setMockInitialValues({
          AppSettingsService.staffNameLanguagePrefKey: 'ROMAJI_WESTERN',
        });
        await AppSettingsService.load();

        await AppSettingsService.seedStaffNameLanguageFromViewer('NATIVE');
        expect(
          AppSettingsService.staffNameLanguage.value,
          equals(StaffNameLanguage.romajiWestern),
        );

        await AppSettingsService.seedStaffNameLanguageFromViewer(
          'NATIVE',
          fromFreshNetwork: true,
        );
        expect(
          AppSettingsService.staffNameLanguage.value,
          equals(StaffNameLanguage.native),
        );

        final prefs = await SharedPreferences.getInstance();
        expect(
          prefs.getString(AppSettingsService.staffNameLanguagePrefKey),
          equals('NATIVE'),
        );
      },
    );

    test(
      'seedStaffNameLanguageFromViewer seeds when no local preference exists',
      () async {
        await AppSettingsService.seedStaffNameLanguageFromViewer('ROMAJI');
        expect(
          AppSettingsService.staffNameLanguage.value,
          equals(StaffNameLanguage.romaji),
        );

        final prefs = await SharedPreferences.getInstance();
        expect(
          prefs.getString(AppSettingsService.staffNameLanguagePrefKey),
          equals('ROMAJI'),
        );
      },
    );

    test(
      'displayLanguageListenable notifies when either title or staff name language changes',
      () async {
        var notifications = 0;
        void listener() => notifications++;
        AppSettingsService.displayLanguageListenable.addListener(listener);
        addTearDown(
          () => AppSettingsService.displayLanguageListenable.removeListener(
            listener,
          ),
        );

        await AppSettingsService.setTitleLanguage(TitleLanguage.english);
        expect(notifications, equals(1));

        await AppSettingsService.setStaffNameLanguage(StaffNameLanguage.native);
        expect(notifications, equals(2));
      },
    );

    test('displayAdultContent defaults to false', () {
      expect(AppSettingsService.displayAdultContent.value, isFalse);
    });

    test(
      'setDisplayAdultContent updates notifier and persists to SharedPreferences',
      () async {
        await AppSettingsService.setDisplayAdultContent(true);
        expect(AppSettingsService.displayAdultContent.value, isTrue);

        final prefs = await SharedPreferences.getInstance();
        expect(
          prefs.getBool(AppSettingsService.displayAdultContentPrefKey),
          isTrue,
        );

        await AppSettingsService.setDisplayAdultContent(false);
        expect(AppSettingsService.displayAdultContent.value, isFalse);
        expect(
          prefs.getBool(AppSettingsService.displayAdultContentPrefKey),
          isFalse,
        );
      },
    );

    test(
      'load restores displayAdultContent from SharedPreferences and defaults to false',
      () async {
        SharedPreferences.setMockInitialValues({
          AppSettingsService.displayAdultContentPrefKey: true,
        });
        await AppSettingsService.load();
        expect(AppSettingsService.displayAdultContent.value, isTrue);

        SharedPreferences.setMockInitialValues({});
        await AppSettingsService.load();
        expect(AppSettingsService.displayAdultContent.value, isFalse);
      },
    );

    test(
      'seedDisplayAdultContentFromViewer respects existing local preference unless fromFreshNetwork is true',
      () async {
        SharedPreferences.setMockInitialValues({
          AppSettingsService.displayAdultContentPrefKey: false,
        });
        await AppSettingsService.load();

        await AppSettingsService.seedDisplayAdultContentFromViewer(true);
        expect(AppSettingsService.displayAdultContent.value, isFalse);

        await AppSettingsService.seedDisplayAdultContentFromViewer(
          true,
          fromFreshNetwork: true,
        );
        expect(AppSettingsService.displayAdultContent.value, isTrue);

        final prefs = await SharedPreferences.getInstance();
        expect(
          prefs.getBool(AppSettingsService.displayAdultContentPrefKey),
          isTrue,
        );
      },
    );

    test(
      'seedDisplayAdultContentFromViewer seeds when no local preference exists',
      () async {
        await AppSettingsService.seedDisplayAdultContentFromViewer(true);
        expect(AppSettingsService.displayAdultContent.value, isTrue);

        final prefs = await SharedPreferences.getInstance();
        expect(
          prefs.getBool(AppSettingsService.displayAdultContentPrefKey),
          isTrue,
        );
      },
    );

    test(
      'adult sub-options default to false and persist independently',
      () async {
        expect(AppSettingsService.includeAdultContentInSearch.value, isFalse);
        expect(AppSettingsService.displayAdultActivities.value, isFalse);
        expect(AppSettingsService.includeAdultContentInDiscover.value, isFalse);

        await AppSettingsService.setIncludeAdultContentInSearch(true);
        await AppSettingsService.setDisplayAdultActivities(true);
        await AppSettingsService.setIncludeAdultContentInDiscover(true);

        expect(AppSettingsService.includeAdultContentInSearch.value, isTrue);
        expect(AppSettingsService.displayAdultActivities.value, isTrue);
        expect(AppSettingsService.includeAdultContentInDiscover.value, isTrue);

        final prefs = await SharedPreferences.getInstance();
        expect(
          prefs.getBool(AppSettingsService.includeAdultContentInSearchPrefKey),
          isTrue,
        );
        expect(
          prefs.getBool(AppSettingsService.displayAdultActivitiesPrefKey),
          isTrue,
        );
        expect(
          prefs.getBool(
            AppSettingsService.includeAdultContentInDiscoverPrefKey,
          ),
          isTrue,
        );

        AppSettingsService.resetForTesting();
        expect(AppSettingsService.includeAdultContentInSearch.value, isFalse);
        expect(AppSettingsService.displayAdultActivities.value, isFalse);
        expect(AppSettingsService.includeAdultContentInDiscover.value, isFalse);

        await AppSettingsService.load();
        expect(AppSettingsService.includeAdultContentInSearch.value, isTrue);
        expect(AppSettingsService.displayAdultActivities.value, isTrue);
        expect(AppSettingsService.includeAdultContentInDiscover.value, isTrue);
      },
    );

    test(
      'seeders for adult search and activities respect local prefs unless fromFreshNetwork is true',
      () async {
        SharedPreferences.setMockInitialValues({
          AppSettingsService.includeAdultContentInSearchPrefKey: false,
          AppSettingsService.displayAdultActivitiesPrefKey: false,
        });
        await AppSettingsService.load();

        await AppSettingsService.seedIncludeAdultContentInSearchFromViewer(
          true,
        );
        await AppSettingsService.seedDisplayAdultActivitiesFromViewer(true);
        expect(AppSettingsService.includeAdultContentInSearch.value, isFalse);
        expect(AppSettingsService.displayAdultActivities.value, isFalse);

        await AppSettingsService.seedIncludeAdultContentInSearchFromViewer(
          true,
          fromFreshNetwork: true,
        );
        await AppSettingsService.seedDisplayAdultActivitiesFromViewer(
          true,
          fromFreshNetwork: true,
        );
        expect(AppSettingsService.includeAdultContentInSearch.value, isTrue);
        expect(AppSettingsService.displayAdultActivities.value, isTrue);
      },
    );

    test(
      'effective adult getters gate sub-options by displayAdultContent',
      () async {
        await AppSettingsService.setIncludeAdultContentInSearch(true);
        await AppSettingsService.setDisplayAdultActivities(true);
        await AppSettingsService.setIncludeAdultContentInDiscover(true);

        expect(AppSettingsService.effectiveIncludeAdultInSearch, isFalse);
        expect(AppSettingsService.effectiveDisplayAdultActivities, isFalse);
        expect(AppSettingsService.effectiveIncludeAdultInDiscover, isFalse);

        await AppSettingsService.setDisplayAdultContent(true);
        expect(AppSettingsService.effectiveIncludeAdultInSearch, isTrue);
        expect(AppSettingsService.effectiveDisplayAdultActivities, isTrue);
        expect(AppSettingsService.effectiveIncludeAdultInDiscover, isTrue);
      },
    );
  });
}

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
  });
}

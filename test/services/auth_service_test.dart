import 'package:flutter_test/flutter_test.dart';
import 'package:goodanime/services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'AuthService.saveToken clears stale expiry when expiresInSeconds is null',
    () async {
      await AuthService.saveToken('token-1', expiresInSeconds: 3600);
      expect(await AuthService.getRawToken(), 'token-1');
      expect(await AuthService.getTokenExpiry(), isNotNull);

      await AuthService.saveToken('token-2');
      expect(await AuthService.getRawToken(), 'token-2');
      expect(await AuthService.getTokenExpiry(), isNull);
    },
  );
}

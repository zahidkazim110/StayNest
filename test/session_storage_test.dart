import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:staynest/models/session_storage.dart';
import 'package:staynest/models/user_role.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('there is no signed-in role by default', () async {
    expect(await SessionStorage.signedInRole(), isNull);
  });

  test('saves and clears the signed-in role', () async {
    await SessionStorage.saveSession(UserRole.hostelOwner);
    expect(await SessionStorage.signedInRole(), UserRole.hostelOwner);

    await SessionStorage.saveSession(UserRole.student);
    expect(await SessionStorage.signedInRole(), UserRole.student);

    await SessionStorage.clearSession();
    expect(await SessionStorage.signedInRole(), isNull);
  });

  test('remembers that onboarding was completed', () async {
    expect(await SessionStorage.isOnboardingDone(), isFalse);

    await SessionStorage.markOnboardingDone();
    expect(await SessionStorage.isOnboardingDone(), isTrue);
  });
}

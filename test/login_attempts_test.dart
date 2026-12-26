import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:staynest/models/login_attempts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('is not locked at the start', () async {
    expect(await LoginAttempts.secondsLocked(), 0);
  });

  test('locks after the maximum number of failures', () async {
    final now = DateTime(2026, 1, 1, 12);

    for (var i = 0; i < LoginAttempts.maxAttempts - 1; i++) {
      await LoginAttempts.recordFailure(now: now);
    }
    expect(await LoginAttempts.secondsLocked(now: now), 0);

    await LoginAttempts.recordFailure(now: now);
    expect(
      await LoginAttempts.secondsLocked(now: now),
      LoginAttempts.lockDuration.inSeconds,
    );
  });

  test('unlocks after the lock time has passed', () async {
    final now = DateTime(2026, 1, 1, 12);

    for (var i = 0; i < LoginAttempts.maxAttempts; i++) {
      await LoginAttempts.recordFailure(now: now);
    }

    final later = now.add(LoginAttempts.lockDuration).add(
          const Duration(seconds: 1),
        );
    expect(await LoginAttempts.secondsLocked(now: later), 0);
  });

  test('reset clears the failures', () async {
    final now = DateTime(2026, 1, 1, 12);

    for (var i = 0; i < LoginAttempts.maxAttempts; i++) {
      await LoginAttempts.recordFailure(now: now);
    }
    await LoginAttempts.reset();

    expect(await LoginAttempts.secondsLocked(now: now), 0);
  });
}

import 'package:shared_preferences/shared_preferences.dart';

/// On-device limit on repeated wrong passwords. It slows down guessing in the
/// app, but real protection against brute force needs a server.
class LoginAttempts {
  static const int maxAttempts = 5;
  static const Duration lockDuration = Duration(seconds: 30);

  static const String _countKey = 'staynest_failed_logins';
  static const String _lockKey = 'staynest_login_locked_until';

  /// Seconds left before another attempt is allowed, or 0 when not locked.
  static Future<int> secondsLocked({DateTime? now}) async {
    final prefs = await SharedPreferences.getInstance();
    final lockedUntil = prefs.getInt(_lockKey);

    if (lockedUntil == null) return 0;

    final current = (now ?? DateTime.now()).millisecondsSinceEpoch;
    final remainingMs = lockedUntil - current;

    if (remainingMs <= 0) {
      await prefs.remove(_lockKey);
      await prefs.setInt(_countKey, 0);
      return 0;
    }

    return (remainingMs / 1000).ceil();
  }

  static Future<void> recordFailure({DateTime? now}) async {
    final prefs = await SharedPreferences.getInstance();
    final count = (prefs.getInt(_countKey) ?? 0) + 1;

    if (count >= maxAttempts) {
      final lockedUntil =
          (now ?? DateTime.now()).add(lockDuration).millisecondsSinceEpoch;
      await prefs.setInt(_lockKey, lockedUntil);
      await prefs.setInt(_countKey, 0);
      return;
    }

    await prefs.setInt(_countKey, count);
  }

  static Future<void> reset() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_lockKey);
    await prefs.remove(_countKey);
  }
}

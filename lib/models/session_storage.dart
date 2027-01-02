import 'package:shared_preferences/shared_preferences.dart';

import 'user_role.dart';
import '../core/events/app_event.dart';
import '../core/events/app_events.dart';

/// Remembers whether onboarding was completed and which role is signed in,
/// so the app can reopen where the user left off.
class SessionStorage {
  static const String _roleKey = 'staynest_session_role';
  static const String _onboardingKey = 'staynest_onboarding_done';

  static Future<UserRole?> signedInRole() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_roleKey);

    for (final role in UserRole.values) {
      if (role.name == saved) return role;
    }

    return null;
  }

  static Future<void> saveSession(UserRole role) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_roleKey, role.name);
    AppEvents.fire(AppEventName.userLoggedIn, {'role': role.name});
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_roleKey);
    AppEvents.fire(AppEventName.userLoggedOut);
  }

  static Future<bool> isOnboardingDone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingKey) ?? false;
  }

  static Future<void> markOnboardingDone() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingKey, true);
  }
}

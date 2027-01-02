import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'user_role.dart';
import '../core/events/app_event.dart';
import '../core/events/app_events.dart';

/// Local-only credential storage used while StayNest has no backend.
class AuthStorage {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static const String _emailKey = 'staynest_auth_email';
  static const String _saltKey = 'staynest_auth_salt';
  static const String _hashKey = 'staynest_auth_hash';
  static const String _roleKey = 'staynest_auth_role';
  static const String _versionKey = 'staynest_auth_version';

  /// Version 2 hashes the UTF-8 bytes of the password. Earlier builds hashed
  /// UTF-16 code units, which only matches for plain ASCII passwords.
  static const String _currentVersion = '2';

  static final Pbkdf2 _algorithm = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 100000,
    bits: 256,
  );

  static String _toHex(List<int> bytes) {
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  static List<int> _fromHex(String value) {
    return List.generate(
      value.length ~/ 2,
      (i) => int.parse(value.substring(i * 2, i * 2 + 2), radix: 16),
    );
  }

  static Future<List<int>> _deriveHash(
    String password,
    List<int> salt, {
    bool legacy = false,
  }) async {
    final passwordBytes = legacy ? password.codeUnits : utf8.encode(password);

    final key = await _algorithm.deriveKey(
      secretKey: SecretKey(passwordBytes),
      nonce: salt,
    );

    return key.extractBytes();
  }

  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;

    var difference = 0;
    for (var i = 0; i < a.length; i++) {
      difference |= a[i] ^ b[i];
    }

    return difference == 0;
  }

  static Future<void> saveCredentials(
    String email,
    String password, {
    UserRole? role,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    final random = Random.secure();
    final salt = List<int>.generate(16, (_) => random.nextInt(256));

    final hash = await _deriveHash(password, salt);

    await _storage.write(key: _emailKey, value: normalizedEmail);
    await _storage.write(key: _saltKey, value: _toHex(salt));
    await _storage.write(key: _hashKey, value: _toHex(hash));
    await _storage.write(key: _versionKey, value: _currentVersion);

    if (role != null) {
      await _storage.write(key: _roleKey, value: role.name);
    }
    AppEvents.fire(AppEventName.userSignedUp, {'role': role?.name});
  }

  /// True when an account with this email is already saved on this device.
  static Future<bool> isEmailRegistered(String email) async {
    final savedEmail = await _storage.read(key: _emailKey);

    return savedEmail != null && savedEmail == email.trim().toLowerCase();
  }

  /// The role this account was registered with, or null for accounts created
  /// before roles were stored.
  static Future<UserRole?> registeredRole() async {
    final saved = await _storage.read(key: _roleKey);

    for (final role in UserRole.values) {
      if (role.name == saved) return role;
    }

    return null;
  }

  static Future<bool> resetPassword(
    String email,
    String newPassword,
  ) async {
    final savedEmail = await _storage.read(key: _emailKey);

    if (savedEmail == null || email.trim().toLowerCase() != savedEmail) {
      return false;
    }

    final role = await registeredRole();
    await saveCredentials(email, newPassword, role: role);
    return true;
  }

  static Future<bool> verifyCredentials(
    String email,
    String password,
  ) async {
    final savedEmail = await _storage.read(key: _emailKey);
    final savedSalt = await _storage.read(key: _saltKey);
    final savedHash = await _storage.read(key: _hashKey);

    if (savedEmail == null || savedSalt == null || savedHash == null) {
      return false;
    }

    if (email.trim().toLowerCase() != savedEmail) {
      return false;
    }

    final salt = _fromHex(savedSalt);
    final expectedHash = _fromHex(savedHash);
    final savedVersion = await _storage.read(key: _versionKey);

    var matches = _constantTimeEquals(
      await _deriveHash(password, salt),
      expectedHash,
    );

    // Accounts created by older builds may use the legacy hashing input.
    if (!matches && savedVersion != _currentVersion) {
      matches = _constantTimeEquals(
        await _deriveHash(password, salt, legacy: true),
        expectedHash,
      );
    }

    // Upgrade older accounts to the current format after a good login.
    if (matches && savedVersion != _currentVersion) {
      await saveCredentials(
        email,
        password,
        role: await registeredRole(),
      );
    }

    return matches;
  }
}

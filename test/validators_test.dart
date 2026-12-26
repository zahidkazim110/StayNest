import 'package:flutter_test/flutter_test.dart';
import 'package:staynest/core/utils/validators.dart';

void main() {
  group('Validators.email', () {
    test('rejects empty and malformed addresses', () {
      expect(Validators.email(null), 'Email is required');
      expect(Validators.email('   '), 'Email is required');
      expect(Validators.email('student'), isNotNull);
      expect(Validators.email('student@mail'), isNotNull);
      expect(Validators.email('abc@'), 'Enter a valid email address');
      expect(Validators.email('@gmail.com'), 'Enter a valid email address');
    });

    test('accepts a normal address', () {
      expect(Validators.email('student@example.com'), isNull);
      expect(Validators.email('  student@example.com  '), isNull);
    });
  });

  group('Validators.password', () {
    test('requires a minimum length', () {
      expect(Validators.password('abc123'), isNotNull);
    });

    test('requires a letter and a number', () {
      expect(Validators.password('abcdefgh'), isNotNull);
      expect(Validators.password('12345678'), isNotNull);
    });

    test('accepts a strong enough password', () {
      expect(Validators.password('stayNest2026'), isNull);
    });

    test('uses the custom empty message', () {
      expect(
        Validators.password('', emptyMessage: 'Enter a new password'),
        'Enter a new password',
      );
    });
  });

  group('Validators.confirmPassword', () {
    test('must match the original', () {
      expect(Validators.confirmPassword('abc12345', 'abc12345'), isNull);
      expect(Validators.confirmPassword('abc12345', 'other123'), isNotNull);
      expect(Validators.confirmPassword('', 'abc12345'), isNotNull);
    });
  });

  group('Validators.phone', () {
    test('checks digit count', () {
      expect(Validators.phone('0300 1234567'), isNull);
      expect(Validators.phone('12345'), isNotNull);
      expect(Validators.phone(''), isNotNull);
    });
  });

  group('Validators.fullName', () {
    test('needs at least three characters', () {
      expect(Validators.fullName('Al'), isNotNull);
      expect(Validators.fullName('Ali'), isNull);
    });
  });
}

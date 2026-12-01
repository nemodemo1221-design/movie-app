import 'package:flutter_test/flutter_test.dart';
import 'package:movie_app/core/utils/app_validators.dart';

void main() {
  group('AppValidators.validateName', () {
    test('returns error when empty or too short', () {
      expect(AppValidators.validateName(''), isNotNull);
      expect(AppValidators.validateName('  '), isNotNull);
      expect(AppValidators.validateName('Jo'), isNotNull);
    });

    test('returns null for valid name', () {
      expect(AppValidators.validateName('Ali'), isNull);
      expect(AppValidators.validateName('John Doe'), isNull);
    });
  });

  group('AppValidators.validateEmail', () {
    test('returns error for empty or malformed email', () {
      expect(AppValidators.validateEmail(''), isNotNull);
      expect(AppValidators.validateEmail('invalid'), isNotNull);
      expect(AppValidators.validateEmail('user@domain'), isNotNull);
    });

    test('returns null for valid email', () {
      expect(AppValidators.validateEmail('user@example.com'), isNull);
    });
  });

  group('AppValidators.validatePassword', () {
    test('returns error when weak password', () {
      expect(AppValidators.validatePassword(''), isNotNull);
      expect(AppValidators.validatePassword('Short1!'), isNotNull);
      expect(AppValidators.validatePassword('nouppercase1!'), isNotNull);
      expect(AppValidators.validatePassword('NOLOWERCASE1!'), isNotNull);
      expect(AppValidators.validatePassword('NoDigitsHere!'), isNotNull);
      expect(AppValidators.validatePassword('NoSpecialChar1'), isNotNull);
    });

    test('returns null for strong password', () {
      expect(AppValidators.validatePassword('StrongPass1!'), isNull);
    });
  });

  group('AppValidators.validateConfirmPassword', () {
    test('returns error when empty or mismatched', () {
      expect(
        AppValidators.validateConfirmPassword('', 'StrongPass1!'),
        isNotNull,
      );
      expect(
        AppValidators.validateConfirmPassword('Different1!', 'StrongPass1!'),
        isNotNull,
      );
    });

    test('returns null when passwords match', () {
      expect(
        AppValidators.validateConfirmPassword('StrongPass1!', 'StrongPass1!'),
        isNull,
      );
    });
  });

  group('AppValidators.validatePhone', () {
    test('returns error for empty or invalid phone', () {
      expect(AppValidators.validatePhone(''), isNotNull);
      expect(AppValidators.validatePhone('12345'), isNotNull);
      expect(AppValidators.validatePhone('abc12345678'), isNotNull);
    });

    test('returns null for valid phone numbers', () {
      expect(AppValidators.validatePhone('01012345678'), isNull);
      expect(AppValidators.validatePhone('+201012345678'), isNull);
    });
  });
}

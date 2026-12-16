import 'package:nectar/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators.email', () {
    test('accepts a valid email', () {
      expect(Validators.email('user@example.com'), isNull);
    });

    test('rejects empty and malformed emails', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('not-an-email'), isNotNull);
      expect(Validators.email('missing@domain'), isNotNull);
    });
  });

  group('Validators.password', () {
    test('rejects passwords shorter than 6 characters', () {
      expect(Validators.password('12345'), isNotNull);
      expect(Validators.password('123456'), isNull);
    });
  });

  group('Validators.confirmPassword', () {
    test('requires a match with the password', () {
      expect(Validators.confirmPassword('secret1', 'secret1'), isNull);
      expect(Validators.confirmPassword('secret2', 'secret1'), isNotNull);
    });
  });
}

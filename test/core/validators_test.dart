import 'package:flutter_test/flutter_test.dart';
import 'package:loka/core/utils/validators.dart';

void main() {
  group('LokaValidators', () {
    test('validates email addresses', () {
      expect(LokaValidators.email(''), isNotNull);
      expect(LokaValidators.email('invalid-email'), isNotNull);
      expect(LokaValidators.email('alya@loka.app'), isNull);
    });

    test('validates password strength', () {
      expect(LokaValidators.password(''), isNotNull);
      expect(LokaValidators.password('short1'), isNotNull);
      expect(LokaValidators.password('lettersonly'), isNotNull);
      expect(LokaValidators.password('12345678'), isNotNull);
      expect(LokaValidators.password('SafePass1'), isNull);
    });

    test('validates confirm password', () {
      expect(LokaValidators.confirmPassword('', 'SafePass1'), isNotNull);
      expect(
        LokaValidators.confirmPassword('Mismatch1', 'SafePass1'),
        isNotNull,
      );
      expect(LokaValidators.confirmPassword('SafePass1', 'SafePass1'), isNull);
    });

    test('validates username rules', () {
      expect(LokaValidators.username('ab'), isNotNull);
      expect(LokaValidators.username('user name'), isNotNull);
      expect(LokaValidators.username('alya_pratama_01'), isNull);
    });

    test('validates display name length', () {
      expect(LokaValidators.displayName('A'), isNotNull);
      expect(LokaValidators.displayName('Alya Pratama'), isNull);
    });
  });
}

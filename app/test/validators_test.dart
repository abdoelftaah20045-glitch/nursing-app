import 'package:flutter_test/flutter_test.dart';
import 'package:nursing_app/features/auth/validators.dart';

void main() {
  group('البريد', () {
    test('مطلوب', () => expect(validateEmail(''), FieldError.required));
    test(
      'صيغة خاطئة',
      () => expect(validateEmail('nurse@'), FieldError.invalidEmail),
    );
    test(
      'صيغة صحيحة',
      () => expect(validateEmail('nurse@example.com'), isNull),
    );
    test('يقبل المسافات حول البريد', () {
      expect(validateEmail('  nurse@example.com '), isNull);
    });
  });

  group('كلمة المرور', () {
    test('مطلوبة', () => expect(validatePassword(null), FieldError.required));
    test(
      'قصيرة',
      () => expect(validatePassword('1234567'), FieldError.passwordTooShort),
    );
    test(
      'ثمانية أحرف كافية',
      () => expect(validatePassword('12345678'), isNull),
    );
  });

  group('الاسم', () {
    test('مطلوب', () => expect(validateFullName('   '), FieldError.required));
    test('طويل جدًا', () {
      expect(validateFullName('ا' * 121), FieldError.tooLong);
    });
    test('صحيح', () => expect(validateFullName('أحمد علي'), isNull));
  });

  group('الهاتف', () {
    test('اختياري', () => expect(validateOptionalPhone(''), isNull));
    test('بلا رمز دولة', () {
      expect(validateOptionalPhone('01012345678'), FieldError.invalidPhone);
    });
    test('صيغة دولية صحيحة', () {
      expect(validateOptionalPhone('+201012345678'), isNull);
    });
  });
}

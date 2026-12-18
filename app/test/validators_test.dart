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
      expect(validateOptionalPhone('01012345678'), isNull);
      expect(validateOptionalPhone('abc'), FieldError.invalidPhone);
      expect(validateOptionalPhone('+'), FieldError.invalidPhone);
    });
    test('صيغة دولية صحيحة', () {
      expect(validateOptionalPhone('+201012345678'), isNull);
    });
  });

  group('normalizePhone', () {
    test('يحوّل الرقم المحلي المصري إلى +20', () {
      expect(normalizePhone('01012345678'), '+201012345678');
      expect(normalizePhone('1012345678'), '+201012345678');
    });

    test('يقبل + و00 ويتجاهل المسافات والشرطات', () {
      expect(normalizePhone('+20 101 234 5678'), '+201012345678');
      expect(normalizePhone('00201012345678'), '+201012345678');
      expect(normalizePhone('+20-101-234-5678'), '+201012345678');
      expect(normalizePhone('(010) 1234 5678'), '+201012345678');
    });

    test('الفاضي يفضل فاضي', () {
      expect(normalizePhone(''), '');
      expect(normalizePhone(null), '');
      expect(normalizePhone('   '), '');
    });
  });
}

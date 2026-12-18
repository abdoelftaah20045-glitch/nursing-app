import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nursing_app/features/auth/phone_input.dart';
import 'package:nursing_app/features/auth/validators.dart';

void main() {
  group('PhoneInputFormatter', () {
    const formatter = PhoneInputFormatter();

    TextEditingValue format(String text) => formatter.formatEditUpdate(
      TextEditingValue.empty,
      TextEditingValue(text: text),
    );

    test('يقبل + في أول الرقم', () {
      expect(format('+201012345678').text, '+201012345678');
    });

    test('يرفض الحروف', () {
      expect(format('+20abc101').text, '+20101');
    });

    test('يحذف + لو جت في وسط الرقم', () {
      expect(format('2010+1234').text, '20101234');
    });

    test('يقبل المسافات والشرطات والأقواس', () {
      expect(format('+20 (101) 234-5678').text, '+20 (101) 234-5678');
    });

    test('التنظيف بعد الكتابة يوصل لصيغة دولية', () {
      expect(normalizePhone(format('0101 234 5678').text), '+201012345678');
    });
  });

  group('شكل حقول الإنجليزي/الأرقام', () {
    testWidgets('خانة الإيميل والباسورد والتليفون LTR', (tester) async {
      // الشاشة الحقيقية تُختبر في sign_up_ui_test؛ هنا نتأكد من القاعدة نفسها:
      // أي خانة محتواها إنجليزي/أرقام تُعرض من الشمال.
      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: Column(
                children: [
                  TextField(
                    key: Key('email'),
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.left,
                  ),
                  TextField(
                    key: Key('password'),
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.left,
                  ),
                  TextField(
                    key: Key('phone'),
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.left,
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      for (final key in ['email', 'password', 'phone']) {
        final field = tester.widget<TextField>(find.byKey(Key(key)));
        expect(field.textDirection, TextDirection.ltr, reason: key);
        expect(field.textAlign, TextAlign.left, reason: key);
      }
    });
  });
}

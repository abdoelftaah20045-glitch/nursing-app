import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes/fake_auth_repository.dart';
import 'fakes/fake_profile_repository.dart';
import 'support/pump_app.dart';

void main() {
  testWidgets('خطأ بيانات الدخول يظهر برسالة مترجمة', (tester) async {
    final auth = FakeAuthRepository()..failSignIn = true;
    addTearDown(auth.dispose);

    await pumpApp(tester, auth: auth, profiles: FakeProfileRepository());

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'nurse@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');
    await tester.tap(find.widgetWithText(FilledButton, 'دخول'));
    await tester.pumpAndSettle();

    expect(find.text('البريد أو كلمة المرور غير صحيحة'), findsOneWidget);
  });

  testWidgets('نموذج الدخول الفارغ يُظهر أخطاء الحقول', (tester) async {
    final auth = FakeAuthRepository();
    addTearDown(auth.dispose);

    await pumpApp(tester, auth: auth, profiles: FakeProfileRepository());

    await tester.tap(find.widgetWithText(FilledButton, 'دخول'));
    await tester.pumpAndSettle();

    expect(find.text('هذا الحقل مطلوب'), findsNWidgets(2));
  });

  testWidgets('التسجيل يرسل نوع الحساب ويطلب تأكيد البريد', (tester) async {
    final auth = FakeAuthRepository()..autoConfirmSignUp = false;
    addTearDown(auth.dispose);

    await pumpApp(tester, auth: auth, profiles: FakeProfileRepository());

    await tester.tap(find.text('إنشاء حساب جديد'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'مريم أحمد');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'nurse@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(2), '+201012345678');
    await tester.enterText(find.byType(TextFormField).at(3), 'password123');

    await tester.tap(find.text('ممرض'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'إنشاء الحساب'));
    await tester.pumpAndSettle();

    expect(auth.lastSignUp?['requestedRole'], 'nurse');
    expect(auth.lastSignUp?['email'], 'nurse@example.com');
    expect(auth.lastSignUp?['phone'], '+201012345678');
    expect(find.text('تأكيد البريد الإلكتروني'), findsOneWidget);
  });

  testWidgets('رقم محلي يُحوّل تلقائيًا إلى +20 قبل الإرسال', (tester) async {
    final auth = FakeAuthRepository();
    addTearDown(auth.dispose);

    await pumpApp(tester, auth: auth, profiles: FakeProfileRepository());

    await tester.tap(find.text('إنشاء حساب جديد'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'مريم أحمد');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'nurse@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(2), '01012345678');
    await tester.enterText(find.byType(TextFormField).at(3), 'password123');

    await tester.tap(find.widgetWithText(FilledButton, 'إنشاء الحساب'));
    await tester.pumpAndSettle();

    expect(auth.lastSignUp?['phone'], '+201012345678');
  });

  testWidgets('علامة + مقبولة في خانة التليفون', (tester) async {
    final auth = FakeAuthRepository();
    addTearDown(auth.dispose);

    await pumpApp(tester, auth: auth, profiles: FakeProfileRepository());

    await tester.tap(find.text('إنشاء حساب جديد'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'مريم أحمد');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'nurse@example.com',
    );
    await tester.enterText(
      find.byType(TextFormField).at(2),
      '+20 101 234 5678',
    );
    await tester.enterText(find.byType(TextFormField).at(3), 'password123');

    await tester.tap(find.widgetWithText(FilledButton, 'إنشاء الحساب'));
    await tester.pumpAndSettle();

    expect(auth.lastSignUp?['phone'], '+201012345678');
  });
}

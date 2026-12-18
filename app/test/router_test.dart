import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nursing_app/core/config/app_environment.dart';
import 'package:nursing_app/data/models/account.dart';
import 'package:nursing_app/data/models/profile.dart';
import 'package:nursing_app/data/models/user_role.dart';

import 'fakes/fake_auth_repository.dart';
import 'fakes/fake_profile_repository.dart';
import 'support/pump_app.dart';

const String userId = 'user-1';
const AuthSession session = AuthSession(
  userId: userId,
  email: 'user@example.com',
);

Profile profile(String name) => Profile(
  id: userId,
  fullName: name,
  phone: null,
  locale: 'ar',
  isActive: true,
);

void main() {
  testWidgets('الزائر يرى شاشة تسجيل الدخول', (tester) async {
    final auth = FakeAuthRepository();
    addTearDown(auth.dispose);
    await pumpApp(tester, auth: auth, profiles: FakeProfileRepository());

    expect(find.text('تسجيل الدخول'), findsWidgets);
    expect(find.widgetWithText(FilledButton, 'دخول'), findsOneWidget);
  });

  testWidgets('المريض المسجّل يصل إلى شاشته الرئيسية', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final profiles = FakeProfileRepository(
      profiles: {userId: profile('مريم')},
      roles: {
        userId: const [UserRole.patient],
      },
    );

    await pumpApp(tester, auth: auth, profiles: profiles);

    expect(find.text('ابحث عن ممرض'), findsWidgets);
    expect(find.textContaining('مريم'), findsWidgets);
  });

  testWidgets('الممرض يرى شاشته الخاصة', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final profiles = FakeProfileRepository(
      profiles: {userId: profile('أحمد')},
      roles: {
        userId: const [UserRole.nurse],
      },
    );

    await pumpApp(tester, auth: auth, profiles: profiles);

    expect(find.text('طلباتي'), findsWidgets);
  });

  testWidgets('حساب بلا دور يرى شاشة "غير مهيأ"', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final profiles = FakeProfileRepository(
      profiles: {userId: profile('بلا دور')},
    );

    await pumpApp(tester, auth: auth, profiles: profiles);

    expect(find.text('الحساب غير مهيأ'), findsOneWidget);
  });

  testWidgets('فشل قراءة الحساب يظهر كخطأ قابل لإعادة المحاولة', (
    tester,
  ) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final profiles = FakeProfileRepository()..failWithNetwork = true;

    await pumpApp(tester, auth: auth, profiles: profiles);

    expect(
      find.text('تعذّر الوصول إلى الخادم. تحقق من الاتصال.'),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(OutlinedButton, 'إعادة المحاولة'),
      findsOneWidget,
    );
  });

  testWidgets('نسخة بلا إعدادات تقول ذلك بوضوح بدل أن تتعطل', (tester) async {
    final auth = FakeAuthRepository();
    addTearDown(auth.dispose);
    await pumpApp(
      tester,
      auth: auth,
      profiles: FakeProfileRepository(),
      environment: const AppEnvironment(flavor: AppFlavor.development),
    );

    expect(
      find.text('إعدادات الاتصال بالخادم غير موجودة في هذه النسخة'),
      findsOneWidget,
    );
  });

  testWidgets('تسجيل الخروج من شاشة الحساب يعيد إلى الدخول', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final profiles = FakeProfileRepository(
      profiles: {userId: profile('مريم')},
      roles: {
        userId: const [UserRole.patient],
      },
    );

    await pumpApp(tester, auth: auth, profiles: profiles);

    await tester.tap(find.byIcon(Icons.account_circle_outlined));
    await tester.pumpAndSettle();
    expect(find.text('حسابي'), findsWidgets);

    await tester.drag(find.byType(ListView), const Offset(0, -800));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تسجيل الخروج'));
    await tester.pumpAndSettle();

    expect(auth.signOutCount, 1);
    expect(find.widgetWithText(FilledButton, 'دخول'), findsOneWidget);
  });
}

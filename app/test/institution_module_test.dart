import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nursing_app/data/models/account.dart';
import 'package:nursing_app/data/models/institution.dart';
import 'package:nursing_app/data/models/profile.dart';
import 'package:nursing_app/data/models/user_role.dart';

import 'fakes/fake_auth_repository.dart';
import 'fakes/fake_institution_repository.dart';
import 'fakes/fake_profile_repository.dart';
import 'support/pump_app.dart';

const String userId = 'user-1';
const AuthSession session = AuthSession(userId: userId, email: 's@example.com');

Profile profile() => const Profile(
  id: userId,
  fullName: 'منى',
  phone: null,
  locale: 'ar',
  isActive: true,
);

FakeProfileRepository staffProfileRepo(UserRole role) => FakeProfileRepository(
  profiles: {userId: profile()},
  roles: {
    userId: [role],
  },
);

void main() {
  testWidgets('موظف بلا مؤسسة يصل لشاشة التسجيل ويسجّل مؤسسة', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final institutions = FakeInstitutionRepository();

    await pumpApp(
      tester,
      auth: auth,
      profiles: staffProfileRepo(UserRole.agencyStaff),
      institution: institutions,
    );

    await tester.tap(find.text('ملف المؤسسة'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('حسابك غير مرتبط بمؤسسة بعد'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'تسجيل مؤسسة'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'وكالة النور');
    await tester.enterText(find.byType(TextFormField).at(3), 'الإسكندرية');
    await tester.tap(find.widgetWithText(FilledButton, 'حفظ'));
    await tester.pumpAndSettle();

    expect(institutions.registrations, hasLength(1));
    expect(institutions.registrations.single['name'], 'وكالة النور');
    expect(institutions.registrations.single['type'], 'agency');
    expect(institutions.registrations.single['city'], 'الإسكندرية');
    expect(
      find.text('تم إرسال طلب تسجيل المؤسسة، وهو بانتظار الاعتماد'),
      findsOneWidget,
    );
  });

  testWidgets('ملف المؤسسة يعرض الحالة والبيانات', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final institutions = FakeInstitutionRepository(
      institution: const Institution(
        id: 'inst-1',
        name: 'مستشفى الرحمة',
        type: 'hospital',
        status: 'active',
        contactEmail: 'info@example.com',
        city: 'القاهرة',
      ),
    );

    await pumpApp(
      tester,
      auth: auth,
      profiles: staffProfileRepo(UserRole.hospitalStaff),
      institution: institutions,
    );

    await tester.tap(find.text('ملف المؤسسة'));
    await tester.pumpAndSettle();

    expect(find.text('مستشفى الرحمة'), findsOneWidget);
    expect(find.text('معتمدة'), findsOneWidget);
    expect(find.text('مستشفى'), findsOneWidget);
    expect(find.text('info@example.com'), findsOneWidget);
    expect(find.text('القاهرة'), findsOneWidget);
  });

  testWidgets('تسجيل مؤسسة من نوع مستشفى يرسل النوع الصحيح', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final institutions = FakeInstitutionRepository();

    await pumpApp(
      tester,
      auth: auth,
      profiles: staffProfileRepo(UserRole.hospitalStaff),
      institution: institutions,
    );

    await tester.tap(find.text('ملف المؤسسة'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'تسجيل مؤسسة'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'مستشفى الرحمة');
    await tester.tap(find.text('وكالة تمريض'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('مستشفى').last);
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'حفظ'));
    await tester.pumpAndSettle();

    expect(institutions.registrations, hasLength(1));
    expect(institutions.registrations.single['type'], 'hospital');
  });
}

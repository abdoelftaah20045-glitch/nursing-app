import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nursing_app/data/models/account.dart';
import 'package:nursing_app/data/models/institution.dart';
import 'package:nursing_app/data/models/nurse_profile.dart';
import 'package:nursing_app/data/models/profile.dart';
import 'package:nursing_app/data/models/service_catalog.dart';
import 'package:nursing_app/data/models/user_role.dart';

import 'fakes/fake_auth_repository.dart';
import 'fakes/fake_catalog_admin_repository.dart';
import 'fakes/fake_catalog_repository.dart';
import 'fakes/fake_institution_repository.dart';
import 'fakes/fake_nurse_repository.dart';
import 'fakes/fake_profile_repository.dart';
import 'support/pump_app.dart';

const String userId = 'user-1';
const AuthSession session = AuthSession(userId: userId, email: 'r@example.com');

Profile profile() => const Profile(
  id: userId,
  fullName: 'ريم',
  phone: null,
  locale: 'ar',
  isActive: true,
);

FakeCatalogRepository catalogFake() => FakeCatalogRepository(
  categories: const [
    ServiceCategory(id: 'cat-1', nameAr: 'العناية', nameEn: 'Care'),
  ],
  services: const [
    CatalogService(
      id: 'svc-1',
      categoryId: 'cat-1',
      nameAr: 'تغيير ضماد',
      nameEn: 'Dressing change',
      requiredCredentialKind: 'license',
    ),
    CatalogService(
      id: 'svc-2',
      categoryId: 'cat-1',
      nameAr: 'قياس ضغط',
      nameEn: 'Blood pressure',
    ),
  ],
);

FakeProfileRepository roleRepo(UserRole role) => FakeProfileRepository(
  profiles: {userId: profile()},
  roles: {
    userId: [role],
  },
);

void main() {
  testWidgets('الممرض الموثّق يرى ما يستطيع تقديمه', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final nurse = FakeNurseRepository(
      profile: const NurseProfile(
        providerId: 'provider-1',
        verificationStatus: 'verified',
      ),
      credentials: [
        const NurseCredential(
          id: 'cred-1',
          kind: 'license',
          title: 'ترخيص',
          verificationStatus: 'verified',
        ),
      ],
    );

    await pumpApp(
      tester,
      auth: auth,
      profiles: roleRepo(UserRole.nurse),
      nurse: nurse,
      catalog: catalogFake(),
    );

    await tester.tap(find.text('الخدمات').first);
    await tester.pumpAndSettle();

    expect(find.text('الخدمات التي أستطيع تقديمها'), findsOneWidget);
    expect(find.textContaining('يمكنك تقديمها'), findsNWidgets(2));

    await tester.tap(find.text('الخدمات التي أستطيع تقديمها'));
    await tester.pumpAndSettle();
    expect(find.text('تغيير ضماد'), findsOneWidget);
    expect(find.text('قياس ضغط'), findsOneWidget);
  });

  testWidgets('ممرض بلا المؤهل المطلوب يرى تنبيه المؤهل', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final nurse = FakeNurseRepository(
      profile: const NurseProfile(
        providerId: 'provider-1',
        verificationStatus: 'verified',
      ),
    );

    await pumpApp(
      tester,
      auth: auth,
      profiles: roleRepo(UserRole.nurse),
      nurse: nurse,
      catalog: catalogFake(),
    );

    await tester.tap(find.text('الخدمات').first);
    await tester.pumpAndSettle();

    expect(find.textContaining('تحتاج مؤهلًا غير مسجّل عندك'), findsOneWidget);
  });

  testWidgets('المشرف العام يضيف خدمة للكتالوج', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final admin = FakeCatalogAdminRepository(
      categories: const [
        ServiceCategory(id: 'cat-1', nameAr: 'العناية', nameEn: 'Care'),
      ],
    );

    await pumpApp(
      tester,
      auth: auth,
      profiles: roleRepo(UserRole.superAdmin),
      catalogAdmin: admin,
      catalog: catalogFake(),
    );

    await tester.tap(find.text('إدارة الكتالوج'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إضافة خدمة'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'سحب دم');
    await tester.enterText(find.byType(TextField).at(1), 'Blood draw');
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'حفظ'),
      ),
    );
    await tester.pumpAndSettle();

    expect(admin.createdServices, hasLength(1));
    expect(admin.createdServices.single.nameAr, 'سحب دم');
  });

  testWidgets('المؤسسة تضيف خدمة وتحدد سعرها', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final admin = FakeCatalogAdminRepository();

    await pumpApp(
      tester,
      auth: auth,
      profiles: roleRepo(UserRole.agencyStaff),
      institution: FakeInstitutionRepository(
        institution: const Institution(
          id: 'inst-1',
          name: 'وكالة النور',
          type: 'agency',
          status: 'active',
        ),
      ),
      catalogAdmin: admin,
      catalog: catalogFake(),
    );

    await tester.tap(find.text('ملف المؤسسة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('خدمات المؤسسة'));
    await tester.pumpAndSettle();

    expect(find.text('لم تُضف خدمات للمؤسسة بعد'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'إضافة خدمة'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'حفظ'),
      ),
    );
    await tester.pumpAndSettle();

    expect(admin.addedInstitutionServices, hasLength(1));
    expect(admin.addedInstitutionServices.single.institutionId, 'inst-1');
  });

  testWidgets('المؤسسة تضيف قسمًا وتحذفه', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final admin = FakeCatalogAdminRepository();

    await pumpApp(
      tester,
      auth: auth,
      profiles: roleRepo(UserRole.hospitalStaff),
      institution: FakeInstitutionRepository(
        institution: const Institution(
          id: 'inst-1',
          name: 'مستشفى الرحمة',
          type: 'hospital',
          status: 'active',
        ),
      ),
      catalogAdmin: admin,
    );

    await tester.tap(find.text('ملف المؤسسة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الأقسام'));
    await tester.pumpAndSettle();

    expect(find.text('لا توجد أقسام بعد'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'إضافة قسم'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'الطوارئ');
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'حفظ'),
      ),
    );
    await tester.pumpAndSettle();

    expect(admin.departments, hasLength(1));
    expect(find.text('الطوارئ'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    expect(admin.departments, isEmpty);
  });
}

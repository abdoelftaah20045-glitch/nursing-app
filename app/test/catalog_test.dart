import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nursing_app/data/models/account.dart';
import 'package:nursing_app/data/models/profile.dart';
import 'package:nursing_app/data/models/service_catalog.dart';
import 'package:nursing_app/data/models/user_role.dart';

import 'fakes/fake_auth_repository.dart';
import 'fakes/fake_catalog_repository.dart';
import 'fakes/fake_profile_repository.dart';
import 'support/pump_app.dart';

const String userId = 'user-1';
const AuthSession session = AuthSession(userId: userId, email: 'p@example.com');

Profile profile() => const Profile(
  id: userId,
  fullName: 'سالم',
  phone: null,
  locale: 'ar',
  isActive: true,
);

FakeProfileRepository patientProfileRepo() => FakeProfileRepository(
  profiles: {userId: profile()},
  roles: {
    userId: const [UserRole.patient],
  },
);

FakeCatalogRepository catalogFake() => FakeCatalogRepository(
  categories: const [
    ServiceCategory(
      id: 'cat-1',
      nameAr: 'العناية بالجروح',
      nameEn: 'Wound care',
    ),
    ServiceCategory(id: 'cat-2', nameAr: 'الحقن', nameEn: 'Injections'),
  ],
  services: const [
    CatalogService(
      id: 'svc-1',
      categoryId: 'cat-1',
      nameAr: 'تغيير ضماد',
      nameEn: 'Dressing change',
      descriptionAr: 'تنظيف الجرح وتغيير الضماد في المنزل.',
      durationMinutes: 30,
      requiresDocument: true,
      suppliesRequired: ['شاش', 'قفازات'],
      locations: ['home'],
      requiredCredentialKind: 'nursing_license',
    ),
    CatalogService(
      id: 'svc-2',
      categoryId: 'cat-2',
      nameAr: 'حقن عضلي',
      nameEn: 'Intramuscular injection',
      durationMinutes: 15,
      locations: ['home', 'center'],
    ),
  ],
);

void main() {
  testWidgets('الكتالوج يعرض الخدمات ويصفّي بالفئة', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final catalog = catalogFake();

    await pumpApp(
      tester,
      auth: auth,
      profiles: patientProfileRepo(),
      catalog: catalog,
    );

    await tester.tap(find.text('حقن ومحاليل').first);
    await tester.pumpAndSettle();

    expect(find.text('تغيير ضماد'), findsOneWidget);
    expect(find.text('حقن عضلي'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'الحقن'));
    await tester.pumpAndSettle();

    expect(catalog.lastCategoryId, 'cat-2');
    expect(find.text('حقن عضلي'), findsOneWidget);
    expect(find.text('تغيير ضماد'), findsNothing);
  });

  testWidgets('البحث النصي يصل للمستودع', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final catalog = catalogFake();

    await pumpApp(
      tester,
      auth: auth,
      profiles: patientProfileRepo(),
      catalog: catalog,
    );

    await tester.tap(find.text('حقن ومحاليل').first);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'ضماد');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(catalog.lastQuery, 'ضماد');
    expect(find.text('تغيير ضماد'), findsOneWidget);
    expect(find.text('حقن عضلي'), findsNothing);
  });

  testWidgets('تفاصيل الخدمة تعرض المدة والمستلزمات والأماكن', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);

    await pumpApp(
      tester,
      auth: auth,
      profiles: patientProfileRepo(),
      catalog: catalogFake(),
    );

    await tester.tap(find.text('حقن ومحاليل').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('تغيير ضماد'));
    await tester.pumpAndSettle();

    expect(find.text('تنظيف الجرح وتغيير الضماد في المنزل.'), findsOneWidget);
    expect(find.text('30 دقيقة'), findsOneWidget);
    expect(find.text('المنزل'), findsOneWidget);
    expect(find.text('يتطلب مستندًا طبيًا'), findsOneWidget);
    expect(find.text('شاش · قفازات'), findsOneWidget);
    expect(find.text('nursing_license'), findsOneWidget);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nursing_app/data/models/account.dart';
import 'package:nursing_app/data/models/institution_directory.dart';
import 'package:nursing_app/data/models/profile.dart';
import 'package:nursing_app/data/models/user_role.dart';

import 'fakes/fake_auth_repository.dart';
import 'fakes/fake_directory_repository.dart';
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

FakeDirectoryRepository directoryFake() => FakeDirectoryRepository(
  institutions: const [
    DirectoryInstitution(
      id: 'inst-1',
      name: 'وكالة النور',
      type: 'agency',
      city: 'الإسكندرية',
      nursesCount: 12,
      servicesCount: 6,
    ),
    DirectoryInstitution(
      id: 'inst-2',
      name: 'مستشفى الرحمة',
      type: 'hospital',
      city: 'القاهرة',
    ),
  ],
);

void main() {
  testWidgets('المريض يتصفح دليل المؤسسات ويبحث فيه', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final directory = directoryFake();

    await pumpApp(
      tester,
      auth: auth,
      profiles: patientProfileRepo(),
      directory: directory,
    );

    await tester.tap(find.text('المؤسسات').first);
    await tester.pumpAndSettle();

    expect(find.text('وكالة النور'), findsOneWidget);
    expect(find.text('مستشفى الرحمة'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'القاهرة');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(directory.lastSearch, 'القاهرة');
    expect(find.text('مستشفى الرحمة'), findsOneWidget);
    expect(find.text('وكالة النور'), findsNothing);
  });

  testWidgets('المريض يرسل طلب خدمة للمؤسسة ويظهر في طلباته', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final directory = directoryFake();

    await pumpApp(
      tester,
      auth: auth,
      profiles: patientProfileRepo(),
      directory: directory,
    );

    await tester.tap(find.text('المؤسسات').first);
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(TextButton, 'طلب خدمة').first);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).last, 'مطلوب تغيير ضماد');
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'طلب خدمة'),
      ),
    );
    await tester.pumpAndSettle();

    expect(directory.created, hasLength(1));
    expect(directory.created.single.institutionId, 'inst-1');
    expect(directory.created.single.notes, 'مطلوب تغيير ضماد');
    expect(find.text('طلباتي للمؤسسات'), findsOneWidget);
    expect(find.textContaining('مطلوب تغيير ضماد'), findsOneWidget);
  });

  testWidgets('دليل فاضي يعرض رسالة واضحة', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);

    await pumpApp(
      tester,
      auth: auth,
      profiles: patientProfileRepo(),
      directory: FakeDirectoryRepository(),
    );

    await tester.tap(find.text('المؤسسات').first);
    await tester.pumpAndSettle();

    expect(find.text('لا توجد مؤسسات معتمدة مطابقة'), findsOneWidget);
  });
}

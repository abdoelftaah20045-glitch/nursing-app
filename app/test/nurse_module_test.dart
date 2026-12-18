import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nursing_app/data/models/account.dart';
import 'package:nursing_app/data/models/nurse_profile.dart';
import 'package:nursing_app/data/models/profile.dart';
import 'package:nursing_app/data/models/user_role.dart';

import 'fakes/fake_auth_repository.dart';
import 'fakes/fake_nurse_repository.dart';
import 'fakes/fake_profile_repository.dart';
import 'support/pump_app.dart';

const String userId = 'user-1';
const AuthSession session = AuthSession(userId: userId, email: 'n@example.com');

Profile profile() => const Profile(
  id: userId,
  fullName: 'أحمد',
  phone: null,
  locale: 'ar',
  isActive: true,
);

void main() {
  testWidgets('الممرض يحفظ ملفه المهني ويضيف مؤهلًا', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final profiles = FakeProfileRepository(
      profiles: {userId: profile()},
      roles: {
        userId: const [UserRole.nurse],
      },
    );
    final nurse = FakeNurseRepository(
      profile: const NurseProfile(providerId: 'provider-1', yearsExperience: 3),
    );

    await pumpApp(tester, auth: auth, profiles: profiles, nurse: nurse);

    await tester.tap(find.byIcon(Icons.badge_outlined).first);
    await tester.pumpAndSettle();

    expect(find.text('قيد التحقق'), findsWidgets);

    await tester.enterText(find.byType(TextFormField).at(0), '8');
    await tester.enterText(find.byType(TextFormField).at(1), 'خبرة في العناية بالجروح');
    await tester.tap(find.widgetWithText(FilledButton, 'حفظ').first);
    await tester.pumpAndSettle();

    expect(nurse.lastSaved?.yearsExperience, 8);
    expect(nurse.lastSaved?.about, 'خبرة في العناية بالجروح');

    await tester.tap(find.widgetWithText(TextButton, 'إضافة مؤهل'));
    await tester.pumpAndSettle();
    final dialogFields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(dialogFields.at(0), 'ترخيص تمريض');
    await tester.enterText(dialogFields.at(1), 'وزارة الصحة');
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'حفظ'),
      ),
    );
    await tester.pumpAndSettle();

    expect(nurse.credentials, hasLength(1));
    expect(find.text('ترخيص تمريض'), findsOneWidget);
  });

  testWidgets('حساب بلا ملف مهني يرى رسالة واضحة', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final profiles = FakeProfileRepository(
      profiles: {userId: profile()},
      roles: {
        userId: const [UserRole.nurse],
      },
    );
    final nurse = FakeNurseRepository(providerId: null);

    await pumpApp(tester, auth: auth, profiles: profiles, nurse: nurse);

    await tester.tap(find.byIcon(Icons.badge_outlined).first);
    await tester.pumpAndSettle();

    expect(find.text('لا يوجد ملف مهني بعد'), findsOneWidget);
  });
}

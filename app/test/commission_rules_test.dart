import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nursing_app/data/models/account.dart';
import 'package:nursing_app/data/models/commission_rule.dart';
import 'package:nursing_app/data/models/profile.dart';
import 'package:nursing_app/data/models/user_role.dart';

import 'fakes/fake_auth_repository.dart';
import 'fakes/fake_commission_repository.dart';
import 'fakes/fake_profile_repository.dart';
import 'support/pump_app.dart';

const String userId = 'user-1';
const AuthSession session = AuthSession(userId: userId, email: 'a@example.com');

Profile profile() => const Profile(
  id: userId,
  fullName: 'إدارة',
  phone: null,
  locale: 'ar',
  isActive: true,
);

FakeProfileRepository adminProfileRepo() => FakeProfileRepository(
  profiles: {userId: profile()},
  roles: {
    userId: const [UserRole.superAdmin],
  },
);

void main() {
  testWidgets('المشرف العام يضيف قاعدة عمولة بنسبة يدخلها', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final commission = FakeCommissionRepository();

    await pumpApp(
      tester,
      auth: auth,
      profiles: adminProfileRepo(),
      commission: commission,
    );

    await tester.tap(find.text('قواعد العمولة'));
    await tester.pumpAndSettle();

    expect(find.text('لا توجد قواعد عمولة سارية'), findsOneWidget);

    await tester.tap(find.text('إضافة قاعدة'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), '12.5');
    await tester.enterText(find.byType(TextField).at(2), 'قاعدة تجريبية');
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'حفظ'),
      ),
    );
    await tester.pumpAndSettle();

    expect(commission.rules, hasLength(1));
    expect(commission.rules.single.rateBps, 1250);
    expect(commission.rules.single.label, 'قاعدة تجريبية');
    expect(find.text('قاعدة تجريبية'), findsOneWidget);
    expect(find.textContaining('12.50%'), findsOneWidget);
  });

  testWidgets('إغلاق القاعدة يزيلها من السارية', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final commission = FakeCommissionRepository(
      rules: [
        const CommissionRule(
          id: 'rule-1',
          scope: 'platform',
          rateBps: 800,
          label: 'قاعدة قديمة',
        ),
      ],
    );

    await pumpApp(
      tester,
      auth: auth,
      profiles: adminProfileRepo(),
      commission: commission,
    );

    await tester.tap(find.text('قواعد العمولة'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'إغلاق'));
    await tester.pumpAndSettle();

    expect(commission.closed, ['rule-1']);
    expect(find.text('لا توجد قواعد عمولة سارية'), findsOneWidget);
  });

  testWidgets('النسبة غير الصحيحة تُرفض بلا إرسال', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final commission = FakeCommissionRepository();

    await pumpApp(
      tester,
      auth: auth,
      profiles: adminProfileRepo(),
      commission: commission,
    );

    await tester.tap(find.text('قواعد العمولة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إضافة قاعدة'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), '150');
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'حفظ'),
      ),
    );
    await tester.pumpAndSettle();

    expect(commission.rules, isEmpty);
  });

  testWidgets('موظف مؤسسة لا يرى إدارة قواعد العمولة', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);

    await pumpApp(
      tester,
      auth: auth,
      profiles: FakeProfileRepository(
        profiles: {userId: profile()},
        roles: {
          userId: const [UserRole.agencyStaff],
        },
      ),
      commission: FakeCommissionRepository(),
    );

    expect(find.text('قواعد العمولة'), findsNothing);
  });
}

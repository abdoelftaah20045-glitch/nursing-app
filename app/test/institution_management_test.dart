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

FakeProfileRepository staffProfileRepo() => FakeProfileRepository(
  profiles: {userId: profile()},
  roles: {
    userId: const [UserRole.agencyStaff],
  },
);

const Institution agency = Institution(
  id: 'inst-1',
  name: 'وكالة النور',
  type: 'agency',
  status: 'active',
);

void main() {
  testWidgets('إضافة فرع ثم حذفه', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final institutions = FakeInstitutionRepository(institution: agency);

    await pumpApp(
      tester,
      auth: auth,
      profiles: staffProfileRepo(),
      institution: institutions,
    );

    await tester.tap(find.text('ملف المؤسسة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الفروع'));
    await tester.pumpAndSettle();

    expect(find.text('لا توجد فروع بعد'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'إضافة فرع'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'فرع سموحة');
    await tester.enterText(find.byType(TextField).at(1), 'الإسكندرية');
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'حفظ'),
      ),
    );
    await tester.pumpAndSettle();

    expect(institutions.branches, hasLength(1));
    expect(institutions.branches.single.name, 'فرع سموحة');
    expect(find.text('فرع سموحة'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();

    expect(institutions.branches, isEmpty);
    expect(find.text('لا توجد فروع بعد'), findsOneWidget);
  });

  testWidgets('إضافة موظف بالبريد وإزالته', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final institutions = FakeInstitutionRepository(
      institution: agency,
      staff: [
        const InstitutionStaffMember(
          profileId: userId,
          fullName: 'منى',
          title: 'مالك',
        ),
      ],
    );

    await pumpApp(
      tester,
      auth: auth,
      profiles: staffProfileRepo(),
      institution: institutions,
    );

    await tester.tap(find.text('ملف المؤسسة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الطاقم'));
    await tester.pumpAndSettle();

    expect(find.text('منى'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'إضافة موظف'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'nurse@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'ممرضة');
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'حفظ'),
      ),
    );
    await tester.pumpAndSettle();

    expect(institutions.staff, hasLength(2));
    expect(find.text('nurse@example.com'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.person_remove_outlined).last);
    await tester.pumpAndSettle();

    expect(institutions.staff, hasLength(1));
  });

  testWidgets('إضافة وردية ثم إلغاؤها', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final institutions = FakeInstitutionRepository(
      institution: agency,
      staff: [
        const InstitutionStaffMember(
          profileId: userId,
          fullName: 'منى',
          title: 'مالك',
        ),
      ],
    );

    await pumpApp(
      tester,
      auth: auth,
      profiles: staffProfileRepo(),
      institution: institutions,
    );

    await tester.tap(find.text('ملف المؤسسة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الورديات'));
    await tester.pumpAndSettle();

    expect(find.text('لا توجد ورديات بعد'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'إضافة وردية'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'حفظ'),
      ),
    );
    await tester.pumpAndSettle();

    expect(institutions.shifts, hasLength(1));
    expect(institutions.shifts.single.profileId, userId);

    await tester.tap(find.byIcon(Icons.event_busy_outlined));
    await tester.pumpAndSettle();

    expect(institutions.shifts.single.isCancelled, isTrue);
    expect(find.text('ملغاة'), findsOneWidget);
  });

  testWidgets('إسناد طلب خدمة لممرض', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final institutions = FakeInstitutionRepository(
      institution: agency,
      nurses: const [
        InstitutionNurse(providerId: 'prov-1', displayName: 'ممرضة أمل'),
      ],
      requests: [
        ServiceRequestItem(
          id: 'req-1',
          status: 'new',
          createdAt: DateTime(2026, 12, 18, 9),
          patientName: 'مريض أول',
          notes: 'تغيير ضماد',
        ),
      ],
    );

    await pumpApp(
      tester,
      auth: auth,
      profiles: staffProfileRepo(),
      institution: institutions,
    );

    await tester.tap(find.text('ملف المؤسسة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('طلبات الخدمة'));
    await tester.pumpAndSettle();

    expect(find.text('مريض أول'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'إسناد ممرض'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ممرضة أمل'));
    await tester.pumpAndSettle();

    expect(institutions.requests.single.status, 'assigned');
    expect(institutions.requests.single.assignedProviderId, 'prov-1');
  });
}

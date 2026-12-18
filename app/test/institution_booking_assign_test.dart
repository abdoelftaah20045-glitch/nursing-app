import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nursing_app/data/models/account.dart';
import 'package:nursing_app/data/models/booking_summary.dart';
import 'package:nursing_app/data/models/institution.dart';
import 'package:nursing_app/data/models/profile.dart';
import 'package:nursing_app/data/models/provider_match.dart';
import 'package:nursing_app/data/models/user_role.dart';

import 'fakes/fake_auth_repository.dart';
import 'fakes/fake_institution_repository.dart';
import 'fakes/fake_matching_repository.dart';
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
    userId: [UserRole.agencyStaff],
  },
);

const Institution agency = Institution(
  id: 'inst-1',
  name: 'وكالة النور',
  type: 'agency',
  status: 'active',
);

void main() {
  testWidgets('إسناد حجز لموظف من طاقم المؤسسة', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final institutions = FakeInstitutionRepository(
      institution: agency,
      staff: const [
        InstitutionStaffMember(profileId: 'staff-1', fullName: 'هدى منصور'),
        InstitutionStaffMember(profileId: 'staff-2', fullName: 'سامي فؤاد'),
      ],
      bookings: const [
        BookingSummary(
          id: 'booking-1',
          bookingNumber: 'BK-1001',
          status: 'confirmed',
          bookingType: 'scheduled',
          priceMinor: 25000,
          currency: 'EGP',
          serviceName: 'تغيير ضماد',
          providerName: 'ممرضة أمل',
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
    await tester.tap(find.text('حجوزات المؤسسة'));
    await tester.pumpAndSettle();

    expect(find.textContaining('غير مسند'), findsOneWidget);

    await tester.tap(find.text('تغيير ضماد'));
    await tester.pumpAndSettle();

    expect(find.text('إسناد الحجز'), findsOneWidget);

    await tester.tap(find.text('هدى منصور'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'حفظ'));
    await tester.pumpAndSettle();

    expect(institutions.assignments, hasLength(1));
    expect(institutions.assignments.single.bookingId, 'booking-1');
    expect(institutions.assignments.single.profileId, 'staff-1');
    expect(find.textContaining('مسند إلى هدى منصور'), findsOneWidget);
  });

  testWidgets('اقتراح ممرض لطلب خدمة ثم إسناده', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final institutions = FakeInstitutionRepository(
      institution: agency,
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
    final matching = FakeMatchingRepository(
      matches: const [
        ProviderMatch(
          providerId: 'prov-9',
          displayName: 'ممرضة سارة',
          priceMinor: 30000,
          currency: 'EGP',
          rating: 4.8,
          distanceBand: '0-2',
          isVerified: true,
        ),
      ],
    );

    await pumpApp(
      tester,
      auth: auth,
      profiles: staffProfileRepo(),
      institution: institutions,
      matching: matching,
    );

    await tester.tap(find.text('ملف المؤسسة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('طلبات الخدمة'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.auto_awesome));
    await tester.pumpAndSettle();

    expect(matching.lastRequestId, 'req-1');
    expect(find.text('ممرضة سارة'), findsOneWidget);
    expect(find.textContaining('المسافة التقريبية: 0-2'), findsOneWidget);

    await tester.tap(find.text('ممرضة سارة'));
    await tester.pumpAndSettle();

    expect(institutions.requests.single.status, 'assigned');
    expect(institutions.requests.single.assignedProviderId, 'prov-9');
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nursing_app/data/models/account.dart';
import 'package:nursing_app/data/models/booking_summary.dart';
import 'package:nursing_app/data/models/patient_address.dart';
import 'package:nursing_app/data/models/patient_profile.dart';
import 'package:nursing_app/data/models/profile.dart';
import 'package:nursing_app/data/models/user_role.dart';

import 'fakes/fake_auth_repository.dart';
import 'fakes/fake_bookings_repository.dart';
import 'fakes/fake_patient_repository.dart';
import 'fakes/fake_profile_repository.dart';
import 'support/pump_app.dart';

const String userId = 'user-1';
const AuthSession session = AuthSession(userId: userId, email: 'p@example.com');

Profile profile() => const Profile(
  id: userId,
  fullName: 'مريم',
  phone: null,
  locale: 'ar',
  isActive: true,
);

void main() {
  testWidgets('الملف الصحي يحفظ البيانات والموافقة', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final profiles = FakeProfileRepository(
      profiles: {userId: profile()},
      roles: {
        userId: const [UserRole.patient],
      },
    );
    final patient = FakePatientRepository(
      profile: const PatientProfile(profileId: userId),
    );

    await pumpApp(tester, auth: auth, profiles: profiles, patient: patient);

    await tester.tap(find.byIcon(Icons.medical_information_outlined));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'بنسلين');
    final saveButton = find.widgetWithText(FilledButton, 'حفظ');
    await tester.ensureVisible(saveButton);
    await tester.pumpAndSettle();
    await tester.tap(saveButton, warnIfMissed: false);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 100));

    expect(saveButton, findsOneWidget);
    expect(patient.lastSaved, isNotNull, reason: 'لم يُحفظ الملف الصحي');
    expect(patient.lastSaved!.medicalShareConsent, isTrue);
    expect(patient.lastSaved!.allergies, 'بنسلين');
  });

  testWidgets('عناوين الخدمة: إضافة وحذف', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final profiles = FakeProfileRepository(
      profiles: {userId: profile()},
      roles: {
        userId: const [UserRole.patient],
      },
    );
    final patient = FakePatientRepository(
      addresses: [
        const PatientAddress(
          id: 'a1',
          label: 'البيت',
          addressLine: 'شارع 9',
          city: 'القاهرة',
        ),
      ],
    );

    await pumpApp(tester, auth: auth, profiles: profiles, patient: patient);

    await tester.tap(find.byIcon(Icons.medical_information_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.location_on_outlined));
    await tester.pumpAndSettle();

    expect(find.text('البيت'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add_location_alt_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'العمل');
    await tester.enterText(find.byType(TextFormField).at(1), 'شارع الجمهورية');
    await tester.enterText(find.byType(TextFormField).at(2), 'الإسكندرية');
    await tester.tap(find.widgetWithText(FilledButton, 'حفظ'));
    await tester.pumpAndSettle();

    expect(patient.addresses.any((a) => a.label == 'العمل'), isTrue);

    await tester.tap(find.byIcon(Icons.delete_outline).first);
    await tester.pumpAndSettle();
    expect(patient.deletedId, 'a1');
  });

  testWidgets('قائمة الحجوزات تعرض الحالة والسعر', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final profiles = FakeProfileRepository(
      profiles: {userId: profile()},
      roles: {
        userId: const [UserRole.patient],
      },
    );
    final bookings = FakeBookingsRepository(
      bookings: [
        BookingSummary(
          id: 'b1',
          bookingNumber: 'BK-1',
          status: 'confirmed',
          bookingType: 'scheduled',
          priceMinor: 25000,
          currency: 'EGP',
          scheduledStart: DateTime(2026, 12, 20, 10, 30),
          providerName: 'أحمد',
          serviceName: 'تغيير ضماد',
        ),
        BookingSummary(
          id: 'b2',
          bookingNumber: 'BK-2',
          status: 'completed',
          bookingType: 'scheduled',
          priceMinor: 20000,
          currency: 'EGP',
          scheduledStart: DateTime(2026, 12, 10, 9),
          providerName: 'أحمد',
          serviceName: 'قياس العلامات الحيوية',
        ),
      ],
    );

    await pumpApp(tester, auth: auth, profiles: profiles, bookings: bookings);

    await tester.tap(find.byIcon(Icons.event_note_outlined).first);
    await tester.pumpAndSettle();

    expect(find.text('تغيير ضماد'), findsOneWidget);
    expect(find.text('مؤكد'), findsOneWidget);
    expect(find.text('250.00 EGP'), findsOneWidget);

    await tester.tap(find.text('السابقة (1)'));
    await tester.pumpAndSettle();
    expect(find.text('مكتمل'), findsOneWidget);
  });

  testWidgets('لا حجوزات: حالة فراغ واضحة', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final profiles = FakeProfileRepository(
      profiles: {userId: profile()},
      roles: {
        userId: const [UserRole.patient],
      },
    );

    await pumpApp(tester, auth: auth, profiles: profiles);

    await tester.tap(find.byIcon(Icons.event_note_outlined).first);
    await tester.pumpAndSettle();

    expect(find.text('لا توجد حجوزات'), findsWidgets);
  });
}

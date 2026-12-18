import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nursing_app/data/models/account.dart';
import 'package:nursing_app/data/models/booking_summary.dart';
import 'package:nursing_app/data/models/profile.dart';
import 'package:nursing_app/data/models/user_role.dart';

import 'fakes/fake_auth_repository.dart';
import 'fakes/fake_bookings_repository.dart';
import 'fakes/fake_nurse_repository.dart';
import 'fakes/fake_profile_repository.dart';
import 'support/pump_app.dart';

const String userId = 'user-1';
const AuthSession session = AuthSession(userId: userId, email: 'n@example.com');

Profile profile() => const Profile(
  id: userId,
  fullName: 'أمل',
  phone: null,
  locale: 'ar',
  isActive: true,
);

FakeProfileRepository nurseRepo() => FakeProfileRepository(
  profiles: {userId: profile()},
  roles: {
    userId: const [UserRole.nurse],
  },
);

BookingSummary booking(String id, String status, int net, DateTime start) =>
    BookingSummary(
      id: id,
      bookingNumber: 'BK-$id',
      status: status,
      bookingType: 'scheduled',
      priceMinor: net + 5000,
      currency: 'EGP',
      providerNetMinor: net,
      scheduledStart: start,
      serviceName: 'تغيير ضماد',
    );

void main() {
  testWidgets('السجل المالي يجمع صافي الحجوزات المكتملة شهريًا', (
    tester,
  ) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);

    final bookings = FakeBookingsRepository(
      bookings: [
        booking('1', 'completed', 20000, DateTime(2026, 12, 10)),
        booking('2', 'completed', 15000, DateTime(2026, 12, 2)),
        booking('3', 'completed', 30000, DateTime(2026, 11, 20)),
        booking('4', 'cancelled', 99000, DateTime(2026, 11, 1)),
      ],
    );

    await pumpApp(
      tester,
      auth: auth,
      profiles: nurseRepo(),
      bookings: bookings,
      nurse: FakeNurseRepository(providerId: 'provider-1'),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(TextButton, 'السجل المالي'));
    await tester.pumpAndSettle();

    // إجمالي الثلاثة المكتملة فقط (الملغي مستبعد).
    expect(find.textContaining('650.00'), findsWidgets);
    expect(find.text('2026-12'), findsOneWidget);
    expect(find.text('2026-11'), findsOneWidget);
    expect(find.textContaining('3 زيارة مكتملة'), findsOneWidget);
  });
}

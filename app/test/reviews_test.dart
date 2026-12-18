import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nursing_app/data/models/account.dart';
import 'package:nursing_app/data/models/booking_summary.dart';
import 'package:nursing_app/data/models/profile.dart';
import 'package:nursing_app/data/models/user_role.dart';

import 'fakes/fake_auth_repository.dart';
import 'fakes/fake_bookings_repository.dart';
import 'fakes/fake_profile_repository.dart';
import 'fakes/fake_reviews_repository.dart';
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

FakeProfileRepository patientProfileRepo() => FakeProfileRepository(
  profiles: {userId: profile()},
  roles: {
    userId: [UserRole.patient],
  },
);

BookingSummary completedBooking() => BookingSummary(
  id: 'booking-1',
  bookingNumber: 'BK-1001',
  status: 'completed',
  bookingType: 'scheduled',
  priceMinor: 25000,
  currency: 'EGP',
  scheduledStart: DateTime(2026, 12, 10, 10),
  serviceName: 'تغيير ضماد',
  providerName: 'ممرضة أمل',
);

void main() {
  testWidgets('المريضة تقيّم زيارة مكتملة', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final reviews = FakeReviewsRepository();
    final bookings = FakeBookingsRepository(bookings: [completedBooking()]);

    await pumpApp(
      tester,
      auth: auth,
      profiles: patientProfileRepo(),
      bookings: bookings,
      reviews: reviews,
    );

    await tester.tap(find.text('حجوزاتي').first);
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('السابقة'));
    await tester.pumpAndSettle();

    expect(find.text('قيّم الزيارة'), findsOneWidget);

    await tester.tap(find.text('قيّم الزيارة'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('تقييم 4 من 5'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'خدمة ممتازة');
    await tester.tap(find.widgetWithText(FilledButton, 'حفظ'));
    await tester.pumpAndSettle();

    expect(reviews.reviews, hasLength(1));
    expect(reviews.reviews.single.rating, 4);
    expect(reviews.reviews.single.comment, 'خدمة ممتازة');

    // القائمة تُعاد قراءتها بعد الحفظ، فنعود لتبويب السابقة ونرى النجوم.
    await tester.tap(find.textContaining('السابقة'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.star), findsNWidgets(4));
  });

  testWidgets('حجز غير مكتمل لا يعرض زر التقييم', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final reviews = FakeReviewsRepository();
    final bookings = FakeBookingsRepository(
      bookings: [
        BookingSummary(
          id: 'booking-2',
          bookingNumber: 'BK-1002',
          status: 'cancelled',
          bookingType: 'scheduled',
          priceMinor: 20000,
          currency: 'EGP',
          serviceName: 'حقنة',
        ),
      ],
    );

    await pumpApp(
      tester,
      auth: auth,
      profiles: patientProfileRepo(),
      bookings: bookings,
      reviews: reviews,
    );

    await tester.tap(find.text('حجوزاتي').first);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('السابقة'));
    await tester.pumpAndSettle();

    expect(find.text('قيّم الزيارة'), findsNothing);
  });
}

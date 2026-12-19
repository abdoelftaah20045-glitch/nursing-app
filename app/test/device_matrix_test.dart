import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nursing_app/data/models/account.dart';
import 'package:nursing_app/data/models/booking_summary.dart';
import 'package:nursing_app/data/models/profile.dart';
import 'package:nursing_app/data/models/provider_match.dart';
import 'package:nursing_app/data/models/user_role.dart';

import 'fakes/fake_auth_repository.dart';
import 'fakes/fake_bookings_repository.dart';
import 'fakes/fake_matching_repository.dart';
import 'package:nursing_app/data/demo/fake_public_profile_repository.dart';
import 'package:nursing_app/data/models/nurse_public_profile.dart';
import 'fakes/fake_profile_repository.dart';
import 'support/pump_app.dart';

const String userId = 'user-1';
const AuthSession session = AuthSession(userId: userId, email: 'p@example.com');

Profile profile() => const Profile(
  id: userId,
  fullName: 'منى عبد الرحمن',
  phone: '+201000000000',
  locale: 'ar',
  isActive: true,
);

FakeProfileRepository patientRepo() => FakeProfileRepository(
  profiles: {userId: profile()},
  roles: {
    userId: const [UserRole.patient],
  },
);

/// مقاسات شاشات حقيقية: تليفون 5.0"، تليفون 6.7"، تابلت 10".
const Map<String, Size> screens = {
  'small-5.0': Size(360, 640),
  'large-6.7': Size(412, 892),
  'tablet-10': Size(800, 1280),
};

const List<double> textScales = [1.0, 1.3];

FakeMatchingRepository matching() => FakeMatchingRepository(
  matches: const [
    ProviderMatch(
      providerId: 'p1',
      displayName: 'ممرضة أمل حسن',
      headline: 'تمريض منزلي وخبرة ٨ سنوات',
      priceMinor: 25000,
      rating: 4.8,
      reviewsCount: 42,
      distanceBand: '0-2',
      isVerified: true,
      hasAvailability: true,
    ),
    ProviderMatch(
      providerId: 'p2',
      displayName: 'ممرض كريم فؤاد',
      headline: 'رعاية كبار السن والحالات المزمنة',
      priceMinor: 30000,
      rating: 4.5,
      reviewsCount: 18,
      distanceBand: '2-5',
      isVerified: true,
    ),
  ],
);

FakeBookingsRepository bookings() => FakeBookingsRepository(
  bookings: [
    BookingSummary(
      id: 'b1',
      bookingNumber: 'BK-1001',
      status: 'confirmed',
      bookingType: 'scheduled',
      priceMinor: 25000,
      currency: 'EGP',
      scheduledStart: DateTime(2026, 12, 20, 10, 30),
      serviceName: 'تغيير ضماد',
      providerName: 'ممرضة أمل حسن',
    ),
    BookingSummary(
      id: 'b2',
      bookingNumber: 'BK-1002',
      status: 'completed',
      bookingType: 'scheduled',
      priceMinor: 30000,
      currency: 'EGP',
      scheduledStart: DateTime(2026, 12, 1, 16),
      serviceName: 'قياس ضغط وسكر',
      providerName: 'ممرض كريم فؤاد',
    ),
  ],
);

Future<void> applyScale(WidgetTester tester, double scale) async {
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

void main() {
  for (final screen in screens.entries) {
    for (final scale in textScales) {
      for (final mode in ['light', 'dark']) {
        for (final locale in ['ar', 'en']) {
          testWidgets(
            '${screen.key} • نص ×$scale • $mode • $locale — بلا overflow',
            (tester) async {
              tester.view.physicalSize = screen.value;
              tester.view.devicePixelRatio = 1.0;
              addTearDown(tester.view.resetPhysicalSize);
              addTearDown(tester.view.resetDevicePixelRatio);
              await applyScale(tester, scale);

              final auth = FakeAuthRepository(initialSession: session);
              addTearDown(auth.dispose);

              await pumpApp(
                tester,
                auth: auth,
                profiles: patientRepo(),
                matching: matching(),
                bookings: bookings(),
                preferences: {'app_theme_mode': mode, 'app_locale': locale},
              );
              await tester.pumpAndSettle();
              expect(
                tester.takeException(),
                isNull,
                reason: '${screen.key} الرئيسية $mode/$locale ×$scale',
              );

              // البحث
              await tester.tap(find.byIcon(Icons.search_outlined).first);
              await tester.pumpAndSettle();
              expect(
                tester.takeException(),
                isNull,
                reason: '${screen.key} البحث $mode/$locale ×$scale',
              );

              // الحجوزات
              await tester.tap(find.byIcon(Icons.event_note_outlined).first);
              await tester.pumpAndSettle();
              expect(
                tester.takeException(),
                isNull,
                reason: '${screen.key} الحجوزات $mode/$locale ×$scale',
              );
            },
          );
        }
      }
    }
  }

  // شاشات إضافية: دخول، حساب، بروفايل ممرض، حجز زيارة.
  for (final screen in screens.entries) {
    for (final scale in textScales) {
      testWidgets(
        '${screen.key} • نص ×$scale — دخول/حساب/بروفايل/حجز بلا overflow',
        (tester) async {
          tester.view.physicalSize = screen.value;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          await applyScale(tester, scale);

          // شاشة الدخول (بلا جلسة).
          final signedOut = FakeAuthRepository();
          addTearDown(signedOut.dispose);
          await pumpApp(
            tester,
            auth: signedOut,
            profiles: patientRepo(),
            preferences: const {'app_theme_mode': 'light'},
          );
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: '${screen.key} الدخول ×$scale',
          );

          // الحساب + بروفايل الممرض + شاشة الحجز.
          final auth = FakeAuthRepository(initialSession: session);
          addTearDown(auth.dispose);
          await pumpApp(
            tester,
            auth: auth,
            profiles: patientRepo(),
            matching: matching(),
            publicProfiles: FakePublicProfileRepository(
              profiles: {
                'p1': const NursePublicProfile(
                  providerId: 'p1',
                  name: 'ممرضة أمل حسن',
                  headline: 'تمريض منزلي وخبرة ٨ سنوات',
                  about: 'ممرضة معتمدة بخبرة ٨ سنوات في التمريض المنزلي.',
                  isVerified: true,
                  rating: 4.8,
                  reviewsCount: 42,
                  yearsExperience: 8,
                  completedVisits: 264,
                  responseMinutes: 12,
                  credentials: [
                    PublicCredential(
                      title: 'ترخيص تمريض',
                      issuer: 'وزارة الصحة والسكان',
                      year: 2018,
                      verified: true,
                    ),
                  ],
                  services: [
                    PublicService(
                      providerServiceId: 'ps1',
                      name: 'تغيير ضماد',
                      priceMinor: 25000,
                    ),
                  ],
                  area: PublicServiceArea(
                    governorate: 'الإسكندرية',
                    city: 'الإسكندرية',
                    neighborhoods: ['سموحة', 'سيدي جابر'],
                  ),
                  reviews: [
                    PublicReview(
                      authorName: 'منى',
                      rating: 5,
                      comment: 'دقيقة في المواعيد ومطمّنة جدًا.',
                    ),
                  ],
                ),
              },
            ),
            preferences: const {'app_theme_mode': 'dark'},
          );
          await tester.pumpAndSettle();

          await tester.tap(find.byIcon(Icons.person_outline_rounded).first);
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: '${screen.key} الحساب ×$scale',
          );

          await tester.tap(find.byIcon(Icons.search_outlined).first);
          await tester.pumpAndSettle();
          await tester.tap(find.text('ممرضة أمل حسن'));
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: '${screen.key} بروفايل الممرض ×$scale',
          );

          await tester.tap(find.widgetWithText(FilledButton, 'احجز زيارة'));
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: '${screen.key} شاشة الحجز ×$scale',
          );
        },
      );
    }
  }

  // شاشة الترحيب مع شريط حالة حقيقي: الاختبارات بلا insets، فالجهاز الحقيقي
  // كان بيسحب من مساحة المحتوى بكسلات تسبب overflow ما بيظهرش في الاختبار.
  for (final screen in screens.entries) {
    for (final scale in textScales) {
      testWidgets(
        '${screen.key} • نص ×$scale — شاشة الترحيب بشريط حالة بلا overflow',
        (tester) async {
          tester.view.physicalSize = screen.value;
          tester.view.devicePixelRatio = 1.0;
          tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          addTearDown(tester.view.resetPadding);
          await applyScale(tester, scale);

          final auth = FakeAuthRepository();
          addTearDown(auth.dispose);
          await pumpApp(
            tester,
            auth: auth,
            profiles: patientRepo(),
            preferences: const {'welcome_seen': false},
          );
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: '${screen.key} الترحيب ×$scale',
          );
          expect(find.text('يلا نبدأ'), findsOneWidget);
        },
      );
    }
  }
}

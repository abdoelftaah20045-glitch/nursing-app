import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nursing_app/core/config/branding.dart';
import 'package:nursing_app/data/models/account.dart';
import 'package:nursing_app/data/models/booking_summary.dart';
import 'package:nursing_app/data/models/profile.dart';
import 'package:nursing_app/data/models/provider_match.dart';
import 'package:nursing_app/data/models/user_role.dart';
import 'package:nursing_app/features/onboarding/welcome_page.dart';

import 'fakes/fake_auth_repository.dart';
import 'fakes/fake_bookings_repository.dart';
import 'fakes/fake_matching_repository.dart';
import 'fakes/fake_nurse_repository.dart';
import 'package:nursing_app/data/demo/fake_public_profile_repository.dart';
import 'package:nursing_app/data/models/nurse_public_profile.dart';
import 'package:nursing_app/data/models/nurse_profile.dart';
import 'fakes/fake_catalog_repository.dart';
import 'fakes/fake_directory_repository.dart';
import 'fakes/fake_patient_repository.dart';
import 'fakes/fake_profile_repository.dart';
import 'package:nursing_app/data/models/institution_directory.dart';
import 'package:nursing_app/data/models/patient_profile.dart';
import 'package:nursing_app/data/models/service_catalog.dart';
import 'support/pump_app.dart';

const String userId = 'user-1';
const AuthSession session = AuthSession(userId: userId, email: 'a@example.com');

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
    userId: [UserRole.patient],
  },
);

Future<void> shoot(WidgetTester tester, String name) async {
  await tester.pumpAndSettle();
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}

/// يحمّل خط التطبيق في الاختبار، وإلا رُسمت الحروف العربية مربّعات.
Future<void> loadAppFonts() async {
  final bytes = File('assets/fonts/NotoSansArabic.ttf').readAsBytesSync();
  final loader = FontLoader('NotoSansArabic')
    ..addFont(Future<ByteData>.value(ByteData.view(bytes.buffer)));
  await loader.load();

  // خط أيقونات Material حتى تظهر الأيقونات في اللقطات بدل مربّعات.
  final iconPath = File(
    '${Platform.environment['FLUTTER_ROOT'] ?? '/home/sandbox/sdk/flutter'}'
    '/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (iconPath.existsSync()) {
    final iconBytes = iconPath.readAsBytesSync();
    final iconLoader = FontLoader('MaterialIcons')
      ..addFont(Future<ByteData>.value(ByteData.view(iconBytes.buffer)));
    await iconLoader.load();
  }
}

void main() {
  setUpAll(loadAppFonts);

  for (final mode in ['light', 'dark']) {
    testWidgets('لقطة تسجيل الدخول — $mode', (tester) async {
      final auth = FakeAuthRepository();
      addTearDown(auth.dispose);
      await pumpApp(
        tester,
        auth: auth,
        profiles: patientRepo(),
        preferences: {'app_theme_mode': mode},
      );
      await shoot(tester, '${mode}_sign_in');
    });

    testWidgets('لقطة الرئيسية — $mode', (tester) async {
      final auth = FakeAuthRepository(initialSession: session);
      addTearDown(auth.dispose);
      await pumpApp(
        tester,
        auth: auth,
        profiles: patientRepo(),
        catalog: FakeCatalogRepository(
          services: const [
            CatalogService(
              id: 'svc-1',
              categoryId: 'cat-1',
              nameAr: 'تمريض منزلي',
              nameEn: 'Home nursing',
              minPriceMinor: 20000,
              providerCount: 12,
            ),
            CatalogService(
              id: 'svc-2',
              categoryId: 'cat-1',
              nameAr: 'حقن ومحاليل',
              nameEn: 'Injections',
              minPriceMinor: 12000,
              providerCount: 9,
            ),
            CatalogService(
              id: 'svc-3',
              categoryId: 'cat-1',
              nameAr: 'غيار جروح',
              nameEn: 'Wound dressing',
              minPriceMinor: 18000,
              providerCount: 7,
            ),
          ],
        ),
        matching: FakeMatchingRepository(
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
              providerId: 'p3',
              displayName: 'ممرضة سارة منير',
              headline: 'حقن ومحاليل',
              priceMinor: 18000,
              rating: 4.9,
              reviewsCount: 63,
              distanceBand: '0-2',
              isVerified: true,
              hasAvailability: true,
            ),
            ProviderMatch(
              providerId: 'p2',
              displayName: 'ممرض كريم فؤاد',
              headline: 'رعاية كبار السن',
              priceMinor: 30000,
              rating: 4.5,
              reviewsCount: 18,
              distanceBand: '2-5',
              isVerified: true,
            ),
          ],
        ),
        directory: FakeDirectoryRepository(
          institutions: const [
            DirectoryInstitution(
              id: 'inst-1',
              name: 'وكالة النور للتمريض',
              type: 'agency',
              city: 'الإسكندرية',
              nursesCount: 14,
            ),
            DirectoryInstitution(
              id: 'inst-2',
              name: 'مستشفى الرحمة',
              type: 'hospital',
              city: 'القاهرة',
              nursesCount: 38,
            ),
          ],
        ),
        patient: FakePatientRepository(
          profile: const PatientProfile(
            profileId: userId,
            bloodType: 'O+',
            allergies: 'بنسلين',
            chronicConditions: 'لا يوجد',
          ),
        ),
        bookings: FakeBookingsRepository(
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
          ],
        ),
        preferences: {'app_theme_mode': mode},
      );
      await shoot(tester, '${mode}_home');
    });

    testWidgets('لقطة البحث — $mode', (tester) async {
      final auth = FakeAuthRepository(initialSession: session);
      addTearDown(auth.dispose);
      await pumpApp(
        tester,
        auth: auth,
        profiles: patientRepo(),
        matching: FakeMatchingRepository(
          matches: const [
            ProviderMatch(
              providerId: 'p1',
              displayName: 'ممرضة أمل حسن',
              headline: 'تمريض منزلي وخبرة ٨ سنوات',
              priceMinor: 25000,
              currency: 'EGP',
              rating: 4.8,
              reviewsCount: 42,
              distanceBand: '0-2',
              isVerified: true,
              hasAvailability: true,
              matchScore: 4.1,
            ),
            ProviderMatch(
              providerId: 'p2',
              displayName: 'ممرض كريم فؤاد',
              headline: 'رعاية كبار السن',
              priceMinor: 30000,
              currency: 'EGP',
              rating: 4.5,
              reviewsCount: 18,
              distanceBand: '2-5',
              isVerified: true,
              matchScore: 3.4,
            ),
          ],
        ),
        preferences: {'app_theme_mode': mode},
      );
      await tester.tap(find.text('اطلب ممرض الآن'));
      await shoot(tester, '${mode}_search');
    });

    testWidgets('لقطة الملف المهني للممرض — $mode', (tester) async {
      final auth = FakeAuthRepository(initialSession: session);
      addTearDown(auth.dispose);
      await pumpApp(
        tester,
        auth: auth,
        profiles: FakeProfileRepository(
          profiles: {userId: profile()},
          roles: {
            userId: const [UserRole.nurse],
          },
        ),
        nurse: FakeNurseRepository(
          providerId: 'provider-1',
          profile: const NurseProfile(
            providerId: 'provider-1',
            yearsExperience: 8,
            about: 'تمريض منزلي ورعاية كبار السن.',
            verificationStatus: 'verified',
          ),
          credentials: const [
            NurseCredential(
              id: 'c1',
              kind: 'nursing_license',
              title: 'ترخيص تمريض',
              verificationStatus: 'approved',
            ),
            NurseCredential(
              id: 'c2',
              kind: 'first_aid',
              title: 'إسعافات أولية',
              verificationStatus: 'approved',
            ),
          ],
        ),
        preferences: {'app_theme_mode': mode},
      );
      await tester.tap(find.text('ملفي المهني').first);
      await shoot(tester, '${mode}_nurse_profile');
    });

    testWidgets('لقطة بروفايل الممرض للمريض — $mode', (tester) async {
      final auth = FakeAuthRepository(initialSession: session);
      addTearDown(auth.dispose);
      await pumpApp(
        tester,
        auth: auth,
        profiles: patientRepo(),
        matching: FakeMatchingRepository(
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
            ),
          ],
        ),
        publicProfiles: FakePublicProfileRepository(
          profiles: {
            'p1': const NursePublicProfile(
              providerId: 'p1',
              name: 'ممرضة أمل حسن',
              headline: 'تمريض منزلي وخبرة ٨ سنوات',
              about:
                  'ممرضة معتمدة بخبرة ٨ سنوات في التمريض المنزلي والعناية '
                  'بالجروح والحالات المزمنة.',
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
                PublicCredential(
                  title: 'دورة العناية بالجروح المزمنة',
                  issuer: 'نقابة التمريض',
                  year: 2021,
                  verified: true,
                ),
              ],
              services: [
                PublicService(
                  providerServiceId: 'ps1',
                  name: 'تغيير ضماد',
                  priceMinor: 25000,
                ),
                PublicService(
                  providerServiceId: 'ps2',
                  name: 'حقن عضلي',
                  priceMinor: 18000,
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
                  createdAt: null,
                ),
              ],
            ),
          },
        ),
        preferences: {'app_theme_mode': mode},
      );
      await tester.tap(find.text('اطلب ممرض الآن'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ممرضة أمل حسن'));
      await shoot(tester, '${mode}_nurse_public');
    });

    testWidgets('لقطة الحساب — $mode', (tester) async {
      final auth = FakeAuthRepository(initialSession: session);
      addTearDown(auth.dispose);
      await pumpApp(
        tester,
        auth: auth,
        profiles: patientRepo(),
        preferences: {'app_theme_mode': mode},
      );
      await tester.tap(find.text('حسابي').first);
      await shoot(tester, '${mode}_profile');
    });

    testWidgets('لقطة الحجوزات — $mode', (tester) async {
      final auth = FakeAuthRepository(initialSession: session);
      addTearDown(auth.dispose);
      await pumpApp(
        tester,
        auth: auth,
        profiles: patientRepo(),
        bookings: FakeBookingsRepository(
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
              status: 'requested',
              bookingType: 'scheduled',
              priceMinor: 30000,
              currency: 'EGP',
              scheduledStart: DateTime(2026, 12, 22, 16),
              serviceName: 'قياس ضغط وسكر',
              providerName: 'ممرض كريم فؤاد',
            ),
          ],
        ),
        preferences: {'app_theme_mode': mode},
      );
      await tester.tap(find.text('حجوزاتي').first);
      await shoot(tester, '${mode}_bookings');
    });
  }

  testWidgets('لقطة شاشة الترحيب', (tester) async {
    await loadAppFonts();
    final auth = FakeAuthRepository();
    addTearDown(auth.dispose);
    await pumpApp(
      tester,
      auth: auth,
      profiles: patientRepo(),
      preferences: const {'welcome_seen': false},
    );
    // مقاس تليفون حقيقي (412×892) حتى تعكس اللقطة شكل الجهاز الفعلي.
    tester.view.physicalSize = const Size(412, 892);
    await tester.pumpAndSettle();
    // شعار الترحيب صورة أصلية: لازم تُفكّ وتُجهَّز قبل اللقطة، وإلا تظهر فاضية.
    await tester.runAsync(() async {
      await precacheImage(
        const AssetImage(Branding.logoAsset),
        tester.element(find.byType(WelcomePage)),
      );
    });
    await tester.pumpAndSettle();
    await shoot(tester, 'welcome');
  });
}

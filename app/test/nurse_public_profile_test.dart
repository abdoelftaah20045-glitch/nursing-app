import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nursing_app/data/demo/fake_public_profile_repository.dart';
import 'package:nursing_app/data/models/account.dart';
import 'package:nursing_app/data/models/nurse_public_profile.dart';
import 'package:nursing_app/data/models/profile.dart';
import 'package:nursing_app/data/models/provider_match.dart';
import 'package:nursing_app/data/models/user_role.dart';

import 'fakes/fake_auth_repository.dart';
import 'fakes/fake_matching_repository.dart';
import 'fakes/fake_profile_repository.dart';
import 'support/pump_app.dart';

const String userId = 'user-1';
const AuthSession session = AuthSession(userId: userId, email: 'p@example.com');

Profile profile() => const Profile(
  id: userId,
  fullName: 'منى',
  phone: null,
  locale: 'ar',
  isActive: true,
);

FakeProfileRepository patientRepo() => FakeProfileRepository(
  profiles: {userId: profile()},
  roles: {
    userId: const [UserRole.patient],
  },
);

void main() {
  testWidgets('الضغط على كارت الممرض في البحث يفتح بروفايله الصح', (
    tester,
  ) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);

    final matching = FakeMatchingRepository(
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
        ProviderMatch(
          providerId: 'p2',
          displayName: 'ممرض كريم فؤاد',
          headline: 'رعاية كبار السن',
          priceMinor: 30000,
          rating: 4.5,
          reviewsCount: 18,
          distanceBand: '2-5',
        ),
      ],
    );

    final publicProfiles = FakePublicProfileRepository(
      profiles: {
        'p1': const NursePublicProfile(
          providerId: 'p1',
          name: 'ممرضة أمل حسن',
          headline: 'تمريض منزلي وخبرة ٨ سنوات',
          about: 'ممرضة معتمدة بخبرة ٨ سنوات في العناية بالجروح.',
          isVerified: true,
          rating: 4.8,
          reviewsCount: 42,
          yearsExperience: 8,
          completedVisits: 264,
          responseMinutes: 12,
          credentials: [
            PublicCredential(
              title: 'ترخيص تمريض',
              issuer: 'وزارة الصحة',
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
            neighborhoods: ['سموحة'],
          ),
          reviews: [
            PublicReview(
              authorName: 'منى',
              rating: 5,
              comment: 'دقيقة في المواعيد.',
            ),
          ],
        ),
        'p2': const NursePublicProfile(
          providerId: 'p2',
          name: 'ممرض كريم فؤاد',
          rating: 4.5,
          reviewsCount: 18,
        ),
      },
    );

    await pumpApp(
      tester,
      auth: auth,
      profiles: patientRepo(),
      matching: matching,
      publicProfiles: publicProfiles,
    );

    await tester.tap(find.text('اطلب ممرض الآن'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('ممرضة أمل حسن'));
    await tester.pumpAndSettle();

    expect(find.text('بروفايل الممرض'), findsOneWidget);
    expect(find.text('ممرضة أمل حسن'), findsWidgets);
    expect(find.text('نبذة'), findsOneWidget);
    expect(find.text('الشهادات والدورات'), findsOneWidget);
    expect(find.text('الخدمات والأسعار'), findsOneWidget);
    expect(find.text('مناطق العمل'), findsOneWidget);
    expect(find.text('تقييمات المرضى'), findsOneWidget);
    expect(find.text('ترخيص تمريض'), findsOneWidget);
    expect(find.textContaining('264'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'احجز زيارة'), findsOneWidget);

    // البروفايل التاني بيختلف: نفس الشاشة لكن ببياناته.
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ممرض كريم فؤاد'));
    await tester.pumpAndSettle();
    expect(find.text('ممرض كريم فؤاد'), findsWidgets);
    expect(find.text('نبذة'), findsNothing);
  });
}

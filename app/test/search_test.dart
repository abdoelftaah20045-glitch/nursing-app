import 'package:flutter_test/flutter_test.dart';
import 'package:nursing_app/data/models/account.dart';
import 'package:nursing_app/data/models/profile.dart';
import 'package:nursing_app/data/models/provider_match.dart';
import 'package:nursing_app/data/models/user_role.dart';

import 'fakes/fake_auth_repository.dart';
import 'fakes/fake_catalog_repository.dart';
import 'fakes/fake_matching_repository.dart';
import 'fakes/fake_profile_repository.dart';
import 'support/pump_app.dart';

const String userId = 'user-1';
const AuthSession session = AuthSession(userId: userId, email: 'p@example.com');

Profile profile() => const Profile(
  id: userId,
  fullName: 'سالم',
  phone: null,
  locale: 'ar',
  isActive: true,
);

FakeProfileRepository patientProfileRepo() => FakeProfileRepository(
  profiles: {userId: profile()},
  roles: {
    userId: const [UserRole.patient],
  },
);

FakeMatchingRepository matchingFake() => FakeMatchingRepository(
  matches: const [
    ProviderMatch(
      providerId: 'prov-1',
      displayName: 'أمل حسن',
      priceMinor: 25000,
      currency: 'EGP',
      rating: 4.8,
      reviewsCount: 12,
      distanceBand: '2-5',
      isVerified: true,
      hasAvailability: true,
      matchReasons: ['verified', 'has_availability', 'rated', 'nearby'],
    ),
    ProviderMatch(
      providerId: 'prov-2',
      displayName: 'سعيد فؤاد',
      priceMinor: 40000,
      currency: 'EGP',
      rating: 4.1,
      reviewsCount: 3,
      matchReasons: ['rated', 'has_price'],
    ),
  ],
);

void main() {
  testWidgets('البحث يعرض الممرضين وأسباب المطابقة والترتيب', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final matching = matchingFake();

    await pumpApp(
      tester,
      auth: auth,
      profiles: patientProfileRepo(),
      catalog: FakeCatalogRepository(),
      matching: matching,
    );

    await tester.tap(find.text('ابحث عن ممرض').hitTestable().first);
    await tester.pumpAndSettle();

    expect(find.text('أمل حسن'), findsOneWidget);
    expect(find.text('سعيد فؤاد'), findsOneWidget);
    expect(find.text('موثّق'), findsOneWidget);
    expect(find.text('قريب منك'), findsOneWidget);
    expect(find.textContaining('المسافة التقريبية: 2-5 كم'), findsOneWidget);

    await tester.tap(find.text('الأفضل مطابقة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الأقل سعرًا').last);
    await tester.pumpAndSettle();

    expect(matching.lastSort, 'price');
  });
}

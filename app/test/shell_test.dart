import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nursing_app/core/config/app_environment.dart';
import 'package:nursing_app/data/models/account.dart';
import 'package:nursing_app/data/models/profile.dart';
import 'package:nursing_app/data/models/user_role.dart';

import 'fakes/fake_auth_repository.dart';
import 'fakes/fake_connectivity_service.dart';
import 'fakes/fake_profile_repository.dart';
import 'support/pump_app.dart';

const String userId = 'user-1';
const AuthSession session = AuthSession(
  userId: userId,
  email: 'user@example.com',
);

Profile profile(String name) => Profile(
  id: userId,
  fullName: name,
  phone: null,
  locale: 'ar',
  isActive: true,
);

void main() {
  testWidgets('الشاشة الرئيسية بالعربية واتجاه RTL', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final profiles = FakeProfileRepository(
      profiles: {userId: profile('مريم')},
      roles: {
        userId: const [UserRole.patient],
      },
    );

    await pumpApp(tester, auth: auth, profiles: profiles);

    expect(find.text('ابحث عن ممرض'), findsWidgets);
    final context = tester.element(find.textContaining('مريم').first);
    expect(Directionality.of(context), TextDirection.rtl);
  });

  testWidgets('شريط انقطاع الاتصال يظهر ويختفي', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final connectivity = FakeConnectivityService();
    addTearDown(connectivity.dispose);
    final profiles = FakeProfileRepository(
      profiles: {userId: profile('مريم')},
      roles: {
        userId: const [UserRole.patient],
      },
    );

    await pumpApp(
      tester,
      auth: auth,
      profiles: profiles,
      connectivity: connectivity,
    );
    expect(find.text('لا يوجد اتصال بالإنترنت'), findsNothing);

    connectivity.setOnline(false);
    await tester.pumpAndSettle();
    expect(find.text('لا يوجد اتصال بالإنترنت'), findsOneWidget);

    connectivity.setOnline(true);
    await tester.pumpAndSettle();
    expect(find.text('لا يوجد اتصال بالإنترنت'), findsNothing);
  });

  testWidgets('نسخة بلا إعدادات تقول ذلك بدل أن تتعطل', (tester) async {
    final auth = FakeAuthRepository();
    addTearDown(auth.dispose);

    await pumpApp(
      tester,
      auth: auth,
      profiles: FakeProfileRepository(),
      environment: const AppEnvironment(flavor: AppFlavor.development),
    );

    expect(
      find.text('إعدادات الاتصال بالخادم غير موجودة في هذه النسخة'),
      findsOneWidget,
    );
  });
}

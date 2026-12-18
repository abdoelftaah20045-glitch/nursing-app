import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nursing_app/core/services/location_service.dart';
import 'package:nursing_app/data/models/account.dart';
import 'package:nursing_app/data/models/nurse_profile.dart';
import 'package:nursing_app/data/models/nurse_service_area.dart';
import 'package:nursing_app/data/models/profile.dart';
import 'package:nursing_app/data/models/user_role.dart';

import 'fakes/fake_auth_repository.dart';
import 'fakes/fake_location_service.dart';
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

FakeProfileRepository nurseProfileRepo() => FakeProfileRepository(
  profiles: {userId: profile()},
  roles: {
    userId: const [UserRole.nurse],
  },
);

Future<void> openArea(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.badge_outlined).first);
  await tester.pumpAndSettle();
  await tester.tap(find.text('منطقة عملي'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('الممرض يحفظ منطقته والأحياء', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final nurse = FakeNurseRepository(
      profile: const NurseProfile(providerId: 'provider-1'),
    );

    await pumpApp(
      tester,
      auth: auth,
      profiles: nurseProfileRepo(),
      nurse: nurse,
    );
    await openArea(tester);

    await tester.enterText(find.byType(TextField).at(0), 'الإسكندرية');
    await tester.enterText(find.byType(TextField).at(1), 'سموحة');
    await tester.enterText(find.byType(TextField).at(2), 'سموحة، سيدي جابر');
    await tester.tap(find.widgetWithText(FilledButton, 'حفظ'));
    await tester.pumpAndSettle();

    expect(nurse.serviceArea?.governorate, 'الإسكندرية');
    expect(nurse.serviceArea?.city, 'سموحة');
    expect(nurse.serviceArea?.neighborhoods, ['سموحة', 'سيدي جابر']);
  });

  testWidgets('مشاركة الموقع تحتاج موافقة وتُحفظ بموافقة صريحة', (
    tester,
  ) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final nurse = FakeNurseRepository(
      profile: const NurseProfile(providerId: 'provider-1'),
      serviceArea: const NurseServiceArea(
        providerId: 'provider-1',
        governorate: 'الإسكندرية',
        city: 'سموحة',
      ),
    );
    final location = FakeLocationService(
      position: const DevicePosition(latitude: 31.2, longitude: 29.9),
    );

    await pumpApp(
      tester,
      auth: auth,
      profiles: nurseProfileRepo(),
      nurse: nurse,
      location: location,
    );
    await openArea(tester);

    await tester.tap(find.byType(SwitchListTile).first);
    await tester.pumpAndSettle();

    expect(location.calls, 1);
    expect(nurse.sharedLocation?.latitude, 31.2);
    expect(nurse.sharedLocation?.city, 'سموحة');
  });

  testWidgets('رفض إذن الموقع لا يشارك شيئًا', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final nurse = FakeNurseRepository(
      profile: const NurseProfile(providerId: 'provider-1'),
    );
    final location = FakeLocationService(failureKind: 'denied');

    await pumpApp(
      tester,
      auth: auth,
      profiles: nurseProfileRepo(),
      nurse: nurse,
      location: location,
    );
    await openArea(tester);

    await tester.tap(find.byType(SwitchListTile).first);
    await tester.pumpAndSettle();

    expect(nurse.sharedLocation, isNull);
    expect(find.text('لم يُسمح بالوصول للموقع'), findsOneWidget);
  });

  testWidgets('إيقاف المشاركة يحذف الإحداثيات', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final nurse = FakeNurseRepository(
      profile: const NurseProfile(providerId: 'provider-1'),
      sharedLocation: (latitude: 31.2, longitude: 29.9, city: 'سموحة'),
    );

    await pumpApp(
      tester,
      auth: auth,
      profiles: nurseProfileRepo(),
      nurse: nurse,
    );
    await openArea(tester);

    await tester.tap(find.byType(SwitchListTile).first);
    await tester.pumpAndSettle();

    expect(nurse.clearLocationCalls, 1);
    expect(nurse.sharedLocation, isNull);
  });

  testWidgets('مشاركة التتبع مطفأة افتراضيًا ويشغّلها الممرض بنفسه', (
    tester,
  ) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final nurse = FakeNurseRepository(
      profile: const NurseProfile(providerId: 'provider-1'),
    );

    await pumpApp(
      tester,
      auth: auth,
      profiles: nurseProfileRepo(),
      nurse: nurse,
    );
    await openArea(tester);

    expect(nurse.trackingShared, isFalse);
    await tester.tap(find.text('مشاركة نقاط التتبع أثناء الحجز'));
    await tester.pumpAndSettle();

    expect(nurse.trackingShared, isTrue);
  });
}

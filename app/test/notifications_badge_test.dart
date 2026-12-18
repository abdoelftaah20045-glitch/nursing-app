import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nursing_app/data/models/account.dart';
import 'package:nursing_app/data/models/app_notification.dart';
import 'package:nursing_app/data/models/profile.dart';
import 'package:nursing_app/data/models/user_role.dart';

import 'fakes/fake_auth_repository.dart';
import 'fakes/fake_notifications_repository.dart';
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
  testWidgets('جرس الرئيسية يعرض عدد الإشعارات غير المقروءة', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);

    final notifications = FakeNotificationsRepository(
      items: [
        AppNotification(
          id: 'n1',
          category: 'booking_confirmed',
          titleKey: 'x',
          createdAt: DateTime(2026, 12, 18, 9),
        ),
        AppNotification(
          id: 'n2',
          category: 'booking_reminder',
          titleKey: 'y',
          createdAt: DateTime(2026, 12, 18, 8),
        ),
        AppNotification(
          id: 'n3',
          category: 'review_received',
          titleKey: 'z',
          createdAt: DateTime(2026, 12, 17, 8),
          readAt: DateTime(2026, 12, 17, 9),
        ),
      ],
    );

    await pumpApp(
      tester,
      auth: auth,
      profiles: patientRepo(),
      notifications: notifications,
    );
    await tester.pumpAndSettle();

    expect(find.byType(Badge), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('بلا إشعارات غير مقروءة لا تظهر شارة', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);

    await pumpApp(
      tester,
      auth: auth,
      profiles: patientRepo(),
      notifications: FakeNotificationsRepository(),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Badge), findsNothing);
  });
}

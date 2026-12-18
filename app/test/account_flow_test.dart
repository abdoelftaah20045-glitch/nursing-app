import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nursing_app/data/models/account.dart';
import 'package:nursing_app/data/models/app_notification.dart';
import 'package:nursing_app/data/models/profile.dart';
import 'package:nursing_app/data/models/user_role.dart';

import 'fakes/fake_auth_repository.dart';
import 'fakes/fake_complaints_repository.dart';
import 'fakes/fake_notifications_repository.dart';
import 'fakes/fake_profile_repository.dart';
import 'support/pump_app.dart';

const String userId = 'user-1';
const AuthSession session = AuthSession(userId: userId, email: 'p@example.com');

Profile profile({String name = 'مريم', bool active = true}) => Profile(
  id: userId,
  fullName: name,
  phone: null,
  locale: 'ar',
  isActive: active,
);

void main() {
  testWidgets('الحساب بلا اسم يمر أولًا باستكمال الملف', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final profiles = FakeProfileRepository(
      profiles: {userId: profile(name: '')},
      roles: {
        userId: const [UserRole.patient],
      },
    );

    await pumpApp(tester, auth: auth, profiles: profiles);

    expect(find.text('أكمل بياناتك'), findsWidgets);

    await tester.enterText(find.byType(TextFormField).at(0), 'مريم أحمد');
    await tester.tap(find.widgetWithText(FilledButton, 'حفظ ومتابعة'));
    await tester.pumpAndSettle();

    expect(profiles.lastUpdate?['fullName'], 'مريم أحمد');
    expect(find.text('ابحث عن ممرض'), findsWidgets);
  });

  testWidgets('الحساب الموقوف يرى شاشة الإيقاف فقط', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final profiles = FakeProfileRepository(
      profiles: {userId: profile(active: false)},
      roles: {
        userId: const [UserRole.patient],
      },
    );

    await pumpApp(tester, auth: auth, profiles: profiles);

    expect(find.text('الحساب موقوف'), findsOneWidget);
    expect(find.text('ابحث عن ممرض'), findsNothing);
  });

  testWidgets('الإعدادات تغيّر اللغة فورًا', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final profiles = FakeProfileRepository(
      profiles: {userId: profile()},
      roles: {
        userId: const [UserRole.patient],
      },
    );

    await pumpApp(tester, auth: auth, profiles: profiles);

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(find.text('الإعدادات'), findsWidgets);

    await tester.tap(find.byType(DropdownButtonFormField<Locale>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English').last);
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsWidgets);
  });

  testWidgets('الإشعارات تُقرأ من المستودع وتُعلَّم كمقروءة', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final profiles = FakeProfileRepository(
      profiles: {userId: profile()},
      roles: {
        userId: const [UserRole.patient],
      },
    );
    final notifications = FakeNotificationsRepository(
      items: [
        AppNotification(
          id: 'n1',
          category: 'booking.confirmed',
          titleKey: 'notificationBookingConfirmed',
          createdAt: DateTime(2026, 12, 18),
        ),
        AppNotification(
          id: 'n2',
          category: 'booking.completed',
          titleKey: 'notificationBookingCompleted',
          createdAt: DateTime(2026, 12, 17),
          readAt: DateTime(2026, 12, 17),
        ),
      ],
    );

    await pumpApp(
      tester,
      auth: auth,
      profiles: profiles,
      notifications: notifications,
    );

    await tester.tap(find.byIcon(Icons.notifications_none));
    await tester.pumpAndSettle();

    expect(find.text('تم تأكيد الحجز'), findsOneWidget);
    expect(find.text('اكتملت الخدمة'), findsOneWidget);

    await tester.tap(find.text('تم تأكيد الحجز'));
    await tester.pumpAndSettle();
    expect(notifications.markedRead, ['n1']);
  });

  testWidgets('نموذج الدعم يرسل الطلب فعلًا', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    final profiles = FakeProfileRepository(
      profiles: {userId: profile()},
      roles: {
        userId: const [UserRole.patient],
      },
    );
    final complaints = FakeComplaintsRepository();

    await pumpApp(
      tester,
      auth: auth,
      profiles: profiles,
      complaints: complaints,
    );

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('المساعدة والدعم'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'تأخر الموعد');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'وصلت الممرضة متأخرة نصف ساعة عن الموعد المتفق عليه',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'إرسال'));
    await tester.pumpAndSettle();

    expect(complaints.submitted, hasLength(1));
    expect(complaints.submitted.first['subject'], 'تأخر الموعد');
    expect(find.textContaining('وصلنا طلبك'), findsOneWidget);
  });
}

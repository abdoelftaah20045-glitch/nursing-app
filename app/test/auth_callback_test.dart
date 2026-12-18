import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nursing_app/data/models/account.dart';
import 'package:nursing_app/data/models/profile.dart';
import 'package:nursing_app/data/models/user_role.dart';
import 'package:nursing_app/features/auth/auth_callback_page.dart';
import 'package:nursing_app/l10n/generated/app_localizations.dart';

import 'fakes/fake_auth_repository.dart';
import 'fakes/fake_profile_repository.dart';
import 'support/pump_app.dart';

const String userId = 'user-1';
const AuthSession session = AuthSession(userId: userId, email: 'a@example.com');

void main() {
  group('تحليل رابط العودة', () {
    test('رابط تأكيد الحساب', () {
      final uri = Uri.parse(
        'nursing://auth-callback#access_token=t&refresh_token=r&type=signup',
      );
      expect(isAuthCallbackLink(uri), isTrue);
      expect(authCallbackKind(uri), AuthCallbackKind.confirmation);
    });

    test('رابط إعادة تعيين كلمة المرور', () {
      final uri = Uri.parse(
        'nursing://auth-callback#access_token=t&refresh_token=r&type=recovery',
      );
      expect(authCallbackKind(uri), AuthCallbackKind.recovery);
    });

    test('رابط غريب لا يُعدّ رابط مصادقة', () {
      final uri = Uri.parse('https://example.com/auth-callback');
      expect(isAuthCallbackLink(uri), isFalse);
      expect(authCallbackKind(uri), AuthCallbackKind.unknown);
    });

    test('باراميترات في query تُقرأ كذلك', () {
      final uri = Uri.parse('nursing://auth-callback?type=recovery');
      expect(authCallbackKind(uri), AuthCallbackKind.recovery);
    });
  });

  testWidgets('تأكيد الحساب: رسالة نجاح بعد وجود جلسة', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    await pumpApp(
      tester,
      auth: auth,
      profiles: FakeProfileRepository(
        profiles: {
          userId: const Profile(
            id: userId,
            fullName: 'منى',
            phone: null,
            locale: 'ar',
            isActive: true,
          ),
        },
        roles: {
          userId: const [UserRole.patient],
        },
      ),
    );

    final router =
        tester.widget<MaterialApp>(find.byType(MaterialApp)).routerConfig!
            as GoRouter;
    router.go('/auth-callback?type=signup');
    await tester.pumpAndSettle();

    expect(find.byType(AuthCallbackPage), findsOneWidget);
    final l10n = AppLocalizations.of(
      tester.element(find.byType(AuthCallbackPage)),
    );
    expect(find.text(l10n.authCallbackConfirmed), findsOneWidget);
  });

  testWidgets('إعادة التعيين: نموذج كلمة مرور جديدة', (tester) async {
    final auth = FakeAuthRepository(initialSession: session);
    addTearDown(auth.dispose);
    await pumpApp(
      tester,
      auth: auth,
      profiles: FakeProfileRepository(
        profiles: {
          userId: const Profile(
            id: userId,
            fullName: 'منى',
            phone: null,
            locale: 'ar',
            isActive: true,
          ),
        },
        roles: {
          userId: const [UserRole.patient],
        },
      ),
    );

    final router =
        tester.widget<MaterialApp>(find.byType(MaterialApp)).routerConfig!
            as GoRouter;
    router.go('/auth-callback?type=recovery');
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(AuthCallbackPage)),
    );
    expect(find.text(l10n.authCallbackNewPassword), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'newpassword1');
    await tester.enterText(find.byType(TextField).at(1), 'newpassword1');
    await tester.tap(find.widgetWithText(FilledButton, l10n.authPasswordSave));
    await tester.pumpAndSettle();

    expect(auth.lastUpdatedPassword, 'newpassword1');
    expect(find.text(l10n.authCallbackPasswordSaved), findsOneWidget);
  });

  testWidgets('بلا جلسة: رسالة فشل بعد انتهاء المحاولة', (tester) async {
    final auth = FakeAuthRepository();
    addTearDown(auth.dispose);
    await pumpApp(tester, auth: auth, profiles: FakeProfileRepository());

    final router =
        tester.widget<MaterialApp>(find.byType(MaterialApp)).routerConfig!
            as GoRouter;
    router.go('/auth-callback?type=signup');
    await tester.pump();
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(AuthCallbackPage)),
    );
    expect(find.text(l10n.authCallbackFailed), findsOneWidget);
  });
}

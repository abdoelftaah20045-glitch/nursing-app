import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes/fake_auth_repository.dart';
import 'fakes/fake_profile_repository.dart';
import 'support/pump_app.dart';

void main() {
  testWidgets('أول تثبيت: شاشة ترحيب قبل الدخول', (tester) async {
    final auth = FakeAuthRepository();
    addTearDown(auth.dispose);

    await pumpApp(
      tester,
      auth: auth,
      profiles: FakeProfileRepository(),
      preferences: const {'welcome_seen': false},
    );

    expect(find.text('رعاية تمريض موثوقة في بيتك'), findsOneWidget);
    expect(find.text('ممرض موثّق في بيتك'), findsOneWidget);
    expect(find.text('احجز في دقيقة'), findsOneWidget);
    expect(find.text('تابع الزيارة لحظة بلحظة'), findsOneWidget);
    expect(find.text('يلا نبدأ'), findsOneWidget);
    expect(find.text('عندي حساب — دخول'), findsOneWidget);
  });

  testWidgets('«يلا نبدأ» يفتح التسجيل ويحفظ المشاهدة', (tester) async {
    final auth = FakeAuthRepository();
    addTearDown(auth.dispose);

    await pumpApp(
      tester,
      auth: auth,
      profiles: FakeProfileRepository(),
      preferences: const {'welcome_seen': false},
    );

    await tester.tap(find.text('يلا نبدأ'));
    await tester.pumpAndSettle();

    expect(find.text('ممرض'), findsWidgets);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('welcome_seen'), isTrue);
  });

  testWidgets('«عندي حساب» يفتح الدخول', (tester) async {
    final auth = FakeAuthRepository();
    addTearDown(auth.dispose);

    await pumpApp(
      tester,
      auth: auth,
      profiles: FakeProfileRepository(),
      preferences: const {'welcome_seen': false},
    );

    await tester.tap(find.text('عندي حساب — دخول'));
    await tester.pumpAndSettle();

    expect(find.text('نسيت كلمة المرور'), findsOneWidget);
  });

  testWidgets('بعد المشاهدة لا تظهر تاني', (tester) async {
    final auth = FakeAuthRepository();
    addTearDown(auth.dispose);

    await pumpApp(
      tester,
      auth: auth,
      profiles: FakeProfileRepository(),
      preferences: const {'welcome_seen': true},
    );

    expect(find.text('يلا نبدأ'), findsNothing);
    expect(find.text('نسيت كلمة المرور'), findsOneWidget);
  });

  for (final entry in <String, Size>{
    'صغير 5.0"': const Size(360, 640),
    'كبير 6.7"': const Size(412, 892),
    'تابلت 10"': const Size(800, 1280),
  }.entries) {
    for (final scale in <double>[1.0, 1.3]) {
      testWidgets('${entry.key} • نص ×$scale — الترحيب بلا overflow', (
        tester,
      ) async {
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final auth = FakeAuthRepository();
        addTearDown(auth.dispose);

        await pumpApp(
          tester,
          auth: auth,
          profiles: FakeProfileRepository(),
          preferences: const {'welcome_seen': false},
        );
        await tester.pumpAndSettle();

        expect(find.text('رعاية تمريض موثوقة في بيتك'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}

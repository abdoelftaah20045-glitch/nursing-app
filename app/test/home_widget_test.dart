import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nursing_app/app.dart';
import 'package:nursing_app/core/config/app_environment.dart';
import 'package:nursing_app/core/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes/fake_connectivity_service.dart';

Future<void> pumpApp(
  WidgetTester tester, {
  FakeConnectivityService? connectivity,
  AppEnvironment environment = const AppEnvironment(
    flavor: AppFlavor.development,
    apiBaseUrl: '',
  ),
}) async {
  SharedPreferences.setMockInitialValues({});
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appEnvironmentProvider.overrideWithValue(environment),
        connectivityServiceProvider.overrideWithValue(
          connectivity ?? FakeConnectivityService(),
        ),
      ],
      child: const NursingApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('الشاشة تظهر بالعربية افتراضيًا', (tester) async {
    await pumpApp(tester);
    expect(find.text('خدمات التمريض'), findsWidgets);
    expect(find.text('لا توجد حجوزات بعد'), findsOneWidget);
  });

  testWidgets('العنوان يتبع اللغة المختارة', (tester) async {
    await pumpApp(tester);
    final context = tester.element(find.text('لا توجد حجوزات بعد'));
    expect(Directionality.of(context), TextDirection.rtl);
  });

  testWidgets('قائمة المظهر تحتوي الخيارات الثلاثة', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byIcon(Icons.brightness_6_outlined));
    await tester.pumpAndSettle();
    expect(find.text('نهاري'), findsOneWidget);
    expect(find.text('ليلي'), findsOneWidget);
    expect(find.text('حسب النظام'), findsOneWidget);
  });

  testWidgets('شريط عدم الاتصال يظهر ويختفي', (tester) async {
    final connectivity = FakeConnectivityService();
    addTearDown(connectivity.dispose);

    await pumpApp(tester, connectivity: connectivity);
    expect(find.text('لا يوجد اتصال بالإنترنت'), findsNothing);

    connectivity.setOnline(false);
    await tester.pumpAndSettle();
    expect(find.text('لا يوجد اتصال بالإنترنت'), findsOneWidget);

    connectivity.setOnline(true);
    await tester.pumpAndSettle();
    expect(find.text('لا يوجد اتصال بالإنترنت'), findsNothing);
  });

  testWidgets('إعدادات خاطئة تُظهر رسالة واضحة', (tester) async {
    await pumpApp(
      tester,
      environment: AppEnvironment.fromValues(
        flavor: 'production',
        apiBaseUrl: 'http://insecure.example.com',
      ),
    );
    expect(
      find.text('إعدادات الاتصال بالخادم غير موجودة في هذه النسخة'),
      findsOneWidget,
    );
  });
}

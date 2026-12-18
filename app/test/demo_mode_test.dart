import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nursing_app/app.dart';
import 'package:nursing_app/core/config/app_environment.dart';
import 'package:nursing_app/core/providers.dart';
import 'package:nursing_app/data/demo/demo_backend.dart';
import 'package:shared_preferences/shared_preferences.dart';

const AppEnvironment emptyEnvironment = AppEnvironment(
  flavor: AppFlavor.development,
);

void main() {
  test('بدون إعدادات خادم كل المستودعات تتحول لبيانات العرض المحلية', () {
    final container = ProviderContainer(
      overrides: [
        appEnvironmentProvider.overrideWithValue(emptyEnvironment),
        demoModeProvider.overrideWithValue(true),
      ],
    );
    addTearDown(container.dispose);

    expect(
      container.read(bookingsRepositoryProvider),
      DemoBackend.instance.bookings,
    );
    expect(
      container.read(matchingRepositoryProvider),
      DemoBackend.instance.matching,
    );
    expect(
      container.read(catalogRepositoryProvider),
      DemoBackend.instance.catalog,
    );
    expect(
      container.read(patientRepositoryProvider),
      DemoBackend.instance.patient,
    );
    expect(container.read(authRepositoryProvider), DemoBackend.instance.auth);
  });

  test('بيانات العرض فيها ممرضون ومؤسسات وحجوزات بحالات مختلفة', () async {
    final demo = DemoBackend.instance;
    final nurses = await demo.matching.search();
    final institutions = await demo.directory.list();
    final bookings = await demo.bookings.fetchForPatient(DemoBackend.userId);

    expect(nurses.length, greaterThanOrEqualTo(6));
    expect(institutions.length, greaterThanOrEqualTo(2));
    expect(
      bookings.map((b) => b.status).toSet(),
      containsAll(<String>['confirmed', 'requested', 'completed']),
    );
  });

  test('الحجز الجديد يظهر في حجوزات المريض', () async {
    final demo = DemoBackend.instance;
    final before = (await demo.bookings.fetchForPatient(
      DemoBackend.userId,
    )).length;

    await demo.bookings.create(
      providerId: 'p1',
      providerServiceId: 'ps1',
      scheduledStart: DateTime.now().add(const Duration(days: 5)),
      patientAddressLine: 'شارع النيل 12',
    );

    final after = await demo.bookings.fetchForPatient(DemoBackend.userId);
    expect(after.length, before + 1);
    expect(after.first.status, 'requested');
  });

  testWidgets('التطبيق يقلع بلا خادم ويوصل لشاشة دخول شغالة', (tester) async {
    // شاشة الترحيب مغطاة في welcome_test؛ هنا نختبر الإقلاع للدخول.
    SharedPreferences.setMockInitialValues(<String, Object>{
      'welcome_seen': true,
    });
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appEnvironmentProvider.overrideWithValue(emptyEnvironment),
          demoModeProvider.overrideWithValue(true),
        ],
        child: const NursingApp(),
      ),
    );
    await tester.pumpAndSettle();

    // شريط النسخة التجريبية + شاشة الدخول.
    expect(find.textContaining('نسخة تجريبية'), findsOneWidget);
    expect(find.text('خدمات التمريض'), findsWidgets);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'demo@nursing.app',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'demo1234');
    await tester.tap(find.widgetWithText(FilledButton, 'دخول'));
    await tester.pumpAndSettle();

    // الدخول يوصل للرئيسية ببيانات العرض.
    expect(find.textContaining('منى عبد الرحمن'), findsWidgets);
  });
}

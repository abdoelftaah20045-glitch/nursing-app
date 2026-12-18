import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nursing_app/core/providers.dart';
import 'package:nursing_app/data/demo/demo_admin_console_repository.dart';
import 'package:nursing_app/data/models/admin_console.dart';
import 'package:nursing_app/features/admin/admin_overview_page.dart';
import 'package:nursing_app/features/admin/admin_bookings_page.dart';
import 'package:nursing_app/features/admin/admin_institutions_page.dart';
import 'package:nursing_app/features/admin/admin_payments_page.dart';
import 'package:nursing_app/features/admin/admin_tickets_page.dart';
import 'package:nursing_app/features/admin/admin_providers_page.dart';
import 'package:nursing_app/l10n/generated/app_localizations.dart';

Widget _wrap(Widget child, {Locale locale = const Locale('ar')}) =>
    ProviderScope(
      overrides: [
        adminConsoleRepositoryProvider.overrideWithValue(
          DemoAdminConsoleRepository(),
        ),
      ],
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    );

void main() {
  testWidgets('لوحة الأدمن تعرض الأرقام وقائمة انتظار التوثيق', (tester) async {
    tester.view.physicalSize = const Size(412, 892);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_wrap(const AdminOverviewPage()));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(AdminOverviewPage)),
    );

    expect(find.text(l10n.adminOverviewTitle), findsOneWidget);
    expect(find.text(l10n.adminPendingDocuments), findsOneWidget);
    expect(find.text('أمل حسن'), findsOneWidget);
    expect(find.text('سارة منير'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('قبول مستند يزيله من القائمة ويظهر تأكيد', (tester) async {
    tester.view.physicalSize = const Size(412, 892);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_wrap(const AdminOverviewPage()));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(AdminOverviewPage)),
    );

    await tester.tap(
      find.widgetWithText(FilledButton, l10n.adminApprove).first,
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.adminApproveDone), findsOneWidget);
    expect(find.text('أمل حسن'), findsNothing);
    expect(find.text('سارة منير'), findsOneWidget);
  });

  testWidgets('الرفض بلا سبب لا يُرسل القرار', (tester) async {
    tester.view.physicalSize = const Size(412, 892);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_wrap(const AdminOverviewPage()));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(AdminOverviewPage)),
    );

    await tester.tap(
      find.widgetWithText(OutlinedButton, l10n.adminReject).first,
    );
    await tester.pumpAndSettle();
    expect(find.text(l10n.adminRejectReason), findsOneWidget);

    // إغلاق الحوار بلا سبب: المستند يبقى في القائمة.
    await tester.tap(
      find.text(
        MaterialLocalizations.of(
          tester.element(find.byType(AlertDialog)),
        ).cancelButtonLabel,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('أمل حسن'), findsOneWidget);
  });

  test('نسخة العرض ترجع أرقامًا متسقة', () async {
    final repo = DemoAdminConsoleRepository();
    final overview = await repo.fetchOverview();
    expect(overview.providersTotal, 3);
    expect(overview.providersApproved, 1);
    expect(overview.documentsPending, 2);
    final docs = await repo.fetchPendingDocuments();
    expect(docs.map((d) => d.id), containsAll(<String>['doc-1', 'doc-2']));
    expect(overview, isA<AdminOverview>());
  });

  testWidgets('اعتماد مقدّم خدمة من قائمة المراجعة يزيله من القائمة', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 892);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_wrap(const AdminProvidersPage()));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(AdminProvidersPage)),
    );

    expect(find.text('أمل حسن'), findsOneWidget);

    await tester.tap(
      find.widgetWithText(FilledButton, l10n.adminApprove).first,
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.adminProviderApproved), findsOneWidget);
    expect(find.text(l10n.adminProvidersEmpty), findsOneWidget);
  });

  testWidgets('تبويب «موقوف» يعرض الموقوفين فقط', (tester) async {
    tester.view.physicalSize = const Size(412, 892);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_wrap(const AdminProvidersPage()));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(AdminProvidersPage)),
    );

    await tester.tap(
      find.widgetWithText(ChoiceChip, l10n.adminProviderStatusSuspended),
    );
    await tester.pumpAndSettle();

    expect(find.text('هدى فتحي'), findsOneWidget);
    expect(find.text('أمل حسن'), findsNothing);
  });

  testWidgets('اعتماد مؤسسة معلّقة يزيلها من قائمة الانتظار', (tester) async {
    tester.view.physicalSize = const Size(412, 892);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_wrap(const AdminInstitutionsPage()));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(AdminInstitutionsPage)),
    );

    expect(find.text('وكالة رعاية الإسكندرية'), findsOneWidget);

    await tester.tap(
      find.widgetWithText(FilledButton, l10n.adminApprove).first,
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.adminInstitutionUpdated), findsOneWidget);
    expect(find.text(l10n.adminInstitutionsEmpty), findsOneWidget);
  });

  testWidgets('إغلاق تذكرة دعم يزيلها من قائمة المفتوحة', (tester) async {
    tester.view.physicalSize = const Size(412, 892);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_wrap(const AdminTicketsPage()));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(AdminTicketsPage)),
    );

    expect(find.text('الحجز اتأخر'), findsOneWidget);

    await tester.tap(find.text(l10n.adminCloseTicket));
    await tester.pumpAndSettle();

    expect(find.text(l10n.adminTicketClosed), findsOneWidget);
    expect(find.text(l10n.adminTicketsEmpty), findsOneWidget);
  });

  testWidgets('متابعة الحجوزات تعرض الطرفين والمبلغ وتفلتر بالحالة', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 892);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_wrap(const AdminBookingsPage()));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(AdminBookingsPage)),
    );

    expect(find.text('منى عبد الرحمن ← أمل حسن'), findsOneWidget);

    await tester.tap(
      find.widgetWithText(ChoiceChip, l10n.adminBookingStatusCancelled),
    );
    await tester.pumpAndSettle();

    expect(find.text('هدى فتحي ← أمل حسن'), findsOneWidget);
    expect(find.text('منى عبد الرحمن ← أمل حسن'), findsNothing);
  });

  // شاشات الأدمن على مقاسات مختلفة ونص مكبّر: لا overflow.
  const sizes = <String, Size>{
    'صغير 5.0"': Size(360, 640),
    'كبير 6.7"': Size(412, 892),
    'تابلت 10"': Size(800, 1280),
  };
  for (final entry in sizes.entries) {
    for (final scale in <double>[1.0, 1.3]) {
      testWidgets('${entry.key} • نص ×$scale — شاشات الأدمن بلا overflow', (
        tester,
      ) async {
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        for (final page in <Widget>[
          const AdminOverviewPage(),
          const AdminProvidersPage(),
          const AdminInstitutionsPage(),
          const AdminTicketsPage(),
          const AdminBookingsPage(),
          const AdminPaymentsPage(),
        ]) {
          await tester.pumpWidget(_wrap(page));
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: '${entry.key} ×$scale — ${page.runtimeType}',
          );
        }
      });
    }
  }

  testWidgets('المدفوعات تعرض إيراد الأيام ومدخل قواعد العمولة', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 892);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_wrap(const AdminPaymentsPage()));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(AdminPaymentsPage)),
    );

    expect(find.text(l10n.commissionRulesTitle), findsOneWidget);
    expect(find.text(l10n.adminDailyRevenue), findsOneWidget);
    expect(find.text('2026-12-18'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

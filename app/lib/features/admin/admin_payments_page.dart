import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/admin_console.dart';
import '../../l10n/generated/app_localizations.dart';
import '../shell/app_scaffold.dart';

/// المدفوعات والعمولة: إجمالي المنصة + إيراد كل يوم، ومدخل لقواعد العمولة
/// المتغيرة. لا تُحسب أي نسبة هنا: النسبة تُدار في `commission_rules`.
class AdminPaymentsPage extends ConsumerStatefulWidget {
  const AdminPaymentsPage({super.key});

  @override
  ConsumerState<AdminPaymentsPage> createState() => _AdminPaymentsPageState();
}

class _AdminPaymentsPageState extends ConsumerState<AdminPaymentsPage> {
  late Future<(AdminOverview, List<AdminDailyRevenue>)> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<(AdminOverview, List<AdminDailyRevenue>)> _load() async {
    final repo = ref.read(adminConsoleRepositoryProvider);
    final overview = await repo.fetchOverview();
    final days = await repo.fetchDailyRevenue();
    return (overview, days);
  }

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppScaffold(
      title: l10n.adminPaymentsTitle,
      body: FutureBuilder<(AdminOverview, List<AdminDailyRevenue>)>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }
          if (snapshot.hasError) {
            return ErrorView(
              message: l10n.errorUnexpected,
              retryLabel: l10n.commonRetry,
              onRetry: _reload,
            );
          }
          final (overview, days) = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: _MoneyCard(
                      label: l10n.adminStatGmv,
                      value: overview.gmvMinor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MoneyCard(
                      label: l10n.adminStatRevenue,
                      value: overview.platformRevenueMinor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.percent_outlined),
                  title: Text(l10n.commissionRulesTitle),
                  subtitle: Text(l10n.commissionRulesEmptyHint),
                  trailing: const Icon(Icons.chevron_left),
                  onTap: () => context.push(Routes.commissionRules),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                l10n.adminDailyRevenue,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              if (days.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: EmptyView(
                    icon: Icons.payments_outlined,
                    title: l10n.adminDailyRevenueEmpty,
                  ),
                )
              else
                ...days.map(
                  (day) => Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _date(day.day),
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.adminBookingsCount(day.bookings),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${day.gmvMinor ~/ 100} ${l10n.adminCurrencySuffix} • ${day.revenueMinor ~/ 100} ${l10n.adminCurrencySuffix}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  String _date(DateTime value) {
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '${value.year}-$month-$day';
  }
}

class _MoneyCard extends StatelessWidget {
  const _MoneyCard({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            Text(
              '${value ~/ 100} ${l10n.adminCurrencySuffix}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ],
        ),
      ),
    );
  }
}

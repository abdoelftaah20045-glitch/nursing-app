import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/booking_summary.dart';
import '../../l10n/generated/app_localizations.dart';
import '../bookings/bookings_page.dart';
import '../session/session_controller.dart';
import '../shell/app_scaffold.dart';

/// السجل المالي للممرض: كل حجز مكتمل بصافي المستحق، ومجموع الشهر.
/// كل الأرقام من اللقطة المالية المحفوظة مع الحجز — لا حساب في التطبيق.
class NurseEarningsPage extends ConsumerStatefulWidget {
  const NurseEarningsPage({super.key});

  @override
  ConsumerState<NurseEarningsPage> createState() => _NurseEarningsPageState();
}

class _NurseEarningsPageState extends ConsumerState<NurseEarningsPage> {
  Future<List<BookingSummary>>? _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final userId = ref.read(sessionProvider).value?.session?.userId;
    final bookings = ref.read(bookingsRepositoryProvider);
    final nurses = ref.read(nurseRepositoryProvider);
    setState(() {
      _future = () async {
        if (userId == null) return <BookingSummary>[];
        final providerId = await nurses.fetchProviderId(userId);
        if (providerId == null) return <BookingSummary>[];
        return bookings.fetchForProvider(providerId);
      }();
    });
  }

  String _monthLabel(DateTime value) =>
      '${value.year}-${value.month.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return AppScaffold(
      title: l10n.earningsTitle,
      actions: [
        IconButton(
          tooltip: l10n.commonBack,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ],
      body: FutureBuilder<List<BookingSummary>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return LoadingView(message: l10n.commonLoading);
          }
          if (snapshot.hasError) {
            return ErrorView(
              message: l10n.errorNetwork,
              retryLabel: l10n.commonRetry,
              onRetry: _load,
            );
          }
          final completed = (snapshot.data ?? const <BookingSummary>[])
              .where((booking) => booking.status == 'completed')
              .toList(growable: false);
          if (completed.isEmpty) {
            return EmptyView(
              icon: Icons.receipt_long_outlined,
              title: l10n.earningsEmpty,
            );
          }

          final byMonth = <String, List<BookingSummary>>{};
          for (final booking in completed) {
            final date = booking.scheduledStart;
            final key = date == null ? '—' : _monthLabel(date);
            byMonth.putIfAbsent(key, () => <BookingSummary>[]).add(booking);
          }
          final months = byMonth.keys.toList()..sort((a, b) => b.compareTo(a));
          final totalMinor = completed.fold<int>(
            0,
            (sum, booking) => sum + (booking.providerNetMinor ?? 0),
          );
          final currency = completed.first.currency;

          return SafeArea(
            child: ListView(
              padding: AppSpacing.screen,
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.m),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: AppRadius.cardLargeBorder,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.earningsTotal,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        formatMinor(totalMinor, currency),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.earningsCompletedCount(completed.length),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.l),
                for (final month in months) ...[
                  Row(
                    children: [
                      Text(month, style: theme.textTheme.titleMedium),
                      const Spacer(),
                      Text(
                        formatMinor(
                          byMonth[month]!.fold<int>(
                            0,
                            (sum, booking) =>
                                sum + (booking.providerNetMinor ?? 0),
                          ),
                          currency,
                        ),
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s),
                  for (final booking in byMonth[month]!)
                    Card(
                      margin: const EdgeInsets.only(bottom: AppSpacing.s),
                      child: ListTile(
                        leading: const Icon(Icons.receipt_long_outlined),
                        title: Text(
                          booking.serviceName ?? booking.bookingNumber,
                        ),
                        subtitle: Text(
                          [
                            booking.bookingNumber,
                            if (booking.scheduledStart != null)
                              '${booking.scheduledStart!.year}-'
                                  '${booking.scheduledStart!.month.toString().padLeft(2, '0')}-'
                                  '${booking.scheduledStart!.day.toString().padLeft(2, '0')}',
                          ].join(' • '),
                        ),
                        trailing: Text(
                          formatMinor(
                            booking.providerNetMinor ?? 0,
                            booking.currency,
                          ),
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: AppSpacing.m),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

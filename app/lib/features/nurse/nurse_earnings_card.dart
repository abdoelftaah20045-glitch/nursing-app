import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../data/models/booking_summary.dart';
import '../../l10n/generated/app_localizations.dart';
import '../bookings/bookings_page.dart';
import '../session/session_controller.dart';

/// ملخص أرباح الممرض: مجموع صافي المستحق من الحجوزات المكتملة فقط.
/// الأرقام تأتي من اللقطة المالية المحفوظة مع كل حجز، لا من حساب في التطبيق.
class NurseEarningsCard extends ConsumerStatefulWidget {
  const NurseEarningsCard({super.key});

  @override
  ConsumerState<NurseEarningsCard> createState() => _NurseEarningsCardState();
}

class _NurseEarningsCardState extends ConsumerState<NurseEarningsCard> {
  Future<List<BookingSummary>>? _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final userId = ref.read(sessionProvider).value?.session?.userId;
    final repository = ref.read(bookingsRepositoryProvider);
    setState(() {
      _future = userId == null
          ? Future.value(const <BookingSummary>[])
          : repository.fetchForProvider(userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Card(
      child: FutureBuilder<List<BookingSummary>>(
        future: _future,
        builder: (context, snapshot) {
          final bookings = snapshot.data ?? const <BookingSummary>[];
          final completed = bookings.where((b) => b.status == 'completed');
          final net = completed.fold<int>(
            0,
            (sum, booking) => sum + (booking.providerNetMinor ?? 0),
          );
          final currency = completed.isEmpty ? 'EGP' : completed.first.currency;

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.account_balance_wallet_outlined,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      l10n.nurseEarningsTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (snapshot.connectionState != ConnectionState.done)
                  const LinearProgressIndicator()
                else if (completed.isEmpty)
                  Text(l10n.nurseEarningsEmpty)
                else
                  Text(
                    formatMinor(net, currency),
                    style: theme.textTheme.headlineSmall,
                  ),
                const SizedBox(height: 4),
                Text(
                  l10n.nurseEarningsBody,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton.icon(
                    onPressed: () => context.push(Routes.nurseEarnings),
                    icon: const Icon(Icons.receipt_long_outlined),
                    label: Text(l10n.earningsTitle),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

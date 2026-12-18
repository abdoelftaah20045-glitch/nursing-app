import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/booking_summary.dart';
import '../../data/models/user_role.dart';
import '../../data/repositories/bookings_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../session/session_controller.dart';
import '../shell/app_scaffold.dart';

/// حجوزات المستخدم: القادمة والسابقة، بحالاتها الحقيقية من قاعدة البيانات.
class BookingsPage extends ConsumerStatefulWidget {
  const BookingsPage({super.key});

  @override
  ConsumerState<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends ConsumerState<BookingsPage> {
  Future<List<BookingSummary>>? _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final account = ref.read(sessionProvider).value;
    final userId = account?.session?.userId;
    if (userId == null) {
      setState(() => _future = Future.value(const <BookingSummary>[]));
      return;
    }
    final repository = ref.read(bookingsRepositoryProvider);
    setState(() {
      _future = account?.primaryRole == UserRole.patient
          ? repository.fetchForPatient(userId)
          : Future.value(const <BookingSummary>[]);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppScaffold(
      title: l10n.bookingsTitle,
      actions: [
        IconButton(
          tooltip: l10n.commonBack,
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            final role = ref.read(sessionProvider).value?.primaryRole;
            context.go(role == null ? Routes.signIn : Routes.homeFor(role));
          },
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
              message: snapshot.error is BookingsFailure
                  ? l10n.errorNetwork
                  : l10n.errorUnexpected,
              retryLabel: l10n.commonRetry,
              onRetry: _load,
            );
          }
          final bookings = snapshot.data ?? const <BookingSummary>[];
          if (bookings.isEmpty) {
            return EmptyView(
              icon: Icons.event_busy_outlined,
              title: l10n.bookingsEmpty,
            );
          }

          final upcoming = bookings.where((b) => b.isActive).toList();
          final history = bookings.where((b) => b.isFinished).toList();

          return DefaultTabController(
            length: 2,
            child: Column(
              children: [
                TabBar(
                  tabs: [
                    Tab(text: '${l10n.bookingsUpcoming} (${upcoming.length})'),
                    Tab(text: '${l10n.bookingsHistory} (${history.length})'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _BookingList(items: upcoming, emptyLabel: l10n.bookingsEmpty),
                      _BookingList(items: history, emptyLabel: l10n.bookingsEmpty),
                    ],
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

class _BookingList extends StatelessWidget {
  const _BookingList({required this.items, required this.emptyLabel});

  final List<BookingSummary> items;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return EmptyView(icon: Icons.event_note_outlined, title: emptyLabel);
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) => _BookingCard(booking: items[index]),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking});

  final BookingSummary booking;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final start = booking.scheduledStart;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    booking.serviceName ?? l10n.bookingsTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Chip(
                  label: Text(bookingStatusText(l10n, booking.status)),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (start != null)
              Text(
                '${start.year}-${start.month.toString().padLeft(2, '0')}-'
                '${start.day.toString().padLeft(2, '0')} '
                '${start.hour.toString().padLeft(2, '0')}:'
                '${start.minute.toString().padLeft(2, '0')}',
                style: theme.textTheme.bodyMedium,
              ),
            if (booking.providerName != null)
              Text(
                booking.providerName!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            const SizedBox(height: 8),
            Text(
              formatMinor(booking.priceMinor, booking.currency),
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// السعر يُخزَّن بالقرش؛ يُعرض هنا بلا أي حساب عملة في الكود.
String formatMinor(int minor, String currency) {
  final whole = minor ~/ 100;
  final fraction = (minor % 100).toString().padLeft(2, '0');
  return '$whole.$fraction $currency';
}

String bookingStatusText(AppLocalizations l10n, String status) => switch (status) {
  'requested' => l10n.bookingStatusRequested,
  'confirmed' => l10n.bookingStatusConfirmed,
  'in_progress' => l10n.bookingStatusInProgress,
  'completed' => l10n.bookingStatusCompleted,
  'cancelled' => l10n.bookingStatusCancelled,
  'declined' => l10n.bookingStatusDeclined,
  'no_show' => l10n.bookingStatusNoShow,
  _ => status,
};

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/admin_console.dart';
import '../../l10n/generated/app_localizations.dart';
import '../shell/app_scaffold.dart';

/// متابعة الحجوزات للأدمن: الحالة والمبلغ والطرفان. قراءة فقط:
/// لا تعديل على حجز من هنا، لأن تغيير حالة الحجز له مساره المحمي.
class AdminBookingsPage extends ConsumerStatefulWidget {
  const AdminBookingsPage({super.key});

  @override
  ConsumerState<AdminBookingsPage> createState() => _AdminBookingsPageState();
}

class _AdminBookingsPageState extends ConsumerState<AdminBookingsPage> {
  String? _status;
  late Future<List<AdminBookingRow>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<AdminBookingRow>> _load() =>
      ref.read(adminConsoleRepositoryProvider).fetchBookings(status: _status);

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final statuses = <String?>[
      null,
      'requested',
      'confirmed',
      'in_progress',
      'completed',
      'cancelled',
    ];
    return AppScaffold(
      title: l10n.adminBookingsTitle,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final status in statuses)
                  ChoiceChip(
                    label: Text(
                      status == null
                          ? l10n.adminBookingsAll
                          : _statusLabel(l10n, status),
                    ),
                    selected: _status == status,
                    onSelected: (_) {
                      setState(() {
                        _status = status;
                        _future = _load();
                      });
                    },
                  ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<AdminBookingRow>>(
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
                final bookings = snapshot.data ?? const <AdminBookingRow>[];
                if (bookings.isEmpty) {
                  return EmptyView(
                    icon: Icons.event_busy_outlined,
                    title: l10n.adminBookingsEmpty,
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: bookings.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final booking = bookings[index];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${booking.patientName} ← ${booking.providerName}',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _statusLabel(l10n, booking.status),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_date(booking.scheduledStart)} • ${booking.totalMinor ~/ 100} ${l10n.adminCurrencySuffix}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _date(DateTime value) {
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    return '${value.year}-$month-$day $hour:$minute';
  }

  String _statusLabel(AppLocalizations l10n, String status) => switch (status) {
    'confirmed' => l10n.adminBookingStatusConfirmed,
    'in_progress' => l10n.adminBookingStatusInProgress,
    'completed' => l10n.adminBookingStatusCompleted,
    'cancelled' => l10n.adminBookingStatusCancelled,
    'declined' => l10n.adminBookingStatusDeclined,
    'no_show' => l10n.adminBookingStatusNoShow,
    _ => l10n.adminBookingStatusRequested,
  };
}

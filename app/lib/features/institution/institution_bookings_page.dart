import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/booking_summary.dart';
import '../../l10n/generated/app_localizations.dart';
import '../bookings/bookings_page.dart';
import '../session/session_controller.dart';
import '../shell/app_scaffold.dart';

/// حجوزات المؤسسة: كل حجوزات مقدّمي الخدمة التابعين لها.
class InstitutionBookingsPage extends ConsumerStatefulWidget {
  const InstitutionBookingsPage({super.key});

  @override
  ConsumerState<InstitutionBookingsPage> createState() =>
      _InstitutionBookingsPageState();
}

class _InstitutionBookingsPageState
    extends ConsumerState<InstitutionBookingsPage> {
  Future<List<BookingSummary>>? _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final profileId = ref.read(sessionProvider).value?.session?.userId;
    final repository = ref.read(institutionRepositoryProvider);
    setState(() {
      _future = () async {
        if (profileId == null) return <BookingSummary>[];
        final institution = await repository.fetchMine(profileId);
        if (institution == null) return <BookingSummary>[];
        return repository.fetchBookings(institution.id);
      }();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppScaffold(
      title: l10n.institutionBookings,
      actions: [
        IconButton(
          tooltip: l10n.commonBack,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(Routes.institutionProfile),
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
          final bookings = snapshot.data ?? const <BookingSummary>[];
          if (bookings.isEmpty) {
            return EmptyView(
              icon: Icons.event_busy_outlined,
              title: l10n.institutionBookingsEmpty,
            );
          }

          return SafeArea(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: bookings.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final booking = bookings[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.event_note_outlined),
                    title: Text(booking.serviceName ?? booking.bookingNumber),
                    subtitle: Text(
                      [
                        if (booking.providerName != null) booking.providerName!,
                        if (booking.assignedStaffName != null)
                          l10n.institutionAssignedTo(booking.assignedStaffName!)
                        else
                          l10n.institutionUnassigned,
                        formatMinor(booking.priceMinor, booking.currency),
                      ].join(' — '),
                    ),
                    trailing: Chip(
                      label: Text(bookingStatusText(l10n, booking.status)),
                      visualDensity: VisualDensity.compact,
                    ),
                    onTap: () => context.go(
                      '${Routes.institutionBookingAssign}?booking=${booking.id}',
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/booking_summary.dart';
import '../../data/models/provider_contact.dart';
import '../../l10n/generated/app_localizations.dart';
import '../session/session_controller.dart';
import '../shell/app_scaffold.dart';
import 'bookings_page.dart';

/// تفاصيل حجز واحد. رقم مقدّم الخدمة يظهر بعد قبول الحجز فقط.
class BookingDetailsPage extends ConsumerStatefulWidget {
  const BookingDetailsPage({required this.bookingId, super.key});

  final String bookingId;

  @override
  ConsumerState<BookingDetailsPage> createState() => _BookingDetailsPageState();
}

class _BookingDetailsPageState extends ConsumerState<BookingDetailsPage> {
  Future<({BookingSummary? booking, ProviderContact? contact})>? _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final userId = ref.read(sessionProvider).value?.session?.userId;
    final repository = ref.read(bookingsRepositoryProvider);
    setState(() {
      _future = () async {
        if (userId == null) {
          return (booking: null, contact: null);
        }
        final bookings = await repository.fetchForPatient(userId);
        final booking = bookings
            .where((item) => item.id == widget.bookingId)
            .firstOrNull;
        final contact = await repository.fetchProviderContact(widget.bookingId);
        return (booking: booking, contact: contact);
      }();
    });
  }

  Color _statusColor(BuildContext context, String status) {
    final scheme = Theme.of(context).colorScheme;
    final statusColors = AppStatusColors.of(context);
    return switch (status) {
      'requested' => statusColors.warning,
      'confirmed' || 'in_progress' => scheme.primary,
      'completed' => statusColors.success,
      _ => scheme.error,
    };
  }

  Color _statusSurface(BuildContext context, String status) {
    final scheme = Theme.of(context).colorScheme;
    final statusColors = AppStatusColors.of(context);
    return switch (status) {
      'requested' => statusColors.warningSurface,
      'confirmed' || 'in_progress' => scheme.primaryContainer,
      'completed' => statusColors.successSurface,
      _ => scheme.errorContainer,
    };
  }

  String _when(DateTime value) =>
      '${value.year}-${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')} • '
      '${value.hour.toString().padLeft(2, '0')}:'
      '${value.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return AppScaffold(
      title: l10n.bookingDetailsTitle,
      actions: [
        IconButton(
          tooltip: l10n.commonBack,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(Routes.bookings),
        ),
      ],
      body:
          FutureBuilder<({BookingSummary? booking, ProviderContact? contact})>(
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
              final booking = snapshot.data?.booking;
              if (booking == null) {
                return EmptyView(
                  icon: Icons.event_busy_outlined,
                  title: l10n.bookingsEmpty,
                );
              }
              final contact = snapshot.data?.contact;

              return SafeArea(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    booking.serviceName ??
                                        booking.bookingNumber,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _statusSurface(
                                      context,
                                      booking.status,
                                    ),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    bookingStatusText(l10n, booking.status),
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(
                                          color: _statusColor(
                                            context,
                                            booking.status,
                                          ),
                                        ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _DetailRow(
                              icon: Icons.confirmation_number_outlined,
                              label: l10n.bookingNumberLabel,
                              value: booking.bookingNumber,
                            ),
                            if (booking.scheduledStart != null)
                              _DetailRow(
                                icon: Icons.schedule_rounded,
                                label: l10n.bookingCreateTime,
                                value: _when(booking.scheduledStart!),
                              ),
                            if (booking.providerName != null)
                              _DetailRow(
                                icon: Icons.person_outline_rounded,
                                label: l10n.bookingProviderLabel,
                                value: booking.providerName!,
                              ),
                            _DetailRow(
                              icon: Icons.payments_outlined,
                              label: l10n.bookingPriceLabel,
                              value: formatMinor(
                                booking.priceMinor,
                                booking.currency,
                              ),
                              emphasize: true,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.phone_in_talk_outlined,
                                  size: 20,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  l10n.bookingNursePhone,
                                  style: theme.textTheme.titleSmall,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              contact?.phone == null || contact!.phone!.isEmpty
                                  ? l10n.bookingNursePhoneLocked
                                  : contact.phone!,
                              style: theme.textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.bookingNursePhoneHint,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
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

/// سطر تفصيل: تسمية وقيمة.
class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  value,
                  style: emphasize
                      ? theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        )
                      : theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

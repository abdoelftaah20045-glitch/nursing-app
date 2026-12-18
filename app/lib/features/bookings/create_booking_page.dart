import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/availability_rule.dart';
import '../../data/models/patient_address.dart';
import '../../data/models/provider_service_offer.dart';
import '../../data/repositories/bookings_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../session/session_controller.dart';
import '../shell/app_scaffold.dart';
import 'bookings_page.dart';

/// إنشاء طلب حجز: الخدمة والموعد والعنوان. السعر والعمولة يحسبهما السيرفر.
class CreateBookingPage extends ConsumerStatefulWidget {
  const CreateBookingPage({required this.providerId, super.key});

  final String providerId;

  @override
  ConsumerState<CreateBookingPage> createState() => _CreateBookingPageState();
}

class _CreateBookingPageState extends ConsumerState<CreateBookingPage> {
  Future<
    ({
      List<ProviderServiceOffer> offers,
      List<PatientAddress> addresses,
      List<AvailabilityRule> availability,
    })
  >?
  _future;

  ProviderServiceOffer? _offer;
  PatientAddress? _address;
  DateTime _start = DateTime.now().add(const Duration(days: 1));
  final TextEditingController _notes = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  void _load() {
    final userId = ref.read(sessionProvider).value?.session?.userId;
    final matching = ref.read(matchingRepositoryProvider);
    final patients = ref.read(patientRepositoryProvider);
    final nurses = ref.read(nurseRepositoryProvider);
    setState(() {
      _future = () async {
        final offers = await matching.fetchProviderServices(widget.providerId);
        final addresses = userId == null
            ? const <PatientAddress>[]
            : await patients.fetchAddresses(userId);
        List<AvailabilityRule> availability;
        try {
          availability = await nurses.fetchAvailability(widget.providerId);
        } on Exception {
          availability = const <AvailabilityRule>[];
        }
        _offer ??= offers.isEmpty ? null : offers.first;
        _address ??= addresses.isEmpty ? null : addresses.first;
        return (
          offers: offers,
          addresses: addresses,
          availability: availability,
        );
      }();
    });
  }

  /// مواعيد متاحة من جدول إتاحة الممرض: الأيام القادمة اللي فيها وردية.
  List<DateTime> _slots(List<AvailabilityRule> rules) {
    if (rules.isEmpty) return const <DateTime>[];
    final now = DateTime.now();
    final slots = <DateTime>[];
    for (var day = 0; day < 14 && slots.length < 9; day++) {
      final date = DateTime(
        now.year,
        now.month,
        now.day,
      ).add(Duration(days: day));
      final weekday = date.weekday % 7; // 0 = الأحد، نفس ترتيب القاعدة.
      final dayRules = rules.where(
        (rule) => rule.isActive && rule.weekday == weekday,
      );
      for (final rule in dayRules) {
        for (
          var minutes = rule.startMinutes;
          minutes + 45 <= rule.endMinutes && slots.length < 9;
          minutes += 90
        ) {
          final slot = date.add(Duration(minutes: minutes));
          if (slot.isAfter(now.add(const Duration(hours: 1)))) slots.add(slot);
        }
      }
    }
    return slots;
  }

  String _dateLabel(DateTime value) =>
      '${value.year}-${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')} • '
      '${value.hour.toString().padLeft(2, '0')}:'
      '${value.minute.toString().padLeft(2, '0')}';

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_start),
    );
    if (time == null) return;
    setState(() {
      _start = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final offer = _offer;
    if (offer == null || _busy) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(bookingsRepositoryProvider)
          .create(
            providerId: widget.providerId,
            providerServiceId: offer.providerServiceId,
            scheduledStart: _start,
            patientAddressLine: _address == null
                ? null
                : '${_address!.addressLine} · ${_address!.city}',
            notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
          );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.bookingCreated)));
      context.go(Routes.bookings);
    } on BookingsFailure {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.errorUnexpected)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return AppScaffold(
      title: l10n.bookingCreateTitle,
      actions: [
        IconButton(
          tooltip: l10n.commonBack,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ],
      body:
          FutureBuilder<
            ({
              List<ProviderServiceOffer> offers,
              List<PatientAddress> addresses,
              List<AvailabilityRule> availability,
            })
          >(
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
              final offers = snapshot.data?.offers ?? const [];
              final addresses = snapshot.data?.addresses ?? const [];
              if (offers.isEmpty) {
                return EmptyView(
                  icon: Icons.medical_services_outlined,
                  title: l10n.bookingCreateNoServices,
                );
              }

              return SafeArea(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(
                      l10n.bookingCreateService,
                      style: theme.textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    for (final offer in offers)
                      RadioListTile<bool>(
                        value: true,
                        groupValue:
                            _offer?.providerServiceId ==
                            offer.providerServiceId,
                        onChanged: (_) => setState(() => _offer = offer),
                        title: Text(offer.name),
                        subtitle: offer.priceMinor == null
                            ? null
                            : Text(
                                formatMinor(offer.priceMinor!, offer.currency),
                              ),
                      ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.bookingCreateTime,
                      style: theme.textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    if (_slots(
                      snapshot.data?.availability ?? const [],
                    ).isNotEmpty) ...[
                      Text(
                        l10n.bookingCreateSlotsHint,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final slot in _slots(
                            snapshot.data?.availability ?? const [],
                          ))
                            ChoiceChip(
                              label: Text(_dateLabel(slot)),
                              selected: _start == slot,
                              onSelected: (_) => setState(() => _start = slot),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                    OutlinedButton.icon(
                      onPressed: _pickDateTime,
                      icon: const Icon(Icons.event_outlined),
                      label: Text(_dateLabel(_start)),
                    ),
                    if (addresses.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        l10n.bookingCreateAddress,
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(height: 8),
                      for (final address in addresses)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            _address?.id == address.id
                                ? Icons.radio_button_checked
                                : Icons.radio_button_unchecked,
                            color: theme.colorScheme.primary,
                          ),
                          title: Text(address.label),
                          subtitle: Text(
                            '${address.addressLine} · ${address.city}',
                          ),
                          onTap: () => setState(() => _address = address),
                        ),
                    ],
                    const SizedBox(height: 16),
                    TextField(
                      controller: _notes,
                      maxLines: 3,
                      maxLength: 500,
                      decoration: InputDecoration(
                        labelText: l10n.bookingCreateNotes,
                      ),
                    ),
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: _busy ? null : _submit,
                      child: Text(l10n.bookingCreateSubmit),
                    ),
                  ],
                ),
              );
            },
          ),
    );
  }
}

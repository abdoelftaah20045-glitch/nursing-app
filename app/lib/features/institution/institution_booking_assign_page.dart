import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/booking_summary.dart';
import '../../data/models/institution.dart';
import '../../data/repositories/institution_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../session/session_controller.dart';
import '../shell/app_scaffold.dart';

/// شاشة إسناد الحجز: موظف المؤسسة يختار من طاقمه من يتابع الحجز.
/// الإسناد هو ما يفتح بيانات التتبع والملف الطبي للموظف، فبدونه لا يرى شيئًا.
class InstitutionBookingAssignPage extends ConsumerStatefulWidget {
  const InstitutionBookingAssignPage({required this.bookingId, super.key});

  final String bookingId;

  @override
  ConsumerState<InstitutionBookingAssignPage> createState() =>
      _InstitutionBookingAssignPageState();
}

class _InstitutionBookingAssignPageState
    extends ConsumerState<InstitutionBookingAssignPage> {
  Future<
    ({
      BookingSummary? booking,
      List<InstitutionStaffMember> staff,
    })
  >?
  _future;

  String? _selectedProfileId;
  bool _selectionTouched = false;
  bool _saving = false;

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
        if (profileId == null) {
          return (booking: null, staff: <InstitutionStaffMember>[]);
        }
        final institution = await repository.fetchMine(profileId);
        if (institution == null) {
          return (booking: null, staff: <InstitutionStaffMember>[]);
        }
        final bookings = await repository.fetchBookings(institution.id);
        final booking = bookings
            .where((item) => item.id == widget.bookingId)
            .firstOrNull;
        return (
          booking: booking,
          staff: await repository.fetchStaff(institution.id),
        );
      }();
    });
  }

  Future<void> _save(String? profileId) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _saving = true);
    try {
      await ref
          .read(institutionRepositoryProvider)
          .assignBookingStaff(bookingId: widget.bookingId, profileId: profileId);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.institutionAssignSaved)));
      context.go(Routes.institutionBookings);
    } on InstitutionFailure {
      if (!mounted) return;
      setState(() => _saving = false);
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
      title: l10n.institutionAssignBooking,
      actions: [
        IconButton(
          tooltip: l10n.commonBack,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(Routes.institutionBookings),
        ),
      ],
      body:
          FutureBuilder<
            ({
              BookingSummary? booking,
              List<InstitutionStaffMember> staff,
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
              final booking = snapshot.data?.booking;
              final staff = (snapshot.data?.staff ?? const [])
                  .where((member) => member.isActive)
                  .toList(growable: false);
              if (booking == null) {
                return EmptyView(
                  icon: Icons.event_busy_outlined,
                  title: l10n.institutionBookingsEmpty,
                );
              }
              if (staff.isEmpty) {
                return EmptyView(
                  icon: Icons.groups_outlined,
                  title: l10n.institutionTeamEmpty,
                );
              }

              if (!_selectionTouched) {
                _selectedProfileId = booking.assignedStaffProfileId;
              }

              return SafeArea(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.event_note_outlined),
                        title: Text(
                          booking.serviceName ?? booking.bookingNumber,
                        ),
                        subtitle: Text(
                          [
                            if (booking.providerName != null)
                              booking.providerName!,
                            if (booking.assignedStaffName != null)
                              l10n.institutionAssignedTo(
                                booking.assignedStaffName!,
                              )
                            else
                              l10n.institutionUnassigned,
                          ].join(' — '),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.institutionAssignBookingIntro,
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    _StaffOption(
                      title: l10n.institutionUnassigned,
                      selected: _selectedProfileId == null,
                      onTap: () => setState(() {
                        _selectionTouched = true;
                        _selectedProfileId = null;
                      }),
                    ),
                    for (final member in staff)
                      _StaffOption(
                        title: member.fullName,
                        subtitle: member.title,
                        selected: _selectedProfileId == member.profileId,
                        onTap: () => setState(() {
                          _selectionTouched = true;
                          _selectedProfileId = member.profileId;
                        }),
                      ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _saving
                          ? null
                          : () => _save(_selectedProfileId),
                      child: Text(l10n.commonSave),
                    ),
                  ],
                ),
              );
            },
          ),
    );
  }
}

/// خيار واحد في قائمة الطاقم: زر دائري + الاسم، بدل RadioListTile المهجور.
class _StaffOption extends StatelessWidget {
  const _StaffOption({
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
      ),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      onTap: onTap,
    );
  }
}

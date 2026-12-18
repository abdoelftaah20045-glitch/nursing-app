import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/institution.dart';
import '../../data/repositories/institution_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../session/session_controller.dart';
import '../shell/app_scaffold.dart';

/// ورديات الطاقم: عرض، إضافة، وإلغاء.
class InstitutionShiftsPage extends ConsumerStatefulWidget {
  const InstitutionShiftsPage({super.key});

  @override
  ConsumerState<InstitutionShiftsPage> createState() =>
      _InstitutionShiftsPageState();
}

class _InstitutionShiftsPageState extends ConsumerState<InstitutionShiftsPage> {
  Future<
    ({
      Institution? institution,
      List<InstitutionShift> shifts,
      List<InstitutionStaffMember> staff,
    })
  >?
  _future;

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
          return (
            institution: null,
            shifts: <InstitutionShift>[],
            staff: <InstitutionStaffMember>[],
          );
        }
        final institution = await repository.fetchMine(profileId);
        if (institution == null) {
          return (
            institution: null,
            shifts: <InstitutionShift>[],
            staff: <InstitutionStaffMember>[],
          );
        }
        return (
          institution: institution,
          shifts: await repository.fetchShifts(institution.id),
          staff: await repository.fetchStaff(institution.id),
        );
      }();
    });
  }

  String _dateTimeLabel(DateTime value) =>
      '${value.year}-${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')} '
      '${value.hour.toString().padLeft(2, '0')}:'
      '${value.minute.toString().padLeft(2, '0')}';

  Future<void> _add(
    Institution institution,
    List<InstitutionStaffMember> staff,
  ) async {
    final l10n = AppLocalizations.of(context);
    if (staff.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.institutionTeamEmpty)));
      return;
    }

    var memberId = staff.first.profileId;
    var day = DateTime.now().add(const Duration(days: 1));
    var startMinutes = 9 * 60;
    var endMinutes = 17 * 60;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.institutionAddShift),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              InputDecorator(
                decoration: InputDecoration(
                  labelText: l10n.institutionShiftStaff,
                ),
                child: DropdownButton<String>(
                  isExpanded: true,
                  underline: const SizedBox.shrink(),
                  value: memberId,
                  items: [
                    for (final member in staff)
                      DropdownMenuItem(
                        value: member.profileId,
                        child: Text(member.fullName),
                      ),
                  ],
                  onChanged: (value) =>
                      setDialogState(() => memberId = value ?? memberId),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: day,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked != null) setDialogState(() => day = picked);
                },
                icon: const Icon(Icons.event_outlined),
                label: Text(_dateTimeLabel(day)),
              ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay(
                            hour: startMinutes ~/ 60,
                            minute: startMinutes % 60,
                          ),
                        );
                        if (picked != null) {
                          setDialogState(
                            () =>
                                startMinutes = picked.hour * 60 + picked.minute,
                          );
                        }
                      },
                      child: Text(
                        '${l10n.institutionShiftStart} '
                        '${(startMinutes ~/ 60).toString().padLeft(2, '0')}:'
                        '${(startMinutes % 60).toString().padLeft(2, '0')}',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay(
                            hour: endMinutes ~/ 60,
                            minute: endMinutes % 60,
                          ),
                        );
                        if (picked != null) {
                          setDialogState(
                            () => endMinutes = picked.hour * 60 + picked.minute,
                          );
                        }
                      },
                      child: Text(
                        '${l10n.institutionShiftEnd} '
                        '${(endMinutes ~/ 60).toString().padLeft(2, '0')}:'
                        '${(endMinutes % 60).toString().padLeft(2, '0')}',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.commonSave),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true) return;
    if (!mounted) return;
    if (endMinutes <= startMinutes) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.availabilityInvalidWindow)));
      return;
    }

    final startsAt = DateTime(
      day.year,
      day.month,
      day.day,
      startMinutes ~/ 60,
      startMinutes % 60,
    );
    final endsAt = DateTime(
      day.year,
      day.month,
      day.day,
      endMinutes ~/ 60,
      endMinutes % 60,
    );

    try {
      await ref
          .read(institutionRepositoryProvider)
          .addShift(
            institutionId: institution.id,
            profileId: memberId,
            startsAt: startsAt,
            endsAt: endsAt,
          );
      _load();
    } on InstitutionFailure {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.errorUnexpected)));
      }
    }
  }

  Future<void> _cancel(InstitutionShift shift) async {
    final l10n = AppLocalizations.of(context);
    try {
      await ref.read(institutionRepositoryProvider).cancelShift(shift.id);
      _load();
    } on InstitutionFailure {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.errorUnexpected)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return AppScaffold(
      title: l10n.institutionShifts,
      actions: [
        IconButton(
          tooltip: l10n.commonBack,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(Routes.institutionProfile),
        ),
      ],
      body:
          FutureBuilder<
            ({
              Institution? institution,
              List<InstitutionShift> shifts,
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
              final bundle = snapshot.data;
              final institution = bundle?.institution;
              if (institution == null) {
                return EmptyView(
                  icon: Icons.apartment_outlined,
                  title: l10n.institutionEntryNone,
                );
              }
              final shifts = bundle!.shifts;

              return SafeArea(
                child: Column(
                  children: [
                    Expanded(
                      child: shifts.isEmpty
                          ? EmptyView(
                              icon: Icons.schedule_outlined,
                              title: l10n.institutionShiftsEmpty,
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.all(16),
                              itemCount: shifts.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final shift = shifts[index];
                                return Card(
                                  child: ListTile(
                                    leading: const Icon(
                                      Icons.schedule_outlined,
                                    ),
                                    title: Text(
                                      shift.fullName ?? shift.profileId,
                                    ),
                                    subtitle: Text(
                                      '${_dateTimeLabel(shift.startsAt)} → '
                                      '${_dateTimeLabel(shift.endsAt)}',
                                    ),
                                    trailing: shift.isCancelled
                                        ? Text(
                                            l10n.institutionShiftCancelled,
                                            style: theme.textTheme.bodySmall,
                                          )
                                        : IconButton(
                                            tooltip:
                                                l10n.institutionCancelShift,
                                            icon: const Icon(
                                              Icons.event_busy_outlined,
                                            ),
                                            onPressed: () => _cancel(shift),
                                          ),
                                  ),
                                );
                              },
                            ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => _add(institution, bundle.staff),
                          icon: const Icon(Icons.add),
                          label: Text(l10n.institutionAddShift),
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

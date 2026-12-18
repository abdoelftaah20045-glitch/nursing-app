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

/// طاقم المؤسسة: عرض، إضافة بالبريد، وإزالة.
class InstitutionTeamPage extends ConsumerStatefulWidget {
  const InstitutionTeamPage({super.key});

  @override
  ConsumerState<InstitutionTeamPage> createState() =>
      _InstitutionTeamPageState();
}

class _InstitutionTeamPageState extends ConsumerState<InstitutionTeamPage> {
  Future<({Institution? institution, List<InstitutionStaffMember> staff})>?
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
          return (institution: null, staff: <InstitutionStaffMember>[]);
        }
        final institution = await repository.fetchMine(profileId);
        if (institution == null) {
          return (institution: null, staff: <InstitutionStaffMember>[]);
        }
        return (
          institution: institution,
          staff: await repository.fetchStaff(institution.id),
        );
      }();
    });
  }

  String _roleLabel(AppLocalizations l10n, Institution institution) =>
      institution.isAgency
      ? l10n.institutionTypeAgency
      : l10n.institutionTypeHospital;

  Future<void> _add(Institution institution) async {
    final l10n = AppLocalizations.of(context);
    final email = TextEditingController();
    final title = TextEditingController();
    var role = institution.isAgency ? 'agency_staff' : 'hospital_staff';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.institutionAddStaff),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: l10n.institutionStaffEmail,
                ),
              ),
              TextField(
                controller: title,
                decoration: InputDecoration(
                  labelText: l10n.institutionStaffTitle,
                ),
              ),
              const SizedBox(height: 8),
              InputDecorator(
                decoration: InputDecoration(
                  labelText: l10n.institutionStaffRole,
                ),
                child: DropdownButton<String>(
                  isExpanded: true,
                  underline: const SizedBox.shrink(),
                  value: role,
                  items: [
                    DropdownMenuItem(
                      value: role,
                      child: Text(_roleLabel(l10n, institution)),
                    ),
                  ],
                  onChanged: (value) =>
                      setDialogState(() => role = value ?? role),
                ),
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

    if (confirmed != true || email.text.trim().isEmpty) return;
    try {
      await ref
          .read(institutionRepositoryProvider)
          .addStaff(
            institutionId: institution.id,
            email: email.text,
            role: role,
            title: title.text.isEmpty ? null : title.text,
          );
      _load();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.institutionStaffAdded)));
      }
    } on InstitutionFailure catch (failure) {
      if (!mounted) return;
      final message = switch (failure.kind) {
        'email_unknown' => l10n.institutionStaffEmailUnknown,
        'forbidden' => l10n.errorUnexpected,
        _ => l10n.errorUnexpected,
      };
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _remove(
    Institution institution,
    InstitutionStaffMember member,
  ) async {
    final l10n = AppLocalizations.of(context);
    try {
      await ref
          .read(institutionRepositoryProvider)
          .removeStaff(
            institutionId: institution.id,
            profileId: member.profileId,
          );
      _load();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.institutionStaffRemoved)));
      }
    } on InstitutionFailure catch (failure) {
      if (!mounted) return;
      final message = failure.kind == 'last_staff'
          ? l10n.institutionLastStaff
          : l10n.errorUnexpected;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final myProfileId = ref.watch(
      sessionProvider.select((value) => value.value?.session?.userId),
    );

    return AppScaffold(
      title: l10n.institutionTeam,
      actions: [
        IconButton(
          tooltip: l10n.commonBack,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(Routes.institutionProfile),
        ),
      ],
      body:
          FutureBuilder<
            ({Institution? institution, List<InstitutionStaffMember> staff})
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
              final staff = bundle!.staff;

              return SafeArea(
                child: Column(
                  children: [
                    Expanded(
                      child: staff.isEmpty
                          ? EmptyView(
                              icon: Icons.groups_outlined,
                              title: l10n.institutionTeamEmpty,
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.all(16),
                              itemCount: staff.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final member = staff[index];
                                final isMe = member.profileId == myProfileId;
                                return Card(
                                  child: ListTile(
                                    leading: const Icon(Icons.person_outline),
                                    title: Text(member.fullName),
                                    subtitle: Text(
                                      [
                                        if (member.title != null) member.title!,
                                        if (isMe) l10n.institutionRoleOwner,
                                      ].join(' — '),
                                    ),
                                    trailing: IconButton(
                                      tooltip: l10n.commonDelete,
                                      icon: const Icon(
                                        Icons.person_remove_outlined,
                                      ),
                                      onPressed: () =>
                                          _remove(institution, member),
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
                          onPressed: () => _add(institution),
                          icon: const Icon(Icons.person_add_alt),
                          label: Text(l10n.institutionAddStaff),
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

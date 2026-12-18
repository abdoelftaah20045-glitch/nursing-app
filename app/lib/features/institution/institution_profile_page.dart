import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/institution.dart';
import '../../l10n/generated/app_localizations.dart';
import '../session/session_controller.dart';
import '../shell/app_scaffold.dart';

/// ملف المؤسسة: البيانات الأساسية وحالة الاعتماد كما هي في قاعدة البيانات.
class InstitutionProfilePage extends ConsumerWidget {
  const InstitutionProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final profileId = ref.watch(
      sessionProvider.select((value) => value.value?.session?.userId),
    );

    return AppScaffold(
      title: l10n.institutionProfileTitle,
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
      body: FutureBuilder<Institution?>(
        future: profileId == null
            ? Future<Institution?>.value(null)
            : ref.read(institutionRepositoryProvider).fetchMine(profileId),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return LoadingView(message: l10n.commonLoading);
          }
          if (snapshot.hasError) {
            return ErrorView(
              message: l10n.errorNetwork,
              retryLabel: l10n.commonRetry,
              onRetry: () => context.go(Routes.institutionProfile),
            );
          }
          final institution = snapshot.data;
          if (institution == null) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.apartment_outlined, size: 48),
                    const SizedBox(height: 12),
                    Text(
                      l10n.institutionEntryNone,
                      style: theme.textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.institutionRegisterIntro,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: () => context.push(Routes.institutionRegister),
                      child: Text(l10n.institutionRegisterTitle),
                    ),
                  ],
                ),
              ),
            );
          }

          final approved = institution.isApproved;
          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: ListTile(
                    leading: Icon(
                      approved
                          ? Icons.verified_outlined
                          : Icons.hourglass_bottom,
                      color: approved
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outline,
                    ),
                    title: Text(institution.name),
                    subtitle: Text(
                      approved
                          ? l10n.institutionStatusActive
                          : l10n.institutionStatusPending,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.store_outlined),
                        title: Text(l10n.institutionBranches),
                        trailing: const Icon(Icons.chevron_left),
                        onTap: () => context.push(Routes.institutionBranches),
                      ),
                      ListTile(
                        leading: const Icon(Icons.groups_outlined),
                        title: Text(l10n.institutionTeam),
                        trailing: const Icon(Icons.chevron_left),
                        onTap: () => context.push(Routes.institutionTeam),
                      ),
                      ListTile(
                        leading: const Icon(Icons.medical_services_outlined),
                        title: Text(l10n.institutionServicesTitle),
                        trailing: const Icon(Icons.chevron_left),
                        onTap: () => context.push(Routes.institutionServices),
                      ),
                      ListTile(
                        leading: const Icon(Icons.account_tree_outlined),
                        title: Text(l10n.institutionDepartments),
                        trailing: const Icon(Icons.chevron_left),
                        onTap: () =>
                            context.push(Routes.institutionDepartments),
                      ),
                      ListTile(
                        leading: const Icon(Icons.schedule_outlined),
                        title: Text(l10n.institutionShifts),
                        trailing: const Icon(Icons.chevron_left),
                        onTap: () => context.push(Routes.institutionShifts),
                      ),
                      ListTile(
                        leading: const Icon(Icons.assignment_outlined),
                        title: Text(l10n.institutionRequests),
                        trailing: const Icon(Icons.chevron_left),
                        onTap: () => context.push(Routes.institutionRequests),
                      ),
                      ListTile(
                        leading: const Icon(Icons.event_note_outlined),
                        title: Text(l10n.institutionBookings),
                        trailing: const Icon(Icons.chevron_left),
                        onTap: () => context.push(Routes.institutionBookings),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        title: Text(l10n.institutionType),
                        trailing: Text(
                          institution.isAgency
                              ? l10n.institutionTypeAgency
                              : l10n.institutionTypeHospital,
                        ),
                      ),
                      if (institution.contactEmail != null)
                        ListTile(
                          title: Text(l10n.institutionContactEmail),
                          trailing: Text(institution.contactEmail!),
                        ),
                      if (institution.contactPhone != null)
                        ListTile(
                          title: Text(l10n.institutionContactPhone),
                          trailing: Text(institution.contactPhone!),
                        ),
                      if (institution.city != null)
                        ListTile(
                          title: Text(l10n.institutionCity),
                          trailing: Text(institution.city!),
                        ),
                      if (institution.addressLine != null)
                        ListTile(
                          title: Text(l10n.institutionAddress),
                          trailing: Text(institution.addressLine!),
                        ),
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

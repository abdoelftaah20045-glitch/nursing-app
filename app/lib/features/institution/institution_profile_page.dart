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
            return EmptyView(
              icon: Icons.apartment_outlined,
              title: l10n.institutionEntryNone,
              message: l10n.institutionRegisterIntro,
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

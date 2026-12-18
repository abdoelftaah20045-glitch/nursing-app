import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../data/models/institution.dart';
import '../../l10n/generated/app_localizations.dart';
import '../session/session_controller.dart';

/// بطاقة في الرئيسية: إمّا تسجيل مؤسسة، أو حالة المؤسسة المرتبطة بالحساب.
class InstitutionEntryCard extends ConsumerWidget {
  const InstitutionEntryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final profileId = ref.watch(
      sessionProvider.select((value) => value.value?.session?.userId),
    );
    if (profileId == null) return const SizedBox.shrink();

    return FutureBuilder<Institution?>(
      future: ref.read(institutionRepositoryProvider).fetchMine(profileId),
      builder: (context, snapshot) {
        final institution = snapshot.data;
        final loading = snapshot.connectionState != ConnectionState.done;
        return Card(
          child: ListTile(
            leading: const Icon(Icons.apartment_outlined),
            title: Text(
              institution?.name ?? l10n.institutionEntryNone,
              style: theme.textTheme.titleMedium,
            ),
            subtitle: Text(
              institution == null
                  ? l10n.institutionRegisterIntro
                  : (institution.isApproved
                        ? l10n.institutionStatusActive
                        : l10n.institutionStatusPending),
            ),
            trailing: loading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.chevron_left),
            onTap: loading
                ? null
                : () => context.push(
                    institution == null
                        ? Routes.institutionRegister
                        : Routes.institutionProfile,
                  ),
          ),
        );
      },
    );
  }
}

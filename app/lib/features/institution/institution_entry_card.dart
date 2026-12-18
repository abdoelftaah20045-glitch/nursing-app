import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/routes.dart';
import '../../l10n/generated/app_localizations.dart';

/// بطاقة في الرئيسية تفتح ملف المؤسسة، ومنه تسجيل مؤسسة إن لم تكن هناك مؤسسة.
class InstitutionEntryCard extends StatelessWidget {
  const InstitutionEntryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Card(
      child: ListTile(
        leading: const Icon(Icons.apartment_outlined),
        title: Text(l10n.institutionProfileTitle),
        subtitle: Text(
          l10n.institutionRegisterIntro,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: const Icon(Icons.chevron_left),
        onTap: () => context.push(Routes.institutionProfile),
      ),
    );
  }
}

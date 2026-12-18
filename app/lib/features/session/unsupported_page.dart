import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/widgets/state_views.dart';
import '../../data/repositories/auth_repository.dart';
import '../../l10n/generated/app_localizations.dart';

/// حساب مسجّل لكن بلا دور معروف (مثال: دور أضافته المنصة ولم يعرفه هذا الإصدار).
class UnsupportedPage extends ConsumerWidget {
  const UnsupportedPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: EmptyView(
          icon: Icons.person_off_outlined,
          title: l10n.unsupportedTitle,
          message: l10n.unsupportedBody,
          action: OutlinedButton(
            onPressed: () async {
              try {
                await ref.read(authRepositoryProvider).signOut();
              } on AuthFailure {
                // الخروج محليًا يتم عبر الراوتر عند تغيّر الجلسة.
              }
            },
            child: Text(l10n.profileSignOut),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/widgets/state_views.dart';
import '../../data/repositories/auth_repository.dart';
import '../../l10n/generated/app_localizations.dart';

/// حساب موقوف من الإدارة: لا شاشات ولا بيانات، فقط سبب واضح وخروج.
class BlockedPage extends ConsumerWidget {
  const BlockedPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: EmptyView(
          icon: Icons.lock_outline,
          title: l10n.accountBlockedTitle,
          message: l10n.accountBlockedBody,
          action: OutlinedButton(
            onPressed: () async {
              try {
                await ref.read(authRepositoryProvider).signOut();
              } on AuthFailure {
                // الراوتر يعيد التوجيه عند تغيّر الجلسة.
              }
            },
            child: Text(l10n.profileSignOut),
          ),
        ),
      ),
    );
  }
}

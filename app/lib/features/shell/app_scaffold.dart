import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/connectivity/connectivity_service.dart';
import '../../core/widgets/state_views.dart';
import '../../l10n/generated/app_localizations.dart';

/// هيكل موحّد للشاشات الداخلية: عنوان، شريط عدم الاتصال، ومحتوى.
class AppScaffold extends ConsumerWidget {
  const AppScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.floatingActionButton,
    this.bottomBar,
  });

  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final online = ref.watch(connectivityProvider).value ?? true;

    return Scaffold(
      appBar: AppBar(title: Text(title), actions: actions),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomBar,
      body: Column(
        children: [
          if (!online)
            ConnectionBanner(
              message: l10n.commonOffline,
              hint: l10n.commonOfflineAction,
            ),
          Expanded(child: body),
        ],
      ),
    );
  }
}

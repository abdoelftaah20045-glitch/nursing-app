import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/language_names.dart';
import '../../core/localization/locale_controller.dart';
import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/theme/theme_controller.dart';
import '../../data/repositories/auth_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../session/session_controller.dart';
import '../shell/app_scaffold.dart';

/// الإعدادات: اللغة، المظهر، الإشعارات، المساعدة، والحساب.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final account = ref.watch(sessionProvider).value;
    final locale = ref.watch(localeControllerProvider);
    final themeMode = ref.watch(themeControllerProvider);

    return AppScaffold(
      title: l10n.settingsTitle,
      actions: [
        IconButton(
          tooltip: l10n.commonBack,
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            final role = account?.primaryRole;
            context.go(role == null ? Routes.signIn : Routes.homeFor(role));
          },
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.profileLanguage, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          DropdownButtonFormField<Locale>(
            initialValue: locale,
            decoration: const InputDecoration(),
            items: [
              for (final item in supportedLocales)
                DropdownMenuItem(value: item, child: Text(languageName(item))),
            ],
            onChanged: (value) {
              if (value != null) {
                ref.read(localeControllerProvider.notifier).setLocale(value);
              }
            },
          ),
          const SizedBox(height: 24),
          Text(l10n.profileTheme, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          SegmentedButton<ThemeMode>(
            segments: [
              ButtonSegment(
                value: ThemeMode.light,
                label: Text(l10n.themeLight),
                icon: const Icon(Icons.light_mode_outlined),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                label: Text(l10n.themeDark),
                icon: const Icon(Icons.dark_mode_outlined),
              ),
              ButtonSegment(
                value: ThemeMode.system,
                label: Text(l10n.themeSystem),
                icon: const Icon(Icons.brightness_auto_outlined),
              ),
            ],
            selected: {themeMode},
            onSelectionChanged: (selection) {
              ref
                  .read(themeControllerProvider.notifier)
                  .setMode(selection.first);
            },
          ),
          const Divider(height: 40),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.notifications_outlined),
            title: Text(l10n.settingsNotifications),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go(Routes.notifications),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.support_agent),
            title: Text(l10n.settingsHelp),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go(Routes.support),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.person_outline),
            title: Text(l10n.settingsAccount),
            subtitle: Text(account?.session?.email ?? '—'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go(Routes.profile),
          ),
          const Divider(height: 40),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.info_outline),
            title: Text(l10n.settingsVersion),
            subtitle: const Text('0.1.0 (1)'),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () async {
              try {
                await ref.read(authRepositoryProvider).signOut();
              } on AuthFailure {
                // الخروج يتم عبر تغيّر الجلسة في الراوتر.
              }
            },
            icon: const Icon(Icons.logout),
            label: Text(l10n.profileSignOut),
          ),
        ],
      ),
    );
  }
}

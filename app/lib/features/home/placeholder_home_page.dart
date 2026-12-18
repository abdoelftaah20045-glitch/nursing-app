import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/theme_controller.dart';
import '../../l10n/generated/app_localizations.dart';
import '../institution/institution_entry_card.dart';
import '../shell/app_scaffold.dart';

/// الشاشة الوحيدة في هذه المرحلة: تثبت أن الثيم والتعريب والحالات تعمل.
/// الشاشات الحقيقية تُبنى في المراحل التالية.
class PlaceholderHomePage extends ConsumerWidget {
  const PlaceholderHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final themeMode = ref.watch(themeControllerProvider);

    return AppScaffold(
      title: l10n.appTitle,
      actions: [
        PopupMenuButton<ThemeMode>(
          icon: const Icon(Icons.brightness_6_outlined),
          tooltip: l10n.profileTheme,
          initialValue: themeMode,
          onSelected: (mode) =>
              ref.read(themeControllerProvider.notifier).setMode(mode),
          itemBuilder: (context) => [
            PopupMenuItem(value: ThemeMode.light, child: Text(l10n.themeLight)),
            PopupMenuItem(value: ThemeMode.dark, child: Text(l10n.themeDark)),
            PopupMenuItem(
              value: ThemeMode.system,
              child: Text(l10n.themeSystem),
            ),
          ],
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const InstitutionEntryCard(),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.homeWelcome(l10n.appTitle),
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.homePlaceholderNotice,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: Card(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.event_note_outlined,
                      size: 40,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.homeEmptyBookings,
                      style: theme.textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/l10n_messages.dart';
import '../../core/router/routes.dart';
import '../../data/models/account.dart';
import '../../data/models/user_role.dart';
import '../../data/repositories/profile_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/auth_messages.dart';
import '../institution/institution_entry_card.dart';
import '../nurse/nurse_earnings_card.dart';
import '../session/session_controller.dart';
import '../shell/app_scaffold.dart';

/// الشاشة الرئيسية لكل دور. المحتوى الحقيقي (الحجز والخدمات) في المرحلة القادمة،
/// وما هنا أساس ثابت: الدور، الحالات الأربع، والتنقل إلى الحساب.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider);

    return session.when(
      loading: () => Scaffold(body: Center(child: Text(l10n.splashLoading))),
      error: (error, _) => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  error is ProfileFailure
                      ? profileFailureText(l10n, error.kind)
                      : l10n.errorUnexpected,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () => ref.invalidate(sessionProvider),
                  child: Text(l10n.commonRetry),
                ),
              ],
            ),
          ),
        ),
      ),
      data: (account) {
        final role = account.primaryRole;
        if (role == null) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l10n.errorNoRole, textAlign: TextAlign.center),
              ),
            ),
          );
        }
        return AppScaffold(
          title: homeTitleText(l10n, role),
          actions: [
            IconButton(
              tooltip: l10n.notificationsTitle,
              icon: const Icon(Icons.notifications_none),
              onPressed: () => context.go(Routes.notifications),
            ),
            IconButton(
              tooltip: l10n.profileTitle,
              icon: const Icon(Icons.account_circle_outlined),
              onPressed: () => context.go(Routes.profile),
            ),
            IconButton(
              tooltip: l10n.bookingsTitle,
              icon: const Icon(Icons.event_note_outlined),
              onPressed: () => context.go(Routes.bookings),
            ),
            IconButton(
              tooltip: l10n.settingsTitle,
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => context.go(Routes.settings),
            ),
          ],
          body: _RoleBody(account: account, role: role),
        );
      },
    );
  }
}

class _RoleBody extends StatelessWidget {
  const _RoleBody({required this.account, required this.role});

  final AccountState account;
  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.homeWelcome(account.displayName),
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  roleText(l10n, role),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.construction_outlined,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(l10n.homePlaceholderNotice)),
              ],
            ),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.apartment_outlined),
            title: Text(l10n.directoryTitle),
            subtitle: Text(l10n.directorySearchHint),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => context.push(Routes.directory),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.person_search_outlined),
            title: Text(l10n.searchTitle),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => context.push(Routes.search),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.category_outlined),
            title: Text(l10n.catalogTitle),
            subtitle: Text(l10n.catalogSearchHint),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => context.push(Routes.catalog),
          ),
        ),
        const SizedBox(height: 12),
        if (role == UserRole.superAdmin) ...[
          Card(
            child: ListTile(
              leading: const Icon(Icons.category_outlined),
              title: Text(l10n.adminCatalogTitle),
              subtitle: Text(l10n.adminAddService),
              trailing: const Icon(Icons.chevron_left),
              onTap: () => context.push(Routes.adminCatalog),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.percent_outlined),
              title: Text(l10n.commissionRulesTitle),
              subtitle: Text(l10n.commissionRulesEmptyHint),
              trailing: const Icon(Icons.chevron_left),
              onTap: () => context.push(Routes.commissionRules),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (role == UserRole.agencyStaff || role == UserRole.hospitalStaff) ...[
          const InstitutionEntryCard(),
          const SizedBox(height: 12),
        ],
        if (role == UserRole.nurse) ...[
          const NurseEarningsCard(),
          Card(
            child: ListTile(
              leading: Icon(
                Icons.badge_outlined,
                color: theme.colorScheme.primary,
              ),
              title: Text(l10n.nurseProfileTitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go(Routes.nurseProfile),
            ),
          ),
          Card(
            child: ListTile(
              leading: Icon(
                Icons.medical_services_outlined,
                color: theme.colorScheme.primary,
              ),
              title: Text(l10n.nurseServicesTitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go(Routes.nurseServices),
            ),
          ),
        ],
        if (role == UserRole.patient) ...[
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: Icon(
                Icons.medical_information_outlined,
                color: theme.colorScheme.primary,
              ),
              title: Text(l10n.patientHomeHealthProfile),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go(Routes.patientProfile),
            ),
          ),
          Card(
            child: ListTile(
              leading: Icon(
                Icons.event_note_outlined,
                color: theme.colorScheme.primary,
              ),
              title: Text(l10n.bookingsTitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go(Routes.bookings),
            ),
          ),
        ] else ...[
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
      ],
    );
  }
}

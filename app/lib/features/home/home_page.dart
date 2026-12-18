import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/l10n_messages.dart';
import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';
import '../../data/models/account.dart';
import '../../data/models/booking_summary.dart';
import '../../data/models/institution_directory.dart';
import '../../data/models/patient_profile.dart';
import '../../data/models/provider_match.dart';
import '../../data/models/service_catalog.dart';
import '../../data/models/user_role.dart';
import '../../data/repositories/profile_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/auth_messages.dart';
import '../institution/institution_entry_card.dart';
import '../nurse/nurse_earnings_card.dart';
import '../session/session_controller.dart';
import '../bookings/bookings_page.dart';
import '../shell/app_scaffold.dart';
import '../shell/home_bottom_bar.dart';

/// الشاشة الرئيسية لكل دور: مدخل لكل ما يحتاجه المستخدم فعليًا.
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
              icon: _NotificationsBell(
                unread: ref.watch(unreadNotificationsProvider).value ?? 0,
              ),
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
          bottomBar: HomeBottomBar(index: 0, homeRoute: _homeRoute(role)),
          body: _RoleBody(account: account, role: role),
        );
      },
    );
  }
}

String _homeRoute(UserRole role) => switch (role) {
  UserRole.patient => Routes.patientHome,
  UserRole.nurse => Routes.nurseHome,
  UserRole.agencyStaff => Routes.agencyHome,
  UserRole.hospitalStaff => Routes.hospitalHome,
  UserRole.superAdmin => Routes.adminHome,
};

class _RoleBody extends StatelessWidget {
  const _RoleBody({required this.account, required this.role});

  final AccountState account;
  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    if (role == UserRole.patient) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _Greeting(account: account, role: role),
          const SizedBox(height: 16),
          const _EmergencyCard(),
          const SizedBox(height: 16),
          const _ServiceShortcuts(),
          const SizedBox(height: 16),
          const _NextVisitCard(),
          const SizedBox(height: 20),
          const _PopularServices(),
          const SizedBox(height: 20),
          const _TrustedInstitutions(),
          const SizedBox(height: 20),
          const _AvailableNurses(),
          const _RepeatBookings(),
          const SizedBox(height: 20),
          const _HealthFileCard(),
          const SizedBox(height: 16),
          const _HealthTipCard(),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: Icon(
                Icons.medical_information_outlined,
                color: theme.colorScheme.primary,
              ),
              title: Text(l10n.patientHomeHealthProfile),
              trailing: const Icon(Icons.chevron_left),
              onTap: () => context.go(Routes.patientProfile),
            ),
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 16),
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
              leading: const Icon(Icons.admin_panel_settings_outlined),
              title: Text(l10n.adminOverviewTitle),
              subtitle: Text(l10n.adminPendingDocuments),
              trailing: const Icon(Icons.chevron_left),
              onTap: () => context.push(Routes.adminOverview),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.badge_outlined),
              title: Text(l10n.adminProvidersTitle),
              subtitle: Text(l10n.adminProviderStatusPending),
              trailing: const Icon(Icons.chevron_left),
              onTap: () => context.push(Routes.adminProviders),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.apartment_outlined),
              title: Text(l10n.adminInstitutionsTitle),
              subtitle: Text(l10n.adminInstitutionStatusPending),
              trailing: const Icon(Icons.chevron_left),
              onTap: () => context.push(Routes.adminInstitutions),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.support_agent_outlined),
              title: Text(l10n.adminTicketsTitle),
              subtitle: Text(l10n.adminTicketStatusOpen),
              trailing: const Icon(Icons.chevron_left),
              onTap: () => context.push(Routes.adminTickets),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.event_note_outlined),
              title: Text(l10n.adminBookingsTitle),
              subtitle: Text(l10n.adminBookingStatusConfirmed),
              trailing: const Icon(Icons.chevron_left),
              onTap: () => context.push(Routes.adminBookings),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.payments_outlined),
              title: Text(l10n.adminPaymentsTitle),
              subtitle: Text(l10n.adminStatRevenue),
              trailing: const Icon(Icons.chevron_left),
              onTap: () => context.push(Routes.adminPayments),
            ),
          ),
          const SizedBox(height: 12),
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

/// ترحيب مختصر بلا بطاقة: الاسم والدور.
class _Greeting extends StatelessWidget {
  const _Greeting({required this.account, required this.role});

  final AccountState account;
  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 8, start: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.homeWelcome(account.displayName),
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 2),
          Text(
            roleText(l10n, role),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// الكارت الأزرق الكبير: الطلب السريع.
class _EmergencyCard extends StatelessWidget {
  const _EmergencyCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [theme.colorScheme.primary, AppColors.brandDark],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.medical_services_rounded,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.homeCtaTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            l10n.homeCtaSubtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.92),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: theme.colorScheme.primary,
              ),
              onPressed: () => context.push(Routes.search),
              child: Text(l10n.homeCtaAction),
            ),
          ),
        ],
      ),
    );
  }
}

/// صف خدمات سريعة: بطاقات مربعة بأيقونة ونص.
class _ServiceShortcuts extends StatelessWidget {
  const _ServiceShortcuts();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final items = <({IconData icon, String label, String route})>[
      (
        icon: Icons.home_repair_service_outlined,
        label: l10n.homeShortcutHomeNursing,
        route: Routes.search,
      ),
      (
        icon: Icons.vaccines_outlined,
        label: l10n.homeShortcutInjections,
        route: Routes.catalog,
      ),
      (
        icon: Icons.apartment_outlined,
        label: l10n.homeShortcutInstitutions,
        route: Routes.directory,
      ),
      (
        icon: Icons.event_note_outlined,
        label: l10n.homeShortcutBookings,
        route: Routes.bookings,
      ),
    ];

    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => context.push(items[i].route),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 8,
                ),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        items[i].icon,
                        color: theme.colorScheme.onPrimaryContainer,
                        size: 22,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      items[i].label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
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

/// زيارة المريض القادمة: الحالة والموعد والممرض والسعر، ومنها لتفاصيل الحجز.
class _NextVisitCard extends ConsumerStatefulWidget {
  const _NextVisitCard();

  @override
  ConsumerState<_NextVisitCard> createState() => _NextVisitCardState();
}

class _NextVisitCardState extends ConsumerState<_NextVisitCard> {
  Future<List<BookingSummary>>? _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final userId = ref.read(sessionProvider).value?.session?.userId;
    final repository = ref.read(bookingsRepositoryProvider);
    setState(() {
      _future = userId == null
          ? Future.value(const <BookingSummary>[])
          : repository.fetchForPatient(userId);
    });
  }

  String _when(DateTime value) =>
      '${value.year}-${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')} • '
      '${value.hour.toString().padLeft(2, '0')}:'
      '${value.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return FutureBuilder<List<BookingSummary>>(
      future: _future,
      builder: (context, snapshot) {
        final bookings = snapshot.data ?? const <BookingSummary>[];
        final next = bookings.where((booking) => booking.isActive).firstOrNull;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      l10n.homeNextVisitTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                    const Spacer(),
                    if (next != null)
                      Chip(
                        label: Text(
                          bookingStatusText(l10n, next.status),
                          style: theme.textTheme.labelMedium,
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                if (next == null)
                  Text(
                    l10n.homeNextVisitEmpty,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  )
                else ...[
                  Text(
                    next.serviceName ?? next.bookingNumber,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 18,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        next.scheduledStart == null
                            ? l10n.bookingStatusRequested
                            : _when(next.scheduledStart!),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                  if (next.providerName != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.person_outline_rounded,
                          size: 18,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          next.providerName!,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 10),
                  Text(
                    l10n.homeTrackNote,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => context.go(Routes.bookings),
                      child: Text(l10n.homeViewBooking),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// نصيحة صحية قصيرة: نص ثابت من التطبيق، بلا أي خدمة خارجية.
class _HealthTipCard extends StatelessWidget {
  const _HealthTipCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final status = AppStatusColors.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: status.successSurface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline_rounded, color: status.success),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.homeHealthTipTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: status.success,
                  ),
                ),
                const SizedBox(height: 4),
                Text(l10n.homeHealthTipBody, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// «خدمات شائعة»: صف أفقي من الكتالوج الحقيقي، كل كارت يفتح الخدمة نفسها.
class _PopularServices extends ConsumerStatefulWidget {
  const _PopularServices();

  @override
  ConsumerState<_PopularServices> createState() => _PopularServicesState();
}

class _PopularServicesState extends ConsumerState<_PopularServices> {
  Future<List<CatalogService>>? _future;

  @override
  void initState() {
    super.initState();
    _future = ref.read(catalogRepositoryProvider).fetchServices(limit: 6);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return FutureBuilder<List<CatalogService>>(
      future: _future,
      builder: (context, snapshot) {
        final services = snapshot.data ?? const <CatalogService>[];
        if (snapshot.connectionState == ConnectionState.done &&
            services.isEmpty) {
          return const SizedBox.shrink();
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionHeader(
              title: l10n.homePopularServices,
              actionLabel: l10n.homeSeeAll,
              onAction: () => context.push(Routes.catalog),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 176 * MediaQuery.textScalerOf(context).scale(1),
              child: snapshot.connectionState != ConnectionState.done
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: services.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final service = services[index];
                        return SizedBox(
                          width: 148,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () =>
                                context.push('${Routes.catalog}/${service.id}'),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: theme.cardColor,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: theme.colorScheme.outlineVariant,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(9),
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.primaryContainer,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      Icons.medical_services_outlined,
                                      size: 20,
                                      color:
                                          theme.colorScheme.onPrimaryContainer,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    service.nameAr,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleSmall,
                                  ),
                                  if (service.minPriceMinor != null) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      l10n.homeFromPrice(
                                        formatMinor(
                                          service.minPriceMinor!,
                                          service.currency,
                                        ),
                                      ),
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: theme.colorScheme.primary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

/// «مؤسسات معتمدة»: من دليل المؤسسات الحقيقي، وحالة فاضية لطيفة لو مفيش.
class _TrustedInstitutions extends ConsumerStatefulWidget {
  const _TrustedInstitutions();

  @override
  ConsumerState<_TrustedInstitutions> createState() =>
      _TrustedInstitutionsState();
}

class _TrustedInstitutionsState extends ConsumerState<_TrustedInstitutions> {
  Future<List<DirectoryInstitution>>? _future;

  @override
  void initState() {
    super.initState();
    _future = ref.read(directoryRepositoryProvider).list();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return FutureBuilder<List<DirectoryInstitution>>(
      future: _future,
      builder: (context, snapshot) {
        final institutions = snapshot.data ?? const <DirectoryInstitution>[];
        final loading = snapshot.connectionState != ConnectionState.done;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionHeader(
              title: l10n.homeTrustedInstitutions,
              actionLabel: l10n.homeSeeAll,
              onAction: () => context.push(Routes.directory),
            ),
            const SizedBox(height: 10),
            if (loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (institutions.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Icon(
                        Icons.apartment_outlined,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.homeInstitutionsEmpty,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton(
                        onPressed: () => context.push(Routes.directory),
                        child: Text(l10n.directoryTitle),
                      ),
                    ],
                  ),
                ),
              )
            else
              SizedBox(
                height: 108,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: institutions.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final institution = institutions[index];
                    return SizedBox(
                      width: 210,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: theme.cardColor,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: theme.colorScheme.outlineVariant,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  institution.isAgency
                                      ? Icons.groups_2_outlined
                                      : Icons.local_hospital_outlined,
                                  size: 20,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    institution.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleSmall,
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            Text(
                              [
                                institution.isAgency
                                    ? l10n.institutionTypeAgency
                                    : l10n.institutionTypeHospital,
                                if (institution.city != null) institution.city!,
                                l10n.homeNursesCount(institution.nursesCount),
                              ].join(' • '),
                              maxLines: 2,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

/// كارت صغير لحالة الملف الصحي: مكتمل أو ناقص.
class _HealthFileCard extends ConsumerStatefulWidget {
  const _HealthFileCard();

  @override
  ConsumerState<_HealthFileCard> createState() => _HealthFileCardState();
}

class _HealthFileCardState extends ConsumerState<_HealthFileCard> {
  Future<PatientProfile?>? _future;

  @override
  void initState() {
    super.initState();
    final userId = ref.read(sessionProvider).value?.session?.userId;
    _future = userId == null
        ? Future.value(null)
        : ref.read(patientRepositoryProvider).fetchMedicalProfile(userId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final status = AppStatusColors.of(context);

    return FutureBuilder<PatientProfile?>(
      future: _future,
      builder: (context, snapshot) {
        final profile = snapshot.data;
        final complete =
            profile != null &&
            (profile.bloodType ?? '').isNotEmpty &&
            (profile.allergies ?? '').isNotEmpty;
        if (snapshot.connectionState != ConnectionState.done) {
          return const SizedBox.shrink();
        }
        return Card(
          child: ListTile(
            leading: Icon(
              complete
                  ? Icons.verified_user_outlined
                  : Icons.health_and_safety_outlined,
              color: complete ? status.success : theme.colorScheme.primary,
            ),
            title: Text(
              complete ? l10n.homeHealthFileReady : l10n.homeHealthFileMissing,
            ),
            subtitle: Text(
              complete
                  ? l10n.homeHealthFileReadyHint
                  : l10n.homeHealthFileMissingHint,
            ),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => context.go(Routes.patientProfile),
          ),
        );
      },
    );
  }
}

/// عنوان قسم مع رابط «الكل».
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
        TextButton(onPressed: onAction, child: Text(actionLabel)),
      ],
    );
  }
}

/// «ممرضون متاحون الآن»: من البحث الحقيقي، وحالة فاضية مفيدة لو مفيش.
class _AvailableNurses extends ConsumerStatefulWidget {
  const _AvailableNurses();

  @override
  ConsumerState<_AvailableNurses> createState() => _AvailableNursesState();
}

class _AvailableNursesState extends ConsumerState<_AvailableNurses> {
  Future<List<ProviderMatch>>? _future;

  @override
  void initState() {
    super.initState();
    _future = ref.read(matchingRepositoryProvider).search(limit: 6);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return FutureBuilder<List<ProviderMatch>>(
      future: _future,
      builder: (context, snapshot) {
        final matches = snapshot.data ?? const <ProviderMatch>[];
        final loading = snapshot.connectionState != ConnectionState.done;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionHeader(
              title: l10n.homeAvailableNurses,
              actionLabel: l10n.homeSeeAll,
              onAction: () => context.push(Routes.search),
            ),
            const SizedBox(height: 10),
            if (loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (matches.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Icon(
                        Icons.person_search_outlined,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.homeAvailableNursesEmpty,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton(
                        onPressed: () => context.push(Routes.search),
                        child: Text(l10n.searchTitle),
                      ),
                    ],
                  ),
                ),
              )
            else
              SizedBox(
                height: 128 * MediaQuery.textScalerOf(context).scale(1),
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: matches.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final match = matches[index];
                    return SizedBox(
                      width: 190,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: theme.cardColor,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: theme.colorScheme.outlineVariant,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 16,
                                  backgroundColor:
                                      theme.colorScheme.primaryContainer,
                                  child: Icon(
                                    Icons.person_rounded,
                                    size: AppSizes.icon,
                                    color: theme.colorScheme.onPrimaryContainer,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    match.displayName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleSmall,
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            Row(
                              children: [
                                if (match.rating > 0) ...[
                                  Icon(
                                    Icons.star_rounded,
                                    size: 14,
                                    color: theme.colorScheme.primary,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    match.rating.toStringAsFixed(1),
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                if (match.distanceBand != null)
                                  Expanded(
                                    child: Text(
                                      l10n.searchDistanceBand(
                                        match.distanceBand!,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            if (match.priceMinor != null)
                              Text(
                                formatMinor(match.priceMinor!, match.currency),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

/// «احجز زيارة سابقة تاني»: من الحجوزات المكتملة فعليًا.
class _RepeatBookings extends ConsumerStatefulWidget {
  const _RepeatBookings();

  @override
  ConsumerState<_RepeatBookings> createState() => _RepeatBookingsState();
}

class _RepeatBookingsState extends ConsumerState<_RepeatBookings> {
  Future<List<BookingSummary>>? _future;

  @override
  void initState() {
    super.initState();
    final userId = ref.read(sessionProvider).value?.session?.userId;
    _future = userId == null
        ? Future.value(const <BookingSummary>[])
        : ref.read(bookingsRepositoryProvider).fetchForPatient(userId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return FutureBuilder<List<BookingSummary>>(
      future: _future,
      builder: (context, snapshot) {
        final done = (snapshot.data ?? const <BookingSummary>[])
            .where((booking) => booking.status == 'completed')
            .toList(growable: false);
        if (snapshot.connectionState != ConnectionState.done || done.isEmpty) {
          return const SizedBox.shrink();
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            _SectionHeader(
              title: l10n.homeRepeatBookings,
              actionLabel: l10n.homeSeeAll,
              onAction: () => context.go(Routes.bookings),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 96 * MediaQuery.textScalerOf(context).scale(1),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: done.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final booking = done[index];
                  return SizedBox(
                    width: 200,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => context.go(Routes.bookings),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: theme.cardColor,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: theme.colorScheme.outlineVariant,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              booking.serviceName ?? booking.bookingNumber,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall,
                            ),
                            const Spacer(),
                            if (booking.providerName != null)
                              Text(
                                booking.providerName!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

/// جرس الإشعارات مع شارة عدد غير المقروء.
class _NotificationsBell extends StatelessWidget {
  const _NotificationsBell({required this.unread});

  final int unread;

  @override
  Widget build(BuildContext context) {
    const icon = Icon(Icons.notifications_none);
    if (unread <= 0) return icon;
    return Badge(label: Text(unread > 9 ? '+9' : '$unread'), child: icon);
  }
}

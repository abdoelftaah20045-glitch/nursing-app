import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/service_catalog.dart';
import '../../data/repositories/catalog_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../shell/app_scaffold.dart';

/// تفاصيل خدمة: الوصف، المدة، المستلزمات، الأماكن، والمؤهل المطلوب.
class ServiceDetailPage extends ConsumerWidget {
  const ServiceDetailPage({required this.serviceId, super.key});

  final String serviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final localeCode = Localizations.localeOf(context).languageCode;

    return AppScaffold(
      title: l10n.catalogTitle,
      actions: [
        IconButton(
          tooltip: l10n.commonBack,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ],
      body: FutureBuilder<CatalogService?>(
        future: ref.read(catalogRepositoryProvider).fetchService(serviceId),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return LoadingView(message: l10n.commonLoading);
          }
          if (snapshot.hasError) {
            return ErrorView(
              message: snapshot.error is CatalogFailure
                  ? l10n.errorNetwork
                  : l10n.errorUnexpected,
              retryLabel: l10n.commonRetry,
              onRetry: () => context.pop(),
            );
          }
          final service = snapshot.data;
          if (service == null) {
            return EmptyView(
              icon: Icons.search_off_outlined,
              title: l10n.catalogEmpty,
            );
          }

          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  service.nameFor(localeCode),
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  service.descriptionFor(localeCode) ??
                      l10n.serviceNoDescription,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                if (service.durationMinutes != null)
                  ListTile(
                    leading: const Icon(Icons.timer_outlined),
                    title: Text(l10n.serviceDuration),
                    trailing: Text(
                      l10n.serviceMinutes(service.durationMinutes!),
                    ),
                  ),
                if (service.locations.isNotEmpty)
                  ListTile(
                    leading: const Icon(Icons.place_outlined),
                    title: Text(l10n.serviceLocations),
                    subtitle: Text(
                      service.locations
                          .map((location) => _locationLabel(l10n, location))
                          .join(' · '),
                    ),
                  ),
                if (service.requiresDocument)
                  ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: Text(l10n.serviceRequiresDocument),
                  ),
                if (service.requiredCredentialKind != null)
                  ListTile(
                    leading: const Icon(Icons.verified_outlined),
                    title: Text(l10n.serviceCredential),
                    subtitle: Text(service.requiredCredentialKind!),
                  ),
                if (service.suppliesRequired.isNotEmpty)
                  ListTile(
                    leading: const Icon(Icons.inventory_2_outlined),
                    title: Text(l10n.serviceSupplies),
                    subtitle: Text(service.suppliesRequired.join(' · ')),
                  ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () =>
                      context.push(Routes.searchForService(service.id)),
                  icon: const Icon(Icons.person_search_outlined),
                  label: Text(l10n.searchFindNurse),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _locationLabel(AppLocalizations l10n, String location) =>
      switch (location) {
        'center' => l10n.locationCenter,
        'hospital' => l10n.locationHospital,
        _ => l10n.locationHome,
      };
}

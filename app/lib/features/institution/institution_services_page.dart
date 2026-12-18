import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/catalog_admin.dart';
import '../../data/models/institution.dart';
import '../../data/models/service_catalog.dart';
import '../../data/repositories/catalog_admin_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../bookings/bookings_page.dart';
import '../session/session_controller.dart';
import '../shell/app_scaffold.dart';

/// خدمات المؤسسة: إضافة خدمة من الكتالوج، وتحديد سعرها، وعرض الحالة.
class InstitutionServicesPage extends ConsumerStatefulWidget {
  const InstitutionServicesPage({super.key});

  @override
  ConsumerState<InstitutionServicesPage> createState() =>
      _InstitutionServicesPageState();
}

class _InstitutionServicesPageState
    extends ConsumerState<InstitutionServicesPage> {
  Future<
    ({
      Institution? institution,
      List<InstitutionServiceItem> services,
      List<CatalogService> catalog,
    })
  >?
  _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final profileId = ref.read(sessionProvider).value?.session?.userId;
    final institutions = ref.read(institutionRepositoryProvider);
    final admin = ref.read(catalogAdminRepositoryProvider);
    final catalog = ref.read(catalogRepositoryProvider);
    setState(() {
      _future = () async {
        if (profileId == null) {
          return (
            institution: null,
            services: <InstitutionServiceItem>[],
            catalog: <CatalogService>[],
          );
        }
        final institution = await institutions.fetchMine(profileId);
        if (institution == null) {
          return (
            institution: null,
            services: <InstitutionServiceItem>[],
            catalog: <CatalogService>[],
          );
        }
        return (
          institution: institution,
          services: await admin.fetchInstitutionServices(institution.id),
          catalog: await catalog.fetchServices(),
        );
      }();
    });
  }

  void _notify(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _add(
    Institution institution,
    List<CatalogService> catalog,
    List<InstitutionServiceItem> current,
  ) async {
    final l10n = AppLocalizations.of(context);
    final existing = current.map((item) => item.serviceId).toSet();
    final available = catalog
        .where((service) => !existing.contains(service.id))
        .toList(growable: false);
    if (available.isEmpty) {
      _notify(l10n.institutionServicesAllAdded);
      return;
    }

    var serviceId = available.first.id;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.institutionAddService),
          content: InputDecorator(
            decoration: InputDecoration(labelText: l10n.adminCategory),
            child: DropdownButton<String>(
              isExpanded: true,
              underline: const SizedBox.shrink(),
              value: serviceId,
              items: [
                for (final service in available)
                  DropdownMenuItem(
                    value: service.id,
                    child: Text(service.nameAr),
                  ),
              ],
              onChanged: (value) =>
                  setDialogState(() => serviceId = value ?? serviceId),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.commonSave),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true) return;

    try {
      await ref
          .read(catalogAdminRepositoryProvider)
          .addInstitutionService(
            institutionId: institution.id,
            serviceId: serviceId,
          );
      _load();
      _notify(l10n.institutionServiceAdded);
    } on CatalogAdminFailure {
      _notify(l10n.errorUnexpected);
    }
  }

  Future<void> _setPrice(InstitutionServiceItem item) async {
    final l10n = AppLocalizations.of(context);
    final price = TextEditingController(
      text: item.priceMinor == null ? '' : (item.priceMinor! / 100).toString(),
    );
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.institutionServicePrice),
        content: TextField(
          controller: price,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: l10n.institutionServicePrice),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final value = double.tryParse(price.text.trim().replaceAll(',', '.'));
    if (value == null || value < 0) {
      _notify(l10n.institutionServicePriceInvalid);
      return;
    }
    try {
      await ref
          .read(catalogAdminRepositoryProvider)
          .setInstitutionServicePrice(
            providerServiceId: item.providerServiceId,
            amountMinor: (value * 100).round(),
            currency: item.currency,
          );
      _load();
      _notify(l10n.institutionServicePriceSaved);
    } on CatalogAdminFailure {
      _notify(l10n.errorUnexpected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return AppScaffold(
      title: l10n.institutionServicesTitle,
      actions: [
        IconButton(
          tooltip: l10n.commonBack,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(Routes.institutionProfile),
        ),
      ],
      body:
          FutureBuilder<
            ({
              Institution? institution,
              List<InstitutionServiceItem> services,
              List<CatalogService> catalog,
            })
          >(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return LoadingView(message: l10n.commonLoading);
              }
              if (snapshot.hasError) {
                return ErrorView(
                  message: l10n.errorNetwork,
                  retryLabel: l10n.commonRetry,
                  onRetry: _load,
                );
              }
              final data = snapshot.data;
              final institution = data?.institution;
              if (institution == null) {
                return EmptyView(
                  icon: Icons.apartment_outlined,
                  title: l10n.institutionEntryNone,
                );
              }
              final services = data!.services;
              final catalog = data.catalog;

              return SafeArea(
                child: Column(
                  children: [
                    Expanded(
                      child: services.isEmpty
                          ? EmptyView(
                              icon: Icons.medical_services_outlined,
                              title: l10n.institutionServicesEmpty,
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.all(16),
                              itemCount: services.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final item = services[index];
                                return Card(
                                  child: ListTile(
                                    leading: const Icon(
                                      Icons.medical_services_outlined,
                                    ),
                                    title: Text(item.serviceName),
                                    subtitle: Text(
                                      item.priceMinor == null
                                          ? l10n.institutionServiceNoPrice
                                          : formatMinor(
                                              item.priceMinor!,
                                              item.currency,
                                            ),
                                      style: theme.textTheme.bodySmall,
                                    ),
                                    trailing: TextButton(
                                      onPressed: () => _setPrice(item),
                                      child: Text(
                                        l10n.institutionServiceSetPrice,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => _add(institution, catalog, services),
                          icon: const Icon(Icons.add),
                          label: Text(l10n.institutionAddService),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/catalog_admin.dart';
import '../../data/models/service_catalog.dart';
import '../../data/repositories/catalog_admin_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../session/session_controller.dart';
import '../shell/app_scaffold.dart';

/// إدارة الكتالوج للمشرف العام: الخدمات والفئات.
class AdminCatalogPage extends ConsumerStatefulWidget {
  const AdminCatalogPage({super.key});

  @override
  ConsumerState<AdminCatalogPage> createState() => _AdminCatalogPageState();
}

class _AdminCatalogPageState extends ConsumerState<AdminCatalogPage> {
  Future<({List<AdminServiceItem> services, List<ServiceCategory> categories})>?
  _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final repository = ref.read(catalogAdminRepositoryProvider);
    setState(() {
      _future = () async {
        final services = await repository.fetchAllServices();
        final categories = await repository.fetchCategories();
        return (services: services, categories: categories);
      }();
    });
  }

  void _notify(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _addCategory() async {
    final l10n = AppLocalizations.of(context);
    final nameAr = TextEditingController();
    final nameEn = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.adminAddCategory),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameAr,
              decoration: InputDecoration(labelText: l10n.adminNameAr),
            ),
            TextField(
              controller: nameEn,
              decoration: InputDecoration(labelText: l10n.adminNameEn),
            ),
          ],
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
    if (nameAr.text.trim().isEmpty || nameEn.text.trim().isEmpty) {
      _notify(l10n.adminRequiredFields);
      return;
    }
    try {
      await ref
          .read(catalogAdminRepositoryProvider)
          .createCategory(nameAr: nameAr.text, nameEn: nameEn.text);
      _load();
      _notify(l10n.adminCategorySaved);
    } on CatalogAdminFailure {
      _notify(l10n.errorUnexpected);
    }
  }

  Future<void> _addService(List<ServiceCategory> categories) async {
    final l10n = AppLocalizations.of(context);
    if (categories.isEmpty) {
      _notify(l10n.adminNeedCategoryFirst);
      return;
    }
    final nameAr = TextEditingController();
    final nameEn = TextEditingController();
    final duration = TextEditingController();
    var categoryId = categories.first.id;
    var requiresDocument = false;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.adminAddService),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                InputDecorator(
                  decoration: InputDecoration(labelText: l10n.adminCategory),
                  child: DropdownButton<String>(
                    isExpanded: true,
                    underline: const SizedBox.shrink(),
                    value: categoryId,
                    items: [
                      for (final category in categories)
                        DropdownMenuItem(
                          value: category.id,
                          child: Text(category.nameAr),
                        ),
                    ],
                    onChanged: (value) =>
                        setDialogState(() => categoryId = value ?? categoryId),
                  ),
                ),
                TextField(
                  controller: nameAr,
                  decoration: InputDecoration(labelText: l10n.adminNameAr),
                ),
                TextField(
                  controller: nameEn,
                  decoration: InputDecoration(labelText: l10n.adminNameEn),
                ),
                TextField(
                  controller: duration,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l10n.adminDurationMinutes,
                  ),
                ),
                SwitchListTile(
                  value: requiresDocument,
                  onChanged: (value) =>
                      setDialogState(() => requiresDocument = value),
                  title: Text(l10n.serviceRequiresDocument),
                  contentPadding: EdgeInsets.zero,
                ),
              ],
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
    if (nameAr.text.trim().isEmpty || nameEn.text.trim().isEmpty) {
      _notify(l10n.adminRequiredFields);
      return;
    }
    try {
      await ref
          .read(catalogAdminRepositoryProvider)
          .createService(
            categoryId: categoryId,
            nameAr: nameAr.text,
            nameEn: nameEn.text,
            durationMinutes: int.tryParse(duration.text.trim()),
            requiresDocument: requiresDocument,
          );
      _load();
      _notify(l10n.adminServiceSaved);
    } on CatalogAdminFailure {
      _notify(l10n.errorUnexpected);
    }
  }

  Future<void> _toggle(AdminServiceItem service) async {
    final l10n = AppLocalizations.of(context);
    try {
      await ref
          .read(catalogAdminRepositoryProvider)
          .setServiceActive(serviceId: service.id, isActive: !service.isActive);
      _load();
      _notify(l10n.adminServiceUpdated);
    } on CatalogAdminFailure {
      _notify(l10n.errorUnexpected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return AppScaffold(
      title: l10n.adminCatalogTitle,
      actions: [
        IconButton(
          tooltip: l10n.adminAddCategory,
          icon: const Icon(Icons.category_outlined),
          onPressed: _addCategory,
        ),
        IconButton(
          tooltip: l10n.commonBack,
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            final role = ref.read(sessionProvider).value?.primaryRole;
            context.go(role == null ? Routes.signIn : Routes.homeFor(role));
          },
        ),
      ],
      body:
          FutureBuilder<
            ({
              List<AdminServiceItem> services,
              List<ServiceCategory> categories,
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
              final services =
                  snapshot.data?.services ?? const <AdminServiceItem>[];
              if (services.isEmpty) {
                return EmptyView(
                  icon: Icons.category_outlined,
                  title: l10n.catalogEmpty,
                );
              }

              return SafeArea(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: services.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final service = services[index];
                    return Card(
                      child: ListTile(
                        leading: Icon(
                          service.isActive
                              ? Icons.check_circle_outline
                              : Icons.pause_circle_outline,
                        ),
                        title: Text(service.nameAr),
                        subtitle: Text(
                          [
                            service.nameEn,
                            if (service.durationMinutes != null)
                              l10n.serviceMinutes(service.durationMinutes!),
                          ].join(' · '),
                          style: theme.textTheme.bodySmall,
                        ),
                        trailing: Switch(
                          value: service.isActive,
                          onChanged: (_) => _toggle(service),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          final data = _future;
          data?.then((value) => _addService(value.categories));
        },
        icon: const Icon(Icons.add),
        label: Text(l10n.adminAddService),
      ),
    );
  }
}

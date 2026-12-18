import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/catalog_admin.dart';
import '../../data/models/institution.dart';
import '../../data/repositories/catalog_admin_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../session/session_controller.dart';
import '../shell/app_scaffold.dart';

/// أقسام المؤسسة: عرض، إضافة، وحذف.
class InstitutionDepartmentsPage extends ConsumerStatefulWidget {
  const InstitutionDepartmentsPage({super.key});

  @override
  ConsumerState<InstitutionDepartmentsPage> createState() =>
      _InstitutionDepartmentsPageState();
}

class _InstitutionDepartmentsPageState
    extends ConsumerState<InstitutionDepartmentsPage> {
  Future<({Institution? institution, List<InstitutionDepartment> departments})>?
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
    setState(() {
      _future = () async {
        if (profileId == null) {
          return (institution: null, departments: <InstitutionDepartment>[]);
        }
        final institution = await institutions.fetchMine(profileId);
        if (institution == null) {
          return (institution: null, departments: <InstitutionDepartment>[]);
        }
        return (
          institution: institution,
          departments: await admin.fetchDepartments(institution.id),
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

  Future<void> _add(Institution institution) async {
    final l10n = AppLocalizations.of(context);
    final name = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.institutionAddDepartment),
        content: TextField(
          controller: name,
          decoration: InputDecoration(
            labelText: l10n.institutionDepartmentName,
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
    );
    if (confirmed != true || name.text.trim().length < 2) return;

    try {
      await ref
          .read(catalogAdminRepositoryProvider)
          .addDepartment(institutionId: institution.id, name: name.text);
      _load();
    } on CatalogAdminFailure {
      _notify(l10n.errorUnexpected);
    }
  }

  Future<void> _delete(InstitutionDepartment department) async {
    final l10n = AppLocalizations.of(context);
    try {
      await ref
          .read(catalogAdminRepositoryProvider)
          .deleteDepartment(department.id);
      _load();
    } on CatalogAdminFailure {
      _notify(l10n.errorUnexpected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppScaffold(
      title: l10n.institutionDepartments,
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
              List<InstitutionDepartment> departments,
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
              final departments = data!.departments;

              return SafeArea(
                child: Column(
                  children: [
                    Expanded(
                      child: departments.isEmpty
                          ? EmptyView(
                              icon: Icons.account_tree_outlined,
                              title: l10n.institutionDepartmentsEmpty,
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.all(16),
                              itemCount: departments.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final department = departments[index];
                                return Card(
                                  child: ListTile(
                                    leading: const Icon(
                                      Icons.account_tree_outlined,
                                    ),
                                    title: Text(department.name),
                                    trailing: IconButton(
                                      tooltip: l10n.commonDelete,
                                      icon: const Icon(Icons.delete_outline),
                                      onPressed: () => _delete(department),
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
                          onPressed: () => _add(institution),
                          icon: const Icon(Icons.add),
                          label: Text(l10n.institutionAddDepartment),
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

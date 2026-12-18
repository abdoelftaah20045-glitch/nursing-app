import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/routes.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/service_catalog.dart';
import '../../data/models/user_role.dart';
import '../../data/repositories/catalog_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../session/session_controller.dart';
import '../shell/app_scaffold.dart';

/// كتالوج الخدمات من قاعدة البيانات: بحث، فئات، وقائمة الخدمات.
class CatalogPage extends ConsumerStatefulWidget {
  const CatalogPage({super.key});

  @override
  ConsumerState<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends ConsumerState<CatalogPage> {
  final _search = TextEditingController();
  String? _categoryId;

  /// للممرض: المؤهلات الموثّقة وحالة اعتماده، لحساب ما يستطيع تقديمه.
  Set<String>? _credentialKinds;
  bool _nurseVerified = false;
  bool _eligibleOnly = false;
  Future<({List<ServiceCategory> categories, List<CatalogService> services})>?
  _future;

  @override
  void initState() {
    super.initState();
    _load();
    _loadNurseContext();
  }

  Future<void> _loadNurseContext() async {
    final account = ref.read(sessionProvider).value;
    final userId = account?.session?.userId;
    if (account?.primaryRole != UserRole.nurse || userId == null) return;
    final nurses = ref.read(nurseRepositoryProvider);
    try {
      final providerId = await nurses.fetchProviderId(userId);
      if (providerId == null) return;
      final profile = await nurses.fetchProfile(providerId);
      final credentials = await nurses.fetchCredentials(providerId);
      if (!mounted) return;
      setState(() {
        _credentialKinds = credentials
            .where((credential) => credential.isVerified)
            .map((credential) => credential.kind)
            .toSet();
        _nurseVerified = profile?.isVerified ?? false;
      });
    } on Exception {
      // فشل قراءة سياق الممرض لا يمنع تصفح الكتالوج.
    }
  }

  bool _canProvide(CatalogService service) {
    final kinds = _credentialKinds;
    if (kinds == null || !_nurseVerified) return false;
    if (service.requiredCredentialKind == null) return true;
    return kinds.contains(service.requiredCredentialKind);
  }

  bool _needsCredential(CatalogService service) {
    final kinds = _credentialKinds;
    if (kinds == null || service.requiredCredentialKind == null) return false;
    return !kinds.contains(service.requiredCredentialKind);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _load() {
    final repository = ref.read(catalogRepositoryProvider);
    final query = _search.text;
    final categoryId = _categoryId;
    setState(() {
      _future = () async {
        final categories = await repository.fetchCategories();
        final services = await repository.fetchServices(
          categoryId: categoryId,
          query: query,
        );
        return (categories: categories, services: services);
      }();
    });
  }

  String _localeCode(BuildContext context) =>
      Localizations.localeOf(context).languageCode;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final localeCode = _localeCode(context);

    return AppScaffold(
      title: l10n.catalogTitle,
      actions: [
        IconButton(
          tooltip: l10n.commonBack,
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            final role = ref.read(sessionProvider).value?.primaryRole;
            context.go(role == null ? Routes.signIn : Routes.homeFor(role));
          },
        ),
      ],
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                controller: _search,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _load(),
                decoration: InputDecoration(
                  hintText: l10n.catalogSearchHint,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _search.clear();
                      _load();
                    },
                  ),
                ),
              ),
            ),
            Expanded(
              child:
                  FutureBuilder<
                    ({
                      List<ServiceCategory> categories,
                      List<CatalogService> services,
                    })
                  >(
                    future: _future,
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
                          onRetry: _load,
                        );
                      }
                      final data = snapshot.data;
                      final categories =
                          data?.categories ?? const <ServiceCategory>[];
                      final allServices =
                          data?.services ?? const <CatalogService>[];
                      final services = _eligibleOnly
                          ? allServices
                                .where(_canProvide)
                                .toList(growable: false)
                          : allServices;

                      return Column(
                        children: [
                          SizedBox(
                            height: 48,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  child: ChoiceChip(
                                    label: Text(l10n.catalogAllCategories),
                                    selected: _categoryId == null,
                                    onSelected: (_) {
                                      _categoryId = null;
                                      _load();
                                    },
                                  ),
                                ),
                                for (final category in categories)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    child: ChoiceChip(
                                      label: Text(category.nameFor(localeCode)),
                                      selected: _categoryId == category.id,
                                      onSelected: (_) {
                                        _categoryId = category.id;
                                        _load();
                                      },
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (_credentialKinds != null)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: FilterChip(
                                  label: Text(l10n.catalogFilterEligible),
                                  selected: _eligibleOnly,
                                  onSelected: (value) =>
                                      setState(() => _eligibleOnly = value),
                                ),
                              ),
                            ),
                          Expanded(
                            child: services.isEmpty
                                ? EmptyView(
                                    icon: Icons.medical_services_outlined,
                                    title: l10n.catalogEmpty,
                                  )
                                : ListView.separated(
                                    padding: const EdgeInsets.all(16),
                                    itemCount: services.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(height: 8),
                                    itemBuilder: (context, index) {
                                      final service = services[index];
                                      return Card(
                                        child: ListTile(
                                          leading: const Icon(
                                            Icons.medical_services_outlined,
                                          ),
                                          title: Text(
                                            service.nameFor(localeCode),
                                          ),
                                          subtitle: Text(
                                            [
                                              if (service.durationMinutes !=
                                                  null)
                                                l10n.serviceMinutes(
                                                  service.durationMinutes!,
                                                ),
                                              if (service.requiresDocument)
                                                l10n.serviceRequiresDocument,
                                              if (_credentialKinds != null)
                                                _canProvide(service)
                                                    ? l10n.catalogEligible
                                                    : (_needsCredential(service)
                                                          ? l10n.catalogNeedsCredential
                                                          : l10n.catalogPendingApproval),
                                            ].join(' — '),
                                            style: theme.textTheme.bodySmall,
                                          ),
                                          trailing: const Icon(
                                            Icons.chevron_left,
                                          ),
                                          onTap: () => context.push(
                                            Routes.serviceDetail(service.id),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                          ),
                        ],
                      );
                    },
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

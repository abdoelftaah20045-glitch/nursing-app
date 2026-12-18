import 'package:nursing_app/data/models/catalog_admin.dart';
import 'package:nursing_app/data/models/service_catalog.dart';
import 'package:nursing_app/data/repositories/catalog_admin_repository.dart';

class FakeCatalogAdminRepository implements CatalogAdminRepository {
  FakeCatalogAdminRepository({
    List<AdminServiceItem>? services,
    List<ServiceCategory>? categories,
    List<InstitutionDepartment>? departments,
    List<InstitutionServiceItem>? institutionServices,
  }) : services = services ?? <AdminServiceItem>[],
       categories = categories ?? <ServiceCategory>[],
       departments = departments ?? <InstitutionDepartment>[],
       institutionServices = institutionServices ?? <InstitutionServiceItem>[];

  final List<AdminServiceItem> services;
  final List<ServiceCategory> categories;
  final List<InstitutionDepartment> departments;
  final List<InstitutionServiceItem> institutionServices;
  final List<({String nameAr, String nameEn, String categoryId})>
  createdServices = <({String nameAr, String nameEn, String categoryId})>[];
  final List<String> createdCategories = <String>[];
  final List<String> deactivated = <String>[];
  final List<({String serviceId, String institutionId})>
  addedInstitutionServices = <({String serviceId, String institutionId})>[];
  final List<({String providerServiceId, int amountMinor})> prices =
      <({String providerServiceId, int amountMinor})>[];
  bool fail = false;

  @override
  Future<List<AdminServiceItem>> fetchAllServices() async {
    if (fail) throw const CatalogAdminFailure();
    return List<AdminServiceItem>.unmodifiable(services);
  }

  @override
  Future<void> createCategory({
    required String nameAr,
    required String nameEn,
  }) async {
    if (fail) throw const CatalogAdminFailure();
    createdCategories.add(nameAr);
    categories.add(
      ServiceCategory(
        id: 'cat-${categories.length + 1}',
        nameAr: nameAr,
        nameEn: nameEn,
      ),
    );
  }

  @override
  Future<void> createService({
    required String categoryId,
    required String nameAr,
    required String nameEn,
    String? descriptionAr,
    int? durationMinutes,
    bool requiresDocument = false,
    String? requiredCredentialKind,
    List<String> suppliesRequired = const <String>[],
    List<String> serviceLocations = const <String>['home'],
  }) async {
    if (fail) throw const CatalogAdminFailure();
    createdServices.add((
      nameAr: nameAr,
      nameEn: nameEn,
      categoryId: categoryId,
    ));
    services.add(
      AdminServiceItem(
        id: 'svc-${services.length + 1}',
        categoryId: categoryId,
        nameAr: nameAr,
        nameEn: nameEn,
        durationMinutes: durationMinutes,
        requiresDocument: requiresDocument,
        requiredCredentialKind: requiredCredentialKind,
      ),
    );
  }

  @override
  Future<void> setServiceActive({
    required String serviceId,
    required bool isActive,
  }) async {
    if (fail) throw const CatalogAdminFailure();
    if (!isActive) deactivated.add(serviceId);
  }

  @override
  Future<List<ServiceCategory>> fetchCategories() async {
    if (fail) throw const CatalogAdminFailure();
    return List<ServiceCategory>.unmodifiable(categories);
  }

  @override
  Future<List<InstitutionDepartment>> fetchDepartments(
    String institutionId,
  ) async {
    if (fail) throw const CatalogAdminFailure();
    return List<InstitutionDepartment>.unmodifiable(departments);
  }

  @override
  Future<void> addDepartment({
    required String institutionId,
    required String name,
  }) async {
    if (fail) throw const CatalogAdminFailure();
    departments.add(
      InstitutionDepartment(id: 'dep-${departments.length + 1}', name: name),
    );
  }

  @override
  Future<void> deleteDepartment(String departmentId) async {
    if (fail) throw const CatalogAdminFailure();
    departments.removeWhere((department) => department.id == departmentId);
  }

  @override
  Future<List<InstitutionServiceItem>> fetchInstitutionServices(
    String institutionId,
  ) async {
    if (fail) throw const CatalogAdminFailure();
    return List<InstitutionServiceItem>.unmodifiable(institutionServices);
  }

  @override
  Future<void> addInstitutionService({
    required String institutionId,
    required String serviceId,
  }) async {
    if (fail) throw const CatalogAdminFailure();
    addedInstitutionServices.add((
      serviceId: serviceId,
      institutionId: institutionId,
    ));
  }

  @override
  Future<void> setInstitutionServicePrice({
    required String providerServiceId,
    required int amountMinor,
    String currency = 'EGP',
  }) async {
    if (fail) throw const CatalogAdminFailure();
    prices.add((
      providerServiceId: providerServiceId,
      amountMinor: amountMinor,
    ));
  }
}

import '../models/catalog_admin.dart';
import '../models/service_catalog.dart';

class CatalogAdminFailure implements Exception {
  const CatalogAdminFailure({this.detail});

  final String? detail;

  @override
  String toString() => 'CatalogAdminFailure(${detail ?? ''})';
}

/// إدارة الكتالوج: المشرف العام يدير الخدمات والفئات،
/// وموظف المؤسسة يدير خدمات مؤسسته وأقسامها.
abstract class CatalogAdminRepository {
  Future<List<AdminServiceItem>> fetchAllServices();

  Future<void> createCategory({required String nameAr, required String nameEn});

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
  });

  Future<void> setServiceActive({
    required String serviceId,
    required bool isActive,
  });

  Future<List<ServiceCategory>> fetchCategories();

  // ------------------------- نطاق المؤسسة -------------------------
  Future<List<InstitutionDepartment>> fetchDepartments(String institutionId);

  Future<void> addDepartment({
    required String institutionId,
    required String name,
  });

  Future<void> deleteDepartment(String departmentId);

  Future<List<InstitutionServiceItem>> fetchInstitutionServices(
    String institutionId,
  );

  Future<void> addInstitutionService({
    required String institutionId,
    required String serviceId,
  });

  Future<void> setInstitutionServicePrice({
    required String providerServiceId,
    required int amountMinor,
    String currency = 'EGP',
  });
}

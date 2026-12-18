import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../models/catalog_admin.dart';
import '../models/service_catalog.dart';
import 'catalog_admin_repository.dart';

class SupabaseCatalogAdminRepository implements CatalogAdminRepository {
  SupabaseCatalogAdminRepository(this._client);

  final sb.SupabaseClient _client;

  @override
  Future<List<AdminServiceItem>> fetchAllServices() async {
    try {
      final rows = await _client
          .from('services')
          .select()
          .order('sort_order')
          .order('name_ar');
      return rows
          .map(
            (row) => AdminServiceItem.fromMap(Map<String, dynamic>.from(row)),
          )
          .toList(growable: false);
    } catch (error) {
      throw CatalogAdminFailure(detail: error.toString());
    }
  }

  @override
  Future<void> createCategory({
    required String nameAr,
    required String nameEn,
  }) async {
    try {
      await _client.from('service_categories').insert({
        'name_ar': nameAr.trim(),
        'name_en': nameEn.trim(),
      });
    } catch (error) {
      throw CatalogAdminFailure(detail: error.toString());
    }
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
    try {
      // الكود مطلوب وفريد؛ يُشتق من الاسم الإنجليزي مع لاحقة عشوائية قصيرة.
      final base = nameEn
          .toLowerCase()
          .replaceAll(RegExp('[^a-z0-9]+'), '_')
          .replaceAll(RegExp('^_|_\$'), '');
      final code =
          '${base.isEmpty ? 'service' : base}_${DateTime.now().millisecondsSinceEpoch % 100000}';
      await _client.from('services').insert({
        'category_id': categoryId,
        'code': code,
        'name_ar': nameAr.trim(),
        'name_en': nameEn.trim(),
        'description_ar': descriptionAr?.trim(),
        'default_duration_minutes': durationMinutes,
        'requires_document': requiresDocument,
        'required_credential_kind': requiredCredentialKind,
        'supplies_required': suppliesRequired,
        'service_locations': serviceLocations,
      });
    } catch (error) {
      throw CatalogAdminFailure(detail: error.toString());
    }
  }

  @override
  Future<void> setServiceActive({
    required String serviceId,
    required bool isActive,
  }) async {
    try {
      await _client
          .from('services')
          .update({'is_active': isActive})
          .eq('id', serviceId);
    } catch (error) {
      throw CatalogAdminFailure(detail: error.toString());
    }
  }

  @override
  Future<List<ServiceCategory>> fetchCategories() async {
    try {
      final rows = await _client
          .from('service_categories')
          .select('id, name_ar, name_en')
          .order('sort_order');
      return rows
          .map((row) => ServiceCategory.fromMap(Map<String, dynamic>.from(row)))
          .toList(growable: false);
    } catch (error) {
      throw CatalogAdminFailure(detail: error.toString());
    }
  }

  Future<String?> _institutionProviderId(String institutionId) async {
    final row = await _client
        .from('providers')
        .select('id')
        .eq('institution_id', institutionId)
        .eq('kind', 'institution')
        .maybeSingle();
    return row?['id'] as String?;
  }

  @override
  Future<List<InstitutionDepartment>> fetchDepartments(
    String institutionId,
  ) async {
    try {
      final rows = await _client
          .from('institution_departments')
          .select('id, name')
          .eq('institution_id', institutionId)
          .order('name');
      return rows
          .map(
            (row) =>
                InstitutionDepartment.fromMap(Map<String, dynamic>.from(row)),
          )
          .toList(growable: false);
    } catch (error) {
      throw CatalogAdminFailure(detail: error.toString());
    }
  }

  @override
  Future<void> addDepartment({
    required String institutionId,
    required String name,
  }) async {
    try {
      await _client.from('institution_departments').insert({
        'institution_id': institutionId,
        'name': name.trim(),
      });
    } catch (error) {
      throw CatalogAdminFailure(detail: error.toString());
    }
  }

  @override
  Future<void> deleteDepartment(String departmentId) async {
    try {
      await _client
          .from('institution_departments')
          .delete()
          .eq('id', departmentId);
    } catch (error) {
      throw CatalogAdminFailure(detail: error.toString());
    }
  }

  @override
  Future<List<InstitutionServiceItem>> fetchInstitutionServices(
    String institutionId,
  ) async {
    try {
      final providerId = await _institutionProviderId(institutionId);
      if (providerId == null) return const <InstitutionServiceItem>[];
      final rows = await _client
          .from('provider_services')
          .select(
            'id, service_id, is_active, service:services(name_ar), '
            'provider_pricing(amount_minor, currency, effective_to)',
          )
          .eq('provider_id', providerId);
      return rows
          .map(
            (row) =>
                InstitutionServiceItem.fromMap(Map<String, dynamic>.from(row)),
          )
          .toList(growable: false);
    } catch (error) {
      throw CatalogAdminFailure(detail: error.toString());
    }
  }

  @override
  Future<void> addInstitutionService({
    required String institutionId,
    required String serviceId,
  }) async {
    try {
      final providerId = await _institutionProviderId(institutionId);
      if (providerId == null) {
        throw const CatalogAdminFailure(detail: 'institution provider missing');
      }
      await _client.from('provider_services').insert({
        'provider_id': providerId,
        'service_id': serviceId,
        'approval_status': 'pending',
      });
    } catch (error) {
      throw CatalogAdminFailure(detail: error.toString());
    }
  }

  @override
  Future<void> setInstitutionServicePrice({
    required String providerServiceId,
    required int amountMinor,
    String currency = 'EGP',
  }) async {
    try {
      await _client
          .from('provider_pricing')
          .update({'effective_to': DateTime.now().toUtc().toIso8601String()})
          .eq('provider_service_id', providerServiceId)
          .isFilter('effective_to', null);
      await _client.from('provider_pricing').insert({
        'provider_service_id': providerServiceId,
        'amount_minor': amountMinor,
        'currency': currency,
        'unit': 'visit',
      });
    } catch (error) {
      throw CatalogAdminFailure(detail: error.toString());
    }
  }
}

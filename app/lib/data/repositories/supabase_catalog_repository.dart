import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../models/service_catalog.dart';
import 'catalog_repository.dart';

class SupabaseCatalogRepository implements CatalogRepository {
  SupabaseCatalogRepository(this._client);

  final sb.SupabaseClient _client;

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
      throw CatalogFailure(detail: error.toString());
    }
  }

  @override
  Future<List<CatalogService>> fetchServices({
    String? categoryId,
    String? query,
    int limit = 100,
  }) async {
    try {
      var request = _client
          .from('services')
          .select(
            'id, category_id, name_ar, name_en, description_ar, description_en, '
            'default_duration_minutes, requires_document, required_credential_kind, '
            'supplies_required, service_locations',
          )
          .eq('is_active', true);
      if (categoryId != null) request = request.eq('category_id', categoryId);
      if (query != null && query.trim().isNotEmpty) {
        final text = query.trim();
        request = request.or('name_ar.ilike.%$text%,name_en.ilike.%$text%');
      }
      final rows = await request.order('sort_order').limit(limit);
      return rows
          .map((row) => CatalogService.fromMap(Map<String, dynamic>.from(row)))
          .toList(growable: false);
    } catch (error) {
      throw CatalogFailure(detail: error.toString());
    }
  }

  @override
  Future<CatalogService?> fetchService(String serviceId) async {
    try {
      final row = await _client
          .from('services')
          .select(
            'id, category_id, name_ar, name_en, description_ar, description_en, '
            'default_duration_minutes, requires_document, required_credential_kind, '
            'supplies_required, service_locations',
          )
          .eq('id', serviceId)
          .maybeSingle();
      if (row == null) return null;
      return CatalogService.fromMap(Map<String, dynamic>.from(row));
    } catch (error) {
      throw CatalogFailure(detail: error.toString());
    }
  }
}

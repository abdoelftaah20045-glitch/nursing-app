import '../models/service_catalog.dart';

class CatalogFailure implements Exception {
  const CatalogFailure({this.detail});

  final String? detail;

  @override
  String toString() => 'CatalogFailure(${detail ?? ''})';
}

abstract class CatalogRepository {
  Future<List<ServiceCategory>> fetchCategories();

  /// الخدمات مع عدد مقدّمي الخدمة وأقل سعر، مع تصفية اختيارية بالفئة أو بالبحث.
  Future<List<CatalogService>> fetchServices({
    String? categoryId,
    String? query,
    int limit = 100,
  });

  Future<CatalogService?> fetchService(String serviceId);
}

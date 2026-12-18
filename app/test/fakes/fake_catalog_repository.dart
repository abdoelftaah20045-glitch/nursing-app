import 'package:nursing_app/data/models/service_catalog.dart';
import 'package:nursing_app/data/repositories/catalog_repository.dart';

class FakeCatalogRepository implements CatalogRepository {
  FakeCatalogRepository({
    List<ServiceCategory>? categories,
    List<CatalogService>? services,
  }) : categories = categories ?? <ServiceCategory>[],
       services = services ?? <CatalogService>[];

  final List<ServiceCategory> categories;
  final List<CatalogService> services;
  String? lastQuery;
  String? lastCategoryId;
  bool fail = false;

  @override
  Future<List<ServiceCategory>> fetchCategories() async {
    if (fail) throw const CatalogFailure();
    return List<ServiceCategory>.unmodifiable(categories);
  }

  @override
  Future<List<CatalogService>> fetchServices({
    String? categoryId,
    String? query,
    int limit = 100,
  }) async {
    if (fail) throw const CatalogFailure();
    lastQuery = query;
    lastCategoryId = categoryId;
    return services
        .where((service) {
          final matchesCategory =
              categoryId == null || service.categoryId == categoryId;
          final text = (query ?? '').trim();
          final matchesText =
              text.isEmpty ||
              service.nameAr.contains(text) ||
              service.nameEn.toLowerCase().contains(text.toLowerCase());
          return matchesCategory && matchesText;
        })
        .toList(growable: false);
  }

  @override
  Future<CatalogService?> fetchService(String serviceId) async {
    if (fail) throw const CatalogFailure();
    for (final service in services) {
      if (service.id == serviceId) return service;
    }
    return null;
  }
}

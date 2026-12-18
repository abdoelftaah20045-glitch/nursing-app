enum ComplaintCategory {
  serviceQuality('service_quality'),
  safety('safety'),
  billing('billing'),
  conduct('conduct'),
  technical('technical'),
  other('other');

  const ComplaintCategory(this.dbValue);

  final String dbValue;

  static ComplaintCategory fromDb(String? value) {
    for (final category in ComplaintCategory.values) {
      if (category.dbValue == value) return category;
    }
    return ComplaintCategory.other;
  }
}

class ComplaintsFailure implements Exception {
  const ComplaintsFailure({this.detail});

  final String? detail;

  @override
  String toString() => 'ComplaintsFailure(${detail ?? ''})';
}

abstract class ComplaintsRepository {
  Future<void> submit({
    required String subject,
    required String description,
    required ComplaintCategory category,
    String? bookingId,
  });
}

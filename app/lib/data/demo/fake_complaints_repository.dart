import 'package:nursing_app/data/repositories/complaints_repository.dart';

class FakeComplaintsRepository implements ComplaintsRepository {
  final List<Map<String, String>> submitted = <Map<String, String>>[];
  bool fail = false;

  @override
  Future<void> submit({
    required String subject,
    required String description,
    required ComplaintCategory category,
    String? bookingId,
  }) async {
    if (fail) throw const ComplaintsFailure();
    submitted.add({
      'subject': subject,
      'description': description,
      'category': category.dbValue,
    });
  }
}

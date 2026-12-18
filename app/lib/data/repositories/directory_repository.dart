import '../models/institution_directory.dart';

class DirectoryFailure implements Exception {
  const DirectoryFailure({this.detail});

  final String? detail;

  @override
  String toString() => 'DirectoryFailure(${detail ?? ''})';
}

/// دليل المؤسسات المعتمدة، وطلبات المريض إليها.
abstract class DirectoryRepository {
  Future<List<DirectoryInstitution>> list({String? search});

  Future<void> createServiceRequest({
    required String institutionId,
    String? serviceId,
    String? notes,
    DateTime? preferredAt,
    String? addressLine,
  });

  Future<List<PatientServiceRequest>> fetchMyRequests();
}

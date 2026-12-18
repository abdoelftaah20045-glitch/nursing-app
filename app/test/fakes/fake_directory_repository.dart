import 'package:nursing_app/data/models/institution_directory.dart';
import 'package:nursing_app/data/repositories/directory_repository.dart';

class FakeDirectoryRepository implements DirectoryRepository {
  FakeDirectoryRepository({
    List<DirectoryInstitution>? institutions,
    List<PatientServiceRequest>? requests,
  }) : institutions = institutions ?? <DirectoryInstitution>[],
       requests = requests ?? <PatientServiceRequest>[];

  final List<DirectoryInstitution> institutions;
  final List<PatientServiceRequest> requests;
  final List<({String institutionId, String? notes})> created =
      <({String institutionId, String? notes})>[];
  String? lastSearch;
  bool fail = false;

  @override
  Future<List<DirectoryInstitution>> list({String? search}) async {
    if (fail) throw const DirectoryFailure();
    lastSearch = search;
    final text = (search ?? '').trim();
    return institutions
        .where(
          (institution) =>
              text.isEmpty ||
              institution.name.contains(text) ||
              (institution.city ?? '').contains(text),
        )
        .toList(growable: false);
  }

  @override
  Future<void> createServiceRequest({
    required String institutionId,
    String? serviceId,
    String? notes,
    DateTime? preferredAt,
    String? addressLine,
  }) async {
    if (fail) throw const DirectoryFailure();
    created.add((institutionId: institutionId, notes: notes));
    requests.add(
      PatientServiceRequest(
        id: 'req-${requests.length + 1}',
        status: 'new',
        createdAt: DateTime(2026, 12, 18, 13),
        institutionName: institutions
            .firstWhere(
              (institution) => institution.id == institutionId,
              orElse: () =>
                  const DirectoryInstitution(id: '', name: '', type: 'agency'),
            )
            .name,
        notes: notes,
      ),
    );
  }

  @override
  Future<List<PatientServiceRequest>> fetchMyRequests() async {
    if (fail) throw const DirectoryFailure();
    return List<PatientServiceRequest>.unmodifiable(requests);
  }
}

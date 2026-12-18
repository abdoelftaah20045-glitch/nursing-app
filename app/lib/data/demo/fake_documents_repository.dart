import 'dart:typed_data';

import 'package:nursing_app/data/repositories/documents_repository.dart';

class FakeDocumentsRepository implements DocumentsRepository {
  final List<({String owner, String type, int size})> uploads =
      <({String owner, String type, int size})>[];
  bool fail = false;

  @override
  Future<String> uploadDocument({
    required String ownerProfileId,
    required String documentType,
    required Uint8List bytes,
    required String mimeType,
    required String fileExtension,
  }) async {
    if (fail) throw const DocumentsFailure();
    uploads.add((
      owner: ownerProfileId,
      type: documentType,
      size: bytes.length,
    ));
    return 'doc-${uploads.length}';
  }
}

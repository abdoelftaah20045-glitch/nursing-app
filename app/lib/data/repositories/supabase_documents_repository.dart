import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../../core/utils/ids.dart';
import 'documents_repository.dart';
import 'storage_repository.dart';

class SupabaseDocumentsRepository implements DocumentsRepository {
  SupabaseDocumentsRepository(this._client, this._storage);

  final sb.SupabaseClient _client;
  final StorageRepository _storage;

  @override
  Future<String> uploadDocument({
    required String ownerProfileId,
    required String documentType,
    required Uint8List bytes,
    required String mimeType,
    required String fileExtension,
  }) async {
    // المسار يبدأ دائمًا بمعرّف صاحبه، وهو ما تعتمد عليه سياسات التخزين.
    final path = '$ownerProfileId/${newUuid()}.$fileExtension';
    await _storage.upload(
      bucket: 'documents',
      path: path,
      bytes: bytes,
      contentType: mimeType,
    );
    try {
      final row = await _client
          .from('documents')
          .insert({
            'owner_profile_id': ownerProfileId,
            'document_type': documentType,
            'storage_bucket': 'documents',
            'storage_path': path,
            'mime_type': mimeType,
            'byte_size': bytes.length,
          })
          .select('id')
          .single();
      return row['id'] as String;
    } catch (error) {
      throw DocumentsFailure(detail: error.toString());
    }
  }
}

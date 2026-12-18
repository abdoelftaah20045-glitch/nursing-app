import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'storage_repository.dart';

class SupabaseStorageRepository implements StorageRepository {
  SupabaseStorageRepository(this._client);

  final sb.SupabaseClient _client;

  @override
  Future<void> upload({
    required String bucket,
    required String path,
    required Uint8List bytes,
    required String contentType,
  }) async {
    try {
      await _client.storage
          .from(bucket)
          .uploadBinary(
            path,
            bytes,
            fileOptions: sb.FileOptions(contentType: contentType, upsert: true),
          );
    } catch (error) {
      throw StorageFailure(detail: error.toString());
    }
  }

  @override
  Future<String> signedUrl({
    required String bucket,
    required String path,
    Duration ttl = const Duration(hours: 1),
  }) async {
    try {
      return await _client.storage
          .from(bucket)
          .createSignedUrl(path, ttl.inSeconds);
    } catch (error) {
      throw StorageFailure(detail: error.toString());
    }
  }
}

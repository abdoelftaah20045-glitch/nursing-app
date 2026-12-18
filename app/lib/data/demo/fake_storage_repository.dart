import 'dart:typed_data';

import 'package:nursing_app/data/repositories/storage_repository.dart';

class FakeStorageRepository implements StorageRepository {
  final List<({String bucket, String path, int size})> uploads =
      <({String bucket, String path, int size})>[];
  bool fail = false;

  @override
  Future<void> upload({
    required String bucket,
    required String path,
    required Uint8List bytes,
    required String contentType,
  }) async {
    if (fail) throw const StorageFailure();
    uploads.add((bucket: bucket, path: path, size: bytes.length));
  }

  @override
  Future<String> signedUrl({
    required String bucket,
    required String path,
    Duration ttl = const Duration(hours: 1),
  }) async {
    if (fail) throw const StorageFailure();
    return 'https://signed.example/$bucket/$path';
  }
}

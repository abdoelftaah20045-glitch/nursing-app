import 'dart:typed_data';

/// فشل في التخزين: رفع ملف أو إنشاء رابط موقّع.
class StorageFailure implements Exception {
  const StorageFailure({this.detail});

  final String? detail;

  @override
  String toString() => 'StorageFailure(${detail ?? ''})';
}

/// مخازن الملفات الخاصة. لا روابط عامة: القراءة برابط موقّع قصير العمر فقط.
abstract class StorageRepository {
  Future<void> upload({
    required String bucket,
    required String path,
    required Uint8List bytes,
    required String contentType,
  });

  Future<String> signedUrl({
    required String bucket,
    required String path,
    Duration ttl = const Duration(hours: 1),
  });
}

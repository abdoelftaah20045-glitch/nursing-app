import 'dart:typed_data';

/// فشل في رفع مستند أو تسجيله.
class DocumentsFailure implements Exception {
  const DocumentsFailure({this.detail});

  final String? detail;

  @override
  String toString() => 'DocumentsFailure(${detail ?? ''})';
}

/// مستندات المستخدم: الملف في مخزن خاص، والصف في جدول documents.
abstract class DocumentsRepository {
  /// يرفع الصورة ثم يسجّل المستند ويعيد معرّفه.
  Future<String> uploadDocument({
    required String ownerProfileId,
    required String documentType,
    required Uint8List bytes,
    required String mimeType,
    required String fileExtension,
  });
}

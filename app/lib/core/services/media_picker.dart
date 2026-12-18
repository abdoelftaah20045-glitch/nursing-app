import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

/// صورة اختارها المستخدم من المعرض أو الكاميرا، جاهزة للرفع.
class PickedMedia {
  const PickedMedia({
    required this.bytes,
    required this.fileName,
    required this.mimeType,
  });

  final Uint8List bytes;
  final String fileName;
  final String mimeType;

  int get byteSize => bytes.length;

  /// امتداد الملف من اسمه، وإلا من نوعه.
  String get extension {
    final dot = fileName.lastIndexOf('.');
    if (dot != -1 && dot < fileName.length - 1) {
      return fileName.substring(dot + 1).toLowerCase();
    }
    return switch (mimeType) {
      'image/png' => 'png',
      'image/webp' => 'webp',
      'image/heic' => 'heic',
      _ => 'jpg',
    };
  }
}

/// اختيار صورة من الجهاز. تُستبدل في الاختبارات ببديل لا يفتح واجهة النظام.
abstract class MediaPicker {
  Future<PickedMedia?> pickImage({bool fromCamera = false});
}

class ImagePickerMediaPicker implements MediaPicker {
  ImagePickerMediaPicker([ImagePicker? picker])
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<PickedMedia?> pickImage({bool fromCamera = false}) async {
    final file = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    return PickedMedia(
      bytes: bytes,
      fileName: file.name,
      mimeType: file.mimeType ?? 'image/jpeg',
    );
  }
}

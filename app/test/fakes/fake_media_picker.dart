import 'dart:convert';
import 'dart:typed_data';

import 'package:nursing_app/core/services/media_picker.dart';

class FakeMediaPicker implements MediaPicker {
  FakeMediaPicker({this.media});

  PickedMedia? media;
  int pickCount = 0;
  bool? lastFromCamera;

  @override
  Future<PickedMedia?> pickImage({bool fromCamera = false}) async {
    pickCount += 1;
    lastFromCamera = fromCamera;
    return media;
  }

  static PickedMedia sample({String fileName = 'license.jpg'}) => PickedMedia(
    bytes: Uint8List.fromList(utf8.encode('fake-image-bytes')),
    fileName: fileName,
    mimeType: 'image/jpeg',
  );
}

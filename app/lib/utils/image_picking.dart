import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

import '../data/app_exception.dart';

class PickedImage {
  const PickedImage(this.bytes, this.fileName);

  final Uint8List bytes;
  final String fileName;
}

Future<PickedImage?> pickImage() async {
  final file = await ImagePicker().pickImage(source: ImageSource.gallery);
  if (file == null) return null;
  final extension = file.name.split('.').last.toLowerCase();
  if (!['jpg', 'jpeg', 'png', 'webp'].contains(extension)) {
    throw const AppException('Only JPG, PNG and WEBP images are allowed');
  }
  final bytes = await file.readAsBytes();
  if (bytes.length > 2 * 1024 * 1024) {
    throw const AppException('The image must be 2 MB or smaller');
  }
  return PickedImage(bytes, file.name);
}

// ignore_for_file: use_build_context_synchronously

import 'package:darzi_nearby/darzi_nearby.dart';

class MyImagePicker {
  Future<XFile?> getImage({int? maxSize, required BuildContext context}) async {
    final pic = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pic == null) return null;
    // final croppedImage = await getImageCropper(
    //   context,
    //   pic.path,
    // );
    return pic;
  }

  Future<XFile?> getDarziMediaImage({
    int? maxSize,
    required BuildContext context,
  }) async {
    final pic = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pic == null) return null;
    return pic;
  }
}

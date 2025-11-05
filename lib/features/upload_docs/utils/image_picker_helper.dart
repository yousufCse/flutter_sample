import 'package:image_picker/image_picker.dart';

class ImagePickerHelper {
  Future<List<XFile>> pickMultiImage() async {
    final images = await ImagePicker().pickMultiImage();

    return images;
  }
}

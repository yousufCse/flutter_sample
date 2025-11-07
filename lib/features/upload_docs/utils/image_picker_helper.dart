import 'package:flutter_sample/features/upload_docs/utils/doc_model.dart';
import 'package:image_picker/image_picker.dart';

abstract class FilePicker {
  Future<List<Document>> pickMultiDocument();
}

class MultiImagePicker implements FilePicker {
  final ImagePicker imagePicker;

  MultiImagePicker({required ImagePicker picker}) : imagePicker = picker;

  @override
  Future<List<Document>> pickMultiDocument() async {
    final images = await imagePicker.pickMultiImage();
    return _convertXFilesToDocuments(images);
  }

  List<Document> _convertXFilesToDocuments(List<XFile> files) {
    return files
        .map((file) => Document(
              id: _documentId(file),
              status: 'pending',
              filePath: file.path,
            ))
        .toList();
  }

  String _documentId(XFile file) =>
      DateTime.now().millisecondsSinceEpoch.toString();
}

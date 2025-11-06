import 'package:image_picker/image_picker.dart';

class Doc {
  final String id;
  final String status;
  final XFile file;

  Doc({required this.id, required this.status, required this.file});
}

class DocQueue {
  static final List<Doc> _docs = [];

  static clearAll() {
    _docs.clear();
  }

  static int pendingCount() {
    return _docs.where((doc) => doc.status == 'pending').length;
  }

  static int uploadedCount() {
    return _docs.where((doc) => doc.status == 'successed').length;
  }

  static addDoc(Doc doc) {
    _docs.add(doc);
  }

  static addAllDocs(List<Doc> docs) {
    _docs.addAll(docs);
  }

  static void removeDoc(String id) {
    _docs.removeWhere((doc) => doc.id == id);
  }

  static Doc? getNextPendingDoc() {
    try {
      return _docs.firstWhere(
          (doc) => doc.status == 'pending' || doc.status == 'failed');
    } catch (e) {
      return null;
    }
  }

  static void updateStatus(String id, String status) {
    for (var doc in _docs) {
      if (doc.id == id) {
        final updatedDoc = Doc(id: doc.id, status: status, file: doc.file);
        final index = _docs.indexOf(doc);
        _docs[index] = updatedDoc;
        break;
      }
    }
  }

  static List<Doc> get doc => _docs;
}

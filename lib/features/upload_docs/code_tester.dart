// ignore_for_file: avoid_print

// pending, uploading, uploaded, failed

void main(List<String> args) {
  print('Code tester running...');
  final docQueue = DocumentQueue();
  docQueue.addDocument(Document(id: '1', name: 'file1.txt', status: 'pending'));
  docQueue.addDocument(Document(id: '2', name: 'file2.txt', status: 'pending'));
  docQueue.addDocument(Document(id: '3', name: 'file3.txt', status: 'pending'));
  docQueue.uploadAll();
}

class Document {
  final String id;
  final String name;
  final String status;

  Document({required this.id, required this.name, required this.status});
}

class DocumentQueue {
  final List<Document> _documents = [];

  get documents => _documents;

  void addDocument(Document doc) {
    _documents.add(doc);
  }

  void addAllDocuments(List<Document> docs) {
    _documents.addAll(docs);
  }

  void removeDocument(String id) {
    _documents.removeWhere((doc) => doc.id == id);
  }

  void updateStatus(String id, String status) {
    for (var doc in _documents) {
      if (doc.id == id) {
        final index = _documents.indexOf(doc);
        _documents[index] =
            Document(id: doc.id, name: doc.name, status: status);
        break;
      }
    }
  }

  Document getNextPendingDocument() {
    return _documents.firstWhere((doc) => doc.status == 'pending');
  }

  Future<void> uploadAll() async {
    for (var doc in _documents) {
      if (doc.status != 'pending') continue;
      updateStatus(doc.id, 'uploading');
      await Future.delayed(const Duration(seconds: 3));
      updateStatus(doc.id, 'uploaded');
      printDocuments();
    }
  }

  void printDocuments() {
    final documentNames =
        _documents.map((doc) => '${doc.id} @${doc.status}').toList();
    print('Current Documents: $documentNames');
  }
}

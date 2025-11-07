import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'doc_model.dart';

const _keyDocuments = 'documents';

abstract class Storage {
  Future<void> updateDocumentStatus(String documentId, String status);
  Future<void> saveDocument(Document document);
  Future<Document?> getDocumentById(String documentId);
  Future<List<Document>> getAllDocument();
  Future<void> saveAllDocument(List<Document> documents);
  Future<Document?> getPendingDocument();
  Future<void> clearAllDocuments();
}

class SharedPreferencesStorage implements Storage {
  final SharedPreferences _prefs;

  SharedPreferencesStorage(this._prefs);

  @override
  Future<void> updateDocumentStatus(String documentId, String status) async {
    final documents = await getAllDocument();
    for (var doc in documents) {
      if (doc.id == documentId) {
        final updatedDoc =
            Document(id: doc.id, status: status, filePath: doc.filePath);
        documents.remove(doc);
        documents.add(updatedDoc);
        break;
      }
    }
    await saveAllDocument(documents);
  }

  @override
  Future<void> saveDocument(Document document) async {
    final documents = await getAllDocument();
    documents.removeWhere((doc) => doc.id == document.id);
    documents.add(document);
    await saveAllDocument(documents);
  }

  @override
  Future<Document?> getDocumentById(String documentId) async {
    final documents = await getAllDocument();
    return documents.firstWhere((doc) => doc.id == documentId);
  }

  @override
  Future<List<Document>> getAllDocument() async {
    final docList = _prefs.getStringList(_keyDocuments) ?? [];
    return docList.map((docString) => Document.fromJson(docString)).toList();
  }

  @override
  Future<void> saveAllDocument(List<Document> documents) async {
    await _prefs.setStringList(
      _keyDocuments,
      documents.map((doc) => jsonEncode(doc.toJson())).toList(),
    );
  }

  @override
  Future<Document?> getPendingDocument() async {
    final docu = await getAllDocument();
    final doc = docu.firstWhere(
      (doc) => doc.status == 'pending',
    );
    return doc;
  }

  @override
  Future<void> clearAllDocuments() {
    _prefs.remove(_keyDocuments);
    return Future.value();
  }
}

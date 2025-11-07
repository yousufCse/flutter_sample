import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_sample/features/upload_docs/utils/doc_model.dart';

import 'storage.dart';

const _url = 'https://api.escuelajs.co/api/v1/files/upload';

class Api {
  final Dio _dio;
  final Storage _storage;

  Api({required Dio dio, required Storage storage})
      : _dio = dio,
        _storage = storage;

  Future<void> uploadDocument(Document document) async {
    final file = File(document.filePath);
    if (!file.existsSync()) {
      throw Exception('File does not exist at path: ${document.filePath}');
    }

    await _savePendingStatus(document);

    final result = await _dio.post(
      _url,
      data: await _getData(file),
      options: _options,
      onSendProgress: (sent, total) {
        _updateProgress(document, sent, total);
      },
    );

    if (result.statusCode == 200 || result.statusCode == 201) {
      await _saveUploadStatus(document);
    } else {
      await _saveFailedStatus(document);
    }
  }

  void _updateProgress(Document document, int sent, int total) {
    // final progress = (sent / total * 100).toInt();
    // AppLog.d('Upload progress: $progress%');
  }

  Future<FormData> _getData(File file) async {
    return FormData.fromMap({
      'file': await MultipartFile.fromFile(
        file.path,
        filename: file.path.split('/').last,
      ),
    });
  }

  Options get _options {
    return Options(
      headers: {'Content-Type': 'multipart/form-data'},
      sendTimeout: const Duration(minutes: 5),
      receiveTimeout: const Duration(minutes: 5),
    );
  }

  Future<void> _saveUploadStatus(Document document) async {
    await _storage.updateDocumentStatus(document.id, 'uploaded');
  }

  Future<void> _saveFailedStatus(Document document) async {
    await _storage.updateDocumentStatus(document.id, 'failed');
  }

  Future<void> _savePendingStatus(Document document) async {
    await _storage.updateDocumentStatus(document.id, 'pending');
  }
}

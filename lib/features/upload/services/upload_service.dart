import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/upload_item.dart';

class UploadService {
  static const String _storageKey = 'uploads';
  final _dio = Dio();
  List<UploadItem> _uploads = [];

  Future<void> init() async {
    await _loadUploads();
  }

  Future<void> _loadUploads() async {
    final prefs = await SharedPreferences.getInstance();
    final String? uploadsJson = prefs.getString(_storageKey);
    if (uploadsJson != null) {
      final List<dynamic> decoded = json.decode(uploadsJson);
      _uploads = decoded.map((item) => UploadItem.fromJson(item)).toList();
    }
  }

  Future<void> _saveUploads() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded =
        json.encode(_uploads.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  Future<void> addUpload(String filePath) async {
    final item = UploadItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      filePath: filePath,
    );
    _uploads.add(item);
    await _saveUploads();
  }

  Future<void> uploadFile(UploadItem item) async {
    try {
      item.status = 'uploading';
      await _saveUploads();

      final file = File(item.filePath);
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(file.path),
      });

      await _dio.post(
        'https://api.escuelajs.co/api/v1/files/upload', // Replace with your actual upload URL
        data: formData,
        onSendProgress: (sent, total) {
          item.progress = sent / total;
          _saveUploads();
        },
      );

      item.status = 'uploaded';
      item.progress = 1.0;
      await _saveUploads();
    } catch (e) {
      item.status = 'error';
      item.error = e.toString();
      await _saveUploads();
    }
  }

  Future<void> retryUpload(UploadItem item) async {
    item.status = 'pending';
    item.progress = 0.0;
    item.error = null;
    await _saveUploads();
    await uploadFile(item);
  }

  Future<void> uploadAll() async {
    final pendingUploads = _uploads
        .where((item) => item.status == 'pending' || item.status == 'error')
        .toList();

    for (var item in pendingUploads) {
      await uploadFile(item);
    }
  }

  List<UploadItem> getUploads() {
    return List.from(_uploads);
  }
}

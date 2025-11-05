import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sample/app.dart';
import 'package:workmanager/workmanager.dart';

import 'common/utils/app_log.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  Workmanager().initialize(callbackDispatcher);
  runApp(const App());
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      AppLog.d("Background Task executed: $task, inputData: $inputData");

      final filePath = inputData?['filePath'] as String?;
      if (filePath == null || filePath.isEmpty) {
        AppLog.d('No file path provided');
        return Future.value(false);
      }

      final file = File(filePath);
      AppLog.d('Starting upload for file: ${file.path}');

      if (!await file.exists()) {
        AppLog.d('File does not exist: ${file.path}');
        return Future.value(false);
      }

      final fileSize = await file.length();
      AppLog.d('File size: ${fileSize / 1024 / 1024} MB');

      final dio = Dio();
      final result = await dio.post(
        'https://api.escuelajs.co/api/v1/files/upload',
        data: FormData.fromMap({
          'file': await MultipartFile.fromFile(
            file.path,
            filename: file.path.split('/').last,
          ),
        }),
        options: Options(
          headers: {'Content-Type': 'multipart/form-data'},
          sendTimeout: const Duration(minutes: 5),
          receiveTimeout: const Duration(minutes: 5),
        ),
        onSendProgress: (sent, total) {
          final progress = (sent / total * 100).toInt();
          AppLog.d('Upload progress: $progress%');
        },
      );

      AppLog.d('Upload result: ${result.statusCode} - ${result.data}');

      // Delete file after successful upload
      if (result.statusCode == 200 || result.statusCode == 201) {
        await file.delete();
        AppLog.d('File deleted after successful upload');
        return Future.value(true);
      } else {
        AppLog.d('Upload failed with status: ${result.statusCode}');
        return Future.value(false);
      }
    } catch (e, stackTrace) {
      AppLog.d('Upload error: $e');
      AppLog.d('Stack trace: $stackTrace');
      return Future.value(false);
    }
  });
}

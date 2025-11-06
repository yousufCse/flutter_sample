// ignore_for_file: avoid_print

import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sample/common/utils/app_log.dart';
import 'package:flutter_sample/features/upload_docs/utils/image_picker_helper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:workmanager/workmanager.dart';

import 'utils/doc_model.dart';

class UploadDocsScreen extends StatefulWidget {
  const UploadDocsScreen({super.key});

  @override
  State<UploadDocsScreen> createState() => _UploadDocsScreenState();
}

class _UploadDocsScreenState extends State<UploadDocsScreen> {
  @override
  void initState() {
    AppLog.d(
        'UploadDocsScreen initialized, size of doc queue: ${DocQueue.doc.length}');
    super.initState();
  }

  List<XFile> pickedFiles = [];

  void _onAddPressed() {
    ImagePickerHelper().pickMultiImage().then((images) {
      pickedFiles.addAll(images);
      DocQueue.addAllDocs(images
          .map((e) => Doc(id: e.path, status: 'pending', file: e))
          .toList());

      setSafeState();
      AppLog.d('Picked ${images.length} images');
    }, onError: (error) {
      AppLog.d('Error picking images: $error');
    });
  }

  _uploadAllWithoutBackground() {
    uploadDoc();
  }

  void _uploadAll() async {
    if (pickedFiles.isEmpty) {
      AppLog.d('No files to upload');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No files selected')),
      );
      return;
    }

    // Upload each file as a separate background task
    for (var i = 0; i < pickedFiles.length; i++) {
      final filePath = pickedFiles[i].path;
      AppLog.d('Scheduling upload for: $filePath');

      await Workmanager().registerOneOffTask(
        'uploadTask_${DateTime.now().millisecondsSinceEpoch}_$i',
        'uploadTask',
        inputData: {
          'filePath': filePath,
        },
        constraints: Constraints(
          networkType: NetworkType.connected,
        ),
      );
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text('${pickedFiles.length} file(s) scheduled for upload')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload Documents'),
      ),
      body: Column(
        mainAxisSize: MainAxisSize.max,
        children: [
          Text(
            '${DocQueue.uploadedCount()} / ${DocQueue.doc.length}',
            style: const TextStyle(fontSize: 18),
          ),
          Expanded(
              child: ListView.builder(
            itemCount: DocQueue.doc.length,
            itemBuilder: (context, index) {
              return ListTile(
                  title: Image.file(
                    File(DocQueue.doc[index].file.path),
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                  ),
                  subtitle: Row(
                    children: [
                      Text(DocQueue.doc[index].file.name),
                      const Spacer(),
                      Text(DocQueue.doc[index].status),
                    ],
                  ),
                  trailing: createIcon(DocQueue.doc[index].status));
            },
          )),
          SafeArea(
            child: OutlinedButton(
                onPressed: _uploadAllWithoutBackground,
                child: const Text('Upload All without Background')),
          ),
          SafeArea(
            child: OutlinedButton(
                onPressed: () {
                  DocQueue.clearAll();
                  setSafeState();
                },
                child: const Text('Clear All')),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _onAddPressed,
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> uploadDoc() async {
    try {
      final doc = DocQueue.getNextPendingDoc();

      if (doc == null) {
        AppLog.d('No pending documents to upload');
        return;
      }

      DocQueue.updateStatus(doc.id, 'uploading');
      AppLog.d('File pending status updated to uploading: ${doc.file.name}');

      setSafeState();
      final file = File(doc.file.path);

      final fileSize = await file.length();
      AppLog.d('File size: ${fileSize / 1024 / 1024} MB');

      final dio = Dio();
      await Future.delayed(const Duration(seconds: 3));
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
          // final progress = (sent / total * 100).toInt();
          // AppLog.d('Upload progress: $progress%');
        },
      );

      if (result.statusCode == 200 || result.statusCode == 201) {
        await file.delete();

        DocQueue.updateStatus(doc.id, 'successed');

        setSafeState();
        await Future.delayed(const Duration(seconds: 3));
        AppLog.d('File deleted after successful upload: ${doc.file.name}');
      } else {
        DocQueue.updateStatus(doc.id, 'failed');
        setSafeState();
        AppLog.d('Upload failed with status: ${doc.file.name}');
      }

      await uploadDoc();
    } catch (e, stackTrace) {
      AppLog.d('Upload error: $e');
      AppLog.d('Stack trace: $stackTrace');
    }
  }

  void setSafeState() {
    if (mounted) {
      setState(() {});
    }
  }
}

Widget? createIcon(String status) {
  switch (status) {
    case 'pending':
      return IconButton(
          onPressed: () {},
          icon: const Icon(
            Icons.hourglass_top,
            color: Colors.amber,
          ));
    case 'uploading':
      return const CircularProgressIndicator();
    case 'successed':
      return IconButton(
          onPressed: () {},
          icon: const Icon(
            Icons.done,
            color: Colors.green,
          ));
    case 'failed':
      return IconButton(
          onPressed: () {},
          icon: const Icon(
            Icons.error,
            color: Colors.red,
          ));
    default:
      return null;
  }
}

// ignore_for_file: avoid_print

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_sample/common/utils/app_log.dart';
import 'package:flutter_sample/features/upload_docs/utils/image_picker_helper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:workmanager/workmanager.dart';

class UploadDocsScreen extends StatefulWidget {
  const UploadDocsScreen({super.key});

  @override
  State<UploadDocsScreen> createState() => _UploadDocsScreenState();
}

class _UploadDocsScreenState extends State<UploadDocsScreen> {
  @override
  void initState() {
    super.initState();
  }

  List<XFile> pickedFiles = [];

  void _onAddPressed() {
    ImagePickerHelper().pickMultiImage().then((images) {
      pickedFiles.addAll(images);
      setState(() {});
      AppLog.d('Picked ${images.length} images');
    }, onError: (error) {
      AppLog.d('Error picking images: $error');
    });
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

  void _cancelAll() {
    setState(() {
      pickedFiles.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All files cleared')),
    );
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
          Expanded(
              child: ListView.builder(
            itemCount: pickedFiles.length,
            itemBuilder: (context, index) {
              return ListTile(
                title: Image.file(
                  File(pickedFiles[index].path),
                  width: 100,
                  height: 100,
                  fit: BoxFit.cover,
                ),
                subtitle: Row(
                  children: [
                    Text(pickedFiles[index].name),
                    const Spacer(),
                    Text(pickedFiles[index].name),
                  ],
                ),
              );
            },
          )),
          SafeArea(
            child: OutlinedButton(
                onPressed: _uploadAll, child: const Text('Upload All')),
          ),
          SafeArea(
            child: OutlinedButton(
                onPressed: _cancelAll, child: const Text('Cancel All')),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _onAddPressed,
        child: const Icon(Icons.add),
      ),
    );
  }
}

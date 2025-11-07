// ignore_for_file: avoid_print

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:workmanager/workmanager.dart';

import 'utils/dependency.dart';
import 'utils/doc_model.dart';

class UploadDocsScreen extends StatefulWidget {
  const UploadDocsScreen({super.key});

  @override
  State<UploadDocsScreen> createState() => _UploadDocsScreenState();
}

class _UploadDocsScreenState extends State<UploadDocsScreen> {
  @override
  void initState() {
    _loadDoucments();
    super.initState();
  }

  void _loadDoucments() async {
    pickedFiles = await Dependency.instance.storage.getAllDocument();
    setSafeState();

    Timer.periodic(const Duration(seconds: 2), (timer) async {
      pickedFiles = await Dependency.instance.storage.getAllDocument();
      setSafeState();
    });
  }

  List<Document> pickedFiles = [];

  void _onAddPressed() async {
    final documentList =
        await Dependency.instance.filePicker.pickMultiDocument();
    await Dependency.instance.storage.saveAllDocument(documentList);
    setSafeState();
  }

  void _uploadAll() async {
    await Workmanager().registerOneOffTask(
      'uploadTask_${DateTime.now().millisecondsSinceEpoch}',
      'uploadTask',
      inputData: {
        'filePath': '',
      },
      constraints: Constraints(
        networkType: NetworkType.connected,
      ),
    );
  }

  void _clearAll() async {
    await Dependency.instance.storage.clearAllDocuments();
  }

  void _retryPending() {}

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
            '${pickedFiles.length} Documents picked',
            style: const TextStyle(fontSize: 18),
          ),
          Expanded(
              child: ListView.builder(
            itemCount: pickedFiles.length,
            itemBuilder: (context, index) {
              return ListTile(
                  title: Image.file(
                    File(pickedFiles[index].filePath),
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                  ),
                  subtitle: Row(
                    children: [
                      Text(pickedFiles[index].filePath.split('/').last),
                      const Spacer(),
                      Text(pickedFiles[index].status),
                    ],
                  ),
                  trailing: createIcon(pickedFiles[index].status));
            },
          )),
          OutlinedButton(
              onPressed: _uploadAll, child: const Text('Upload All')),
          OutlinedButton(onPressed: _clearAll, child: const Text('Clear All')),
          SafeArea(
            child: OutlinedButton(
                onPressed: _retryPending, child: const Text('Retry')),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _onAddPressed,
        child: const Icon(Icons.add),
      ),
    );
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

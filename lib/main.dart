import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_sample/app.dart';
import 'package:flutter_sample/features/upload_docs/utils/doc_model.dart';
import 'package:workmanager/workmanager.dart';

import 'features/upload_docs/utils/dependency.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Dependency.initialize();
  Workmanager().initialize(callbackDispatcher);
  runApp(const App());
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      await uploadPendingDocuments();
    } catch (e) {
      // Handle error if necessary
    }
    return Future.value(true);
  });
}

Future<void> uploadPendingDocuments() async {
  await Dependency.initialize();

  final storage = Dependency.instance.storage;
  final api = Dependency.instance.api;

  Document? document = await storage.getPendingDocument();
  while (document != null) {
    try {
      await api.uploadDocument(document);
    } catch (e) {
      // Handle upload error if necessary
    }
    document = await storage.getPendingDocument();
  }
}

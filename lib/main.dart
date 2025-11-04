import 'dart:async';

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
    AppLog.d("Background Task executed: $task, inputData: $inputData");
    // Do your quick background work here
    return Future.value(true);
  });
}

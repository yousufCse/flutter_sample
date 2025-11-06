// ignore_for_file: avoid_print

import 'package:flutter/material.dart';
import 'package:flutter_sample/features/home/presentation/screen/home_screen.dart';

import 'common/utils/app_log.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> with WidgetsBindingObserver {
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomeScreen(),
    );
  }

  @override
  void initState() {
    // WidgetsBinding.instance.addObserver(this);
    AppLog.d('Intiti statat');
    super.initState();
  }

  // @override
  // void didChangeAppLifecycleState(AppLifecycleState state) {
  //   AppLog.d('AppLifecycleState changed: $state');
  //   super.didChangeAppLifecycleState(state);
  // }
}

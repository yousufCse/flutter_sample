// ignore_for_file: avoid_print

import 'package:flutter/material.dart';
import 'package:flutter_sample/features/home/presentation/screen/home_screen.dart';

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
    super.initState();
  }
}

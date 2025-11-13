import 'package:flutter/material.dart';
import 'package:flutter_sample/features/video_call/presentation/call_home_screen.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: CallHomeScreen(),
    );
  }
}

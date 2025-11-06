// ignore_for_file: avoid_print

import 'package:flutter/material.dart';
import 'package:flutter_sample/common/utils/app_log.dart';
import 'package:flutter_sample/features/upload_docs/upload_docs.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  int _counter = 0;
  String _status = 'resumed';

  @override
  void initState() {
    WidgetsBinding.instance.addObserver(this);
    // _incrementCounter();
    super.initState();
  }

  void _incrementCounter() async {
    for (var i = _counter; i < 100; i++) {
      if (_status != 'resumed') {
        AppLog.d('App is in resumed state, stopping counter increment');
        break;
      }

      await Future.delayed(const Duration(seconds: 1));
      setState(() {
        _counter++;
      });
      AppLog.d('Counter updated: $_counter');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.max,
        children: [
          const Text('Home'),
          Text('Counter: $_status'),
          const SizedBox(height: 20),
          Text('Status: $_counter'),
          const SizedBox(height: 20),
          OutlinedButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) {
                  return const UploadDocsScreen();
                }));
              },
              child: const Text('Upload Documents')),
          SafeArea(
            child: OutlinedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: const Text('Close')),
          ),
        ],
      ),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    AppLog.d('AppLifecycleState changed: $state');
    setState(() {
      _status = state.name;
    });

    if (state == AppLifecycleState.resumed) {
      // _incrementCounter();
    }
    super.didChangeAppLifecycleState(state);
  }
}

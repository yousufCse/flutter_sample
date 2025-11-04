import 'dart:developer';

class AppLog {
  static void d(String message) {
    // ignore: avoid_print
    // print('www.d.com: $message');
    log('www.d.com: $message');
  }
}

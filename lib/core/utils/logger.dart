import 'dart:developer' as developer;

class DevLogger {
  static void log(String message, {String name = 'MediaGrab', Object? error}) {
    developer.log(
      message,
      name: name,
      error: error,
      time: DateTime.now(),
    );
  }
}

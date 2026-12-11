import 'package:flutter/foundation.dart';

// A tiny logger. It prints only in debug mode, never in a release build.
class Logger {
  Logger._();

  static void info(String message) {
    if (kDebugMode) debugPrint('[INFO] $message');
  }

  static void error(String message, [Object? error]) {
    if (kDebugMode) debugPrint('[ERROR] $message ${error ?? ''}');
  }
}
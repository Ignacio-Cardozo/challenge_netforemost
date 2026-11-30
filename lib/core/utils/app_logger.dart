import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Signature of the function that finally writes a log entry.
typedef LogSink = void Function(
  String message, {
  required String name,
  required int level,
  Object? error,
  StackTrace? stackTrace,
});

/// Minimal logger for technical diagnostics.
///
/// Enabled only in debug builds by default, so release builds never print
/// request details. Entries go to `dart:developer`, which shows them in the
/// IDE debug console and Flutter DevTools (Logging tab).
class AppLogger {
  /// Creates a logger that writes to [sink] when [enabled].
  const AppLogger({this.enabled = kDebugMode, this.sink = _developerSink});

  /// Severity used for informational entries (`dart:developer` INFO).
  static const int infoLevel = 800;

  /// Severity used for error entries (`dart:developer` SEVERE).
  static const int errorLevel = 1000;

  /// Whether entries are written at all.
  final bool enabled;

  /// Destination of the entries; replaceable in tests.
  final LogSink sink;

  /// Logs an informational [message] under the [name] category.
  void info(String message, {String name = 'app'}) {
    if (!enabled) return;
    sink(message, name: name, level: infoLevel);
  }

  /// Logs an error [message] with its optional [error] and [stackTrace]
  /// under the [name] category.
  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    String name = 'app',
  }) {
    if (!enabled) return;
    sink(
      message,
      name: name,
      level: errorLevel,
      error: error,
      stackTrace: stackTrace,
    );
  }

  static void _developerSink(
    String message, {
    required String name,
    required int level,
    Object? error,
    StackTrace? stackTrace,
  }) {
    developer.log(
      message,
      name: name,
      level: level,
      error: error,
      stackTrace: stackTrace,
    );
  }
}

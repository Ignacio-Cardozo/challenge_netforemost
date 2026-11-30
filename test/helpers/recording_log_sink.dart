/// A single entry captured by [RecordingLogSink].
typedef LogEntry = ({
  String message,
  String name,
  int level,
  Object? error,
  StackTrace? stackTrace,
});

/// In-memory `LogSink` that records every entry for assertions.
class RecordingLogSink {
  /// Entries written so far, oldest first.
  final List<LogEntry> entries = [];

  /// Records an entry; matches the `LogSink` signature.
  void call(
    String message, {
    required String name,
    required int level,
    Object? error,
    StackTrace? stackTrace,
  }) {
    entries.add((
      message: message,
      name: name,
      level: level,
      error: error,
      stackTrace: stackTrace,
    ));
  }
}

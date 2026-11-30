import 'package:challenge_netforemost/core/utils/app_logger.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/recording_log_sink.dart';

void main() {
  late RecordingLogSink sink;

  setUp(() => sink = RecordingLogSink());

  test('writes info entries with the INFO level and category', () {
    AppLogger(enabled: true, sink: sink.call).info('hello', name: 'http');

    expect(sink.entries.single.message, 'hello');
    expect(sink.entries.single.name, 'http');
    expect(sink.entries.single.level, AppLogger.infoLevel);
  });

  test('writes error entries with the error and stack trace', () {
    final error = StateError('boom');
    final stackTrace = StackTrace.current;

    AppLogger(
      enabled: true,
      sink: sink.call,
    ).error('failed', error: error, stackTrace: stackTrace);

    final entry = sink.entries.single;
    expect(entry.message, 'failed');
    expect(entry.level, AppLogger.errorLevel);
    expect(entry.error, error);
    expect(entry.stackTrace, stackTrace);
  });

  test('writes nothing when disabled', () {
    AppLogger(enabled: false, sink: sink.call)
      ..info('hidden')
      ..error('hidden');

    expect(sink.entries, isEmpty);
  });
}

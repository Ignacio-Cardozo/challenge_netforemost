import 'package:challenge_netforemost/core/network/debug_log_interceptor.dart';
import 'package:challenge_netforemost/core/network/dio_client.dart';
import 'package:challenge_netforemost/core/utils/app_logger.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/recording_log_sink.dart';

/// Records the options forwarded with [next] instead of resolving a
/// real request.
class _RecordingRequestHandler extends RequestInterceptorHandler {
  RequestOptions? forwarded;

  @override
  void next(RequestOptions requestOptions) => forwarded = requestOptions;
}

/// Records the response forwarded with [next].
class _RecordingResponseHandler extends ResponseInterceptorHandler {
  Response<dynamic>? forwarded;

  @override
  void next(Response<dynamic> response) => forwarded = response;
}

/// Records the error forwarded with [next].
class _RecordingErrorHandler extends ErrorInterceptorHandler {
  DioException? forwarded;

  @override
  void next(DioException error) => forwarded = error;
}

void main() {
  const secret = 'SECRET-KEY-123';

  late RecordingLogSink sink;
  late DebugLogInterceptor interceptor;

  setUp(() {
    sink = RecordingLogSink();
    interceptor = DebugLogInterceptor(
      logger: AppLogger(enabled: true, sink: sink.call),
    );
  });

  RequestOptions requestOptions() => RequestOptions(
    baseUrl: 'https://dataservice.accuweather.com',
    path: '/locations/v1/cities/search',
    queryParameters: {'q': 'Miami', 'apikey': secret},
  );

  group('redact', () {
    test('hides the API key value in URLs and free text', () {
      expect(
        DebugLogInterceptor.redact(
          '/search?q=Mi&apikey=$secret&details=true '
          '{"Reference":"/search?apikey=$secret"}',
        ),
        '/search?q=Mi&apikey=***&details=true '
        '{"Reference":"/search?apikey=***"}',
      );
    });

    test('leaves text without an API key untouched', () {
      expect(DebugLogInterceptor.redact('/search?q=Mi'), '/search?q=Mi');
    });
  });

  test('logs requests with the API key redacted', () {
    final handler = _RecordingRequestHandler();

    interceptor.onRequest(requestOptions(), handler);

    expect(handler.forwarded, isNotNull);

    final entry = sink.entries.single;
    expect(entry.level, AppLogger.infoLevel);
    expect(entry.name, DebugLogInterceptor.logName);
    expect(entry.message, startsWith('--> GET https://'));
    expect(entry.message, contains('apikey=***'));
    expect(entry.message, isNot(contains(secret)));
  });

  test('logs responses with status and redacted URL', () {
    final handler = _RecordingResponseHandler();

    interceptor.onResponse(
      Response<Object?>(requestOptions: requestOptions(), statusCode: 200),
      handler,
    );

    expect(handler.forwarded, isNotNull);
    expect(sink.entries.single.message, startsWith('<-- 200 GET'));
    expect(sink.entries.single.message, isNot(contains(secret)));
  });

  test('logs errors with status and body, redacting echoed keys', () {
    final options = requestOptions();
    final handler = _RecordingErrorHandler();

    interceptor.onError(
      DioException.badResponse(
        statusCode: 401,
        requestOptions: options,
        response: Response<Object?>(
          requestOptions: options,
          statusCode: 401,
          data: {
            'Code': 'Unauthorized',
            'Message': 'Api Authorization failed',
            'Reference': '/locations/v1/cities/search?q=Miami&apikey=$secret',
          },
        ),
      ),
      handler,
    );

    expect(handler.forwarded, isNotNull);
    final entry = sink.entries.single;
    expect(entry.level, AppLogger.errorLevel);
    expect(entry.message, startsWith('<-- 401 GET'));
    expect(entry.message, contains('Api Authorization failed'));
    expect(entry.message, isNot(contains(secret)));
  });

  group('DioClient', () {
    test('adds the interceptor when logging is enabled', () {
      final dio = Dio();
      DioClient(
        dio: dio,
        apiKey: secret,
        logger: AppLogger(enabled: true, sink: sink.call),
      );

      expect(dio.interceptors.whereType<DebugLogInterceptor>(), hasLength(1));
    });

    test('does not add the interceptor when logging is disabled', () {
      final dio = Dio();
      DioClient(
        dio: dio,
        apiKey: secret,
        logger: const AppLogger(enabled: false),
      );

      expect(dio.interceptors.whereType<DebugLogInterceptor>(), isEmpty);
    });
  });
}

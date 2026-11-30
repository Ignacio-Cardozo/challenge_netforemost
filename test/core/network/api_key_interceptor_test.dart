import 'package:challenge_netforemost/core/constants/api_constants.dart';
import 'package:challenge_netforemost/core/error/exceptions.dart';
import 'package:challenge_netforemost/core/network/api_key_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records what the interceptor forwards or rejects.
class _RecordingRequestHandler extends RequestInterceptorHandler {
  RequestOptions? forwarded;
  DioException? rejected;

  @override
  void next(RequestOptions requestOptions) => forwarded = requestOptions;

  @override
  void reject(
    DioException error, [
    bool callFollowingErrorInterceptor = false,
  ]) => rejected = error;
}

void main() {
  RequestOptions requestOptions() =>
      RequestOptions(path: '/locations/v1/cities/search');

  test('sends the key in the Authorization Bearer header', () {
    final handler = _RecordingRequestHandler();

    ApiKeyInterceptor(apiKey: ' zpka_test_key ')
        .onRequest(requestOptions(), handler);

    final options = handler.forwarded;
    expect(options, isNotNull);
    expect(
      options?.headers[ApiConstants.authorizationHeader],
      'Bearer zpka_test_key',
    );
    expect(options?.queryParameters, isNot(contains('apikey')));
  });

  test('rejects the request locally when no key is configured', () {
    final handler = _RecordingRequestHandler();

    ApiKeyInterceptor(apiKey: '  ').onRequest(requestOptions(), handler);

    expect(handler.forwarded, isNull);
    expect(handler.rejected?.error, isA<UnauthorizedException>());
  });
}

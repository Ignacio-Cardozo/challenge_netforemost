import 'dart:convert';
import 'dart:typed_data';

import 'package:challenge_netforemost/core/constants/api_constants.dart';
import 'package:challenge_netforemost/core/error/exceptions.dart';
import 'package:challenge_netforemost/core/network/dio_client.dart';
import 'package:challenge_netforemost/core/utils/app_logger.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// HTTP adapter that never touches the network: it records each request
/// and answers with the scripted [handler].
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody jsonBody(Object? body, {int statusCode = 200}) =>
    ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

void main() {
  const apiKey = 'zpka_test_key';
  const path = '/locations/v1/cities/search';

  late Dio dio;

  DioClient buildClient(_FakeAdapter adapter, {String key = apiKey}) {
    dio = Dio()..httpClientAdapter = adapter;
    return DioClient(
      dio: dio,
      apiKey: key,
      logger: const AppLogger(enabled: false),
    );
  }

  group('successful requests', () {
    test('returns the decoded JSON body', () async {
      final adapter = _FakeAdapter(
        (_) async => jsonBody([
          {'Key': '347936', 'LocalizedName': 'Miami'},
        ]),
      );

      final result = await buildClient(adapter).get(path);

      expect(result, [
        {'Key': '347936', 'LocalizedName': 'Miami'},
      ]);
    });

    test(
      'targets the AccuWeather base URL with the query parameters',
      () async {
        final adapter = _FakeAdapter((_) async => jsonBody(<Object?>[]));

        await buildClient(adapter).get(path, queryParameters: {'q': 'Miami'});

        final request = adapter.requests.single;
        expect(request.uri.origin, ApiConstants.baseUrl);
        expect(request.uri.path, path);
        expect(request.uri.queryParameters, {'q': 'Miami'});
      },
    );

    test('authenticates with a Bearer token, never in the URL', () async {
      final adapter = _FakeAdapter((_) async => jsonBody(<Object?>[]));

      await buildClient(adapter).get(path);

      final request = adapter.requests.single;
      expect(
        request.headers[ApiConstants.authorizationHeader],
        'Bearer $apiKey',
      );
      expect(
        request.uri.queryParameters,
        isNot(contains(ApiConstants.apiKeyQueryParam)),
      );
    });

    test('applies the configured timeouts', () async {
      final adapter = _FakeAdapter((_) async => jsonBody(<Object?>[]));

      await buildClient(adapter).get(path);

      expect(dio.options.connectTimeout, ApiConstants.connectTimeout);
      expect(dio.options.receiveTimeout, ApiConstants.receiveTimeout);
      expect(dio.options.sendTimeout, ApiConstants.sendTimeout);
    });
  });

  group('failures are thrown as typed AppExceptions', () {
    final byStatus = <int, Matcher>{
      400: isA<BadRequestException>(),
      401: isA<UnauthorizedException>(),
      403: isA<UnauthorizedException>(),
      404: isA<NotFoundException>(),
      500: isA<ServerException>(),
      503: isA<ServerException>(),
    };

    byStatus.forEach((statusCode, matcher) {
      test('HTTP $statusCode', () async {
        final adapter = _FakeAdapter(
          (_) async => jsonBody({
            'Code': 'Error',
            'Message': 'AccuWeather error',
          }, statusCode: statusCode),
        );

        await expectLater(
          buildClient(adapter).get(path),
          throwsA(
            allOf(
              matcher,
              isA<AppException>()
                  .having((e) => e.statusCode, 'statusCode', statusCode)
                  .having(
                    (e) => e.message,
                    'message',
                    contains('AccuWeather error'),
                  ),
            ),
          ),
        );
      });
    });

    test('connection timeout', () async {
      final adapter = _FakeAdapter(
        (options) => Future.error(
          DioException.connectionTimeout(
            timeout: ApiConstants.connectTimeout,
            requestOptions: options,
          ),
        ),
      );

      await expectLater(
        buildClient(adapter).get(path),
        throwsA(isA<RequestTimeoutException>()),
      );
    });

    test('no connectivity', () async {
      final adapter = _FakeAdapter(
        (options) => Future.error(
          DioException.connectionError(
            requestOptions: options,
            reason: 'Failed host lookup',
          ),
        ),
      );

      await expectLater(
        buildClient(adapter).get(path),
        throwsA(isA<NetworkException>()),
      );
    });

    test('malformed JSON body', () async {
      final adapter = _FakeAdapter(
        (_) async => ResponseBody.fromString(
          '{not valid json',
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        ),
      );

      await expectLater(
        buildClient(adapter).get(path),
        throwsA(isA<ParsingException>()),
      );
    });

    test('missing API key is rejected before any request is sent', () async {
      final adapter = _FakeAdapter((_) async => jsonBody(<Object?>[]));

      await expectLater(
        buildClient(adapter, key: '  ').get(path),
        throwsA(isA<UnauthorizedException>()),
      );
      expect(adapter.requests, isEmpty);
    });
  });
}

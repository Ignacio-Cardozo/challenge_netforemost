import 'package:challenge_netforemost/core/error/exceptions.dart';
import 'package:challenge_netforemost/core/network/dio_exception_mapper.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final options = RequestOptions(path: '/locations/v1/cities/search');

  DioException withType(DioExceptionType type, {Object? error}) =>
      DioException(requestOptions: options, type: type, error: error);

  DioException badResponse(int? statusCode, {Object? data}) =>
      DioException.badResponse(
        statusCode: statusCode ?? 0,
        requestOptions: options,
        response: Response<Object?>(
          requestOptions: options,
          statusCode: statusCode,
          data: data,
        ),
      );

  group('map — transport errors', () {
    for (final type in [
      DioExceptionType.connectionTimeout,
      DioExceptionType.sendTimeout,
      DioExceptionType.receiveTimeout,
      DioExceptionType.transformTimeout,
    ]) {
      test('maps ${type.name} to RequestTimeoutException', () {
        expect(
          DioExceptionMapper.map(withType(type)),
          isA<RequestTimeoutException>(),
        );
      });
    }

    test('maps connectionError to NetworkException', () {
      expect(
        DioExceptionMapper.map(withType(DioExceptionType.connectionError)),
        isA<NetworkException>(),
      );
    });

    test('maps badCertificate to NetworkException', () {
      final result = DioExceptionMapper.map(
        withType(DioExceptionType.badCertificate),
      );

      expect(result, isA<NetworkException>());
      expect(result.message, contains('certificate'));
    });

    test('maps cancel to UnexpectedException', () {
      final result = DioExceptionMapper.map(withType(DioExceptionType.cancel));

      expect(result, isA<UnexpectedException>());
      expect(result.message, contains('cancelled'));
    });

    test('returns an AppException attached by an interceptor unchanged', () {
      const attached = UnauthorizedException('API key not provided.');

      final result = DioExceptionMapper.map(
        withType(DioExceptionType.unknown, error: attached),
      );

      expect(result, same(attached));
    });

    test('maps decoding errors to ParsingException', () {
      expect(
        DioExceptionMapper.map(
          withType(
            DioExceptionType.unknown,
            error: const FormatException('Unexpected character'),
          ),
        ),
        isA<ParsingException>(),
      );
    });

    test('maps type errors to ParsingException', () {
      expect(
        DioExceptionMapper.map(
          withType(DioExceptionType.unknown, error: TypeError()),
        ),
        isA<ParsingException>(),
      );
    });

    test('maps any other unknown error to UnexpectedException', () {
      final result = DioExceptionMapper.map(
        withType(DioExceptionType.unknown, error: StateError('boom')),
      );

      expect(result, isA<UnexpectedException>());
      expect(result.message, contains('boom'));
    });

    test('uses a default message when the unknown error has no details', () {
      final result = DioExceptionMapper.map(withType(DioExceptionType.unknown));

      expect(result, isA<UnexpectedException>());
      expect(result.message, 'Unknown network error.');
    });
  });

  group('map — HTTP error responses', () {
    final expectations = <int, ({Type type, int? statusCode})>{
      400: (type: BadRequestException, statusCode: 400),
      401: (type: UnauthorizedException, statusCode: 401),
      403: (type: UnauthorizedException, statusCode: 403),
      404: (type: NotFoundException, statusCode: 404),
      500: (type: ServerException, statusCode: 500),
      503: (type: ServerException, statusCode: 503),
      418: (type: UnexpectedException, statusCode: 418),
    };

    expectations.forEach((code, expected) {
      test('maps HTTP $code to ${expected.type}', () {
        final result = DioExceptionMapper.map(badResponse(code));

        expect(result.runtimeType, expected.type);
        expect(result.statusCode, expected.statusCode);
      });
    });

    test('appends the AccuWeather "Message" to the technical message', () {
      final result = DioExceptionMapper.map(
        badResponse(
          401,
          data: {'Code': 'Unauthorized', 'Message': 'Api Authorization failed'},
        ),
      );

      expect(result.message, 'Invalid API key. Api Authorization failed');
    });

    test('also reads a lowercase "message" key', () {
      final result = DioExceptionMapper.map(
        badResponse(404, data: {'message': 'Location not found'}),
      );

      expect(result.message, 'Resource not found. Location not found');
    });

    for (final data in <Object?>[
      null,
      'plain text body',
      {'Message': '   '},
      {'Message': 42},
      ['unexpected'],
    ]) {
      test('ignores a missing or malformed error body: $data', () {
        final result = DioExceptionMapper.map(badResponse(500, data: data));

        expect(result, isA<ServerException>());
        expect(result.message, 'Server error.');
      });
    }
  });

  group('fromStatusCode', () {
    test('treats a null status code as unexpected', () {
      final result = DioExceptionMapper.fromStatusCode(null);

      expect(result, isA<UnexpectedException>());
      expect(result.statusCode, isNull);
    });

    test('covers the whole 5xx range', () {
      expect(DioExceptionMapper.fromStatusCode(599), isA<ServerException>());
      expect(
        DioExceptionMapper.fromStatusCode(600),
        isA<UnexpectedException>(),
      );
    });
  });
}

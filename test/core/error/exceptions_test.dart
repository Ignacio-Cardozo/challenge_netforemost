import 'package:challenge_netforemost/core/error/exceptions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('default status codes', () {
    final expectations = <AppException, int?>{
      const BadRequestException(): 400,
      const UnauthorizedException(): 401,
      const NotFoundException(): 404,
      const ServerException(): 500,
      const NetworkException(): null,
      const RequestTimeoutException(): null,
      const ParsingException(): null,
      const UnexpectedException(): null,
    };

    expectations.forEach((exception, statusCode) {
      test('${exception.runtimeType} -> $statusCode', () {
        expect(exception.statusCode, statusCode);
        expect(exception.message, isNotEmpty);
      });
    });
  });

  group('custom status codes', () {
    test('UnauthorizedException keeps 403', () {
      expect(const UnauthorizedException('Forbidden', 403).statusCode, 403);
    });

    test('ServerException keeps the 5xx code', () {
      expect(const ServerException('Quota exceeded', 503).statusCode, 503);
    });

    test('UnexpectedException keeps any code', () {
      expect(const UnexpectedException('Teapot', 418).statusCode, 418);
    });
  });

  group('toString', () {
    test('includes type, HTTP status and message', () {
      expect(
        const NotFoundException('Location not found.').toString(),
        'NotFoundException (HTTP 404): Location not found.',
      );
    });

    test('omits the status when there is none', () {
      expect(
        const NetworkException('Offline.').toString(),
        'NetworkException: Offline.',
      );
    });
  });

  test('every subtype is an Exception', () {
    const exceptions = <AppException>[
      NetworkException(),
      RequestTimeoutException(),
      BadRequestException(),
      UnauthorizedException(),
      NotFoundException(),
      ServerException(),
      ParsingException(),
      UnexpectedException(),
    ];

    expect(exceptions, everyElement(isA<Exception>()));
  });
}

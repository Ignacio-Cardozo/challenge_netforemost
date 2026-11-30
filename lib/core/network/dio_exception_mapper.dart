import 'package:challenge_netforemost/core/error/exceptions.dart';
import 'package:dio/dio.dart';

/// Translates [DioException]s into the app's typed [AppException]s.
///
/// This is the single place where HTTP client errors are interpreted, so
/// the rest of the app never depends on Dio types.
abstract final class DioExceptionMapper {
  /// Maps [exception] to the most specific [AppException] subtype.
  ///
  /// Timeouts become [RequestTimeoutException], connectivity problems become
  /// [NetworkException], and HTTP error responses are mapped by status code
  /// through [fromStatusCode]. If an interceptor already attached an
  /// [AppException] as the error, it is returned unchanged.
  static AppException map(DioException exception) {
    final error = exception.error;
    if (error is AppException) return error;

    switch (exception.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const RequestTimeoutException();
      case DioExceptionType.connectionError:
        return const NetworkException();
      case DioExceptionType.badCertificate:
        return const NetworkException('Untrusted server certificate.');
      case DioExceptionType.badResponse:
        return fromStatusCode(
          exception.response?.statusCode,
          serverMessage: _extractServerMessage(exception.response?.data),
        );
      case DioExceptionType.cancel:
        return const UnexpectedException('The request was cancelled.');
      case DioExceptionType.unknown:
        // Decoding errors surface as `unknown` with a Format/Type error.
        if (error is FormatException || error is TypeError) {
          return ParsingException(error.toString());
        }
        return UnexpectedException(
          exception.message ?? error?.toString() ?? 'Unknown network error.',
        );
    }
  }

  /// Maps an HTTP [statusCode] to the matching [AppException].
  ///
  /// [serverMessage] is the optional message returned by the API, kept for
  /// debugging. `null` or unhandled codes yield an [UnexpectedException].
  static AppException fromStatusCode(int? statusCode, {String? serverMessage}) {
    final detail = serverMessage == null ? '' : ' $serverMessage';
    return switch (statusCode) {
      400 => BadRequestException('Bad request.$detail'),
      401 => UnauthorizedException('Invalid API key.$detail'),
      403 => UnauthorizedException('API key not authorized.$detail', 403),
      404 => NotFoundException('Resource not found.$detail'),
      final int code when code >= 500 && code < 600 => ServerException(
        'Server error.$detail',
        code,
      ),
      _ => UnexpectedException('Unexpected HTTP status.$detail', statusCode),
    };
  }

  /// Reads AccuWeather's error body (`{"Code": ..., "Message": ...}`)
  /// defensively, returning `null` when it is absent or malformed.
  static String? _extractServerMessage(Object? data) {
    if (data is Map) {
      final message = data['Message'] ?? data['message'];
      if (message is String && message.trim().isNotEmpty) return message;
    }
    return null;
  }
}

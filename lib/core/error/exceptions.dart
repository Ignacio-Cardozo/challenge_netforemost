/// Base type for every exception thrown by the data layer.
///
/// Data sources throw [AppException] subtypes only, so repositories can map
/// them exhaustively to domain `Failure` objects and raw HTTP client errors
/// never leak to the presentation layer.
sealed class AppException implements Exception {
  /// Creates an exception with a technical [message] and optional
  /// HTTP [statusCode].
  const AppException(this.message, {this.statusCode});

  /// Technical description of the error, intended for logs and debugging.
  final String message;

  /// HTTP status code that caused the error, when one was received.
  final int? statusCode;

  @override
  String toString() {
    final code = statusCode == null ? '' : ' (HTTP $statusCode)';
    return '$runtimeType$code: $message';
  }
}

/// Thrown when the device cannot reach the API (no internet, DNS failure,
/// refused connection or invalid certificate).
final class NetworkException extends AppException {
  /// Creates a [NetworkException] with an optional [message].
  const NetworkException([super.message = 'Unable to reach the server.']);
}

/// Thrown when connecting to, sending to or receiving from the API takes
/// longer than the configured timeouts.
final class RequestTimeoutException extends AppException {
  /// Creates a [RequestTimeoutException] with an optional [message].
  const RequestTimeoutException([super.message = 'The request timed out.']);
}

/// Thrown when the API answers `400 Bad Request`, usually because of
/// malformed or missing query parameters.
final class BadRequestException extends AppException {
  /// Creates a [BadRequestException] with an optional [message].
  const BadRequestException([super.message = 'Bad request.'])
    : super(statusCode: 400);
}

/// Thrown when the API key is missing, invalid or lacks permissions
/// (`401 Unauthorized` / `403 Forbidden`).
final class UnauthorizedException extends AppException {
  /// Creates an [UnauthorizedException] with an optional [message] and
  /// [statusCode] (defaults to `401`).
  const UnauthorizedException([
    super.message = 'Invalid or missing API key.',
    int statusCode = 401,
  ]) : super(statusCode: statusCode);
}

/// Thrown when the requested resource or location does not exist
/// (`404 Not Found`).
final class NotFoundException extends AppException {
  /// Creates a [NotFoundException] with an optional [message].
  const NotFoundException([super.message = 'Resource not found.'])
    : super(statusCode: 404);
}

/// Thrown when the API fails on its side (any `5xx` status code).
///
/// AccuWeather also answers `503` when the daily request quota is exceeded.
final class ServerException extends AppException {
  /// Creates a [ServerException] with an optional [message] and
  /// [statusCode] (defaults to `500`).
  const ServerException([
    super.message = 'Internal server error.',
    int statusCode = 500,
  ]) : super(statusCode: statusCode);
}

/// Thrown when a response body cannot be decoded or does not have the
/// expected shape.
final class ParsingException extends AppException {
  /// Creates a [ParsingException] with an optional [message].
  const ParsingException([super.message = 'Unexpected response format.']);
}

/// Thrown for any error not covered by a more specific [AppException],
/// including unhandled status codes and cancelled requests.
final class UnexpectedException extends AppException {
  /// Creates an [UnexpectedException] with an optional [message] and
  /// [statusCode].
  const UnexpectedException([
    super.message = 'An unexpected error occurred.',
    int? statusCode,
  ]) : super(statusCode: statusCode);
}

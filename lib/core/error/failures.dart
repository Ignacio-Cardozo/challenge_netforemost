import 'package:equatable/equatable.dart';

/// Base type for every error surfaced to the domain and presentation layers.
///
/// Each subtype carries a user-friendly [message] that the UI can display
/// as-is. Being `sealed`, BLoCs and widgets can `switch` over failures
/// exhaustively to pick icons or retry actions.
sealed class Failure extends Equatable {
  /// Creates a failure with a user-facing [message].
  const Failure(this.message);

  /// Human-readable explanation of what went wrong, safe to show in the UI.
  final String message;

  @override
  List<Object?> get props => [message];
}

/// The device has no connectivity or the server could not be reached.
final class NetworkFailure extends Failure {
  /// Creates a [NetworkFailure] with an optional custom [message].
  const NetworkFailure([
    super.message =
        'No internet connection. Please check your network and try again.',
  ]);
}

/// The server took too long to respond.
final class TimeoutFailure extends Failure {
  /// Creates a [TimeoutFailure] with an optional custom [message].
  const TimeoutFailure([
    super.message = 'The server is taking too long to respond. Please retry.',
  ]);
}

/// The request was rejected as malformed (`400`).
final class BadRequestFailure extends Failure {
  /// Creates a [BadRequestFailure] with an optional custom [message].
  const BadRequestFailure([
    super.message =
        'The request could not be processed. Please check your search.',
  ]);
}

/// The API key is missing, invalid or not authorized (`401` / `403`).
final class InvalidApiKeyFailure extends Failure {
  /// Creates an [InvalidApiKeyFailure] with an optional custom [message].
  const InvalidApiKeyFailure([
    super.message =
        'Invalid or missing AccuWeather API key. '
        'Please verify your configuration.',
  ]);
}

/// The requested location does not exist (`404`).
final class LocationNotFoundFailure extends Failure {
  /// Creates a [LocationNotFoundFailure] with an optional custom [message].
  const LocationNotFoundFailure([
    super.message = 'We could not find that location. Try another search.',
  ]);
}

/// The weather service failed or is temporarily unavailable (`5xx`).
final class ServerFailure extends Failure {
  /// Creates a [ServerFailure] with an optional custom [message].
  const ServerFailure([
    super.message =
        'The weather service is unavailable right now. Please try later.',
  ]);
}

/// The response arrived but its data could not be interpreted.
final class ParsingFailure extends Failure {
  /// Creates a [ParsingFailure] with an optional custom [message].
  const ParsingFailure([
    super.message = 'We received unexpected weather data. Please try again.',
  ]);
}

/// Any other error not covered by a more specific [Failure].
final class UnexpectedFailure extends Failure {
  /// Creates an [UnexpectedFailure] with an optional custom [message].
  const UnexpectedFailure([
    super.message = 'Something went wrong. Please try again.',
  ]);
}

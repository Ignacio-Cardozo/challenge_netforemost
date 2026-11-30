import 'package:challenge_netforemost/core/error/exceptions.dart';
import 'package:challenge_netforemost/core/error/failures.dart';
import 'package:challenge_netforemost/core/utils/app_logger.dart';
import 'package:challenge_netforemost/core/utils/result.dart';
import 'package:challenge_netforemost/features/weather/data/datasources/weather_remote_datasource.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/current_weather_entity.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/daily_forecast_entity.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/location_entity.dart';
import 'package:challenge_netforemost/features/weather/domain/repositories/weather_repository.dart';

/// [WeatherRepository] backed by a [WeatherRemoteDataSource].
///
/// Converts DTOs into domain entities and every thrown [AppException] into
/// the matching [Failure], so callers never deal with exceptions.
///
/// The user-facing [Failure] drops technical details, so each error is
/// first logged (debug builds only) with its type, HTTP status, server
/// message and stack trace.
class WeatherRepositoryImpl implements WeatherRepository {
  /// Creates a repository that reads from [remoteDataSource] and reports
  /// errors to [logger].
  const WeatherRepositoryImpl({
    required this._remoteDataSource,
    this._logger = const AppLogger(),
  });

  final WeatherRemoteDataSource _remoteDataSource;
  final AppLogger _logger;

  /// Category name used for this repository's log entries.
  static const String logName = 'WeatherRepository';

  @override
  Future<Result<List<LocationEntity>>> searchLocations(String query) {
    final trimmed = query.trim();
    // Avoid spending API quota on an empty search.
    if (trimmed.isEmpty) return Future.value(const Success([]));

    return _guard('searchLocations("$trimmed")', () async {
      final models = await _remoteDataSource.searchLocations(trimmed);
      return models.map((model) => model.toEntity()).toList(growable: false);
    });
  }

  @override
  Future<Result<CurrentWeatherEntity>> getCurrentConditions(
    String locationKey,
  ) => _guard('getCurrentConditions($locationKey)', () async {
    final model = await _remoteDataSource.getCurrentConditions(locationKey);
    return model.toEntity();
  });

  @override
  Future<Result<List<DailyForecastEntity>>> getDailyForecast(
    String locationKey,
  ) => _guard('getDailyForecast($locationKey)', () async {
    final models = await _remoteDataSource.getDailyForecast(locationKey);
    return models.map((model) => model.toEntity()).toList(growable: false);
  });

  /// Runs [request] and wraps its outcome in a [Result], logging any
  /// error under the [operation] description.
  Future<Result<T>> _guard<T>(
    String operation,
    Future<T> Function() request,
  ) async {
    try {
      return Success(await request());
    } on AppException catch (exception, stackTrace) {
      _logger.error(
        '$operation failed: $exception',
        error: exception,
        stackTrace: stackTrace,
        name: logName,
      );
      return Failed(mapExceptionToFailure(exception));
    } catch (error, stackTrace) {
      // Last-resort safety net: nothing may escape the repository.
      _logger.error(
        '$operation failed with an unexpected error: $error',
        error: error,
        stackTrace: stackTrace,
        name: logName,
      );
      return Failed<T>(const UnexpectedFailure());
    }
  }

  /// Maps a data-layer [exception] to its user-facing domain [Failure].
  static Failure mapExceptionToFailure(AppException exception) =>
      switch (exception) {
        NetworkException() => const NetworkFailure(),
        RequestTimeoutException() => const TimeoutFailure(),
        BadRequestException() => const BadRequestFailure(),
        UnauthorizedException() => const InvalidApiKeyFailure(),
        NotFoundException() => const LocationNotFoundFailure(),
        ServerException() => const ServerFailure(),
        ParsingException() => const ParsingFailure(),
        UnexpectedException() => const UnexpectedFailure(),
      };
}

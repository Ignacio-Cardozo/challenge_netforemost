import 'package:challenge_netforemost/core/utils/result.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/current_weather_entity.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/daily_forecast_entity.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/location_entity.dart';

/// Contract for retrieving weather data, independent of its source.
///
/// Implementations never throw: every error is returned as a [Failed]
/// result carrying a typed `Failure`.
abstract interface class WeatherRepository {
  /// Searches cities matching [query].
  ///
  /// Returns an empty list for a blank [query] or when nothing matches.
  Future<Result<List<LocationEntity>>> searchLocations(String query);

  /// Fetches the current conditions for the location with [locationKey].
  Future<Result<CurrentWeatherEntity>> getCurrentConditions(String locationKey);

  /// Fetches the 5-day daily forecast for the location with [locationKey],
  /// ordered as returned by the API (today first).
  Future<Result<List<DailyForecastEntity>>> getDailyForecast(
    String locationKey,
  );
}

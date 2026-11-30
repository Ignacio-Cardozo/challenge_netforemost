import 'package:challenge_netforemost/features/weather/domain/entities/current_weather_entity.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/daily_forecast_entity.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/location_entity.dart';

/// Shared, deterministic domain data for widget tests.
abstract final class WeatherTestData {
  /// Miami, Florida.
  static const miami = LocationEntity(
    key: '347936',
    name: 'Miami',
    country: 'United States',
    administrativeArea: 'Florida',
  );

  /// Minnesota (state-level location).
  static const minnesota = LocationEntity(
    key: '2-1',
    name: 'Minnesota',
    country: 'United States',
    administrativeArea: 'Minnesota',
  );

  /// Sunny conditions observed at 11:00 local time.
  static final sunny = CurrentWeatherEntity(
    weatherText: 'Sunny',
    weatherIcon: 1,
    isDayTime: true,
    hasPrecipitation: false,
    observationTime: DateTime(2026, 11, 30, 11),
    temperatureCelsius: 29.4,
    realFeelTemperatureCelsius: 33,
    relativeHumidity: 70,
    windSpeedKmh: 14.8,
  );

  /// Five forecast days starting on Nov 30, 2026.
  static final forecast = List<DailyForecastEntity>.generate(
    5,
    (index) => DailyForecastEntity(
      date: DateTime(2026, 11, 30 + index),
      minTemperatureCelsius: 20.0 + index,
      maxTemperatureCelsius: 28.0 + index,
      dayIcon: 1,
      dayPhrase: 'Sunny',
      nightIcon: 33,
      nightPhrase: 'Clear',
    ),
  );
}

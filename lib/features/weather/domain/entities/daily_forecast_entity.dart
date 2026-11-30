import 'package:equatable/equatable.dart';

/// Forecast for a single day of the 5-day daily forecast.
///
/// Temperatures are nullable because AccuWeather may omit them; the UI
/// should show a placeholder instead of a misleading default value.
class DailyForecastEntity extends Equatable {
  /// Creates the forecast for one day.
  const DailyForecastEntity({
    required this.dayIcon,
    required this.dayPhrase,
    required this.nightIcon,
    required this.nightPhrase,
    this.date,
    this.minTemperatureCelsius,
    this.maxTemperatureCelsius,
  });

  /// Local calendar date of the forecast, if provided.
  final DateTime? date;

  /// Minimum temperature of the day in degrees Celsius.
  final double? minTemperatureCelsius;

  /// Maximum temperature of the day in degrees Celsius.
  final double? maxTemperatureCelsius;

  /// AccuWeather icon number for the daytime (1–44); `0` when unknown.
  final int dayIcon;

  /// Short description of the daytime conditions.
  final String dayPhrase;

  /// AccuWeather icon number for the nighttime (1–44); `0` when unknown.
  final int nightIcon;

  /// Short description of the nighttime conditions.
  final String nightPhrase;

  @override
  List<Object?> get props => [
    date,
    minTemperatureCelsius,
    maxTemperatureCelsius,
    dayIcon,
    dayPhrase,
    nightIcon,
    nightPhrase,
  ];
}

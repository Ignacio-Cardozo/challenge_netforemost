import 'package:equatable/equatable.dart';

/// Current weather conditions observed at a location.
///
/// Measurements are nullable because AccuWeather may omit them; the UI
/// should show a placeholder instead of a misleading default value.
class CurrentWeatherEntity extends Equatable {
  /// Creates a snapshot of the current conditions.
  const CurrentWeatherEntity({
    required this.weatherText,
    required this.weatherIcon,
    required this.isDayTime,
    required this.hasPrecipitation,
    this.observationTime,
    this.temperatureCelsius,
    this.realFeelTemperatureCelsius,
    this.relativeHumidity,
    this.windSpeedKmh,
  });

  /// Short description of the conditions (e.g. `Partly sunny`).
  final String weatherText;

  /// AccuWeather icon number (1–44); `0` when unknown.
  final int weatherIcon;

  /// Whether it is daytime at the location.
  final bool isDayTime;

  /// Whether precipitation is currently falling.
  final bool hasPrecipitation;

  /// Local wall-clock time of the observation, if provided.
  final DateTime? observationTime;

  /// Air temperature in degrees Celsius.
  final double? temperatureCelsius;

  /// AccuWeather RealFeel® temperature in degrees Celsius.
  final double? realFeelTemperatureCelsius;

  /// Relative humidity percentage (0–100).
  final int? relativeHumidity;

  /// Wind speed in kilometers per hour.
  final double? windSpeedKmh;

  @override
  List<Object?> get props => [
    weatherText,
    weatherIcon,
    isDayTime,
    hasPrecipitation,
    observationTime,
    temperatureCelsius,
    realFeelTemperatureCelsius,
    relativeHumidity,
    windSpeedKmh,
  ];
}

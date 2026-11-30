import 'package:challenge_netforemost/core/utils/json_parsing.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/current_weather_entity.dart';

/// DTO for an item of the AccuWeather current conditions response
/// (`/currentconditions/v1/{locationKey}`).
class CurrentWeatherModel extends CurrentWeatherEntity {
  /// Creates a current conditions DTO with the given fields.
  const CurrentWeatherModel({
    required super.weatherText,
    required super.weatherIcon,
    required super.isDayTime,
    required super.hasPrecipitation,
    super.observationTime,
    super.temperatureCelsius,
    super.realFeelTemperatureCelsius,
    super.relativeHumidity,
    super.windSpeedKmh,
  });

  /// Parses current conditions from a decoded AccuWeather [json] object.
  ///
  /// Nested measurements (`Temperature.Metric.Value`, etc.) are read
  /// defensively: any missing level yields `null`. Text fields fall back to
  /// an empty string, the icon to `0` and flags to `false`.
  factory CurrentWeatherModel.fromJson(Map<String, Object?> json) {
    return CurrentWeatherModel(
      weatherText: JsonParsing.asString(json['WeatherText']),
      weatherIcon: JsonParsing.asInt(json['WeatherIcon']) ?? 0,
      isDayTime: JsonParsing.asBool(json['IsDayTime']),
      hasPrecipitation: JsonParsing.asBool(json['HasPrecipitation']),
      observationTime: JsonParsing.asLocalDateTime(
        json['LocalObservationDateTime'],
      ),
      temperatureCelsius: _metricValue(json['Temperature']),
      realFeelTemperatureCelsius: _metricValue(json['RealFeelTemperature']),
      relativeHumidity: JsonParsing.asInt(json['RelativeHumidity']),
      windSpeedKmh: _metricValue(JsonParsing.asMap(json['Wind'])?['Speed']),
    );
  }

  /// Converts this DTO into a plain domain [CurrentWeatherEntity].
  CurrentWeatherEntity toEntity() => CurrentWeatherEntity(
    weatherText: weatherText,
    weatherIcon: weatherIcon,
    isDayTime: isDayTime,
    hasPrecipitation: hasPrecipitation,
    observationTime: observationTime,
    temperatureCelsius: temperatureCelsius,
    realFeelTemperatureCelsius: realFeelTemperatureCelsius,
    relativeHumidity: relativeHumidity,
    windSpeedKmh: windSpeedKmh,
  );

  /// Reads `{ "Metric": { "Value": n } }` from [measurement].
  static double? _metricValue(Object? measurement) {
    final metric = JsonParsing.asMap(JsonParsing.asMap(measurement)?['Metric']);
    return JsonParsing.asDouble(metric?['Value']);
  }
}

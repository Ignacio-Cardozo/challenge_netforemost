import 'package:challenge_netforemost/core/utils/json_parsing.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/daily_forecast_entity.dart';

/// DTO for an item of the `DailyForecasts` array returned by the
/// AccuWeather 5-day forecast (`/forecasts/v1/daily/5day/{locationKey}`).
class DailyForecastModel extends DailyForecastEntity {
  /// Creates a daily forecast DTO with the given fields.
  const DailyForecastModel({
    required super.dayIcon,
    required super.dayPhrase,
    required super.nightIcon,
    required super.nightPhrase,
    super.date,
    super.minTemperatureCelsius,
    super.maxTemperatureCelsius,
  });

  /// Parses one day of forecast from a decoded AccuWeather [json] object.
  ///
  /// Expects metric units (`metric=true`). Missing temperatures yield
  /// `null`, missing icons `0` and missing phrases an empty string.
  factory DailyForecastModel.fromJson(Map<String, Object?> json) {
    final temperature = JsonParsing.asMap(json['Temperature']);
    final day = JsonParsing.asMap(json['Day']);
    final night = JsonParsing.asMap(json['Night']);
    final dateTime = JsonParsing.asLocalDateTime(json['Date']);

    return DailyForecastModel(
      // Keep only the calendar date: the API reports 07:00 local time.
      date: dateTime == null
          ? null
          : DateTime(dateTime.year, dateTime.month, dateTime.day),
      minTemperatureCelsius: _value(temperature?['Minimum']),
      maxTemperatureCelsius: _value(temperature?['Maximum']),
      dayIcon: JsonParsing.asInt(day?['Icon']) ?? 0,
      dayPhrase: JsonParsing.asString(day?['IconPhrase']),
      nightIcon: JsonParsing.asInt(night?['Icon']) ?? 0,
      nightPhrase: JsonParsing.asString(night?['IconPhrase']),
    );
  }

  /// Converts this DTO into a plain domain [DailyForecastEntity].
  DailyForecastEntity toEntity() => DailyForecastEntity(
    date: date,
    minTemperatureCelsius: minTemperatureCelsius,
    maxTemperatureCelsius: maxTemperatureCelsius,
    dayIcon: dayIcon,
    dayPhrase: dayPhrase,
    nightIcon: nightIcon,
    nightPhrase: nightPhrase,
  );

  /// Reads `{ "Value": n }` from [measurement].
  static double? _value(Object? measurement) =>
      JsonParsing.asDouble(JsonParsing.asMap(measurement)?['Value']);
}

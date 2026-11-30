import 'package:challenge_netforemost/features/weather/data/models/current_weather_model.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/current_weather_entity.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../fixtures/fixture_reader.dart';

void main() {
  group('CurrentWeatherModel.fromJson', () {
    test('parses a complete AccuWeather observation', () {
      final json = fixtureList('current_conditions.json').first;

      final model = CurrentWeatherModel.fromJson(json as Map<String, Object?>);

      expect(model.weatherText, 'Partly sunny');
      expect(model.weatherIcon, 3);
      expect(model.isDayTime, isTrue);
      expect(model.hasPrecipitation, isFalse);
      expect(model.temperatureCelsius, 17.8);
      expect(model.realFeelTemperatureCelsius, 19.2);
      expect(model.relativeHumidity, 72);
      expect(model.windSpeedKmh, 9.3);
      // Keeps the location's wall-clock time instead of converting to UTC.
      expect(model.observationTime, DateTime(2026, 11, 30, 9, 15));
    });

    test('toEntity returns a plain domain entity with the same values', () {
      final json = fixtureList('current_conditions.json').first;
      final model = CurrentWeatherModel.fromJson(json as Map<String, Object?>);

      final entity = model.toEntity();

      expect(entity.runtimeType, CurrentWeatherEntity);
      expect(entity.props, model.props);
    });

    test('returns safe defaults for an empty payload', () {
      final model = CurrentWeatherModel.fromJson(const {});

      expect(model.weatherText, isEmpty);
      expect(model.weatherIcon, 0);
      expect(model.isDayTime, isFalse);
      expect(model.hasPrecipitation, isFalse);
      expect(model.observationTime, isNull);
      expect(model.temperatureCelsius, isNull);
      expect(model.realFeelTemperatureCelsius, isNull);
      expect(model.relativeHumidity, isNull);
      expect(model.windSpeedKmh, isNull);
    });

    test('tolerates null nested objects and partial measurements', () {
      final model = CurrentWeatherModel.fromJson(const {
        'WeatherText': null,
        'WeatherIcon': '7',
        'IsDayTime': 'yes',
        'LocalObservationDateTime': 'not-a-date',
        'Temperature': {'Metric': null},
        'RealFeelTemperature': {
          'Metric': {'Value': 'abc'},
        },
        'RelativeHumidity': 55.6,
        'Wind': {'Speed': null},
      });

      expect(model.weatherText, isEmpty);
      expect(model.weatherIcon, 7);
      expect(model.isDayTime, isFalse);
      expect(model.observationTime, isNull);
      expect(model.temperatureCelsius, isNull);
      expect(model.realFeelTemperatureCelsius, isNull);
      expect(model.relativeHumidity, 55);
      expect(model.windSpeedKmh, isNull);
    });

    test('accepts integer temperatures', () {
      final model = CurrentWeatherModel.fromJson(const {
        'Temperature': {
          'Metric': {'Value': 20},
        },
      });

      expect(model.temperatureCelsius, 20.0);
    });
  });
}

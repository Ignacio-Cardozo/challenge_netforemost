import 'package:challenge_netforemost/features/weather/data/models/daily_forecast_model.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/daily_forecast_entity.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../fixtures/fixture_reader.dart';

void main() {
  List<Object?> dailyForecasts() =>
      fixtureMap('daily_forecast.json')['DailyForecasts'] as List<Object?>;

  group('DailyForecastModel.fromJson', () {
    test('parses a complete AccuWeather daily forecast', () {
      final json = dailyForecasts().first as Map<String, Object?>;

      final model = DailyForecastModel.fromJson(json);

      expect(model.date, DateTime(2026, 11, 30));
      expect(model.minTemperatureCelsius, 9.4);
      expect(model.maxTemperatureCelsius, 19.6);
      expect(model.dayIcon, 12);
      expect(model.dayPhrase, 'Showers');
      expect(model.nightIcon, 38);
      expect(model.nightPhrase, 'Mostly cloudy');
    });

    test('parses every day of the 5-day fixture', () {
      final models = dailyForecasts()
          .cast<Map<String, Object?>>()
          .map(DailyForecastModel.fromJson)
          .toList();

      expect(models, hasLength(5));
      expect(models.last.date, DateTime(2026, 12, 4));
      expect(models[3].minTemperatureCelsius, 10.0);
    });

    test('keeps the local calendar date for positive UTC offsets', () {
      final model = DailyForecastModel.fromJson(const {
        'Date': '2026-11-30T07:00:00+09:00',
      });

      expect(model.date, DateTime(2026, 11, 30));
    });

    test('toEntity returns a plain domain entity with the same values', () {
      final model = DailyForecastModel.fromJson(
        dailyForecasts().first as Map<String, Object?>,
      );

      final entity = model.toEntity();

      expect(entity.runtimeType, DailyForecastEntity);
      expect(entity.props, model.props);
    });

    test('returns safe defaults for an empty payload', () {
      final model = DailyForecastModel.fromJson(const {});

      expect(model.date, isNull);
      expect(model.minTemperatureCelsius, isNull);
      expect(model.maxTemperatureCelsius, isNull);
      expect(model.dayIcon, 0);
      expect(model.dayPhrase, isEmpty);
      expect(model.nightIcon, 0);
      expect(model.nightPhrase, isEmpty);
    });

    test('tolerates null nested objects and wrong types', () {
      final model = DailyForecastModel.fromJson(const {
        'Date': 42,
        'Temperature': {
          'Minimum': null,
          'Maximum': {'Value': '25.5'},
        },
        'Day': null,
        'Night': ['unexpected'],
      });

      expect(model.date, isNull);
      expect(model.minTemperatureCelsius, isNull);
      expect(model.maxTemperatureCelsius, 25.5);
      expect(model.dayIcon, 0);
      expect(model.nightPhrase, isEmpty);
    });
  });
}

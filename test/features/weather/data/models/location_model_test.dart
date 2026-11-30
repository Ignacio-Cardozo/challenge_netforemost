import 'package:challenge_netforemost/features/weather/data/models/location_model.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/location_entity.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../fixtures/fixture_reader.dart';

void main() {
  group('LocationModel.fromJson', () {
    test('parses a complete AccuWeather location', () {
      final json = fixtureList('location_search.json').first;

      final model = LocationModel.fromJson(json as Map<String, Object?>);

      expect(model.key, '107487');
      expect(model.name, 'Bogotá');
      expect(model.country, 'Colombia');
      expect(model.administrativeArea, 'Bogotá D.C.');
      expect(model.isValid, isTrue);
      expect(model.displayName, 'Bogotá, Bogotá D.C., Colombia');
    });

    test('toEntity returns an equal plain domain entity', () {
      final json = fixtureList('location_search.json').first;

      final entity = LocationModel.fromJson(json as Map<String, Object?>)
          .toEntity();

      expect(entity.runtimeType, LocationEntity);
      expect(
        entity,
        const LocationEntity(
          key: '107487',
          name: 'Bogotá',
          country: 'Colombia',
          administrativeArea: 'Bogotá D.C.',
        ),
      );
    });

    test('returns safe defaults for an empty payload', () {
      final model = LocationModel.fromJson(const {});

      expect(model.key, isEmpty);
      expect(model.name, isEmpty);
      expect(model.country, isEmpty);
      expect(model.administrativeArea, isEmpty);
      expect(model.isValid, isFalse);
      expect(model.displayName, isEmpty);
    });

    test('tolerates null nested objects and wrong types', () {
      final model = LocationModel.fromJson(const {
        'Key': 12345,
        'LocalizedName': null,
        'EnglishName': 'Lima',
        'Country': null,
        'AdministrativeArea': 'not-a-map',
      });

      expect(model.key, isEmpty);
      expect(model.name, 'Lima');
      expect(model.country, isEmpty);
      expect(model.administrativeArea, isEmpty);
    });

    test('falls back to EnglishName when LocalizedName is blank', () {
      final model = LocationModel.fromJson(const {
        'Key': '1',
        'LocalizedName': '  ',
        'EnglishName': 'Quito',
        'Country': {'LocalizedName': '', 'EnglishName': 'Ecuador'},
      });

      expect(model.name, 'Quito');
      expect(model.country, 'Ecuador');
      expect(model.displayName, 'Quito, Ecuador');
    });
  });
}

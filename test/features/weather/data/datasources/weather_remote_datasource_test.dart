import 'package:challenge_netforemost/core/constants/api_constants.dart';
import 'package:challenge_netforemost/core/error/exceptions.dart';
import 'package:challenge_netforemost/core/network/dio_client.dart';
import 'package:challenge_netforemost/features/weather/data/datasources/weather_remote_datasource.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fixtures/fixture_reader.dart';

class MockDioClient extends Mock implements DioClient {}

void main() {
  late MockDioClient client;
  late WeatherRemoteDataSourceImpl dataSource;

  const locationKey = '107487';

  setUp(() {
    client = MockDioClient();
    dataSource = WeatherRemoteDataSourceImpl(client);
  });

  void stubGet(String path, Map<String, Object?> query, Object? response) {
    when(() => client.get(path, queryParameters: query))
        .thenAnswer((_) async => response);
  }

  group('searchLocations', () {
    const query = {ApiConstants.searchQueryParam: 'Bogota'};

    test('calls the search endpoint and drops entries without key', () async {
      stubGet(
        ApiConstants.locationSearchPath,
        query,
        fixtureList('location_search.json'),
      );

      final result = await dataSource.searchLocations('Bogota');

      expect(result.map((location) => location.key), ['107487', '2626576']);
      verify(
        () =>
            client.get(ApiConstants.locationSearchPath, queryParameters: query),
      ).called(1);
    });

    test('returns an empty list when the API finds nothing', () async {
      stubGet(ApiConstants.locationSearchPath, query, <Object?>[]);

      expect(await dataSource.searchLocations('Bogota'), isEmpty);
    });

    test('throws ParsingException when the body is not a list', () {
      stubGet(ApiConstants.locationSearchPath, query, {'unexpected': true});

      expect(
        () => dataSource.searchLocations('Bogota'),
        throwsA(isA<ParsingException>()),
      );
    });

    test('propagates typed exceptions from the client', () {
      when(
        () =>
            client.get(ApiConstants.locationSearchPath, queryParameters: query),
      ).thenThrow(const UnauthorizedException());

      expect(
        () => dataSource.searchLocations('Bogota'),
        throwsA(isA<UnauthorizedException>()),
      );
    });
  });

  group('getCurrentConditions', () {
    final path = ApiConstants.currentConditions(locationKey);
    const query = {ApiConstants.detailsQueryParam: true};

    test('requests details and parses the first observation', () async {
      stubGet(path, query, fixtureList('current_conditions.json'));

      final result = await dataSource.getCurrentConditions(locationKey);

      expect(result.weatherText, 'Partly sunny');
      expect(result.temperatureCelsius, 17.8);
    });

    test('throws NotFoundException when the list is empty', () {
      stubGet(path, query, <Object?>[]);

      expect(
        () => dataSource.getCurrentConditions(locationKey),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('throws ParsingException when the body is null', () {
      stubGet(path, query, null);

      expect(
        () => dataSource.getCurrentConditions(locationKey),
        throwsA(isA<ParsingException>()),
      );
    });
  });

  group('getDailyForecast', () {
    final path = ApiConstants.dailyForecast5Day(locationKey);
    const query = {ApiConstants.metricQueryParam: true};

    test('requests metric units and parses every day', () async {
      stubGet(path, query, fixtureMap('daily_forecast.json'));

      final result = await dataSource.getDailyForecast(locationKey);

      expect(result, hasLength(5));
      expect(result.first.maxTemperatureCelsius, 19.6);
    });

    test('returns an empty list when DailyForecasts is missing', () async {
      stubGet(path, query, {'Headline': null});

      expect(await dataSource.getDailyForecast(locationKey), isEmpty);
    });

    test('throws ParsingException when the body is not an object', () {
      stubGet(path, query, <Object?>[]);

      expect(
        () => dataSource.getDailyForecast(locationKey),
        throwsA(isA<ParsingException>()),
      );
    });
  });
}

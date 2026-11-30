import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:challenge_netforemost/core/error/failures.dart';
import 'package:challenge_netforemost/core/utils/result.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/current_weather_entity.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/daily_forecast_entity.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/location_entity.dart';
import 'package:challenge_netforemost/features/weather/domain/repositories/weather_repository.dart';
import 'package:challenge_netforemost/features/weather/presentation/bloc/weather_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockWeatherRepository extends Mock implements WeatherRepository {}

void main() {
  late MockWeatherRepository repository;

  const bogota = LocationEntity(
    key: '107487',
    name: 'Bogotá',
    country: 'Colombia',
    administrativeArea: 'Bogotá D.C.',
  );
  const medellin = LocationEntity(
    key: '107060',
    name: 'Medellín',
    country: 'Colombia',
    administrativeArea: 'Antioquia',
  );
  const currentWeather = CurrentWeatherEntity(
    weatherText: 'Partly sunny',
    weatherIcon: 3,
    isDayTime: true,
    hasPrecipitation: false,
    temperatureCelsius: 17.8,
  );
  final forecast = List.generate(
    5,
    (index) => DailyForecastEntity(
      date: DateTime(2026, 11, 30 + index),
      minTemperatureCelsius: 9,
      maxTemperatureCelsius: 20,
      dayIcon: 2,
      dayPhrase: 'Mostly sunny',
      nightIcon: 34,
      nightPhrase: 'Mostly clear',
    ),
  );

  setUp(() {
    repository = MockWeatherRepository();
  });

  WeatherBloc buildBloc() => WeatherBloc(repository: repository);

  void stubSearch(String query, Result<List<LocationEntity>> result) {
    when(() => repository.searchLocations(query))
        .thenAnswer((_) async => result);
  }

  void stubWeather({
    Result<CurrentWeatherEntity> current = const Success(currentWeather),
    Result<List<DailyForecastEntity>>? daily,
  }) {
    when(() => repository.getCurrentConditions(any()))
        .thenAnswer((_) async => current);
    when(() => repository.getDailyForecast(any()))
        .thenAnswer((_) async => daily ?? Success(forecast));
  }

  test('initial state is WeatherInitial', () {
    expect(buildBloc().state, const WeatherInitial());
  });

  group('SearchLocationsRequested', () {
    blocTest<WeatherBloc, WeatherState>(
      'emits [loading, loaded] when locations are found',
      setUp: () => stubSearch('Bogota', const Success([bogota])),
      build: buildBloc,
      act: (bloc) => bloc.add(const SearchLocationsRequested('Bogota')),
      expect: () => const [
        LocationSearchLoading('Bogota'),
        LocationSearchLoaded(query: 'Bogota', locations: [bogota]),
      ],
    );

    blocTest<WeatherBloc, WeatherState>(
      'trims the query before searching',
      setUp: () => stubSearch('Bogota', const Success([bogota])),
      build: buildBloc,
      act: (bloc) => bloc.add(const SearchLocationsRequested('  Bogota ')),
      expect: () => const [
        LocationSearchLoading('Bogota'),
        LocationSearchLoaded(query: 'Bogota', locations: [bogota]),
      ],
      verify: (_) => verify(() => repository.searchLocations('Bogota')),
    );

    blocTest<WeatherBloc, WeatherState>(
      'emits [loading, empty] when nothing matches',
      setUp: () => stubSearch('Xyz', const Success([])),
      build: buildBloc,
      act: (bloc) => bloc.add(const SearchLocationsRequested('Xyz')),
      expect: () => const [
        LocationSearchLoading('Xyz'),
        LocationSearchEmpty('Xyz'),
      ],
    );

    blocTest<WeatherBloc, WeatherState>(
      'resets to initial without calling the API for a blank query',
      build: buildBloc,
      seed: () => const LocationSearchEmpty('Xyz'),
      act: (bloc) => bloc.add(const SearchLocationsRequested('   ')),
      expect: () => const [WeatherInitial()],
      verify: (_) => verifyZeroInteractions(repository),
    );

    for (final failure in const <Failure>[
      InvalidApiKeyFailure(),
      LocationNotFoundFailure(),
      NetworkFailure(),
      TimeoutFailure(),
    ]) {
      blocTest<WeatherBloc, WeatherState>(
        'emits [loading, failure] on ${failure.runtimeType}',
        setUp: () => stubSearch('Bogota', Failed(failure)),
        build: buildBloc,
        act: (bloc) => bloc.add(const SearchLocationsRequested('Bogota')),
        expect: () => [
          const LocationSearchLoading('Bogota'),
          LocationSearchFailure(query: 'Bogota', failure: failure),
        ],
      );
    }

    blocTest<WeatherBloc, WeatherState>(
      'discards the results of an outdated search',
      setUp: () {
        final slowSearch = Completer<Result<List<LocationEntity>>>();
        when(() => repository.searchLocations('Bog'))
            .thenAnswer((_) => slowSearch.future);
        stubSearch('Bogota', const Success([bogota]));
        // Resolve the first search after the second one has completed.
        Future<void>.delayed(
          const Duration(milliseconds: 20),
          () => slowSearch.complete(const Success([medellin])),
        );
      },
      build: buildBloc,
      act: (bloc) => bloc
        ..add(const SearchLocationsRequested('Bog'))
        ..add(const SearchLocationsRequested('Bogota')),
      wait: const Duration(milliseconds: 50),
      expect: () => const [
        LocationSearchLoading('Bog'),
        LocationSearchLoading('Bogota'),
        LocationSearchLoaded(query: 'Bogota', locations: [bogota]),
      ],
    );
  });

  group('WeatherForLocationRequested', () {
    blocTest<WeatherBloc, WeatherState>(
      'emits [loading, loaded] with current conditions and 5-day forecast',
      setUp: stubWeather,
      build: buildBloc,
      act: (bloc) => bloc.add(const WeatherForLocationRequested(bogota)),
      expect: () => [
        const WeatherLoading(bogota),
        WeatherLoaded(
          location: bogota,
          currentWeather: currentWeather,
          forecast: forecast,
        ),
      ],
      verify: (_) {
        verify(() => repository.getCurrentConditions(bogota.key)).called(1);
        verify(() => repository.getDailyForecast(bogota.key)).called(1);
      },
    );

    blocTest<WeatherBloc, WeatherState>(
      'emits [loading, failure] when current conditions fail',
      setUp: () => stubWeather(current: const Failed(InvalidApiKeyFailure())),
      build: buildBloc,
      act: (bloc) => bloc.add(const WeatherForLocationRequested(bogota)),
      expect: () => const [
        WeatherLoading(bogota),
        WeatherFailure(location: bogota, failure: InvalidApiKeyFailure()),
      ],
    );

    blocTest<WeatherBloc, WeatherState>(
      'emits [loading, failure] when the forecast fails',
      setUp: () => stubWeather(daily: const Failed(LocationNotFoundFailure())),
      build: buildBloc,
      act: (bloc) => bloc.add(const WeatherForLocationRequested(bogota)),
      expect: () => const [
        WeatherLoading(bogota),
        WeatherFailure(location: bogota, failure: LocationNotFoundFailure()),
      ],
    );

    blocTest<WeatherBloc, WeatherState>(
      'reports the current conditions failure when both requests fail',
      setUp: () => stubWeather(
        current: const Failed(TimeoutFailure()),
        daily: const Failed(ServerFailure()),
      ),
      build: buildBloc,
      act: (bloc) => bloc.add(const WeatherForLocationRequested(bogota)),
      expect: () => const [
        WeatherLoading(bogota),
        WeatherFailure(location: bogota, failure: TimeoutFailure()),
      ],
    );

    blocTest<WeatherBloc, WeatherState>(
      'emits [loading, failure] on network failure',
      setUp: () => stubWeather(
        current: const Failed(NetworkFailure()),
        daily: const Failed(NetworkFailure()),
      ),
      build: buildBloc,
      act: (bloc) => bloc.add(const WeatherForLocationRequested(bogota)),
      expect: () => const [
        WeatherLoading(bogota),
        WeatherFailure(location: bogota, failure: NetworkFailure()),
      ],
    );
  });

  group('RefreshWeatherRequested', () {
    const oldWeather = CurrentWeatherEntity(
      weatherText: 'Old',
      weatherIcon: 1,
      isDayTime: true,
      hasPrecipitation: false,
    );

    blocTest<WeatherBloc, WeatherState>(
      'keeps the data while refreshing and then emits the new data',
      setUp: stubWeather,
      build: buildBloc,
      seed: () => const WeatherLoaded(
        location: bogota,
        currentWeather: oldWeather,
        forecast: [],
      ),
      act: (bloc) => bloc.add(const RefreshWeatherRequested()),
      expect: () => [
        const WeatherLoaded(
          location: bogota,
          currentWeather: oldWeather,
          forecast: [],
          isRefreshing: true,
        ),
        WeatherLoaded(
          location: bogota,
          currentWeather: currentWeather,
          forecast: forecast,
        ),
      ],
    );

    blocTest<WeatherBloc, WeatherState>(
      'still emits a final state when the refreshed data is unchanged',
      setUp: stubWeather,
      build: buildBloc,
      seed: () => WeatherLoaded(
        location: bogota,
        currentWeather: currentWeather,
        forecast: forecast,
      ),
      act: (bloc) => bloc.add(const RefreshWeatherRequested()),
      expect: () => [
        WeatherLoaded(
          location: bogota,
          currentWeather: currentWeather,
          forecast: forecast,
          isRefreshing: true,
        ),
        WeatherLoaded(
          location: bogota,
          currentWeather: currentWeather,
          forecast: forecast,
        ),
      ],
    );

    blocTest<WeatherBloc, WeatherState>(
      'emits a failure when the refresh fails',
      setUp: () => stubWeather(current: const Failed(NetworkFailure())),
      build: buildBloc,
      seed: () => const WeatherLoaded(
        location: bogota,
        currentWeather: oldWeather,
        forecast: [],
      ),
      act: (bloc) => bloc.add(const RefreshWeatherRequested()),
      expect: () => const [
        WeatherLoaded(
          location: bogota,
          currentWeather: oldWeather,
          forecast: [],
          isRefreshing: true,
        ),
        WeatherFailure(location: bogota, failure: NetworkFailure()),
      ],
    );

    blocTest<WeatherBloc, WeatherState>(
      'retries the location of a previous failure',
      setUp: stubWeather,
      build: buildBloc,
      seed: () =>
          const WeatherFailure(location: bogota, failure: NetworkFailure()),
      act: (bloc) => bloc.add(const RefreshWeatherRequested()),
      expect: () => [
        WeatherLoaded(
          location: bogota,
          currentWeather: currentWeather,
          forecast: forecast,
        ),
      ],
    );

    blocTest<WeatherBloc, WeatherState>(
      'does nothing when no location is selected',
      build: buildBloc,
      act: (bloc) => bloc.add(const RefreshWeatherRequested()),
      expect: () => const <WeatherState>[],
      verify: (_) => verifyZeroInteractions(repository),
    );
  });
}

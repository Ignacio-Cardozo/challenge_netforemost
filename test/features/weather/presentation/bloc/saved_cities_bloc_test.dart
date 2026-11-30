import 'package:bloc_test/bloc_test.dart';
import 'package:challenge_netforemost/core/error/failures.dart';
import 'package:challenge_netforemost/core/utils/result.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/current_weather_entity.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/location_entity.dart';
import 'package:challenge_netforemost/features/weather/domain/repositories/weather_repository.dart';
import 'package:challenge_netforemost/features/weather/presentation/bloc/saved_cities_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockWeatherRepository extends Mock implements WeatherRepository {}

void main() {
  late MockWeatherRepository repository;

  const miami = LocationEntity(
    key: '347936',
    name: 'Miami',
    country: 'United States',
    administrativeArea: 'Florida',
  );
  const bogota = LocationEntity(
    key: '107487',
    name: 'Bogotá',
    country: 'Colombia',
    administrativeArea: 'Bogotá D.C.',
  );
  const sunny = CurrentWeatherEntity(
    weatherText: 'Sunny',
    weatherIcon: 1,
    isDayTime: true,
    hasPrecipitation: false,
    temperatureCelsius: 30,
  );
  const cloudy = CurrentWeatherEntity(
    weatherText: 'Cloudy',
    weatherIcon: 7,
    isDayTime: true,
    hasPrecipitation: false,
    temperatureCelsius: 15,
  );

  setUp(() {
    repository = MockWeatherRepository();
  });

  SavedCitiesBloc buildBloc() => SavedCitiesBloc(repository: repository);

  void stubConditions(String key, Result<CurrentWeatherEntity> result) {
    when(() => repository.getCurrentConditions(key))
        .thenAnswer((_) async => result);
  }

  test('initial state is an empty list', () {
    expect(buildBloc().state, const SavedCitiesState());
  });

  group('SavedCityAdded', () {
    blocTest<SavedCitiesBloc, SavedCitiesState>(
      'adds the city as loading and then with its current conditions',
      setUp: () => stubConditions(miami.key, const Success(sunny)),
      build: buildBloc,
      act: (bloc) => bloc.add(
        const SavedCityAdded(
          location: miami,
          description: '  This is my favorite city. ',
        ),
      ),
      expect: () => const [
        SavedCitiesState(
          cities: [
            SavedCity(
              location: miami,
              description: 'This is my favorite city.',
              isLoading: true,
            ),
          ],
        ),
        SavedCitiesState(
          cities: [
            SavedCity(
              location: miami,
              description: 'This is my favorite city.',
              currentWeather: sunny,
            ),
          ],
        ),
      ],
    );

    blocTest<SavedCitiesBloc, SavedCitiesState>(
      'keeps the city with a typed failure when loading fails',
      setUp: () =>
          stubConditions(miami.key, const Failed(InvalidApiKeyFailure())),
      build: buildBloc,
      act: (bloc) => bloc.add(const SavedCityAdded(location: miami)),
      expect: () => const [
        SavedCitiesState(cities: [SavedCity(location: miami, isLoading: true)]),
        SavedCitiesState(
          cities: [SavedCity(location: miami, failure: InvalidApiKeyFailure())],
        ),
      ],
    );

    blocTest<SavedCitiesBloc, SavedCitiesState>(
      'updates an already saved city instead of duplicating it',
      setUp: () => stubConditions(miami.key, const Success(sunny)),
      build: buildBloc,
      seed: () => const SavedCitiesState(
        cities: [
          SavedCity(location: miami, description: 'Old', currentWeather: sunny),
          SavedCity(location: bogota, currentWeather: cloudy),
        ],
      ),
      act: (bloc) =>
          bloc.add(const SavedCityAdded(location: miami, description: 'New')),
      expect: () => const [
        SavedCitiesState(
          cities: [
            SavedCity(
              location: miami,
              description: 'New',
              currentWeather: sunny,
              isLoading: true,
            ),
            SavedCity(location: bogota, currentWeather: cloudy),
          ],
        ),
        SavedCitiesState(
          cities: [
            SavedCity(
              location: miami,
              description: 'New',
              currentWeather: sunny,
            ),
            SavedCity(location: bogota, currentWeather: cloudy),
          ],
        ),
      ],
    );
  });

  group('SavedCitiesRefreshed', () {
    blocTest<SavedCitiesBloc, SavedCitiesState>(
      'reloads every city and keeps old data for the ones that fail',
      setUp: () {
        stubConditions(miami.key, const Success(cloudy));
        stubConditions(bogota.key, const Failed(NetworkFailure()));
      },
      build: buildBloc,
      seed: () => const SavedCitiesState(
        cities: [
          SavedCity(location: miami, currentWeather: sunny),
          SavedCity(location: bogota, currentWeather: sunny),
        ],
      ),
      act: (bloc) => bloc.add(const SavedCitiesRefreshed()),
      expect: () => const [
        SavedCitiesState(
          cities: [
            SavedCity(location: miami, currentWeather: sunny),
            SavedCity(location: bogota, currentWeather: sunny),
          ],
          isRefreshing: true,
        ),
        SavedCitiesState(
          cities: [
            SavedCity(location: miami, currentWeather: cloudy),
            SavedCity(
              location: bogota,
              currentWeather: sunny,
              failure: NetworkFailure(),
            ),
          ],
        ),
      ],
    );

    blocTest<SavedCitiesBloc, SavedCitiesState>(
      'still emits a final state when the data is unchanged',
      setUp: () => stubConditions(miami.key, const Success(sunny)),
      build: buildBloc,
      seed: () => const SavedCitiesState(
        cities: [SavedCity(location: miami, currentWeather: sunny)],
      ),
      act: (bloc) => bloc.add(const SavedCitiesRefreshed()),
      expect: () => const [
        SavedCitiesState(
          cities: [SavedCity(location: miami, currentWeather: sunny)],
          isRefreshing: true,
        ),
        SavedCitiesState(
          cities: [SavedCity(location: miami, currentWeather: sunny)],
        ),
      ],
    );

    blocTest<SavedCitiesBloc, SavedCitiesState>(
      'does nothing when there are no saved cities',
      build: buildBloc,
      act: (bloc) => bloc.add(const SavedCitiesRefreshed()),
      expect: () => const <SavedCitiesState>[],
      verify: (_) => verifyZeroInteractions(repository),
    );
  });
}

import 'package:challenge_netforemost/core/utils/result.dart';
import 'package:challenge_netforemost/features/weather/domain/repositories/weather_repository.dart';
import 'package:challenge_netforemost/features/weather/presentation/bloc/saved_cities_event.dart';
import 'package:challenge_netforemost/features/weather/presentation/bloc/saved_cities_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

export 'package:challenge_netforemost/features/weather/presentation/bloc/saved_cities_event.dart';
export 'package:challenge_netforemost/features/weather/presentation/bloc/saved_cities_state.dart';

/// Manages the list of cities saved by the user and the current
/// conditions shown for each one.
///
/// The list lives in memory for the app session. Errors never throw: each
/// city keeps its own typed `Failure`.
class SavedCitiesBloc extends Bloc<SavedCitiesEvent, SavedCitiesState> {
  /// Creates the bloc with an empty list, reading weather from
  /// [repository].
  SavedCitiesBloc({required this._repository})
    : super(const SavedCitiesState()) {
    on<SavedCityAdded>(_onSavedCityAdded);
    on<SavedCitiesRefreshed>(_onSavedCitiesRefreshed);
  }

  final WeatherRepository _repository;

  Future<void> _onSavedCityAdded(
    SavedCityAdded event,
    Emitter<SavedCitiesState> emit,
  ) async {
    final key = event.location.key;
    final existing = _findCity(key);
    final pending = SavedCity(
      location: event.location,
      description: event.description.trim(),
      currentWeather: existing?.currentWeather,
      isLoading: true,
    );

    emit(
      SavedCitiesState(
        cities: existing == null
            ? [...state.cities, pending]
            : _replaceCity(key, pending),
        isRefreshing: state.isRefreshing,
      ),
    );

    final updated = await _loadCity(pending);
    emit(
      SavedCitiesState(
        cities: _replaceCity(key, updated),
        isRefreshing: state.isRefreshing,
      ),
    );
  }

  /// Reloads every city in parallel, keeping the current data visible.
  Future<void> _onSavedCitiesRefreshed(
    SavedCitiesRefreshed event,
    Emitter<SavedCitiesState> emit,
  ) async {
    if (state.cities.isEmpty) return;

    emit(SavedCitiesState(cities: state.cities, isRefreshing: true));
    final refreshed = await Future.wait(state.cities.map(_loadCity));
    final byKey = {for (final city in refreshed) city.location.key: city};

    // Read the latest list: a city may have been added meanwhile.
    emit(
      SavedCitiesState(
        cities: [
          for (final city in state.cities) byKey[city.location.key] ?? city,
        ],
      ),
    );
  }

  /// Fetches the current conditions for [city] and returns the updated
  /// entry, keeping the previous data when the request fails.
  Future<SavedCity> _loadCity(SavedCity city) async {
    final result = await _repository.getCurrentConditions(city.location.key);
    return switch (result) {
      Success(data: final weather) => SavedCity(
        location: city.location,
        description: city.description,
        currentWeather: weather,
      ),
      Failed(:final failure) => SavedCity(
        location: city.location,
        description: city.description,
        currentWeather: city.currentWeather,
        failure: failure,
      ),
    };
  }

  SavedCity? _findCity(String key) {
    for (final city in state.cities) {
      if (city.location.key == key) return city;
    }
    return null;
  }

  List<SavedCity> _replaceCity(String key, SavedCity replacement) => [
    for (final city in state.cities)
      city.location.key == key ? replacement : city,
  ];
}

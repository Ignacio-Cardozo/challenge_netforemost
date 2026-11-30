import 'package:challenge_netforemost/core/utils/result.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/location_entity.dart';
import 'package:challenge_netforemost/features/weather/domain/repositories/weather_repository.dart';
import 'package:challenge_netforemost/features/weather/presentation/bloc/weather_event.dart';
import 'package:challenge_netforemost/features/weather/presentation/bloc/weather_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

export 'package:challenge_netforemost/features/weather/presentation/bloc/weather_event.dart';
export 'package:challenge_netforemost/features/weather/presentation/bloc/weather_state.dart';

/// Manages location search and weather loading for the weather feature.
///
/// Translates [WeatherEvent]s into [WeatherState]s using the
/// [WeatherRepository]; it never throws, every error becomes a failure
/// state carrying a typed `Failure`.
class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  /// Creates the bloc in [WeatherInitial] state, reading data from
  /// [repository].
  WeatherBloc({required this._repository}) : super(const WeatherInitial()) {
    on<SearchLocationsRequested>(_onSearchLocationsRequested);
    on<WeatherForLocationRequested>(_onWeatherForLocationRequested);
    on<RefreshWeatherRequested>(_onRefreshWeatherRequested);
  }

  final WeatherRepository _repository;

  /// Id of the latest search/weather request. Responses from older
  /// requests are discarded so a slow reply never overwrites newer data.
  int _latestRequestId = 0;

  Future<void> _onSearchLocationsRequested(
    SearchLocationsRequested event,
    Emitter<WeatherState> emit,
  ) async {
    final requestId = ++_latestRequestId;
    final query = event.query.trim();
    if (query.isEmpty) {
      emit(const WeatherInitial());
      return;
    }

    emit(LocationSearchLoading(query));
    final result = await _repository.searchLocations(query);
    if (requestId != _latestRequestId) return;

    emit(switch (result) {
      Success(data: final locations) when locations.isEmpty =>
        LocationSearchEmpty(query),
      Success(data: final locations) => LocationSearchLoaded(
        query: query,
        locations: locations,
      ),
      Failed(:final failure) => LocationSearchFailure(
        query: query,
        failure: failure,
      ),
    });
  }

  Future<void> _onWeatherForLocationRequested(
    WeatherForLocationRequested event,
    Emitter<WeatherState> emit,
  ) async {
    emit(WeatherLoading(event.location));
    await _loadWeather(event.location, emit);
  }

  /// Reloads the location shown in the current state without emitting
  /// [WeatherLoading], so the UI keeps its data during pull-to-refresh.
  ///
  /// From [WeatherLoaded] it first emits a copy flagged with
  /// `isRefreshing`, guaranteeing a distinct final emission the UI can
  /// await even when the refreshed data is unchanged.
  Future<void> _onRefreshWeatherRequested(
    RefreshWeatherRequested event,
    Emitter<WeatherState> emit,
  ) async {
    switch (state) {
      case final WeatherLoaded loaded:
        emit(
          WeatherLoaded(
            location: loaded.location,
            currentWeather: loaded.currentWeather,
            forecast: loaded.forecast,
            isRefreshing: true,
          ),
        );
        await _loadWeather(loaded.location, emit);
      case WeatherFailure(:final location):
        await _loadWeather(location, emit);
      default:
        // Nothing selected yet: there is nothing to refresh.
        return;
    }
  }

  /// Fetches current conditions and forecast for [location] in parallel
  /// and emits [WeatherLoaded], or [WeatherFailure] if either request fails.
  Future<void> _loadWeather(
    LocationEntity location,
    Emitter<WeatherState> emit,
  ) async {
    final requestId = ++_latestRequestId;
    // The repository never throws, so waiting on both is safe.
    final (currentResult, forecastResult) = await (
      _repository.getCurrentConditions(location.key),
      _repository.getDailyForecast(location.key),
    ).wait;
    if (requestId != _latestRequestId) return;

    emit(switch ((currentResult, forecastResult)) {
      (Success(data: final current), Success(data: final forecast)) =>
        WeatherLoaded(
          location: location,
          currentWeather: current,
          forecast: forecast,
        ),
      (Failed(:final failure), _) || (_, Failed(:final failure)) =>
        WeatherFailure(location: location, failure: failure),
    });
  }
}

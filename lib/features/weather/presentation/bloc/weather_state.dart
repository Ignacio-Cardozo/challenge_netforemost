import 'package:challenge_netforemost/core/error/failures.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/current_weather_entity.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/daily_forecast_entity.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/location_entity.dart';
import 'package:equatable/equatable.dart';

/// Base type for every state emitted by `WeatherBloc`.
///
/// Being `sealed`, the UI can `switch` over it exhaustively.
sealed class WeatherState extends Equatable {
  /// Base constructor for weather states.
  const WeatherState();

  @override
  List<Object?> get props => [];
}

/// Nothing has been searched or selected yet.
final class WeatherInitial extends WeatherState {
  /// Creates the initial state.
  const WeatherInitial();
}

/// A city search for [query] is in progress.
final class LocationSearchLoading extends WeatherState {
  /// Creates a loading state for the search of [query].
  const LocationSearchLoading(this.query);

  /// Query being searched.
  final String query;

  @override
  List<Object?> get props => [query];
}

/// The search for [query] returned at least one location.
final class LocationSearchLoaded extends WeatherState {
  /// Creates a state with the [locations] found for [query].
  const LocationSearchLoaded({required this.query, required this.locations});

  /// Query that produced the results.
  final String query;

  /// Matching locations, in the order returned by the API.
  final List<LocationEntity> locations;

  @override
  List<Object?> get props => [query, locations];
}

/// The search for [query] completed without results.
final class LocationSearchEmpty extends WeatherState {
  /// Creates an empty-results state for [query].
  const LocationSearchEmpty(this.query);

  /// Query that produced no results.
  final String query;

  @override
  List<Object?> get props => [query];
}

/// The search for [query] failed with [failure].
final class LocationSearchFailure extends WeatherState {
  /// Creates a search error state for [query].
  const LocationSearchFailure({required this.query, required this.failure});

  /// Query whose search failed.
  final String query;

  /// Typed reason of the error, with a user-facing message.
  final Failure failure;

  @override
  List<Object?> get props => [query, failure];
}

/// Weather data for [location] is being loaded.
final class WeatherLoading extends WeatherState {
  /// Creates a loading state for [location].
  const WeatherLoading(this.location);

  /// Location whose weather is being loaded.
  final LocationEntity location;

  @override
  List<Object?> get props => [location];
}

/// Current conditions and forecast for [location] are available.
final class WeatherLoaded extends WeatherState {
  /// Creates a loaded state with the weather of [location].
  const WeatherLoaded({
    required this.location,
    required this.currentWeather,
    required this.forecast,
    this.isRefreshing = false,
  });

  /// Location the data belongs to.
  final LocationEntity location;

  /// Current conditions at [location].
  final CurrentWeatherEntity currentWeather;

  /// Daily forecast for the next days, today first.
  final List<DailyForecastEntity> forecast;

  /// Whether a background refresh of this data is in progress.
  ///
  /// Lets pull-to-refresh know when the reload has finished even if the
  /// new data is identical to the current one.
  final bool isRefreshing;

  @override
  List<Object?> get props => [location, currentWeather, forecast, isRefreshing];
}

/// Loading the weather for [location] failed with [failure].
final class WeatherFailure extends WeatherState {
  /// Creates a weather error state for [location].
  const WeatherFailure({required this.location, required this.failure});

  /// Location whose weather could not be loaded (allows retrying).
  final LocationEntity location;

  /// Typed reason of the error, with a user-facing message.
  final Failure failure;

  @override
  List<Object?> get props => [location, failure];
}

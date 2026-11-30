import 'package:challenge_netforemost/features/weather/domain/entities/location_entity.dart';
import 'package:equatable/equatable.dart';

/// Base type for every event handled by `WeatherBloc`.
sealed class WeatherEvent extends Equatable {
  /// Base constructor for weather events.
  const WeatherEvent();

  @override
  List<Object?> get props => [];
}

/// Requests a city search for [query].
///
/// A blank [query] resets the bloc to its initial state without calling
/// the API.
final class SearchLocationsRequested extends WeatherEvent {
  /// Creates a search request for [query].
  const SearchLocationsRequested(this.query);

  /// Free text typed by the user.
  final String query;

  @override
  List<Object?> get props => [query];
}

/// Requests the current conditions and 5-day forecast for [location].
final class WeatherForLocationRequested extends WeatherEvent {
  /// Creates a weather request for [location].
  const WeatherForLocationRequested(this.location);

  /// Location selected by the user.
  final LocationEntity location;

  @override
  List<Object?> get props => [location];
}

/// Reloads the weather of the currently selected location
/// (e.g. pull-to-refresh).
///
/// Ignored when no location has been selected yet.
final class RefreshWeatherRequested extends WeatherEvent {
  /// Creates a refresh request.
  const RefreshWeatherRequested();
}

import 'package:challenge_netforemost/core/error/failures.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/current_weather_entity.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/location_entity.dart';
import 'package:equatable/equatable.dart';

/// A city saved by the user together with its latest weather status.
final class SavedCity extends Equatable {
  /// Creates a saved city entry.
  const SavedCity({
    required this.location,
    this.description = '',
    this.currentWeather,
    this.failure,
    this.isLoading = false,
  });

  /// Saved location.
  final LocationEntity location;

  /// Description written by the user; empty when none was given.
  final String description;

  /// Last successfully loaded conditions, if any.
  final CurrentWeatherEntity? currentWeather;

  /// Reason why the last load failed, if it did.
  final Failure? failure;

  /// Whether the current conditions are being loaded.
  final bool isLoading;

  @override
  List<Object?> get props => [
    location,
    description,
    currentWeather,
    failure,
    isLoading,
  ];
}

/// State of the user's saved cities list.
final class SavedCitiesState extends Equatable {
  /// Creates the state with the given [cities].
  const SavedCitiesState({this.cities = const [], this.isRefreshing = false});

  /// Saved cities in the order they were added.
  final List<SavedCity> cities;

  /// Whether a refresh of all cities is in progress.
  ///
  /// Lets pull-to-refresh know when the reload has finished even if the
  /// new data is identical to the current one.
  final bool isRefreshing;

  @override
  List<Object?> get props => [cities, isRefreshing];
}

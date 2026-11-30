import 'package:challenge_netforemost/features/weather/domain/entities/location_entity.dart';
import 'package:equatable/equatable.dart';

/// Base type for every event handled by `SavedCitiesBloc`.
sealed class SavedCitiesEvent extends Equatable {
  /// Base constructor for saved cities events.
  const SavedCitiesEvent();

  @override
  List<Object?> get props => [];
}

/// Saves [location] with a user [description] and loads its weather.
///
/// Saving a location that is already in the list updates its description
/// instead of duplicating it.
final class SavedCityAdded extends SavedCitiesEvent {
  /// Creates a request to save [location] with [description].
  const SavedCityAdded({required this.location, this.description = ''});

  /// City chosen in the "Add City" sheet.
  final LocationEntity location;

  /// Free text written by the user (may be empty).
  final String description;

  @override
  List<Object?> get props => [location, description];
}

/// Reloads the current conditions of every saved city
/// (e.g. pull-to-refresh).
final class SavedCitiesRefreshed extends SavedCitiesEvent {
  /// Creates a refresh request.
  const SavedCitiesRefreshed();
}

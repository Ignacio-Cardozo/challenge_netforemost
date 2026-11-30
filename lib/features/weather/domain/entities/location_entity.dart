import 'package:equatable/equatable.dart';

/// A city returned by the location search, identified by its AccuWeather
/// [key].
class LocationEntity extends Equatable {
  /// Creates a location with its AccuWeather [key] and display names.
  const LocationEntity({
    required this.key,
    required this.name,
    required this.country,
    required this.administrativeArea,
  });

  /// AccuWeather location key used to request weather data.
  final String key;

  /// Localized city name (e.g. `Bogotá`).
  final String name;

  /// Localized country name; empty when unknown.
  final String country;

  /// Localized state/province/region name; empty when unknown.
  final String administrativeArea;

  /// Human-readable label combining the non-empty name parts,
  /// e.g. `Bogotá, Bogotá D.C., Colombia`.
  String get displayName => [
    name,
    administrativeArea,
    country,
  ].where((part) => part.isNotEmpty).toSet().join(', ');

  @override
  List<Object?> get props => [key, name, country, administrativeArea];
}

import 'package:challenge_netforemost/core/utils/json_parsing.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/location_entity.dart';

/// DTO for an item of the AccuWeather city search response
/// (`/locations/v1/cities/search`).
class LocationModel extends LocationEntity {
  /// Creates a location DTO with the given fields.
  const LocationModel({
    required super.key,
    required super.name,
    required super.country,
    required super.administrativeArea,
  });

  /// Parses a location from a decoded AccuWeather [json] object.
  ///
  /// Missing or malformed fields fall back to empty strings, and localized
  /// names fall back to their English variants. Check [isValid] before
  /// using the result, since a location without key cannot be queried.
  factory LocationModel.fromJson(Map<String, Object?> json) {
    return LocationModel(
      key: JsonParsing.asString(json['Key']),
      name: _localizedName(json),
      country: _localizedName(JsonParsing.asMap(json['Country'])),
      administrativeArea: _localizedName(
        JsonParsing.asMap(json['AdministrativeArea']),
      ),
    );
  }

  /// Whether the location has the key required to fetch its weather.
  bool get isValid => key.isNotEmpty;

  /// Converts this DTO into a plain domain [LocationEntity].
  LocationEntity toEntity() => LocationEntity(
    key: key,
    name: name,
    country: country,
    administrativeArea: administrativeArea,
  );

  static String _localizedName(Map<String, Object?>? json) =>
      JsonParsing.asString(
        json?['LocalizedName'],
        fallback: JsonParsing.asString(json?['EnglishName']),
      );
}

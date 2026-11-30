import 'package:challenge_netforemost/core/constants/api_constants.dart';
import 'package:challenge_netforemost/core/error/exceptions.dart';
import 'package:challenge_netforemost/core/network/dio_client.dart';
import 'package:challenge_netforemost/core/utils/json_parsing.dart';
import 'package:challenge_netforemost/features/weather/data/models/current_weather_model.dart';
import 'package:challenge_netforemost/features/weather/data/models/daily_forecast_model.dart';
import 'package:challenge_netforemost/features/weather/data/models/location_model.dart';

/// Remote source of weather data backed by the AccuWeather REST API.
///
/// Methods throw [AppException] subtypes on failure; mapping them to
/// domain failures is the repository's responsibility.
abstract interface class WeatherRemoteDataSource {
  /// Searches cities matching [query].
  ///
  /// Entries without a location key are discarded.
  Future<List<LocationModel>> searchLocations(String query);

  /// Fetches the current conditions for [locationKey].
  ///
  /// Throws [NotFoundException] when the API returns no observation.
  Future<CurrentWeatherModel> getCurrentConditions(String locationKey);

  /// Fetches the 5-day daily forecast for [locationKey] in metric units.
  Future<List<DailyForecastModel>> getDailyForecast(String locationKey);
}

/// [WeatherRemoteDataSource] implementation that uses [DioClient].
class WeatherRemoteDataSourceImpl implements WeatherRemoteDataSource {
  /// Creates a data source that performs requests through [client].
  const WeatherRemoteDataSourceImpl(this._client);

  final DioClient _client;

  @override
  Future<List<LocationModel>> searchLocations(String query) async {
    final data = await _client.get(
      ApiConstants.locationSearchPath,
      queryParameters: {ApiConstants.searchQueryParam: query},
    );
    if (data is! List) {
      throw const ParsingException('Location search did not return a list.');
    }

    return JsonParsing.asMapList(data)
        .map(LocationModel.fromJson)
        .where((location) => location.isValid)
        .toList(growable: false);
  }

  @override
  Future<CurrentWeatherModel> getCurrentConditions(String locationKey) async {
    final data = await _client.get(
      ApiConstants.currentConditions(locationKey),
      queryParameters: {ApiConstants.detailsQueryParam: true},
    );
    if (data is! List) {
      throw const ParsingException('Current conditions did not return a list.');
    }

    // The endpoint wraps the single observation in a list.
    final observations = JsonParsing.asMapList(data);
    if (observations.isEmpty) {
      throw const NotFoundException('No current conditions available.');
    }
    return CurrentWeatherModel.fromJson(observations.first);
  }

  @override
  Future<List<DailyForecastModel>> getDailyForecast(String locationKey) async {
    final data = await _client.get(
      ApiConstants.dailyForecast5Day(locationKey),
      queryParameters: {ApiConstants.metricQueryParam: true},
    );
    final body = JsonParsing.asMap(data);
    if (body == null) {
      throw const ParsingException('Daily forecast did not return an object.');
    }

    return JsonParsing.asMapList(body['DailyForecasts'])
        .map(DailyForecastModel.fromJson)
        .toList(growable: false);
  }
}

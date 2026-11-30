/// Static configuration for the AccuWeather REST API.
///
/// The API key is never hardcoded: it is injected at build time from the
/// git-ignored `.env` file with `--dart-define-from-file=.env`, or directly
/// with `--dart-define=ACCUWEATHER_API_KEY=<your_key>`.
abstract final class ApiConstants {
  /// Root URL shared by every AccuWeather endpoint.
  static const String baseUrl = 'https://dataservice.accuweather.com';

  /// AccuWeather API key read from the compile-time environment.
  ///
  /// Resolves to an empty string when no key was provided, which the network
  /// layer reports as an invalid API key instead of sending the request.
  static const String apiKey = String.fromEnvironment('ACCUWEATHER_API_KEY');

  /// Whether an API key was supplied at build time.
  static bool get hasApiKey => apiKey.isNotEmpty;

  /// Header that carries the API key on every request.
  static const String authorizationHeader = 'Authorization';

  /// Scheme prefix of the [authorizationHeader] value (`Bearer <key>`).
  static const String bearerPrefix = 'Bearer ';

  /// Legacy query parameter that older keys used for authentication.
  ///
  /// Not sent anymore; kept so logs can still redact it if a URL echoes it.
  static const String apiKeyQueryParam = 'apikey';

  /// Name of the free-text query parameter used by the location search.
  static const String searchQueryParam = 'q';

  /// Name of the query parameter that selects the response language.
  static const String languageQueryParam = 'language';

  /// Name of the query parameter that requests full response details.
  static const String detailsQueryParam = 'details';

  /// Name of the query parameter that requests metric units.
  static const String metricQueryParam = 'metric';

  /// Endpoint that searches cities by name (autocomplete-style results).
  static const String locationSearchPath = '/locations/v1/cities/search';

  /// Base endpoint for current conditions; append `/{locationKey}`.
  static const String currentConditionsPath = '/currentconditions/v1';

  /// Base endpoint for the 5-day daily forecast; append `/{locationKey}`.
  static const String dailyForecast5DayPath = '/forecasts/v1/daily/5day';

  /// Builds the current conditions path for the given [locationKey].
  ///
  /// The key is URI-encoded so unexpected characters cannot alter the path.
  static String currentConditions(String locationKey) =>
      '$currentConditionsPath/${Uri.encodeComponent(locationKey)}';

  /// Builds the 5-day daily forecast path for the given [locationKey].
  ///
  /// The key is URI-encoded so unexpected characters cannot alter the path.
  static String dailyForecast5Day(String locationKey) =>
      '$dailyForecast5DayPath/${Uri.encodeComponent(locationKey)}';

  /// Maximum time allowed to establish a connection with the API.
  static const Duration connectTimeout = Duration(seconds: 10);

  /// Maximum time allowed to receive a complete response from the API.
  static const Duration receiveTimeout = Duration(seconds: 15);

  /// Maximum time allowed to send a request to the API.
  static const Duration sendTimeout = Duration(seconds: 10);
}

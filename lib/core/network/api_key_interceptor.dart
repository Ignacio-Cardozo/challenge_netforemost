import 'package:challenge_netforemost/core/constants/api_constants.dart';
import 'package:challenge_netforemost/core/error/exceptions.dart';
import 'package:dio/dio.dart';

/// Dio interceptor that authenticates every outgoing request with the
/// `Authorization: Bearer <key>` header required by the AccuWeather
/// developer portal keys.
///
/// When no key is configured the request is rejected locally with an
/// [UnauthorizedException], avoiding a pointless round trip to the API.
class ApiKeyInterceptor extends Interceptor {
  /// Creates an interceptor that authenticates requests with [apiKey].
  ApiKeyInterceptor({required String apiKey}) : _apiKey = apiKey.trim();

  final String _apiKey;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (_apiKey.isEmpty) {
      handler.reject(
        DioException(
          requestOptions: options,
          error: const UnauthorizedException(
            'AccuWeather API key not provided. '
            'Set it in .env and run with --dart-define-from-file=.env.',
          ),
        ),
      );
      return;
    }

    options.headers[ApiConstants.authorizationHeader] =
        '${ApiConstants.bearerPrefix}$_apiKey';
    handler.next(options);
  }
}

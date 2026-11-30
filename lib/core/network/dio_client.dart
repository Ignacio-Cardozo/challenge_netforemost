import 'package:challenge_netforemost/core/constants/api_constants.dart';
import 'package:challenge_netforemost/core/error/exceptions.dart';
import 'package:challenge_netforemost/core/network/api_key_interceptor.dart';
import 'package:challenge_netforemost/core/network/dio_exception_mapper.dart';
import 'package:dio/dio.dart';

/// Thin wrapper around [Dio] preconfigured for the AccuWeather API.
///
/// It sets the base URL and timeouts, injects the API key through
/// [ApiKeyInterceptor], and guarantees that callers only ever see typed
/// [AppException]s instead of raw [DioException]s.
class DioClient {
  /// Creates a client for the AccuWeather API.
  ///
  /// [dio] can be supplied to share an instance or to inject a mock in
  /// tests; its options are overwritten with the AccuWeather defaults.
  /// [apiKey] defaults to the build-time key from [ApiConstants.apiKey].
  DioClient({Dio? dio, String apiKey = ApiConstants.apiKey})
    : _dio = dio ?? Dio() {
    _dio.options = BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      sendTimeout: ApiConstants.sendTimeout,
      responseType: ResponseType.json,
      headers: const {'Accept': 'application/json'},
    );
    _dio.interceptors.add(ApiKeyInterceptor(apiKey: apiKey));
  }

  final Dio _dio;

  /// Performs a `GET` request to [path] with optional [queryParameters].
  ///
  /// Returns the decoded JSON body, which may be a `Map`, a `List` or
  /// `null`; callers are responsible for validating its shape.
  /// A [cancelToken] can be passed to abort the request.
  ///
  /// Throws an [AppException] subtype on any failure.
  Future<Object?> get(
    String path, {
    Map<String, Object?>? queryParameters,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.get<Object?>(
        path,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
      );
      return response.data;
    } on DioException catch (e) {
      throw DioExceptionMapper.map(e);
    } on FormatException catch (e) {
      throw ParsingException(e.message);
    }
  }
}

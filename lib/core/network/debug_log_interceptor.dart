import 'package:challenge_netforemost/core/constants/api_constants.dart';
import 'package:challenge_netforemost/core/utils/app_logger.dart';
import 'package:dio/dio.dart';

/// Dio interceptor that logs every request, response and error through
/// [AppLogger], with the API key redacted from URLs and response bodies.
///
/// Meant for debug builds only; `DioClient` adds it when the logger is
/// enabled.
class DebugLogInterceptor extends Interceptor {
  /// Creates an interceptor that writes to [logger].
  DebugLogInterceptor({required this._logger});

  final AppLogger _logger;

  /// Category name used for every entry.
  static const String logName = 'http';

  /// Placeholder that replaces the API key value in logged URLs.
  static const String redactedValue = '***';

  static const String _startKey = 'debug_log_start';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_startKey] = DateTime.now();
    _logger.info(
      '--> ${options.method} ${redactUri(options.uri)}',
      name: logName,
    );
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final options = response.requestOptions;
    _logger.info(
      '<-- ${response.statusCode} ${options.method} '
      '${redactUri(options.uri)}${_elapsed(options)}',
      name: logName,
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final options = err.requestOptions;
    final status = err.response?.statusCode;
    _logger.error(
      redact(
        '<-- ${status ?? err.type.name} ${options.method} '
        '${options.uri}${_elapsed(options)}\n'
        'Response: ${err.response?.data ?? err.message ?? err.error}',
      ),
      error: err.error,
      stackTrace: err.stackTrace,
      name: logName,
    );
    handler.next(err);
  }

  /// Returns [uri] as text with the API key value replaced by
  /// [redactedValue].
  static String redactUri(Uri uri) => redact(uri.toString());

  /// Replaces every `apikey=<value>` occurrence in [text] with
  /// `apikey=***`.
  ///
  /// Also covers response bodies: AccuWeather echoes the full request URL,
  /// key included, in the `Reference` field of its error payloads.
  static String redact(String text) => text.replaceAllMapped(
    _apiKeyPattern,
    (match) => '${match.group(1)}$redactedValue',
  );

  static final RegExp _apiKeyPattern = RegExp(
    '(${ApiConstants.apiKeyQueryParam}=)'
    r'[^&"\s]+',
    caseSensitive: false,
  );

  static String _elapsed(RequestOptions options) {
    final start = options.extra[_startKey];
    if (start is! DateTime) return '';
    return ' (${DateTime.now().difference(start).inMilliseconds} ms)';
  }
}

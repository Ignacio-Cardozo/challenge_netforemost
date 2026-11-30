/// Defensive readers for decoded JSON values.
///
/// Every helper accepts any [Object] (including `null`) and returns either a
/// value of the expected type or a fallback, so DTO factories never crash on
/// missing keys, `null` values or unexpected types.
abstract final class JsonParsing {
  /// Returns [value] as a JSON object, or `null` when it is not a map with
  /// string keys.
  static Map<String, Object?>? asMap(Object? value) =>
      value is Map<String, Object?> ? value : null;

  /// Returns [value] as a list, or an empty list when it is not a list.
  static List<Object?> asList(Object? value) =>
      value is List<Object?> ? value : const [];

  /// Returns the JSON objects contained in [value], skipping any entry that
  /// is not a map. Non-list inputs yield an empty list.
  static List<Map<String, Object?>> asMapList(Object? value) =>
      asList(value).whereType<Map<String, Object?>>().toList(growable: false);

  /// Reads a trimmed string from [value], returning [fallback] when it is
  /// missing, blank or not a string.
  static String asString(Object? value, {String fallback = ''}) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
    return fallback;
  }

  /// Reads a trimmed string from [value], or `null` when it is missing,
  /// blank or not a string.
  static String? asStringOrNull(Object? value) {
    final result = asString(value);
    return result.isEmpty ? null : result;
  }

  /// Reads a number as `double`, or `null` when [value] is not numeric.
  ///
  /// Numeric strings (e.g. `"21.5"`) are also accepted.
  static double? asDouble(Object? value) => switch (value) {
    final num number => number.toDouble(),
    final String text => double.tryParse(text.trim()),
    _ => null,
  };

  /// Reads a number as `int`, or `null` when [value] is not numeric.
  ///
  /// Decimals are truncated and numeric strings are also accepted.
  static int? asInt(Object? value) => switch (value) {
    final int number => number,
    final num number => number.toInt(),
    final String text => int.tryParse(text.trim()),
    _ => null,
  };

  /// Reads a boolean, returning [fallback] when [value] is not a `bool`.
  static bool asBool(Object? value, {bool fallback = false}) =>
      value is bool ? value : fallback;

  /// Parses an ISO-8601 date-time string keeping its wall-clock time, or
  /// returns `null` when [value] is missing or malformed.
  ///
  /// The UTC offset is discarded on purpose: AccuWeather reports times in
  /// the location's local zone (e.g. `2026-11-30T07:00:00+09:00`), and
  /// converting them to UTC or to the device zone could shift the date.
  static DateTime? asLocalDateTime(Object? value) {
    final text = asStringOrNull(value);
    if (text == null) return null;
    final wallClock = _dateTimeWithOffset.firstMatch(text)?.group(1) ?? text;
    return DateTime.tryParse(wallClock);
  }

  /// Captures the date-time part before an optional `Z` / `±hh:mm` suffix.
  static final RegExp _dateTimeWithOffset = RegExp(
    r'^(.+T\d{2}:\d{2}(?::\d{2}(?:\.\d+)?)?)(?:Z|[+-]\d{2}:?\d{2})?$',
  );
}

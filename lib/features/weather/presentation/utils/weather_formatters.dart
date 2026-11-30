/// Pure helpers that turn nullable weather values into display strings.
///
/// Missing values render as [placeholder] instead of a misleading default.
abstract final class WeatherFormatters {
  /// Text shown when a value is not available.
  static const String placeholder = '--';

  static const List<String> _weekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// Formats [celsius] as a rounded temperature, e.g. `18°`.
  static String temperature(double? celsius) =>
      celsius == null ? placeholder : '${celsius.round()}°';

  /// Formats [percent] as a humidity value, e.g. `72%`.
  static String humidity(int? percent) =>
      percent == null ? placeholder : '$percent%';

  /// Formats [kmh] as a rounded wind speed, e.g. `9 km/h`.
  static String windSpeed(double? kmh) =>
      kmh == null ? placeholder : '${kmh.round()} km/h';

  /// Formats [time] as a 12-hour clock, e.g. `11:00 AM`, or [placeholder]
  /// when `null`.
  static String time(DateTime? time) {
    if (time == null) return placeholder;
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour < 12 ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  /// Short day label for [date]: `Today` when it matches [today]
  /// (defaults to now), otherwise the weekday, e.g. `Tue`.
  static String dayLabel(DateTime? date, {DateTime? today}) {
    if (date == null) return placeholder;
    final now = today ?? DateTime.now();
    final isToday =
        date.year == now.year && date.month == now.month && date.day == now.day;
    return isToday ? 'Today' : _weekdays[date.weekday - 1];
  }

  /// Short calendar date for [date], e.g. `Nov 30`.
  static String shortDate(DateTime? date) =>
      date == null ? '' : '${_months[date.month - 1]} ${date.day}';
}

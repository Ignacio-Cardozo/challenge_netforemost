import 'package:challenge_netforemost/core/theme/app_spacing.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/daily_forecast_entity.dart';
import 'package:challenge_netforemost/features/weather/presentation/utils/weather_formatters.dart';
import 'package:challenge_netforemost/features/weather/presentation/widgets/weather_condition_icon.dart';
import 'package:flutter/material.dart';

/// Horizontal, lazily built list with one card per forecast day.
///
/// Shows a short message instead when [forecast] is empty.
class DailyForecastList extends StatelessWidget {
  /// Creates the list for [forecast].
  const DailyForecastList({required this.forecast, super.key});

  /// Days to display, today first.
  final List<DailyForecastEntity> forecast;

  /// Height of the list at the default text size; horizontal lists need
  /// a bounded height, so it grows with the user's text size.
  static const double height = 180;

  /// Width of each day card at the default text size.
  static const double cardWidth = 112;

  @override
  Widget build(BuildContext context) {
    if (forecast.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: Text(
          'Forecast not available.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }

    final textScaler = MediaQuery.textScalerOf(context);

    return SizedBox(
      height: textScaler.scale(height),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: forecast.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (context, index) => _ForecastDayCard(day: forecast[index]),
      ),
    );
  }
}

/// Card summarizing a single forecast day.
class _ForecastDayCard extends StatelessWidget {
  const _ForecastDayCard({required this.day});

  final DailyForecastEntity day;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final phrase = day.dayPhrase.isEmpty
        ? WeatherFormatters.placeholder
        : day.dayPhrase;

    return SizedBox(
      width: MediaQuery.textScalerOf(context)
          .scale(DailyForecastList.cardWidth),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                WeatherFormatters.dayLabel(day.date),
                style: textTheme.titleMedium,
              ),
              Text(
                WeatherFormatters.shortDate(day.date),
                style: textTheme.labelSmall,
              ),
              WeatherConditionIcon(iconNumber: day.dayIcon),
              Text(
                phrase,
                style: textTheme.labelSmall,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: WeatherFormatters.temperature(
                        day.maxTemperatureCelsius,
                      ),
                      style: textTheme.titleMedium,
                    ),
                    TextSpan(
                      text:
                          ' / '
                          '${WeatherFormatters.temperature(day.minTemperatureCelsius)}',
                      style: textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

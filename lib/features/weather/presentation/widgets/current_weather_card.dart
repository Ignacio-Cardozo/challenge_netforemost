import 'package:challenge_netforemost/core/theme/app_colors.dart';
import 'package:challenge_netforemost/core/theme/app_spacing.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/current_weather_entity.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/location_entity.dart';
import 'package:challenge_netforemost/features/weather/presentation/utils/weather_formatters.dart';
import 'package:challenge_netforemost/features/weather/presentation/widgets/weather_condition_icon.dart';
import 'package:flutter/material.dart';

/// Highlighted card with the current conditions at [location].
///
/// Shows the place name, temperature, condition and key metrics
/// (feels-like, humidity and wind). Missing values render as `--`.
class CurrentWeatherCard extends StatelessWidget {
  /// Creates the card for [currentWeather] at [location].
  const CurrentWeatherCard({
    required this.location,
    required this.currentWeather,
    super.key,
  });

  /// Place the conditions belong to.
  final LocationEntity location;

  /// Current conditions to display.
  final CurrentWeatherEntity currentWeather;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final region = [
      location.administrativeArea,
      location.country,
    ].where((part) => part.isNotEmpty).join(', ');
    final condition = currentWeather.weatherText.isEmpty
        ? 'Conditions unavailable'
        : currentWeather.weatherText;

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: AppColors.weatherGradient,
        borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusLg)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              location.name,
              style: textTheme.headlineMedium?.copyWith(
                color: AppColors.onPrimary,
              ),
            ),
            if (region.isNotEmpty)
              Text(
                region,
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.onPrimary.withValues(alpha: 0.85),
                ),
              ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  // Shrinks on large text sizes instead of wrapping the
                  // degree symbol to a new line.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      WeatherFormatters.temperature(
                        currentWeather.temperatureCelsius,
                      ),
                      maxLines: 1,
                      style: textTheme.displayLarge?.copyWith(
                        color: AppColors.onPrimary,
                      ),
                    ),
                  ),
                ),
                WeatherConditionIcon(
                  iconNumber: currentWeather.weatherIcon,
                  size: 72,
                  color: AppColors.onPrimary,
                ),
              ],
            ),
            Text(
              condition,
              style: textTheme.titleMedium?.copyWith(
                color: AppColors.onPrimary,
              ),
            ),
            if (currentWeather.observationTime != null)
              Text(
                'Updated at '
                '${WeatherFormatters.time(currentWeather.observationTime)}',
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.onPrimary.withValues(alpha: 0.85),
                ),
              ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: _Metric(
                    icon: Icons.thermostat,
                    label: 'Feels like',
                    value: WeatherFormatters.temperature(
                      currentWeather.realFeelTemperatureCelsius,
                    ),
                  ),
                ),
                Expanded(
                  child: _Metric(
                    icon: Icons.water_drop_outlined,
                    label: 'Humidity',
                    value: WeatherFormatters.humidity(
                      currentWeather.relativeHumidity,
                    ),
                  ),
                ),
                Expanded(
                  child: _Metric(
                    icon: Icons.air,
                    label: 'Wind',
                    value: WeatherFormatters.windSpeed(
                      currentWeather.windSpeedKmh,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Small icon + value + label block used in the metrics row.
class _Metric extends StatelessWidget {
  const _Metric({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final secondary = AppColors.onPrimary.withValues(alpha: 0.85);

    return Column(
      children: [
        Icon(icon, color: AppColors.onPrimary),
        const SizedBox(height: AppSpacing.xs),
        // Values and labels shrink rather than wrap on large text sizes.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            maxLines: 1,
            style: textTheme.titleMedium?.copyWith(color: AppColors.onPrimary),
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            style: textTheme.labelSmall?.copyWith(color: secondary),
          ),
        ),
      ],
    );
  }
}

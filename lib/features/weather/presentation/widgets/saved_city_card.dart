import 'package:challenge_netforemost/core/theme/app_colors.dart';
import 'package:challenge_netforemost/core/theme/app_spacing.dart';
import 'package:challenge_netforemost/features/weather/presentation/bloc/saved_cities_bloc.dart';
import 'package:challenge_netforemost/features/weather/presentation/utils/weather_formatters.dart';
import 'package:challenge_netforemost/features/weather/presentation/widgets/weather_condition_icon.dart';
import 'package:flutter/material.dart';

/// Figma "Horizontal card": city name and description on the left, and a
/// 92 dp light blue panel with the condition icon and local time on the
/// right. The card is at least 80 dp tall and grows to fit long texts.
class SavedCityCard extends StatelessWidget {
  /// Creates the card for [city]; [onTap] opens its details.
  const SavedCityCard({required this.city, this.onTap, super.key});

  /// Saved city to display.
  final SavedCity city;

  /// Called when the card is tapped.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.cityCardMinHeight,
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Texts wrap instead of being cut: the card grows
                        // to fit them.
                        Text(city.location.name, style: textTheme.titleMedium),
                        if (city.description.isNotEmpty)
                          Text(city.description, style: textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ),
                _WeatherPanel(city: city),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Light blue right panel with the condition icon and the local time.
class _WeatherPanel extends StatelessWidget {
  const _WeatherPanel({required this.city});

  final SavedCity city;

  @override
  Widget build(BuildContext context) {
    final weather = city.currentWeather;
    final Widget status;
    if (weather != null) {
      status = WeatherConditionIcon(iconNumber: weather.weatherIcon, size: 36);
    } else if (city.isLoading) {
      status = const SizedBox.square(
        dimension: 24,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    } else {
      status = const Icon(Icons.cloud_off, size: 32, color: AppColors.error);
    }

    // Fixed width as in the design, so the name and description keep as
    // much room as possible on large text sizes; the time scales down.
    return Container(
      width: AppSpacing.weatherPanelWidth,
      color: AppColors.primaryContainer,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Same 37 x 45 dp slot as the weather image in the design.
          SizedBox(width: 37, height: 45, child: Center(child: status)),
          // Shrinks instead of clipping on large text sizes.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              WeatherFormatters.time(weather?.observationTime),
              maxLines: 1,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

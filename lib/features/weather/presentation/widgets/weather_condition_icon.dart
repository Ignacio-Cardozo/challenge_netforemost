import 'package:challenge_netforemost/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Colored Material icon representing an AccuWeather icon number (1–44).
///
/// Uses bundled Material icons instead of remote images, so it renders
/// offline and never shows a broken image. Unknown numbers fall back to a
/// generic cloud.
class WeatherConditionIcon extends StatelessWidget {
  /// Creates an icon for the AccuWeather [iconNumber].
  const WeatherConditionIcon({
    required this.iconNumber,
    this.size = 32,
    this.color,
    super.key,
  });

  /// AccuWeather icon number as returned by the API.
  final int iconNumber;

  /// Icon size in logical pixels.
  final double size;

  /// Overrides the condition color (e.g. white over a gradient).
  final Color? color;

  /// Maps an AccuWeather [iconNumber] to the closest Material icon.
  static IconData iconFor(int iconNumber) => switch (iconNumber) {
    1 || 2 || 30 => Icons.wb_sunny,
    3 || 4 || 5 => Icons.wb_cloudy,
    6 || 7 || 8 || 38 => Icons.cloud,
    11 => Icons.foggy,
    12 || 13 || 14 || 18 || 39 || 40 => Icons.water_drop,
    15 || 16 || 17 || 41 || 42 => Icons.thunderstorm,
    19 || 20 || 21 || 22 || 23 || 43 || 44 => Icons.ac_unit,
    24 || 25 || 26 || 29 => Icons.grain,
    31 => Icons.severe_cold,
    32 => Icons.air,
    33 || 34 => Icons.nightlight,
    35 || 36 || 37 => Icons.nights_stay,
    _ => Icons.cloud_queue,
  };

  /// Whether [iconNumber] is a partly sunny condition (3–5), drawn as a
  /// sun behind a grey cloud.
  static bool isPartlySunny(int iconNumber) =>
      iconNumber >= 3 && iconNumber <= 5;

  /// Maps an AccuWeather [iconNumber] to its condition color.
  static Color colorFor(int iconNumber) => switch (iconNumber) {
    1 || 2 || 3 || 4 || 5 || 30 => AppColors.weatherSun,
    12 || 13 || 14 || 15 || 16 || 17 || 18 => AppColors.weatherRain,
    39 || 40 || 41 || 42 => AppColors.weatherRain,
    19 || 20 || 21 || 22 || 23 || 24 || 25 || 26 || 29 => AppColors.weatherSnow,
    31 || 43 || 44 => AppColors.weatherSnow,
    33 || 34 || 35 || 36 || 37 => AppColors.weatherNight,
    _ => AppColors.weatherCloud,
  };

  @override
  Widget build(BuildContext context) {
    if (isPartlySunny(iconNumber)) {
      return _SunBehindCloud(size: size, color: color);
    }

    return Icon(
      iconFor(iconNumber),
      size: size,
      color: color ?? colorFor(iconNumber),
    );
  }
}

/// Partly sunny icon: a yellow sun peeking from behind a grey cloud.
///
/// When [color] is given (e.g. white over a gradient) both shapes use it;
/// the sun is slightly translucent so the opaque cloud reads in front.
class _SunBehindCloud extends StatelessWidget {
  const _SunBehindCloud({required this.size, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final override = color;
    final sunColor = override?.withValues(alpha: 0.75) ?? AppColors.weatherSun;
    final cloudColor = override ?? AppColors.weatherCloud;

    return SizedBox.square(
      dimension: size,
      child: Stack(
        children: [
          Positioned(
            top: 0,
            right: 0,
            child: Icon(Icons.wb_sunny, size: size * 0.7, color: sunColor),
          ),
          Positioned(
            left: 0,
            bottom: size * 0.04,
            child: Icon(Icons.cloud, size: size * 0.8, color: cloudColor),
          ),
        ],
      ),
    );
  }
}

import 'package:challenge_netforemost/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Typography tokens of the design system.
///
/// Sizes and weights are placeholders to be aligned with the Figma text
/// styles. Widgets should read them through `Theme.of(context).textTheme`.
abstract final class AppTypography {
  /// Font family applied app-wide; `null` falls back to the platform font.
  static const String? fontFamily = null;

  /// Extra-large style for the current temperature reading.
  static const TextStyle displayLarge = TextStyle(
    fontSize: 72,
    fontWeight: FontWeight.w300,
    height: 1.1,
    color: AppColors.textPrimary,
  );

  /// Large heading, e.g. the selected city name.
  static const TextStyle headlineMedium = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  /// Section titles such as "5-day forecast".
  static const TextStyle titleLarge = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  /// Titles of list tiles and cards.
  static const TextStyle titleMedium = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  /// Default body text.
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );

  /// Secondary body text.
  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  /// Small captions and metadata.
  static const TextStyle labelSmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  /// [TextTheme] built from the tokens above, consumed by `ThemeData`.
  static const TextTheme textTheme = TextTheme(
    displayLarge: displayLarge,
    headlineMedium: headlineMedium,
    titleLarge: titleLarge,
    titleMedium: titleMedium,
    bodyLarge: bodyLarge,
    bodyMedium: bodyMedium,
    labelSmall: labelSmall,
  );
}

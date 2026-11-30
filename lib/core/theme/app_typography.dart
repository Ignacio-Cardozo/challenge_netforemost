import 'package:challenge_netforemost/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Typography tokens read from the Figma file.
///
/// Families, sizes, line heights and letter spacing match the design and
/// scale with the user's text size setting. The fonts are bundled in
/// `assets/fonts/` (SIL Open Font License). Widgets should read these
/// styles through `Theme.of(context).textTheme`.
abstract final class AppTypography {
  /// Main font family of the design, applied app-wide.
  static const String fontFamily = 'WorkSans';

  /// Secondary family the design uses for the empty state message.
  static const String secondaryFontFamily = 'Inter';

  /// Family the design uses for the "Add City" field label.
  static const String labelFontFamily = 'Roboto';

  /// Temperature on the detail screen (not part of the Figma frames).
  static const TextStyle displayLarge = TextStyle(
    fontSize: 64,
    fontWeight: FontWeight.w300,
    height: 1.1,
    color: AppColors.textPrimary,
  );

  /// City name on the detail screen (not part of the Figma frames).
  static const TextStyle headlineMedium = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  /// Section titles on the detail screen (not part of the Figma frames).
  static const TextStyle titleLarge = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  /// SemiBold 16/24, +0.15: city name in cards and "No data Found".
  static const TextStyle titleMedium = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 24 / 16,
    letterSpacing: 0.15,
    color: AppColors.textPrimary,
  );

  /// Regular 16/24: text typed in inputs and search suggestions.
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 24 / 16,
    // Explicit 0: otherwise Material's default 0.5 is inherited.
    letterSpacing: 0,
    color: AppColors.textPrimary,
  );

  /// Regular 14/20, +0.25: city description and local time in cards.
  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 20 / 14,
    letterSpacing: 0.25,
    color: AppColors.textPrimary,
  );

  /// Inter Regular 12: empty state message.
  static const TextStyle bodySmall = TextStyle(
    fontFamily: secondaryFontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textMuted,
  );

  /// SemiBold 16: buttons such as "Save City".
  static const TextStyle labelLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );

  /// Regular 12/16, +0.4: floating labels of text fields and captions.
  static const TextStyle labelSmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 16 / 12,
    letterSpacing: 0.4,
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
    bodySmall: bodySmall,
    labelLarge: labelLarge,
    labelSmall: labelSmall,
  );
}

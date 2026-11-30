import 'package:flutter/material.dart';

/// Color tokens read from the "FrontEnd Flutter Test" Figma file.
///
/// Widgets must reference these names (or `Theme.of(context)`) and never
/// raw hex values.
abstract final class AppColors {
  /// Brand blue: FAB, enabled "Save City", focused inputs, active tab.
  static const Color primary = Color(0xFF0086FF);

  /// Text and icon color over [primary].
  static const Color onPrimary = Color(0xFFFFFFFF);

  /// Light blue background of the weather panel inside each city card.
  static const Color primaryContainer = Color(0xFFC9E5FF);

  /// Black background of the top app bar.
  static const Color appBar = Color(0xFF000000);

  /// Text and icon color over [appBar].
  static const Color onAppBar = Color(0xFFFFFFFF);

  /// Default screen background.
  static const Color background = Color(0xFFFFFFFF);

  /// Background for cards, sheets, menus and inputs.
  static const Color surface = Color(0xFFFFFFFF);

  /// Main text color (city names, descriptions, inputs, suggestions).
  static const Color textPrimary = Color(0xFF1D1B20);

  /// Text field labels ("Add City", "Description").
  static const Color textSecondary = Color(0xFF49454F);

  /// Grey of the empty state texts, inactive tab icons and the navigation
  /// bar border.
  static const Color textMuted = Color(0xFF5E5D5D);

  /// Placeholder text of inputs ("Add a description").
  static const Color hint = Color(0xFF999999);

  /// Border of outlined text fields and the sheet drag handle.
  static const Color outline = Color(0xFF79747E);

  /// Border of the city cards.
  static const Color outlineVariant = Color(0xFFCAC4D0);

  /// Background of the disabled "Save City" button.
  static const Color disabled = Color(0xFF999999);

  /// Text color over [disabled].
  static const Color onDisabled = Color(0xFFFFFFFF);

  /// Modal barrier behind the "Add City" sheet (black at 32%).
  static const Color scrim = Color(0x52000000);

  /// Color for error messages and icons.
  static const Color error = Color(0xFFB3261E);

  /// Sunny / hot conditions icon color.
  static const Color weatherSun = Color(0xFFFFB900);

  /// Cloudy / fog conditions icon color.
  static const Color weatherCloud = Color(0xFF78909C);

  /// Rain and storm conditions icon color.
  static const Color weatherRain = Color(0xFF0086FF);

  /// Snow and ice conditions icon color.
  static const Color weatherSnow = Color(0xFF4FC3F7);

  /// Clear / cloudy night conditions icon color.
  static const Color weatherNight = Color(0xFF3949AB);

  /// Top color of the detail screen header gradient.
  static const Color gradientStart = Color(0xFF4FA8FF);

  /// Bottom color of the detail screen header gradient.
  static const Color gradientEnd = Color(0xFF0066D6);

  /// Vertical gradient behind the current conditions on the detail screen.
  static const LinearGradient weatherGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [gradientStart, gradientEnd],
  );
}

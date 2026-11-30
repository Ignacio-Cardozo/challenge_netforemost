import 'package:flutter/material.dart';

/// Color tokens of the design system.
///
/// Values are placeholders to be replaced with the exact Figma tokens when
/// the presentation layer is built; widgets must reference these names (or
/// `Theme.of(context)`) and never raw hex values.
abstract final class AppColors {
  /// Main brand color, used for primary actions and highlights.
  static const Color primary = Color(0xFF4A90E2);

  /// Darker variant of [primary] for pressed states and contrast.
  static const Color primaryDark = Color(0xFF1E3A8A);

  /// Accent color for secondary highlights (e.g. temperature emphasis).
  static const Color accent = Color(0xFFFFC857);

  /// Default screen background.
  static const Color background = Color(0xFFF5F7FA);

  /// Background for cards, sheets and list tiles.
  static const Color surface = Color(0xFFFFFFFF);

  /// Main text color over light backgrounds.
  static const Color textPrimary = Color(0xFF1F2937);

  /// Secondary text color for captions and metadata.
  static const Color textSecondary = Color(0xFF6B7280);

  /// Text and icon color over [primary] or gradient backgrounds.
  static const Color onPrimary = Color(0xFFFFFFFF);

  /// Color for error messages and destructive states.
  static const Color error = Color(0xFFE53935);

  /// Color for dividers and subtle borders.
  static const Color divider = Color(0xFFE5E7EB);

  /// Top color of the weather header gradient.
  static const Color gradientStart = Color(0xFF6DB3F2);

  /// Bottom color of the weather header gradient.
  static const Color gradientEnd = Color(0xFF1E69DE);

  /// Vertical gradient used behind the main weather information.
  static const LinearGradient weatherGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [gradientStart, gradientEnd],
  );
}

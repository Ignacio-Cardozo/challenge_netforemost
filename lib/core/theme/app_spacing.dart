/// Spacing and radius tokens based on a 4-point grid.
///
/// Use these instead of magic numbers so paddings and gaps stay consistent
/// with the Figma layout.
abstract final class AppSpacing {
  /// 4 logical pixels.
  static const double xs = 4;

  /// 8 logical pixels.
  static const double sm = 8;

  /// 12 logical pixels.
  static const double md = 12;

  /// 16 logical pixels; default screen padding.
  static const double lg = 16;

  /// 24 logical pixels.
  static const double xl = 24;

  /// 32 logical pixels.
  static const double xxl = 32;

  /// Corner radius for small elements such as chips and inputs.
  static const double radiusSm = 8;

  /// Corner radius for cards and list tiles.
  static const double radiusMd = 16;

  /// Corner radius for large containers and bottom sheets.
  static const double radiusLg = 24;
}

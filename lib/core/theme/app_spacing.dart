/// Spacing, radius and size tokens read from the Figma file (360 dp wide
/// frames).
abstract final class AppSpacing {
  /// 2 logical pixels: gap between the logo icon and the wordmark.
  static const double xxs = 2;

  /// 4 logical pixels.
  static const double xs = 4;

  /// 8 logical pixels.
  static const double sm = 8;

  /// 12 logical pixels.
  static const double md = 12;

  /// 16 logical pixels: screen padding, card padding, gaps between cards.
  static const double lg = 16;

  /// 24 logical pixels.
  static const double xl = 24;

  /// 32 logical pixels: space above the city list and inside the sheet.
  static const double xxl = 32;

  /// Corner radius for buttons, text fields and the suggestions menu.
  static const double radiusSm = 4;

  /// Corner radius for city cards.
  static const double radiusMd = 12;

  /// Corner radius for the FAB.
  static const double radiusFab = 16;

  /// Top corner radius of the bottom sheet and the detail header.
  static const double radiusLg = 28;

  /// Height of the black app bar.
  static const double appBarHeight = 64;

  /// Inner padding of the app bar around the logo.
  static const double appBarPadding = 15;

  /// Height of the bottom navigation bar.
  static const double navigationBarHeight = 64;

  /// Size of the navigation bar icons.
  static const double navigationIconSize = 32;

  /// Height of primary buttons such as "Save City".
  static const double buttonHeight = 43;

  /// Height of a single-line outlined text field.
  static const double textFieldHeight = 56;

  /// Height of the multi-line "Description" field.
  static const double descriptionFieldHeight = 118;

  /// Height of each suggestion row in the city search menu.
  static const double menuItemHeight = 48;

  /// Minimum height of a city card.
  static const double cityCardMinHeight = 80;

  /// Width of the light blue weather panel of a city card.
  static const double weatherPanelWidth = 92;

  /// Minimum height of the "Add City" sheet body (between its header and
  /// the button), so it does not jump when suggestions appear.
  static const double addCitySheetBodyMinHeight = 312;

  /// Extra space between the FAB and the navigation bar, on top of the
  /// default 16 dp margin (32 dp in total, as in the design).
  static const double fabExtraBottomMargin = 16;

  /// Maximum width of the main content and bottom sheets, so the 360 dp
  /// phone layout stays readable on tablets, desktop and web.
  static const double maxContentWidth = 600;
}

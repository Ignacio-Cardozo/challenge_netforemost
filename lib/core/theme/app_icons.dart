/// Asset paths of the icons exported from the Figma file (Material
/// Symbols Outlined, plus the custom "+" of the FAB).
///
/// Render them with `SvgIcon` so they take the color and size of the
/// ambient `IconTheme`, like regular `Icon`s.
abstract final class AppIcons {
  /// "Home" tab of the bottom navigation bar.
  static const String navHome = 'assets/icons/nav_home.svg';

  /// "Cities" (location pin) tab of the bottom navigation bar.
  static const String navLocation = 'assets/icons/nav_location.svg';

  /// "Profile" tab of the bottom navigation bar.
  static const String navPerson = 'assets/icons/nav_person.svg';

  /// "+" of the add-city floating action button.
  static const String add = 'assets/icons/add.svg';

  /// Circled "x" that clears the "Add City" field.
  static const String cancel = 'assets/icons/cancel.svg';
}

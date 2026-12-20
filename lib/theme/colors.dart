import 'dart:ui';

/// A complete set of colours for one brightness.
class AppPalette {
  const AppPalette({
    required this.brightness,
    required this.background,
    required this.backgroundMid,
    required this.backgroundGlow,
    required this.surface,
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.error,
  });

  final Brightness brightness;
  final Color background;
  final Color backgroundMid;
  final Color backgroundGlow;
  final Color surface;

  /// Fill colour for primary buttons and active switches.
  final Color primary;

  /// Content drawn on top of [primary].
  final Color onPrimary;

  /// Brand colour for text, icons and borders drawn over [background] or
  /// [surface]. Darker than [primary] in the light palette to stay readable.
  final Color accent;

  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color error;

  static const dark = AppPalette(
    brightness: Brightness.dark,
    background: Color(0xFF101914),
    backgroundMid: Color(0xFF12241C),
    backgroundGlow: Color(0xFF1B392B),
    surface: Color(0xFF1C2921),
    primary: Color(0xFFF4C542),
    onPrimary: Color(0xFF101914),
    accent: Color(0xFFF4C542),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFA7B3AB),
    border: Color(0xFF344239),
    error: Color(0xFFE57373),
  );

  static const light = AppPalette(
    brightness: Brightness.light,
    background: Color(0xFFF4F7F3),
    backgroundMid: Color(0xFFEBF2EC),
    backgroundGlow: Color(0xFFDCEADF),
    surface: Color(0xFFFFFFFF),
    primary: Color(0xFFF2B600),
    onPrimary: Color(0xFF101914),
    accent: Color(0xFF8A6100),
    textPrimary: Color(0xFF14201A),
    textSecondary: Color(0xFF55655A),
    border: Color(0xFFC9D4CC),
    error: Color(0xFFC62828),
  );
}

/// Colours of the active palette.
///
/// The values change when the theme changes (see `AppTheme.of`), so they are
/// getters and cannot be used in `const` expressions.
class AppColors {
  AppColors._();

  static AppPalette _palette = AppPalette.dark;

  static AppPalette get palette => _palette;
  static void use(AppPalette palette) => _palette = palette;
  static bool get isDark => _palette.brightness == Brightness.dark;

  static Color get background => _palette.background;
  static Color get backgroundMid => _palette.backgroundMid;
  static Color get backgroundGlow => _palette.backgroundGlow;
  static Color get surface => _palette.surface;
  static Color get primary => _palette.primary;
  static Color get onPrimary => _palette.onPrimary;
  static Color get accent => _palette.accent;
  static Color get textPrimary => _palette.textPrimary;
  static Color get textSecondary => _palette.textSecondary;
  static Color get border => _palette.border;
  static Color get error => _palette.error;
}

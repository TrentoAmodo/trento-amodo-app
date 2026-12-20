import 'package:material_ui/material_ui.dart';

import 'colors.dart';
import 'typography.dart';
import 'spacing.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get dark => of(AppPalette.dark);
  static ThemeData get light => of(AppPalette.light);

  /// Builds the [ThemeData] for [palette] and makes it the active [AppColors]
  /// palette, so that text styles and colours stay consistent with it.
  static ThemeData of(AppPalette palette) {
    AppColors.use(palette);
    final isDark = palette.brightness == Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      brightness: palette.brightness,
      scaffoldBackgroundColor: palette.background,

      colorScheme: isDark
          ? ColorScheme.dark(
              primary: palette.primary,
              onPrimary: palette.onPrimary,
              surface: palette.surface,
              onSurface: palette.textPrimary,
              error: palette.error,
            )
          : ColorScheme.light(
              primary: palette.primary,
              onPrimary: palette.onPrimary,
              surface: palette.surface,
              onSurface: palette.textPrimary,
              error: palette.error,
            ),

      textTheme: TextTheme(
        headlineLarge: AppTypography.heading,
        titleLarge: AppTypography.subheading,
        bodyMedium: AppTypography.body,
        bodySmall: AppTypography.caption,
        labelLarge: AppTypography.button,
      ),

      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: palette.surface,
        contentTextStyle: AppTypography.body.copyWith(fontSize: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: palette.border),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: palette.primary,
          foregroundColor: palette.onPrimary,
          textStyle: AppTypography.button,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}

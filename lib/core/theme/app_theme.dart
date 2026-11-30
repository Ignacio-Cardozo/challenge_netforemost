import 'package:challenge_netforemost/core/theme/app_colors.dart';
import 'package:challenge_netforemost/core/theme/app_spacing.dart';
import 'package:challenge_netforemost/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

/// Builds the app-wide [ThemeData] from the design tokens in [AppColors],
/// [AppTypography] and [AppSpacing].
abstract final class AppTheme {
  /// Scale Flutter's `InputDecorator` applies to a floating label.
  static const double floatingLabelScale = 0.75;

  /// Style of a text field's floating label for the given [states], with
  /// an optional [fontFamily] override (the design uses Roboto for the
  /// "Add City" label).
  ///
  /// `InputDecorator` always paints the floating label at
  /// [floatingLabelScale], so size and letter spacing are divided by it to
  /// render at the design's 12 px / 0.4.
  static TextStyle floatingLabelStyle(
    Set<WidgetState> states, {
    String? fontFamily,
  }) => AppTypography.labelSmall.copyWith(
    fontFamily: fontFamily,
    fontSize: (AppTypography.labelSmall.fontSize ?? 12) / floatingLabelScale,
    letterSpacing:
        (AppTypography.labelSmall.letterSpacing ?? 0) / floatingLabelScale,
    color: states.contains(WidgetState.focused)
        ? AppColors.primary
        : AppColors.textSecondary,
  );

  /// Light theme used by the application.
  static ThemeData get light {
    const fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusSm)),
      borderSide: BorderSide(color: AppColors.outline),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        onPrimary: AppColors.onPrimary,
        primaryContainer: AppColors.primaryContainer,
        secondary: AppColors.primary,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        onSurfaceVariant: AppColors.textSecondary,
        outline: AppColors.outline,
        outlineVariant: AppColors.outlineVariant,
        error: AppColors.error,
        scrim: AppColors.scrim,
      ),
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: AppTypography.fontFamily,
      textTheme: AppTypography.textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.appBar,
        foregroundColor: AppColors.onAppBar,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: AppSpacing.appBarHeight,
        titleSpacing: AppSpacing.appBarPadding,
      ),
      cardTheme: const CardThemeData(
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: AppColors.outlineVariant),
          borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusMd)),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusFab)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          disabledBackgroundColor: AppColors.disabled,
          disabledForegroundColor: AppColors.onDisabled,
          minimumSize: const Size.fromHeight(AppSpacing.buttonHeight),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(
              Radius.circular(AppSpacing.radiusSm),
            ),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: fieldBorder,
        enabledBorder: fieldBorder,
        // The design draws the focused outline 3 dp wide.
        focusedBorder: fieldBorder.copyWith(
          borderSide: const BorderSide(color: AppColors.primary, width: 3),
        ),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        floatingLabelStyle: const WidgetStateTextStyle.resolveWith(
          AppTheme.floatingLabelStyle,
        ),
        hintStyle: AppTypography.bodyLarge.copyWith(color: AppColors.hint),
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.primary,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: AppColors.scrim,
        // The sheet draws its own 36 dp header, as in the design.
        showDragHandle: false,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusLg),
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
      ),
    );
  }
}

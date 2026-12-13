import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/core/theme/app_colors.dart';
import 'package:uts_powerzone/core/theme/app_glass_tokens.dart';
import 'package:uts_powerzone/core/theme/app_spacing.dart';
import 'package:uts_powerzone/core/theme/app_typography.dart';

/// Construccion centralizada de los temas claro y oscuro de UTS POWER ZONE.
abstract final class AppTheme {
  static ThemeData light() => _buildTheme(
    brightness: Brightness.light,
    colors: PzColorTheme.light,
    glass: PzGlassTheme.light,
  );

  static ThemeData dark() => _buildTheme(
    brightness: Brightness.dark,
    colors: PzColorTheme.dark,
    glass: PzGlassTheme.dark,
  );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required PzColorTheme colors,
    required PzGlassTheme glass,
  }) {
    final bool isDark = brightness == Brightness.dark;
    final TextTheme textTheme = AppTypography.buildTextTheme(
      primaryText: colors.textPrimary,
      secondaryText: colors.textSecondary,
    );

    final ColorScheme colorScheme = ColorScheme(
      brightness: brightness,
      primary: colors.brandPrimary,
      onPrimary: colors.onBrandPrimary,
      primaryContainer: isDark
          ? AppPalette.forest
          : AppPalette.lightSuccessContainer,
      onPrimaryContainer: isDark ? AppPalette.darkInk : AppPalette.forest,
      secondary: colors.brandSecondary,
      onSecondary: colors.onBrandSecondary,
      secondaryContainer: colors.surfaceWarm,
      onSecondaryContainer: colors.onSurfaceWarm,
      tertiary: colors.accentWine,
      onTertiary: colors.onAccentWine,
      tertiaryContainer: colors.infoContainer,
      onTertiaryContainer: colors.onInfoContainer,
      error: colors.error,
      onError: isDark ? AppPalette.darkBackground : AppPalette.white,
      errorContainer: colors.errorContainer,
      onErrorContainer: colors.onErrorContainer,
      surface: colors.surface,
      onSurface: colors.textPrimary,
      onSurfaceVariant: colors.textSecondary,
      outline: colors.border,
      outlineVariant: colors.border.withValues(alpha: 0.65),
      surfaceContainerLowest: colors.background,
      surfaceContainerLow: colors.surfaceSubtle,
      surfaceContainer: colors.surface,
      surfaceContainerHigh: colors.surfaceSubtle,
      surfaceContainerHighest: colors.surfaceWarm,
      shadow: glass.shadowColor,
      scrim: AppPalette.night.withValues(alpha: 0.55),
      inverseSurface: isDark ? AppPalette.smokeWhite : AppPalette.night,
      onInverseSurface: isDark ? AppPalette.ink : AppPalette.smokeWhite,
      inversePrimary: colors.brandHighlight,
    );

    final OutlinedBorder buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.background,
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[colors, glass],
      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleMedium,
        iconTheme: IconThemeData(color: colors.textPrimary, size: 22),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.brandPrimary,
          foregroundColor: colors.onBrandPrimary,
          disabledBackgroundColor: colors.disabledSurface,
          disabledForegroundColor: colors.disabledText,
          minimumSize: const Size(
            AppSpacing.minTouchTarget,
            AppSpacing.primaryButtonHeight,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s20,
            vertical: AppSpacing.s12,
          ),
          elevation: AppSpacing.elevationNone,
          shape: buttonShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.brandHighlight,
          disabledForegroundColor: colors.textSecondary,
          backgroundColor: colors.surface,
          minimumSize: const Size(
            AppSpacing.minTouchTarget,
            AppSpacing.primaryButtonHeight,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s20,
            vertical: AppSpacing.s12,
          ),
          side: BorderSide(color: colors.border, width: AppSpacing.borderThin),
          shape: buttonShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.brandHighlight,
          minimumSize: const Size(
            AppSpacing.minTouchTarget,
            AppSpacing.minTouchTarget,
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        labelStyle: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
        hintStyle: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
        errorStyle: textTheme.bodySmall?.copyWith(color: colors.error),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(color: colors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(color: colors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(
            color: colors.info,
            width: AppSpacing.borderFocus,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(
            color: colors.error,
            width: AppSpacing.borderFocus,
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colors.border,
        thickness: AppSpacing.borderThin,
        space: AppSpacing.s16,
      ),
      iconTheme: IconThemeData(color: colors.textPrimary, size: 22),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.brandHighlight,
        linearTrackColor: colors.surfaceSubtle,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark
            ? AppPalette.darkSurfaceElevated
            : AppPalette.night,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: AppPalette.smokeWhite,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
      ),
    );
  }
}

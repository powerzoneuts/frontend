import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone_dashboard/app/theme/dash_colors.dart';

abstract final class DashSpacing {
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;

  static const double radiusSm = 12;
  static const double radiusMd = 16;
  static const double radiusLg = 20;
  static const double radiusPill = 999;

  static const double sidebarWidth = 256;
  static const double compactBreakpoint = 920;
}

abstract final class DashTheme {
  static ThemeData light() => _build(Brightness.light, DashColorTheme.light);
  static ThemeData dark() => _build(Brightness.dark, DashColorTheme.dark);

  static ThemeData _build(Brightness brightness, DashColorTheme c) {
    final TextTheme textTheme = const TextTheme(
      headlineLarge: TextStyle(
        fontFamily: 'Manrope',
        fontSize: 30,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
      ),
      headlineSmall: TextStyle(
        fontFamily: 'Manrope',
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      titleLarge: TextStyle(
        fontFamily: 'Manrope',
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: TextStyle(
        fontFamily: 'Manrope',
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'DM Sans',
        fontSize: 15,
        fontWeight: FontWeight.w400,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'DM Sans',
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ),
      bodySmall: TextStyle(
        fontFamily: 'DM Sans',
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      labelLarge: TextStyle(
        fontFamily: 'DM Sans',
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    ).apply(bodyColor: c.textPrimary, displayColor: c.textPrimary);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: 'DM Sans',
      scaffoldBackgroundColor: c.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: DashPalette.forest,
        brightness: brightness,
        primary: c.brandPrimary,
        onPrimary: c.onBrandPrimary,
        surface: c.surface,
        error: c.error,
      ),
      textTheme: textTheme,
      cardColor: c.surface,
      dividerColor: c.border,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surfaceSubtle,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DashSpacing.radiusSm),
          borderSide: BorderSide(color: c.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DashSpacing.radiusSm),
          borderSide: BorderSide(color: c.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DashSpacing.radiusSm),
          borderSide: BorderSide(color: c.brandPrimary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
      ),
      extensions: <ThemeExtension<dynamic>>[c],
    );
  }
}

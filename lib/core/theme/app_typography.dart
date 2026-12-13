import 'package:material_ui/material_ui.dart';

/// Escala tipografica oficial basada en Manrope (titulos) y DM Sans (cuerpo).
///
/// Respeta la configuracion de escalado de texto del sistema Android.
abstract final class AppTypography {
  static const String displayFontFamily = 'Manrope';
  static const String bodyFontFamily = 'DM Sans';

  static TextTheme buildTextTheme({
    required Color primaryText,
    required Color secondaryText,
  }) {
    return TextTheme(
      // Titulo principal (30-32 sp)
      displaySmall: TextStyle(
        fontFamily: displayFontFamily,
        fontSize: 31,
        fontWeight: FontWeight.w700,
        height: 1.15,
        letterSpacing: -0.6,
        color: primaryText,
      ),
      headlineLarge: TextStyle(
        fontFamily: displayFontFamily,
        fontSize: 30,
        fontWeight: FontWeight.w700,
        height: 1.18,
        letterSpacing: -0.5,
        color: primaryText,
      ),
      // Encabezado (22-24 sp)
      headlineMedium: TextStyle(
        fontFamily: displayFontFamily,
        fontSize: 23,
        fontWeight: FontWeight.w700,
        height: 1.24,
        letterSpacing: -0.3,
        color: primaryText,
      ),
      headlineSmall: TextStyle(
        fontFamily: displayFontFamily,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.26,
        letterSpacing: -0.2,
        color: primaryText,
      ),
      titleLarge: TextStyle(
        fontFamily: displayFontFamily,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.25,
        color: primaryText,
      ),
      titleMedium: TextStyle(
        fontFamily: displayFontFamily,
        fontSize: 17,
        fontWeight: FontWeight.w700,
        height: 1.32,
        color: primaryText,
      ),
      titleSmall: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: primaryText,
      ),
      // Texto normal (16 sp)
      bodyLarge: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: primaryText,
      ),
      // Texto secundario (14 sp)
      bodyMedium: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.48,
        color: secondaryText,
      ),
      // Metadatos (13-14 sp)
      bodySmall: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 13,
        fontWeight: FontWeight.w500,
        height: 1.4,
        color: secondaryText,
      ),
      labelLarge: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: 0.1,
        color: primaryText,
      ),
      labelMedium: TextStyle(
        fontFamily: bodyFontFamily,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 1.25,
        letterSpacing: 0.2,
        color: secondaryText,
      ),
      labelSmall: TextStyle(
        fontFamily: displayFontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: 0.8,
        color: secondaryText,
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

/// Paleta cromatica oficial del prototipo Hatchable para UTS POWER ZONE.
///
/// Nota: Estos valores corresponden al sistema visual de Hatchable
/// (version de referencia 15, proj_i9Rh6GBBA83J) y no se presentan
/// como valores certificados del manual institucional UTS.
abstract final class AppPalette {
  // Tokens exactos del prototipo Hatchable
  static const Color forest = Color(0xFF173F35);
  static const Color forestSecondary = Color(0xFF24584A);
  static const Color wine = Color(0xFF6B2438);
  static const Color cream = Color(0xFFF1E7D2);
  static const Color night = Color(0xFF0D2230);
  static const Color digitalBlue = Color(0xFF4EA6D8);
  static const Color smokeWhite = Color(0xFFF7F8F4);
  static const Color success = Color(0xFF23845D);
  static const Color error = Color(0xFFB54736);
  static const Color ink = Color(0xFF152720);
  static const Color muted = Color(0xFF66756E);
  static const Color border = Color(0xFFDCE4DC);

  // Tokens derivados del sistema original para superficies y contraste WCAG AA
  static const Color white = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFEEF2EB);
  static const Color lightInfoContainer = Color(0xFFE5F3FA);
  static const Color lightSuccessContainer = Color(0xFFE1F2E8);
  static const Color lightOnSuccessContainer = Color(0xFF174E38);
  static const Color lightWarning = Color(0xFF9C6615);
  static const Color lightWarningContainer = Color(0xFFF7EEDB);
  static const Color lightOnWarningContainer = Color(0xFF5D3B08);
  static const Color lightErrorContainer = Color(0xFFF7E6E3);
  static const Color lightOnErrorContainer = Color(0xFF7A291D);
  static const Color lightHeroStart = Color(0xFF102E27);
  static const Color lightHeroEnd = Color(0xFF214C40);
  static const Color lightDisabledSurface = Color(0xFFE7ECE7);
  static const Color lightDisabledText = Color(0xFF7C8A83);

  // Derivados de modo oscuro basados en Night (#0D2230) y Hatchable dark mode
  static const Color darkBackground = Color(0xFF101A16);
  static const Color darkSurface = Color(0xFF15231D);
  static const Color darkSurfaceElevated = Color(0xFF1D2E27);
  static const Color darkInk = Color(0xFFEDF5ED);
  static const Color darkMuted = Color(0xFFB5C6BA);
  static const Color darkBorder = Color(0xFF2A3E35);
  static const Color darkBrandHighlight = Color(0xFF8CD2B3);
  static const Color darkBrandSecondary = Color(0xFF2D6C5B);
  static const Color darkAccentWine = Color(0xFFD88A9E);
  static const Color darkOnAccentWine = Color(0xFF2A0B14);
  static const Color darkInfoContainer = Color(0xFF133447);
  static const Color darkOnInfoContainer = Color(0xFFCBE9F9);
  static const Color darkSuccess = Color(0xFF5BC496);
  static const Color darkSuccessContainer = Color(0xFF173B2D);
  static const Color darkOnSuccessContainer = Color(0xFFC9EEDB);
  static const Color darkWarning = Color(0xFFE3B15B);
  static const Color darkWarningContainer = Color(0xFF3E2D12);
  static const Color darkOnWarningContainer = Color(0xFFF8E3BA);
  static const Color darkError = Color(0xFFE5806E);
  static const Color darkErrorContainer = Color(0xFF441C16);
  static const Color darkOnErrorContainer = Color(0xFFFAD5CE);
  static const Color darkDisabledSurface = Color(0xFF1A2822);
  static const Color darkDisabledText = Color(0xFF73847A);
}

/// Tokens semanticos independientes por tema (claro / oscuro).
@immutable
class PzColorTheme extends ThemeExtension<PzColorTheme> {
  const PzColorTheme({
    required this.background,
    required this.surface,
    required this.surfaceSubtle,
    required this.surfaceWarm,
    required this.onSurfaceWarm,
    required this.brandPrimary,
    required this.onBrandPrimary,
    required this.brandHighlight,
    required this.brandSecondary,
    required this.onBrandSecondary,
    required this.accentWine,
    required this.onAccentWine,
    required this.info,
    required this.infoContainer,
    required this.onInfoContainer,
    required this.success,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.error,
    required this.errorContainer,
    required this.onErrorContainer,
    required this.disabledSurface,
    required this.disabledText,
    required this.focusRing,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.heroStart,
    required this.heroMiddle,
    required this.heroEnd,
  });

  final Color background;
  final Color surface;
  final Color surfaceSubtle;
  final Color surfaceWarm;
  final Color onSurfaceWarm;
  final Color brandPrimary;
  final Color onBrandPrimary;
  final Color brandHighlight;
  final Color brandSecondary;
  final Color onBrandSecondary;
  final Color accentWine;
  final Color onAccentWine;
  final Color info;
  final Color infoContainer;
  final Color onInfoContainer;
  final Color success;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color error;
  final Color errorContainer;
  final Color onErrorContainer;
  final Color disabledSurface;
  final Color disabledText;
  final Color focusRing;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color heroStart;
  final Color heroMiddle;
  final Color heroEnd;

  static const PzColorTheme light = PzColorTheme(
    background: AppPalette.smokeWhite,
    surface: AppPalette.white,
    surfaceSubtle: AppPalette.lightSurfaceAlt,
    surfaceWarm: AppPalette.cream,
    onSurfaceWarm: AppPalette.ink,
    brandPrimary: AppPalette.forest,
    onBrandPrimary: AppPalette.white,
    brandHighlight: AppPalette.forest,
    brandSecondary: AppPalette.forestSecondary,
    onBrandSecondary: AppPalette.white,
    accentWine: AppPalette.wine,
    onAccentWine: AppPalette.white,
    info: AppPalette.digitalBlue,
    infoContainer: AppPalette.lightInfoContainer,
    onInfoContainer: AppPalette.night,
    success: AppPalette.success,
    successContainer: AppPalette.lightSuccessContainer,
    onSuccessContainer: AppPalette.lightOnSuccessContainer,
    warning: AppPalette.lightWarning,
    warningContainer: AppPalette.lightWarningContainer,
    onWarningContainer: AppPalette.lightOnWarningContainer,
    error: AppPalette.error,
    errorContainer: AppPalette.lightErrorContainer,
    onErrorContainer: AppPalette.lightOnErrorContainer,
    disabledSurface: AppPalette.lightDisabledSurface,
    disabledText: AppPalette.lightDisabledText,
    focusRing: AppPalette.digitalBlue,
    textPrimary: AppPalette.ink,
    textSecondary: AppPalette.muted,
    border: AppPalette.border,
    heroStart: AppPalette.lightHeroStart,
    heroMiddle: AppPalette.forest,
    heroEnd: AppPalette.lightHeroEnd,
  );

  static const PzColorTheme dark = PzColorTheme(
    background: AppPalette.darkBackground,
    surface: AppPalette.darkSurface,
    surfaceSubtle: AppPalette.darkSurfaceElevated,
    surfaceWarm: AppPalette.night,
    onSurfaceWarm: AppPalette.cream,
    brandPrimary: AppPalette.forestSecondary,
    onBrandPrimary: AppPalette.white,
    brandHighlight: AppPalette.darkBrandHighlight,
    brandSecondary: AppPalette.darkBrandSecondary,
    onBrandSecondary: AppPalette.white,
    accentWine: AppPalette.darkAccentWine,
    onAccentWine: AppPalette.darkOnAccentWine,
    info: AppPalette.digitalBlue,
    infoContainer: AppPalette.darkInfoContainer,
    onInfoContainer: AppPalette.darkOnInfoContainer,
    success: AppPalette.darkSuccess,
    successContainer: AppPalette.darkSuccessContainer,
    onSuccessContainer: AppPalette.darkOnSuccessContainer,
    warning: AppPalette.darkWarning,
    warningContainer: AppPalette.darkWarningContainer,
    onWarningContainer: AppPalette.darkOnWarningContainer,
    error: AppPalette.darkError,
    errorContainer: AppPalette.darkErrorContainer,
    onErrorContainer: AppPalette.darkOnErrorContainer,
    disabledSurface: AppPalette.darkDisabledSurface,
    disabledText: AppPalette.darkDisabledText,
    focusRing: AppPalette.digitalBlue,
    textPrimary: AppPalette.darkInk,
    textSecondary: AppPalette.darkMuted,
    border: AppPalette.darkBorder,
    heroStart: AppPalette.night,
    heroMiddle: AppPalette.darkBackground,
    heroEnd: AppPalette.forest,
  );

  @override
  PzColorTheme copyWith({
    Color? background,
    Color? surface,
    Color? surfaceSubtle,
    Color? surfaceWarm,
    Color? onSurfaceWarm,
    Color? brandPrimary,
    Color? onBrandPrimary,
    Color? brandHighlight,
    Color? brandSecondary,
    Color? onBrandSecondary,
    Color? accentWine,
    Color? onAccentWine,
    Color? info,
    Color? infoContainer,
    Color? onInfoContainer,
    Color? success,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? error,
    Color? errorContainer,
    Color? onErrorContainer,
    Color? disabledSurface,
    Color? disabledText,
    Color? focusRing,
    Color? textPrimary,
    Color? textSecondary,
    Color? border,
    Color? heroStart,
    Color? heroMiddle,
    Color? heroEnd,
  }) {
    return PzColorTheme(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      surfaceWarm: surfaceWarm ?? this.surfaceWarm,
      onSurfaceWarm: onSurfaceWarm ?? this.onSurfaceWarm,
      brandPrimary: brandPrimary ?? this.brandPrimary,
      onBrandPrimary: onBrandPrimary ?? this.onBrandPrimary,
      brandHighlight: brandHighlight ?? this.brandHighlight,
      brandSecondary: brandSecondary ?? this.brandSecondary,
      onBrandSecondary: onBrandSecondary ?? this.onBrandSecondary,
      accentWine: accentWine ?? this.accentWine,
      onAccentWine: onAccentWine ?? this.onAccentWine,
      info: info ?? this.info,
      infoContainer: infoContainer ?? this.infoContainer,
      onInfoContainer: onInfoContainer ?? this.onInfoContainer,
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      error: error ?? this.error,
      errorContainer: errorContainer ?? this.errorContainer,
      onErrorContainer: onErrorContainer ?? this.onErrorContainer,
      disabledSurface: disabledSurface ?? this.disabledSurface,
      disabledText: disabledText ?? this.disabledText,
      focusRing: focusRing ?? this.focusRing,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      border: border ?? this.border,
      heroStart: heroStart ?? this.heroStart,
      heroMiddle: heroMiddle ?? this.heroMiddle,
      heroEnd: heroEnd ?? this.heroEnd,
    );
  }

  @override
  PzColorTheme lerp(covariant ThemeExtension<PzColorTheme>? other, double t) {
    if (other is! PzColorTheme) return this;
    return PzColorTheme(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      surfaceWarm: Color.lerp(surfaceWarm, other.surfaceWarm, t)!,
      onSurfaceWarm: Color.lerp(onSurfaceWarm, other.onSurfaceWarm, t)!,
      brandPrimary: Color.lerp(brandPrimary, other.brandPrimary, t)!,
      onBrandPrimary: Color.lerp(onBrandPrimary, other.onBrandPrimary, t)!,
      brandHighlight: Color.lerp(brandHighlight, other.brandHighlight, t)!,
      brandSecondary: Color.lerp(brandSecondary, other.brandSecondary, t)!,
      onBrandSecondary: Color.lerp(
        onBrandSecondary,
        other.onBrandSecondary,
        t,
      )!,
      accentWine: Color.lerp(accentWine, other.accentWine, t)!,
      onAccentWine: Color.lerp(onAccentWine, other.onAccentWine, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
      onInfoContainer: Color.lerp(onInfoContainer, other.onInfoContainer, t)!,
      success: Color.lerp(success, other.success, t)!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      onSuccessContainer: Color.lerp(
        onSuccessContainer,
        other.onSuccessContainer,
        t,
      )!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      onWarningContainer: Color.lerp(
        onWarningContainer,
        other.onWarningContainer,
        t,
      )!,
      error: Color.lerp(error, other.error, t)!,
      errorContainer: Color.lerp(errorContainer, other.errorContainer, t)!,
      onErrorContainer: Color.lerp(
        onErrorContainer,
        other.onErrorContainer,
        t,
      )!,
      disabledSurface: Color.lerp(disabledSurface, other.disabledSurface, t)!,
      disabledText: Color.lerp(disabledText, other.disabledText, t)!,
      focusRing: Color.lerp(focusRing, other.focusRing, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      border: Color.lerp(border, other.border, t)!,
      heroStart: Color.lerp(heroStart, other.heroStart, t)!,
      heroMiddle: Color.lerp(heroMiddle, other.heroMiddle, t)!,
      heroEnd: Color.lerp(heroEnd, other.heroEnd, t)!,
    );
  }
}

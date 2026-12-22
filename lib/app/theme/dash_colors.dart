import 'package:material_ui/material_ui.dart';

/// Paleta institucional exacta de UTS POWER ZONE (Premium Fitness Liquid Glass v1.0).
///
/// Alineada con el repositorio móvil (`frontend/lib/core/theme/app_colors.dart`).
abstract final class DashPalette {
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

  static const Color darkBackground = Color(0xFF101A16);
  static const Color darkSurface = Color(0xFF15231D);
  static const Color darkSurfaceElevated = Color(0xFF1D2E27);
  static const Color darkInk = Color(0xFFEDF5ED);
  static const Color darkMuted = Color(0xFFB5C6BA);
  static const Color darkBorder = Color(0xFF2A3E35);
  static const Color darkBrandHighlight = Color(0xFF8CD2B3);
  static const Color darkAccentWine = Color(0xFFD88A9E);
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
}

@immutable
class DashColorTheme extends ThemeExtension<DashColorTheme> {
  const DashColorTheme({
    required this.background,
    required this.surface,
    required this.surfaceSubtle,
    required this.sidebarBg,
    required this.brandPrimary,
    required this.onBrandPrimary,
    required this.brandHighlight,
    required this.accentWine,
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
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
  });

  final Color background;
  final Color surface;
  final Color surfaceSubtle;
  final Color sidebarBg;
  final Color brandPrimary;
  final Color onBrandPrimary;
  final Color brandHighlight;
  final Color accentWine;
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
  final Color textPrimary;
  final Color textSecondary;
  final Color border;

  static const DashColorTheme light = DashColorTheme(
    background: DashPalette.smokeWhite,
    surface: DashPalette.white,
    surfaceSubtle: DashPalette.lightSurfaceAlt,
    sidebarBg: Color(0xFFEFF3EC),
    brandPrimary: DashPalette.forest,
    onBrandPrimary: DashPalette.white,
    brandHighlight: DashPalette.forestSecondary,
    accentWine: DashPalette.wine,
    info: DashPalette.digitalBlue,
    infoContainer: DashPalette.lightInfoContainer,
    onInfoContainer: DashPalette.night,
    success: DashPalette.success,
    successContainer: DashPalette.lightSuccessContainer,
    onSuccessContainer: DashPalette.lightOnSuccessContainer,
    warning: DashPalette.lightWarning,
    warningContainer: DashPalette.lightWarningContainer,
    onWarningContainer: DashPalette.lightOnWarningContainer,
    error: DashPalette.error,
    errorContainer: DashPalette.lightErrorContainer,
    onErrorContainer: DashPalette.lightOnErrorContainer,
    textPrimary: DashPalette.ink,
    textSecondary: DashPalette.muted,
    border: DashPalette.border,
  );

  static const DashColorTheme dark = DashColorTheme(
    background: DashPalette.darkBackground,
    surface: DashPalette.darkSurface,
    surfaceSubtle: DashPalette.darkSurfaceElevated,
    sidebarBg: Color(0xFF121F19),
    brandPrimary: DashPalette.darkBrandHighlight,
    onBrandPrimary: DashPalette.ink,
    brandHighlight: DashPalette.darkBrandHighlight,
    accentWine: DashPalette.darkAccentWine,
    info: DashPalette.digitalBlue,
    infoContainer: DashPalette.darkInfoContainer,
    onInfoContainer: DashPalette.darkOnInfoContainer,
    success: DashPalette.darkSuccess,
    successContainer: DashPalette.darkSuccessContainer,
    onSuccessContainer: DashPalette.darkOnSuccessContainer,
    warning: DashPalette.darkWarning,
    warningContainer: DashPalette.darkWarningContainer,
    onWarningContainer: DashPalette.darkOnWarningContainer,
    error: DashPalette.darkError,
    errorContainer: DashPalette.darkErrorContainer,
    onErrorContainer: DashPalette.darkOnErrorContainer,
    textPrimary: DashPalette.darkInk,
    textSecondary: DashPalette.darkMuted,
    border: DashPalette.darkBorder,
  );

  @override
  DashColorTheme copyWith({Color? background}) => this;

  @override
  DashColorTheme lerp(
    covariant ThemeExtension<DashColorTheme>? other,
    double t,
  ) {
    if (other is! DashColorTheme) return this;
    return t < 0.5 ? this : other;
  }
}

extension DashColorThemeContext on BuildContext {
  DashColorTheme get dashColors =>
      Theme.of(this).extension<DashColorTheme>() ?? DashColorTheme.light;
}

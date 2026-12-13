/// Tokens centralizados de espaciado, geometria, dimensiones y duraciones.
///
/// Unidad base: 4 dp.
abstract final class AppSpacing {
  static const double base = 4;

  // Escala de espaciado
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s40 = 40;
  static const double s48 = 48;

  // Margenes y separaciones de pantalla (20-24 dp)
  static const double screenHorizontal = s20;
  static const double screenVertical = s24;
  static const double sectionGap = s20;
  static const double cardPadding = s20;

  // Radios de componentes (16-24 dp)
  static const double radiusSm = s12;
  static const double radiusMd = s16;
  static const double radiusLg = s20;
  static const double radiusXl = s24;
  static const double radiusPill = 999;

  // Dimensiones tactiles y de botones
  static const double primaryButtonHeight = 52;
  static const double minTouchTarget = s48;
  static const double borderThin = 1;
  static const double borderFocus = 1.5;

  // Elevaciones
  static const double elevationNone = 0;
  static const double elevationLow = 2;
  static const double elevationFloating = 8;

  // Duraciones de microanimaciones (180-260 ms)
  static const Duration animFast = Duration(milliseconds: 180);
  static const Duration animMedium = Duration(milliseconds: 220);
  static const Duration animSlow = Duration(milliseconds: 260);
}

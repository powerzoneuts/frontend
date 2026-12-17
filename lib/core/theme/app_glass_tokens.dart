import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/core/theme/app_colors.dart';
import 'package:uts_powerzone/core/theme/app_spacing.dart';

/// Intensidades disponibles del material Fresh Apple Liquid Glass.
///
/// - [light]: vidrio sutil para chips, controles ligeros e insignias.
/// - [regular]: vidrio equilibrado para tarjetas y paneles contextuales.
/// - [elevated]: vidrio destacado para navegacion flotante, dialogos y hojas.
enum PzGlassVariant { light, regular, elevated }

/// Parametros resueltos para pintar una instancia especifica de vidrio.
@immutable
class PzGlassStyle {
  const PzGlassStyle({
    required this.blurSigma,
    required this.fillStart,
    required this.fillEnd,
    required this.borderColor,
    required this.specularColor,
    required this.shadowColor,
    required this.shadowBlurRadius,
    required this.shadowOffsetY,
    required this.borderRadius,
    required this.borderWidth,
  });

  final double blurSigma;
  final Color fillStart;
  final Color fillEnd;
  final Color borderColor;
  final Color specularColor;
  final Color shadowColor;
  final double shadowBlurRadius;
  final double shadowOffsetY;
  final double borderRadius;
  final double borderWidth;
}

/// Parametros centralizados para superficies Fresh Apple Liquid Glass.
///
/// Representa una adaptacion visual en Flutter fiel al estilo de Hatchable;
/// no reproduce tecnologia propietaria del sistema operativo de Apple.
@immutable
class PzGlassTheme extends ThemeExtension<PzGlassTheme> {
  const PzGlassTheme({
    required this.blurSigma,
    required this.surfaceOpacity,
    required this.fillStart,
    required this.fillEnd,
    required this.borderColor,
    required this.specularColor,
    required this.shadowColor,
    required this.shadowBlurRadius,
    required this.shadowOffsetY,
    required this.borderRadius,
    required this.borderWidth,
    required this.isDark,
  });

  final double blurSigma;
  final double surfaceOpacity;
  final Color fillStart;
  final Color fillEnd;
  final Color borderColor;
  final Color specularColor;
  final Color shadowColor;
  final double shadowBlurRadius;
  final double shadowOffsetY;
  final double borderRadius;
  final double borderWidth;
  final bool isDark;

  static const PzGlassTheme light = PzGlassTheme(
    blurSigma: 20,
    surfaceOpacity: 0.68,
    fillStart: Color(0xB8FFFFFF),
    fillEnd: Color(0x7AEAF2EC),
    borderColor: Color(0xFAFFFFFF),
    specularColor: Color(0xE6FFFFFF),
    shadowColor: Color(0x220D2230),
    shadowBlurRadius: 26,
    shadowOffsetY: 10,
    borderRadius: AppSpacing.radiusLg,
    borderWidth: 1.2,
    isDark: false,
  );

  static const PzGlassTheme dark = PzGlassTheme(
    blurSigma: 20,
    surfaceOpacity: 0.22,
    fillStart: Color(0x3DFFFFFF),
    fillEnd: Color(0x1E173F35),
    borderColor: Color(0x52EDF5ED),
    specularColor: Color(0x66FFFFFF),
    shadowColor: Color(0x66000000),
    shadowBlurRadius: 28,
    shadowOffsetY: 10,
    borderRadius: AppSpacing.radiusLg,
    borderWidth: 1.2,
    isDark: true,
  );

  /// Resuelve los valores visuales segun variante, contraste y transparencia.
  PzGlassStyle resolve(
    PzGlassVariant variant, {
    bool highContrast = false,
    bool reduceTransparency = false,
    Color? tintColor,
  }) {
    final double sigmaMultiplier = switch (variant) {
      PzGlassVariant.light => 0.72,
      PzGlassVariant.regular => 1.0,
      PzGlassVariant.elevated => 1.35,
    };

    final double alphaBoost = switch (variant) {
      PzGlassVariant.light => isDark ? 0.85 : 0.80,
      PzGlassVariant.regular => 1.0,
      PzGlassVariant.elevated => isDark ? 1.25 : 1.06,
    };

    Color resolvedStart = fillStart;
    Color resolvedEnd = fillEnd;
    Color resolvedBorder = borderColor;

    if (reduceTransparency) {
      resolvedStart = isDark
          ? AppPalette.darkSurfaceElevated
          : AppPalette.white;
      resolvedEnd = isDark
          ? AppPalette.darkSurface
          : AppPalette.lightSurfaceAlt;
      resolvedBorder = isDark ? AppPalette.darkBorder : AppPalette.border;
    } else if (highContrast) {
      resolvedStart = isDark
          ? AppPalette.darkSurfaceElevated.withValues(alpha: 0.92)
          : AppPalette.white.withValues(alpha: 0.94);
      resolvedEnd = isDark
          ? AppPalette.darkSurface.withValues(alpha: 0.88)
          : AppPalette.lightSurfaceAlt.withValues(alpha: 0.90);
      resolvedBorder = isDark
          ? AppPalette.darkInk.withValues(alpha: 0.42)
          : AppPalette.forest.withValues(alpha: 0.28);
    } else {
      resolvedStart = fillStart.withValues(
        alpha: (fillStart.a * alphaBoost).clamp(0.08, 0.94),
      );
      resolvedEnd = fillEnd.withValues(
        alpha: (fillEnd.a * alphaBoost).clamp(0.06, 0.88),
      );
    }

    if (tintColor != null) {
      final double tintBlend = reduceTransparency ? 0.14 : 0.18;
      resolvedStart = Color.lerp(resolvedStart, tintColor, tintBlend)!;
      resolvedEnd = Color.lerp(resolvedEnd, tintColor, tintBlend * 0.85)!;
    }

    final double resolvedRadius = switch (variant) {
      PzGlassVariant.light => AppSpacing.radiusMd,
      PzGlassVariant.regular => borderRadius,
      PzGlassVariant.elevated => AppSpacing.radiusXl,
    };

    final double resolvedShadowBlur = switch (variant) {
      PzGlassVariant.light => 12,
      PzGlassVariant.regular => shadowBlurRadius,
      PzGlassVariant.elevated => 28,
    };

    return PzGlassStyle(
      blurSigma: reduceTransparency ? 0 : blurSigma * sigmaMultiplier,
      fillStart: resolvedStart,
      fillEnd: resolvedEnd,
      borderColor: resolvedBorder,
      specularColor: reduceTransparency
          ? resolvedBorder.withValues(alpha: 0.4)
          : specularColor,
      shadowColor: shadowColor,
      shadowBlurRadius: resolvedShadowBlur,
      shadowOffsetY: variant == PzGlassVariant.light ? 4 : shadowOffsetY,
      borderRadius: resolvedRadius,
      borderWidth: highContrast ? 1.3 : borderWidth,
    );
  }

  @override
  PzGlassTheme copyWith({
    double? blurSigma,
    double? surfaceOpacity,
    Color? fillStart,
    Color? fillEnd,
    Color? borderColor,
    Color? specularColor,
    Color? shadowColor,
    double? shadowBlurRadius,
    double? shadowOffsetY,
    double? borderRadius,
    double? borderWidth,
    bool? isDark,
  }) {
    return PzGlassTheme(
      blurSigma: blurSigma ?? this.blurSigma,
      surfaceOpacity: surfaceOpacity ?? this.surfaceOpacity,
      fillStart: fillStart ?? this.fillStart,
      fillEnd: fillEnd ?? this.fillEnd,
      borderColor: borderColor ?? this.borderColor,
      specularColor: specularColor ?? this.specularColor,
      shadowColor: shadowColor ?? this.shadowColor,
      shadowBlurRadius: shadowBlurRadius ?? this.shadowBlurRadius,
      shadowOffsetY: shadowOffsetY ?? this.shadowOffsetY,
      borderRadius: borderRadius ?? this.borderRadius,
      borderWidth: borderWidth ?? this.borderWidth,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  PzGlassTheme lerp(covariant ThemeExtension<PzGlassTheme>? other, double t) {
    if (other is! PzGlassTheme) return this;
    return PzGlassTheme(
      blurSigma: lerpDouble(blurSigma, other.blurSigma, t)!,
      surfaceOpacity: lerpDouble(surfaceOpacity, other.surfaceOpacity, t)!,
      fillStart: Color.lerp(fillStart, other.fillStart, t)!,
      fillEnd: Color.lerp(fillEnd, other.fillEnd, t)!,
      borderColor: Color.lerp(borderColor, other.borderColor, t)!,
      specularColor: Color.lerp(specularColor, other.specularColor, t)!,
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t)!,
      shadowBlurRadius: lerpDouble(
        shadowBlurRadius,
        other.shadowBlurRadius,
        t,
      )!,
      shadowOffsetY: lerpDouble(shadowOffsetY, other.shadowOffsetY, t)!,
      borderRadius: lerpDouble(borderRadius, other.borderRadius, t)!,
      borderWidth: lerpDouble(borderWidth, other.borderWidth, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

/// Acceso tipado a las extensiones de tema de UTS POWER ZONE.
extension PzThemeBuildContext on BuildContext {
  PzColorTheme get pzColors =>
      Theme.of(this).extension<PzColorTheme>() ?? PzColorTheme.light;

  PzGlassTheme get pzGlass =>
      Theme.of(this).extension<PzGlassTheme>() ?? PzGlassTheme.light;
}

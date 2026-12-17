import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/core/theme/app_glass_tokens.dart';
import 'package:uts_powerzone/core/theme/app_motion.dart';
import 'package:uts_powerzone/core/theme/app_spacing.dart';
import 'package:uts_powerzone/core/theme/theme_mode_provider.dart';

/// Superficie reutilizable Fresh Apple Liquid Glass con variantes
/// (`light`, `regular`, `elevated`), alto contraste y transparencia reducida.
///
/// Debe utilizarse de forma selectiva en navegacion flotante, paneles
/// contextuales y capas superpuestas; nunca detras de texto critico ni QR.
class PzGlassSurface extends ConsumerWidget {
  const PzGlassSurface({
    required this.child,
    this.variant = PzGlassVariant.regular,
    this.padding,
    this.borderRadius,
    this.enableBlur = true,
    this.highContrast = false,
    this.reduceTransparency,
    this.tintColor,
    this.fillStartOverride,
    this.fillEndOverride,
    this.borderColorOverride,
    this.specularColorOverride,
    this.solidFillColorOverride,
    super.key,
  });

  final Widget child;
  final PzGlassVariant variant;
  final EdgeInsetsGeometry? padding;
  final double? borderRadius;
  final bool enableBlur;
  final bool highContrast;
  final bool? reduceTransparency;
  final Color? tintColor;
  final Color? fillStartOverride;
  final Color? fillEndOverride;
  final Color? borderColorOverride;
  final Color? specularColorOverride;
  final Color? solidFillColorOverride;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final PzGlassTheme glass = context.pzGlass;
    final bool prefReducedTransparency = ref.watch(reduceTransparencyProvider);
    final bool resolvedReduceTransparency =
        reduceTransparency ?? prefReducedTransparency;
    final PzGlassStyle style = glass.resolve(
      variant,
      highContrast: highContrast,
      reduceTransparency: resolvedReduceTransparency,
      tintColor: tintColor,
    );

    final Color resolvedStart = resolvedReduceTransparency
        ? (solidFillColorOverride ?? style.fillStart)
        : (fillStartOverride ?? style.fillStart);
    final Color resolvedEnd = resolvedReduceTransparency
        ? (solidFillColorOverride ?? style.fillEnd)
        : (fillEndOverride ?? style.fillEnd);
    final Color resolvedBorder = resolvedReduceTransparency
        ? style.borderColor
        : (borderColorOverride ?? style.borderColor);
    final Color resolvedSpecular = specularColorOverride ?? style.specularColor;

    final double radius = borderRadius ?? style.borderRadius;
    final BorderRadius resolvedRadius = BorderRadius.circular(radius);
    final bool shouldBlur =
        enableBlur && !resolvedReduceTransparency && style.blurSigma > 0;
    final Duration duration = AppMotion.durationOf(
      context,
      duration: AppMotion.fast,
    );

    final Widget surfaceContent = AnimatedContainer(
      duration: duration,
      curve: AppMotion.standardCurve,
      decoration: BoxDecoration(
        borderRadius: resolvedRadius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: const <double>[0.0, 0.45, 1.0],
          colors: <Color>[
            resolvedStart,
            Color.lerp(resolvedStart, resolvedEnd, 0.45)!,
            resolvedEnd,
          ],
        ),
        border: Border.all(color: resolvedBorder, width: style.borderWidth),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: style.shadowColor,
            blurRadius: style.shadowBlurRadius,
            spreadRadius: -2,
            offset: Offset(0, style.shadowOffsetY),
          ),
        ],
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            top: 0,
            left: AppSpacing.s16,
            right: AppSpacing.s16,
            child: IgnorePointer(
              child: Container(
                height: 1.5,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: <Color>[
                      resolvedSpecular.withValues(alpha: 0),
                      resolvedSpecular,
                      resolvedSpecular.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: AppSpacing.s24,
            right: AppSpacing.s24,
            child: IgnorePointer(
              child: Container(
                height: 1,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: <Color>[
                      resolvedSpecular.withValues(alpha: 0),
                      resolvedSpecular.withValues(alpha: 0.42),
                      resolvedSpecular.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: padding ?? const EdgeInsets.all(AppSpacing.cardPadding),
            child: child,
          ),
        ],
      ),
    );

    if (!shouldBlur) {
      return ClipRRect(borderRadius: resolvedRadius, child: surfaceContent);
    }

    return ClipRRect(
      borderRadius: resolvedRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: style.blurSigma,
          sigmaY: style.blurSigma,
        ),
        child: surfaceContent,
      ),
    );
  }
}

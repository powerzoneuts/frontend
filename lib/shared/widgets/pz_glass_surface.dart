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
          colors: <Color>[style.fillStart, style.fillEnd],
        ),
        border: Border.all(color: style.borderColor, width: style.borderWidth),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: style.shadowColor,
            blurRadius: style.shadowBlurRadius,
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
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[
                    style.specularColor.withValues(alpha: 0),
                    style.specularColor,
                    style.specularColor.withValues(alpha: 0),
                  ],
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

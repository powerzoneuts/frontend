import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/core/theme/app_colors.dart';
import 'package:uts_powerzone/core/theme/app_glass_tokens.dart';
import 'package:uts_powerzone/core/theme/app_spacing.dart';

/// Contenedor de superficie solida con borde sutil y radios del sistema visual.
class PzSurface extends StatelessWidget {
  const PzSurface({
    required this.child,
    this.padding,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final Color? borderColor;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final double radius = borderRadius ?? AppSpacing.radiusLg;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor ?? colors.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: borderColor ?? colors.border,
          width: AppSpacing.borderThin,
        ),
      ),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(AppSpacing.cardPadding),
        child: child,
      ),
    );
  }
}

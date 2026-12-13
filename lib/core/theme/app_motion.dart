import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/core/theme/app_spacing.dart';

/// Tokens y utilidades centralizadas de movimiento accesible (180-260 ms).
abstract final class AppMotion {
  static const Duration fast = AppSpacing.animFast;
  static const Duration medium = AppSpacing.animMedium;
  static const Duration slow = AppSpacing.animSlow;

  static const Curve standardCurve = Curves.easeOutCubic;
  static const Curve emphasizedCurve = Curves.easeInOutCubic;

  /// Devuelve `true` si el sistema solicita reducir o desactivar animaciones.
  static bool reduceMotionOf(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  /// Ajusta la duracion segun la preferencia de movimiento reducido.
  static Duration durationOf(
    BuildContext context, {
    Duration duration = medium,
  }) {
    return reduceMotionOf(context) ? Duration.zero : duration;
  }
}

/// Aparicion y desaparicion accesible para paneles y mensajes contextuales.
class PzAnimatedVisibility extends StatelessWidget {
  const PzAnimatedVisibility({
    required this.visible,
    required this.child,
    this.duration = AppMotion.medium,
    super.key,
  });

  final bool visible;
  final Widget child;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final Duration resolvedDuration = AppMotion.durationOf(
      context,
      duration: duration,
    );

    return AnimatedSwitcher(
      duration: resolvedDuration,
      switchInCurve: AppMotion.standardCurve,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (Widget child, Animation<double> animation) {
        if (resolvedDuration == Duration.zero) return child;
        return FadeTransition(
          opacity: animation,
          child: SizeTransition(
            sizeFactor: animation,
            alignment: Alignment.topCenter,
            child: child,
          ),
        );
      },
      child: visible ? child : const SizedBox.shrink(),
    );
  }
}

/// Transicion suave entre estados visuales de un mismo bloque.
class PzAnimatedStateSwitcher extends StatelessWidget {
  const PzAnimatedStateSwitcher({
    required this.child,
    this.duration = AppMotion.fast,
    super.key,
  });

  final Widget child;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final Duration resolvedDuration = AppMotion.durationOf(
      context,
      duration: duration,
    );

    return AnimatedSwitcher(
      duration: resolvedDuration,
      switchInCurve: AppMotion.standardCurve,
      switchOutCurve: AppMotion.standardCurve,
      child: child,
    );
  }
}

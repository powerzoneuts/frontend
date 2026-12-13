import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/core/theme/app_colors.dart';
import 'package:uts_powerzone/core/theme/app_glass_tokens.dart';
import 'package:uts_powerzone/core/theme/app_motion.dart';
import 'package:uts_powerzone/core/theme/app_spacing.dart';
import 'package:uts_powerzone/shared/widgets/pz_primary_button.dart';
import 'package:uts_powerzone/shared/widgets/pz_secondary_button.dart';
import 'package:uts_powerzone/shared/widgets/pz_surface.dart';
import 'package:uts_powerzone/shared/widgets/pz_text.dart';

/// Tipos de estado del sistema alineados con Hatchable (`E01`).
enum PzStatusKind {
  empty,
  error,
  success,
  warning,
  info,
  offline,
  unauthorized,
  pending,
}

/// Bloque skeleton moderado con soporte para movimiento reducido.
class PzSkeleton extends StatefulWidget {
  const PzSkeleton({
    this.width = double.infinity,
    this.height = 16,
    this.borderRadius = AppSpacing.radiusSm,
    super.key,
  });

  final double width;
  final double height;
  final double borderRadius;

  @override
  State<PzSkeleton> createState() => _PzSkeletonState();
}

class _PzSkeletonState extends State<PzSkeleton>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool disableAnimations = AppMotion.reduceMotionOf(context);
    if (disableAnimations) {
      _controller?.dispose();
      _controller = null;
    } else {
      _controller ??= AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1100),
      )..repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final AnimationController? controller = _controller;

    if (controller == null) {
      return Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: colors.surfaceSubtle,
          borderRadius: BorderRadius.circular(widget.borderRadius),
        ),
      );
    }

    return AnimatedBuilder(
      animation: controller,
      builder: (BuildContext context, Widget? child) {
        final Color color = Color.lerp(
          colors.surfaceSubtle,
          colors.border.withValues(alpha: 0.75),
          controller.value,
        )!;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(widget.borderRadius),
          ),
        );
      },
    );
  }
}

/// Tarjeta skeleton compuesta para listas o paneles en carga.
class PzSkeletonCard extends StatelessWidget {
  const PzSkeletonCard({this.semanticLabel, super.key});

  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: semanticLabel ?? 'Cargando contenido',
      child: const PzSurface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            PzSkeleton(width: 140, height: 14),
            SizedBox(height: AppSpacing.s12),
            PzSkeleton(height: 20),
            SizedBox(height: AppSpacing.s8),
            PzSkeleton(width: 220, height: 14),
          ],
        ),
      ),
    );
  }
}

/// Vista centrada para estados alternativos (vacio, error, exito, sin red,
/// acceso no autorizado o accion pendiente), sin depender solo del color.
class PzStatusView extends StatelessWidget {
  const PzStatusView({
    required this.kind,
    required this.title,
    required this.message,
    this.primaryActionLabel,
    this.onPrimaryAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    this.customIcon,
    super.key,
  });

  final PzStatusKind kind;
  final String title;
  final String message;
  final String? primaryActionLabel;
  final VoidCallback? onPrimaryAction;
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;
  final IconData? customIcon;

  @override
  Widget build(BuildContext context) {
    final _StatusVisual visual = _resolveStatusVisual(
      kind: kind,
      colors: context.pzColors,
    );

    return Semantics(
      container: true,
      label: '$title. $message',
      child: PzSurface(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: Container(
                width: 66,
                height: 66,
                decoration: BoxDecoration(
                  color: visual.containerColor,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  border: Border.all(
                    color: visual.foregroundColor.withValues(alpha: 0.2),
                  ),
                ),
                child: Icon(
                  customIcon ?? visual.icon,
                  size: 32,
                  color: visual.foregroundColor,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            PzText(
              title,
              variant: PzTextVariant.title,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s8),
            PzText(
              message,
              variant: PzTextVariant.bodySecondary,
              textAlign: TextAlign.center,
            ),
            if (primaryActionLabel != null &&
                onPrimaryAction != null) ...<Widget>[
              const SizedBox(height: AppSpacing.s20),
              PzPrimaryButton(
                label: primaryActionLabel!,
                onPressed: onPrimaryAction,
              ),
            ],
            if (secondaryActionLabel != null &&
                onSecondaryAction != null) ...<Widget>[
              const SizedBox(height: AppSpacing.s12),
              PzSecondaryButton(
                label: secondaryActionLabel!,
                onPressed: onSecondaryAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Banner informativo contextual con icono, texto y accion opcional.
class PzBanner extends StatelessWidget {
  const PzBanner({
    required this.kind,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.onDismiss,
    super.key,
  });

  final PzStatusKind kind;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final _StatusVisual visual = _resolveStatusVisual(
      kind: kind,
      colors: context.pzColors,
    );

    return Semantics(
      container: true,
      label: message == null ? title : '$title. $message',
      child: PzSurface(
        backgroundColor: visual.containerColor,
        borderColor: visual.foregroundColor.withValues(alpha: 0.28),
        padding: const EdgeInsets.all(AppSpacing.s16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(visual.icon, color: visual.foregroundColor, size: 22),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  PzText(
                    title,
                    variant: PzTextVariant.label,
                    color: visual.foregroundColor,
                  ),
                  if (message != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.s4),
                    PzText(
                      message!,
                      variant: PzTextVariant.bodySecondary,
                      color: visual.foregroundColor,
                    ),
                  ],
                  if (actionLabel != null && onAction != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.s8),
                    TextButton(
                      onPressed: onAction,
                      style: TextButton.styleFrom(
                        foregroundColor: visual.foregroundColor,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s8,
                        ),
                      ),
                      child: Text(actionLabel!),
                    ),
                  ],
                ],
              ),
            ),
            if (onDismiss != null)
              IconButton(
                onPressed: onDismiss,
                tooltip: 'Cerrar aviso',
                icon: Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: visual.foregroundColor,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Muestra un aviso temporal accesible alineado con el sistema visual.
void showPzSnackBar(
  BuildContext context, {
  required String message,
  PzStatusKind kind = PzStatusKind.info,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final PzColorTheme colors = context.pzColors;
  final _StatusVisual visual = _resolveStatusVisual(kind: kind, colors: colors);
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);

  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Row(
        children: <Widget>[
          Icon(visual.icon, color: AppPalette.smokeWhite, size: 20),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppPalette.smokeWhite),
            ),
          ),
        ],
      ),
      action: actionLabel != null && onAction != null
          ? SnackBarAction(
              label: actionLabel,
              textColor: colors.info,
              onPressed: onAction,
            )
          : null,
    ),
  );
}

/// Contador numerico o punto de notificaciones con semantica accesible.
class PzNotificationBadge extends StatelessWidget {
  const PzNotificationBadge({
    required this.count,
    this.maxCount = 99,
    this.semanticLabel,
    super.key,
  });

  final int count;
  final int maxCount;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();

    final PzColorTheme colors = context.pzColors;
    final String label = count > maxCount ? '$maxCount+' : '$count';

    return Semantics(
      label: semanticLabel ?? '$count notificaciones',
      child: Container(
        constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s8,
          vertical: 2,
        ),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colors.accentWine,
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: colors.onAccentWine, letterSpacing: 0),
        ),
      ),
    );
  }
}

/// Barra de progreso lineal determinista con porcentaje y texto visible.
class PzLinearProgress extends StatelessWidget {
  const PzLinearProgress({
    required this.value,
    required this.label,
    this.trailingText,
    super.key,
  });

  final double value;
  final String label;
  final String? trailingText;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final double clamped = value.clamp(0.0, 1.0);
    final int percent = (clamped * 100).round();

    return Semantics(
      label: '$label: $percent%',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: PzText(label, variant: PzTextVariant.label)),
              const SizedBox(width: AppSpacing.s8),
              PzText(
                trailingText ?? '$percent%',
                variant: PzTextVariant.metadata,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            child: LinearProgressIndicator(
              value: clamped,
              minHeight: 8,
              backgroundColor: colors.surfaceSubtle,
              color: colors.brandHighlight,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusVisual {
  const _StatusVisual({
    required this.icon,
    required this.containerColor,
    required this.foregroundColor,
  });

  final IconData icon;
  final Color containerColor;
  final Color foregroundColor;
}

_StatusVisual _resolveStatusVisual({
  required PzStatusKind kind,
  required PzColorTheme colors,
}) {
  return switch (kind) {
    PzStatusKind.empty => _StatusVisual(
      icon: Icons.inbox_outlined,
      containerColor: colors.surfaceSubtle,
      foregroundColor: colors.textPrimary,
    ),
    PzStatusKind.error => _StatusVisual(
      icon: Icons.error_outline_rounded,
      containerColor: colors.errorContainer,
      foregroundColor: colors.onErrorContainer,
    ),
    PzStatusKind.success => _StatusVisual(
      icon: Icons.check_circle_outline_rounded,
      containerColor: colors.successContainer,
      foregroundColor: colors.onSuccessContainer,
    ),
    PzStatusKind.warning => _StatusVisual(
      icon: Icons.warning_amber_rounded,
      containerColor: colors.warningContainer,
      foregroundColor: colors.onWarningContainer,
    ),
    PzStatusKind.info => _StatusVisual(
      icon: Icons.info_outline_rounded,
      containerColor: colors.infoContainer,
      foregroundColor: colors.onInfoContainer,
    ),
    PzStatusKind.offline => _StatusVisual(
      icon: Icons.wifi_off_rounded,
      containerColor: colors.warningContainer,
      foregroundColor: colors.onWarningContainer,
    ),
    PzStatusKind.unauthorized => _StatusVisual(
      icon: Icons.lock_outline_rounded,
      containerColor: colors.errorContainer,
      foregroundColor: colors.onErrorContainer,
    ),
    PzStatusKind.pending => _StatusVisual(
      icon: Icons.schedule_rounded,
      containerColor: colors.surfaceWarm,
      foregroundColor: colors.onSurfaceWarm,
    ),
  };
}

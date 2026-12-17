import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/core/theme/app_colors.dart';
import 'package:uts_powerzone/core/theme/app_glass_tokens.dart';
import 'package:uts_powerzone/core/theme/app_spacing.dart';
import 'package:uts_powerzone/shared/widgets/pz_glass_surface.dart';

/// Boton terciario o textual accesible con area tactil minima de 48 dp.
class PzTertiaryButton extends StatelessWidget {
  const PzTertiaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.semanticLabel,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final bool enabled = onPressed != null && !isLoading;

    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel ?? label,
      child: TextButton(
        onPressed: enabled ? onPressed : null,
        child: isLoading
            ? SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2.0,
                  color: colors.brandHighlight,
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (icon != null) ...<Widget>[
                    Icon(icon, size: 18),
                    const SizedBox(width: AppSpacing.s8),
                  ],
                  Flexible(child: Text(label)),
                ],
              ),
      ),
    );
  }
}

/// Boton destructivo reservado para acciones de cancelacion o eliminacion.
class PzDestructiveButton extends StatelessWidget {
  const PzDestructiveButton({
    required this.label,
    required this.onPressed,
    this.icon = Icons.delete_outline_rounded,
    this.isLoading = false,
    this.outlined = false,
    this.expand = true,
    this.semanticLabel,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool outlined;
  final bool expand;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final bool enabled = onPressed != null && !isLoading;
    final Color foreground = outlined
        ? colors.onErrorContainer
        : AppPalette.white;

    final Widget child = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: foreground,
            ),
          )
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 20),
                const SizedBox(width: AppSpacing.s8),
              ],
              Flexible(child: Text(label, textAlign: TextAlign.center)),
            ],
          );

    final ButtonStyle style = outlined
        ? OutlinedButton.styleFrom(
            foregroundColor: colors.onErrorContainer,
            backgroundColor: colors.errorContainer,
            side: BorderSide(color: colors.error.withValues(alpha: 0.45)),
            minimumSize: const Size(
              AppSpacing.minTouchTarget,
              AppSpacing.primaryButtonHeight,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
          )
        : ElevatedButton.styleFrom(
            backgroundColor: colors.error,
            foregroundColor: AppPalette.white,
            minimumSize: const Size(
              AppSpacing.minTouchTarget,
              AppSpacing.primaryButtonHeight,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
          );

    final Widget button = outlined
        ? OutlinedButton(
            onPressed: enabled
                ? () {
                    HapticFeedback.mediumImpact();
                    onPressed?.call();
                  }
                : null,
            style: style,
            child: child,
          )
        : ElevatedButton(
            onPressed: enabled
                ? () {
                    HapticFeedback.mediumImpact();
                    onPressed?.call();
                  }
                : null,
            style: style,
            child: child,
          );

    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel ?? label,
      child: expand ? SizedBox(width: double.infinity, child: button) : button,
    );
  }
}

/// Boton exclusivamente iconico con area tactil minima garantizada de 48 x 48 dp.
class PzIconButton extends StatelessWidget {
  const PzIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.useGlass = false,
    this.isSelected = false,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool useGlass;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final bool enabled = onPressed != null;

    final Color bgColor = isSelected
        ? colors.brandPrimary
        : colors.surfaceSubtle;
    final Color fgColor = !enabled
        ? colors.disabledText
        : isSelected
        ? colors.onBrandPrimary
        : colors.textPrimary;

    final Widget iconWidget = Icon(icon, size: 20, color: fgColor);

    final Widget content = useGlass
        ? PzGlassSurface(
            variant: PzGlassVariant.light,
            borderRadius: AppSpacing.radiusPill,
            padding: EdgeInsets.zero,
            child: SizedBox(
              width: AppSpacing.minTouchTarget,
              height: AppSpacing.minTouchTarget,
              child: Center(child: iconWidget),
            ),
          )
        : Container(
            width: AppSpacing.minTouchTarget,
            height: AppSpacing.minTouchTarget,
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? colors.brandPrimary : colors.border,
              ),
            ),
            child: Center(child: iconWidget),
          );

    return Semantics(
      button: true,
      enabled: enabled,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: InkWell(
          onTap: enabled
              ? () {
                  HapticFeedback.selectionClick();
                  onPressed?.call();
                }
              : null,
          customBorder: const CircleBorder(),
          child: content,
        ),
      ),
    );
  }
}

/// Boton flotante de accion (FAB) adaptado al sistema visual UTS POWER ZONE.
class PzFloatingActionButton extends StatelessWidget {
  const PzFloatingActionButton({
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.label,
    this.useGlass = false,
    super.key,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final String? label;
  final bool useGlass;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final TextTheme textTheme = Theme.of(context).textTheme;

    if (useGlass) {
      return Semantics(
        button: true,
        label: label ?? tooltip,
        child: Tooltip(
          message: tooltip,
          child: InkWell(
            onTap: onPressed == null
                ? null
                : () {
                    HapticFeedback.lightImpact();
                    onPressed?.call();
                  },
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            child: PzGlassSurface(
              variant: PzGlassVariant.elevated,
              borderRadius: AppSpacing.radiusPill,
              padding: EdgeInsets.symmetric(
                horizontal: label == null ? AppSpacing.s16 : AppSpacing.s20,
                vertical: AppSpacing.s12,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: AppSpacing.minTouchTarget,
                  minHeight: AppSpacing.minTouchTarget - AppSpacing.s16,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(icon, color: colors.brandHighlight, size: 22),
                    if (label != null) ...<Widget>[
                      const SizedBox(width: AppSpacing.s8),
                      Flexible(
                        child: Text(
                          label!,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelLarge?.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    if (label != null) {
      return FloatingActionButton.extended(
        onPressed: onPressed,
        tooltip: tooltip,
        backgroundColor: colors.brandPrimary,
        foregroundColor: colors.onBrandPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        ),
        icon: Icon(icon),
        label: Text(label!),
      );
    }

    return FloatingActionButton(
      onPressed: onPressed,
      tooltip: tooltip,
      backgroundColor: colors.brandPrimary,
      foregroundColor: colors.onBrandPrimary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Icon(icon),
    );
  }
}

/// Boton interactivo con superficie Fresh Apple Liquid Glass.
class PzGlassButton extends StatelessWidget {
  const PzGlassButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.variant = PzGlassVariant.regular,
    this.semanticLabel,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final PzGlassVariant variant;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool enabled = onPressed != null && !isLoading;

    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel ?? label,
      child: Opacity(
        opacity: enabled || isLoading ? 1.0 : 0.56,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled
                ? () {
                    HapticFeedback.selectionClick();
                    onPressed?.call();
                  }
                : null,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            child: PzGlassSurface(
              variant: variant,
              borderRadius: AppSpacing.radiusMd,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s20,
                vertical: AppSpacing.s12,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight:
                      AppSpacing.primaryButtonHeight - (AppSpacing.s12 * 2),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    if (isLoading)
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: colors.brandHighlight,
                        ),
                      )
                    else ...<Widget>[
                      if (icon != null) ...<Widget>[
                        Icon(icon, size: 20, color: colors.brandHighlight),
                        const SizedBox(width: AppSpacing.s8),
                      ],
                      Flexible(
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: textTheme.labelLarge?.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Emblema cuadrado oficial de cuatro colores de Microsoft para acceso institucional.
class PzMicrosoftLogo extends StatelessWidget {
  const PzMicrosoftLogo({this.size = 20, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    final double gap = (size * 0.1).clamp(1.5, 3.0);
    final double tile = (size - gap) / 2;

    return SizedBox(
      width: size,
      height: size,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox(
                width: tile,
                height: tile,
                child: const ColoredBox(color: Color(0xFFF25022)),
              ),
              SizedBox(width: gap),
              SizedBox(
                width: tile,
                height: tile,
                child: const ColoredBox(color: Color(0xFF7FBA00)),
              ),
            ],
          ),
          SizedBox(height: gap),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox(
                width: tile,
                height: tile,
                child: const ColoredBox(color: Color(0xFF00A4EF)),
              ),
              SizedBox(width: gap),
              SizedBox(
                width: tile,
                height: tile,
                child: const ColoredBox(color: Color(0xFFFFB900)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Boton visual generico para inicio de sesion con proveedor externo.
///
/// Componente puramente visual del Design System; en Fase 01 no ejecuta
/// autenticacion ni conecta con Microsoft Entra ID.
class PzExternalAuthButton extends StatelessWidget {
  const PzExternalAuthButton({
    required this.label,
    required this.onPressed,
    this.helperCaption,
    this.isLoading = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final String? helperCaption;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool enabled = onPressed != null && !isLoading;

    return Semantics(
      button: true,
      enabled: enabled,
      label: helperCaption == null ? label : '$label. $helperCaption',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OutlinedButton(
            onPressed: enabled ? onPressed : null,
            style: OutlinedButton.styleFrom(
              backgroundColor: colors.surface,
              foregroundColor: colors.textPrimary,
              side: BorderSide(color: colors.border),
              minimumSize: const Size(
                AppSpacing.minTouchTarget,
                AppSpacing.primaryButtonHeight,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s16,
                vertical: AppSpacing.s12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
            ),
            child: isLoading
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: colors.brandHighlight,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Icon(
                        Icons.verified_user_outlined,
                        size: 20,
                        color: colors.brandHighlight,
                      ),
                      const SizedBox(width: AppSpacing.s12),
                      Flexible(
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: textTheme.labelLarge,
                        ),
                      ),
                    ],
                  ),
          ),
          if (helperCaption != null) ...<Widget>[
            const SizedBox(height: AppSpacing.s4),
            Text(
              helperCaption!,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

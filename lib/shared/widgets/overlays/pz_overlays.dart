import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/core/theme/app_colors.dart';
import 'package:uts_powerzone/core/theme/app_glass_tokens.dart';
import 'package:uts_powerzone/core/theme/app_spacing.dart';
import 'package:uts_powerzone/shared/widgets/buttons/pz_buttons.dart';
import 'package:uts_powerzone/shared/widgets/pz_glass_surface.dart';
import 'package:uts_powerzone/shared/widgets/pz_primary_button.dart';
import 'package:uts_powerzone/shared/widgets/pz_secondary_button.dart';
import 'package:uts_powerzone/shared/widgets/pz_surface.dart';
import 'package:uts_powerzone/shared/widgets/pz_text.dart';

/// Dialogo accesible con soporte para superficie Liquid Glass de alto contraste.
class PzDialog extends StatelessWidget {
  const PzDialog({
    required this.title,
    required this.message,
    this.icon,
    this.primaryLabel,
    this.onPrimaryPressed,
    this.secondaryLabel,
    this.onSecondaryPressed,
    this.isDestructive = false,
    this.useGlass = true,
    super.key,
  });

  final String title;
  final String message;
  final IconData? icon;
  final String? primaryLabel;
  final VoidCallback? onPrimaryPressed;
  final String? secondaryLabel;
  final VoidCallback? onSecondaryPressed;
  final bool isDestructive;
  final bool useGlass;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final Color iconBg = isDestructive
        ? colors.errorContainer
        : colors.surfaceSubtle;
    final Color iconFg = isDestructive
        ? colors.onErrorContainer
        : colors.brandHighlight;

    final Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (icon != null) ...<Widget>[
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Icon(icon, color: iconFg, size: 24),
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
        ],
        PzText(title, variant: PzTextVariant.headline),
        const SizedBox(height: AppSpacing.s8),
        PzText(message, variant: PzTextVariant.bodySecondary),
        const SizedBox(height: AppSpacing.s24),
        if (primaryLabel != null)
          isDestructive
              ? PzDestructiveButton(
                  label: primaryLabel!,
                  onPressed:
                      onPrimaryPressed ?? () => Navigator.of(context).pop(true),
                )
              : PzPrimaryButton(
                  label: primaryLabel!,
                  onPressed:
                      onPrimaryPressed ?? () => Navigator.of(context).pop(true),
                ),
        if (secondaryLabel != null) ...<Widget>[
          const SizedBox(height: AppSpacing.s12),
          PzSecondaryButton(
            label: secondaryLabel!,
            onPressed:
                onSecondaryPressed ?? () => Navigator.of(context).pop(false),
          ),
        ],
      ],
    );

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s20,
        vertical: AppSpacing.s24,
      ),
      child: useGlass
          ? PzGlassSurface(
              variant: PzGlassVariant.elevated,
              highContrast: true,
              padding: const EdgeInsets.all(AppSpacing.s24),
              child: content,
            )
          : PzSurface(
              padding: const EdgeInsets.all(AppSpacing.s24),
              child: content,
            ),
    );
  }
}

/// Abre un dialogo general del sistema de diseno.
Future<T?> showPzDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: builder,
  );
}

/// Abre un dialogo de confirmacion (incluye variante destructiva).
Future<bool> showPzConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Cancelar',
  bool isDestructive = false,
  IconData? icon,
}) async {
  final bool? result = await showPzDialog<bool>(
    context: context,
    builder: (BuildContext context) {
      return PzDialog(
        title: title,
        message: message,
        icon:
            icon ??
            (isDestructive
                ? Icons.warning_amber_rounded
                : Icons.help_outline_rounded),
        primaryLabel: confirmLabel,
        secondaryLabel: cancelLabel,
        isDestructive: isDestructive,
      );
    },
  );
  return result ?? false;
}

/// Panel inferior reutilizable con SafeArea, soporte de teclado y cierre.
class PzBottomSheet extends StatelessWidget {
  const PzBottomSheet({
    required this.title,
    required this.child,
    this.subtitle,
    this.useGlass = true,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final bool useGlass;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final EdgeInsets viewInsets = MediaQuery.viewInsetsOf(context);

    final Widget inner = SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.s20,
          AppSpacing.s12,
          AppSpacing.s20,
          AppSpacing.s20 + viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.border,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        PzText(title, variant: PzTextVariant.headline),
                        if (subtitle != null) ...<Widget>[
                          const SizedBox(height: AppSpacing.s4),
                          PzText(
                            subtitle!,
                            variant: PzTextVariant.bodySecondary,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  PzIconButton(
                    icon: Icons.close_rounded,
                    tooltip: 'Cerrar panel',
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s16),
              child,
            ],
          ),
        ),
      ),
    );

    if (useGlass) {
      return PzGlassSurface(
        variant: PzGlassVariant.elevated,
        highContrast: true,
        borderRadius: AppSpacing.radiusXl,
        padding: EdgeInsets.zero,
        child: inner,
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXl),
        ),
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: inner,
    );
  }
}

/// Abre un panel inferior reutilizable respetando SafeArea y boton atras.
Future<T?> showPzBottomSheet<T>({
  required BuildContext context,
  required String title,
  required WidgetBuilder builder,
  String? subtitle,
  bool useGlass = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext sheetContext) {
      return PzBottomSheet(
        title: title,
        subtitle: subtitle,
        useGlass: useGlass,
        child: builder(sheetContext),
      );
    },
  );
}

/// Elemento de menu contextual reutilizable.
@immutable
class PzContextMenuItem<T> {
  const PzContextMenuItem({
    required this.value,
    required this.label,
    required this.icon,
    this.isDestructive = false,
  });

  final T value;
  final String label;
  final IconData icon;
  final bool isDestructive;
}

/// Boton de menu contextual con area tactil minima de 48 dp.
class PzContextMenuButton<T> extends StatelessWidget {
  const PzContextMenuButton({
    required this.items,
    required this.onSelected,
    this.tooltip = 'Opciones',
    this.icon = Icons.more_horiz_rounded,
    super.key,
  });

  final List<PzContextMenuItem<T>> items;
  final ValueChanged<T> onSelected;
  final String tooltip;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;

    return Semantics(
      button: true,
      label: tooltip,
      child: PopupMenuButton<T>(
        tooltip: tooltip,
        onSelected: onSelected,
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          side: BorderSide(color: colors.border),
        ),
        itemBuilder: (BuildContext context) {
          return items
              .map((PzContextMenuItem<T> item) {
                final Color fg = item.isDestructive
                    ? colors.error
                    : colors.textPrimary;
                return PopupMenuItem<T>(
                  value: item.value,
                  child: Row(
                    children: <Widget>[
                      Icon(item.icon, size: 18, color: fg),
                      const SizedBox(width: AppSpacing.s12),
                      Expanded(
                        child: PzText(
                          item.label,
                          variant: PzTextVariant.bodySecondary,
                          color: fg,
                        ),
                      ),
                    ],
                  ),
                );
              })
              .toList(growable: false);
        },
        child: Container(
          width: AppSpacing.minTouchTarget,
          height: AppSpacing.minTouchTarget,
          decoration: BoxDecoration(
            color: colors.surfaceSubtle,
            shape: BoxShape.circle,
            border: Border.all(color: colors.border),
          ),
          child: Icon(icon, size: 20, color: colors.textPrimary),
        ),
      ),
    );
  }
}

/// Aviso superpuesto flotante Liquid Glass (inspirado en el banner de Hatchable).
class PzOverlayBanner extends StatelessWidget {
  const PzOverlayBanner({
    required this.title,
    required this.message,
    required this.onDismiss,
    this.tag,
    this.icon = Icons.notifications_active_outlined,
    super.key,
  });

  final String title;
  final String message;
  final VoidCallback onDismiss;
  final String? tag;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s8,
        ),
        child: Material(
          color: Colors.transparent,
          child: PzGlassSurface(
            variant: PzGlassVariant.elevated,
            highContrast: true,
            padding: const EdgeInsets.all(AppSpacing.s16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: colors.brandPrimary,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  child: Icon(icon, size: 20, color: colors.onBrandPrimary),
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: PzText(title, variant: PzTextVariant.label),
                          ),
                          if (tag != null)
                            PzText(tag!, variant: PzTextVariant.eyebrow),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      PzText(message, variant: PzTextVariant.bodySecondary),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.s4),
                PzIconButton(
                  icon: Icons.close_rounded,
                  tooltip: 'Cerrar aviso superpuesto',
                  onPressed: onDismiss,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Muestra un aviso flotante superpuesto removible manualmente o por tiempo.
VoidCallback showPzOverlayNotice(
  BuildContext context, {
  required String title,
  required String message,
  String? tag,
  Duration duration = const Duration(seconds: 4),
}) {
  final OverlayState overlay = Overlay.of(context);
  late OverlayEntry entry;
  bool removed = false;

  void dismiss() {
    if (removed) return;
    removed = true;
    entry.remove();
  }

  entry = OverlayEntry(
    builder: (BuildContext context) {
      return Positioned(
        top: 0,
        left: 0,
        right: 0,
        child: PzOverlayBanner(
          title: title,
          message: message,
          tag: tag,
          onDismiss: dismiss,
        ),
      );
    },
  );

  overlay.insert(entry);
  Future<void>.delayed(duration, dismiss);
  return dismiss;
}

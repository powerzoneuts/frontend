import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/core/theme/app_colors.dart';
import 'package:uts_powerzone/core/theme/app_glass_tokens.dart';
import 'package:uts_powerzone/core/theme/app_motion.dart';
import 'package:uts_powerzone/core/theme/app_spacing.dart';
import 'package:uts_powerzone/core/theme/app_typography.dart';
import 'package:uts_powerzone/shared/widgets/feedback/pz_feedback.dart';
import 'package:uts_powerzone/shared/widgets/pz_glass_surface.dart';
import 'package:uts_powerzone/shared/widgets/pz_surface.dart';
import 'package:uts_powerzone/shared/widgets/pz_text.dart';

/// Tonos semanticos disponibles para insignias ([PzBadge]).
enum PzBadgeTone { neutral, primary, wine, success, warning, error, info }

/// Tarjeta informativa generica con opcion de superficie solida o Liquid Glass.
class PzInfoCard extends StatelessWidget {
  const PzInfoCard({
    required this.title,
    required this.description,
    this.icon,
    this.badge,
    this.footer,
    this.useGlass = false,
    super.key,
  });

  final String title;
  final String description;
  final IconData? icon;
  final Widget? badge;
  final Widget? footer;
  final bool useGlass;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final Widget content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  border: Border.all(color: colors.border),
                ),
                child: Icon(icon, size: 20, color: colors.brandHighlight),
              ),
              const SizedBox(width: AppSpacing.s12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (badge != null) ...<Widget>[
                    badge!,
                    const SizedBox(height: AppSpacing.s8),
                  ],
                  PzText(title, variant: PzTextVariant.title),
                  const SizedBox(height: AppSpacing.s4),
                  PzText(description, variant: PzTextVariant.bodySecondary),
                ],
              ),
            ),
          ],
        ),
        if (footer != null) ...<Widget>[
          const SizedBox(height: AppSpacing.s12),
          footer!,
        ],
      ],
    );

    if (useGlass) {
      return PzGlassSurface(variant: PzGlassVariant.regular, child: content);
    }
    return PzSurface(child: content);
  }
}

/// Tarjeta interactiva para navegar o ejecutar una accion contextual.
class PzActionCard extends StatelessWidget {
  const PzActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.trailing,
    this.useGlass = false,
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool useGlass;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;

    final Widget inner = Row(
      children: <Widget>[
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: colors.surfaceSubtle,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: colors.border),
          ),
          child: Icon(icon, size: 22, color: colors.brandHighlight),
        ),
        const SizedBox(width: AppSpacing.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              PzText(title, variant: PzTextVariant.title),
              const SizedBox(height: 2),
              PzText(subtitle, variant: PzTextVariant.bodySecondary),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.s8),
        trailing ??
            Icon(Icons.chevron_right_rounded, color: colors.textSecondary),
      ],
    );

    return Semantics(
      button: true,
      enabled: onTap != null,
      label: '$title. $subtitle',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap == null
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  onTap?.call();
                },
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          child: useGlass
              ? PzGlassSurface(
                  variant: PzGlassVariant.regular,
                  padding: const EdgeInsets.all(AppSpacing.s16),
                  child: inner,
                )
              : PzSurface(
                  padding: const EdgeInsets.all(AppSpacing.s16),
                  child: inner,
                ),
        ),
      ),
    );
  }
}

/// Tarjeta de metrica destacada con etiqueta, valor principal e insignia opcional.
class PzMetricCard extends StatelessWidget {
  const PzMetricCard({
    required this.label,
    required this.value,
    this.caption,
    this.icon,
    this.badge,
    this.useGlass = false,
    super.key,
  });

  final String label;
  final String value;
  final String? caption;
  final IconData? icon;
  final Widget? badge;
  final bool useGlass;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final Widget body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, size: 18, color: colors.brandHighlight),
              const SizedBox(width: AppSpacing.s8),
            ],
            Expanded(child: PzText(label, variant: PzTextVariant.metadata)),
            ?badge,
          ],
        ),
        const SizedBox(height: AppSpacing.s12),
        PzText(value, variant: PzTextVariant.headline),
        if (caption != null) ...<Widget>[
          const SizedBox(height: AppSpacing.s4),
          PzText(caption!, variant: PzTextVariant.caption),
        ],
      ],
    );

    if (useGlass) {
      return PzGlassSurface(variant: PzGlassVariant.light, child: body);
    }
    return PzSurface(child: body);
  }
}

/// Tarjeta de estado resumida con insignia semantica, titulo y mensaje.
class PzStatusCard extends StatelessWidget {
  const PzStatusCard({
    required this.kind,
    required this.statusLabel,
    required this.title,
    required this.description,
    this.action,
    super.key,
  });

  final PzStatusKind kind;
  final String statusLabel;
  final String title;
  final String description;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final PzBadgeTone tone = switch (kind) {
      PzStatusKind.success => PzBadgeTone.success,
      PzStatusKind.warning || PzStatusKind.offline => PzBadgeTone.warning,
      PzStatusKind.error || PzStatusKind.unauthorized => PzBadgeTone.error,
      PzStatusKind.info => PzBadgeTone.info,
      PzStatusKind.pending => PzBadgeTone.wine,
      PzStatusKind.empty => PzBadgeTone.neutral,
    };

    return PzSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          PzBadge(label: statusLabel, tone: tone),
          const SizedBox(height: AppSpacing.s12),
          PzText(title, variant: PzTextVariant.title),
          const SizedBox(height: AppSpacing.s4),
          PzText(description, variant: PzTextVariant.bodySecondary),
          if (action != null) ...<Widget>[
            const SizedBox(height: AppSpacing.s16),
            action!,
          ],
        ],
      ),
    );
  }
}

/// Elemento de lista reutilizable con objetivo tactil minimo de 48 dp.
class PzListTile extends StatelessWidget {
  const PzListTile({
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s12,
            vertical: AppSpacing.s12,
          ),
          child: Row(
            children: <Widget>[
              if (leading != null) ...<Widget>[
                leading!,
                const SizedBox(width: AppSpacing.s12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    PzText(title, variant: PzTextVariant.label),
                    if (subtitle != null) ...<Widget>[
                      const SizedBox(height: 2),
                      PzText(subtitle!, variant: PzTextVariant.bodySecondary),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...<Widget>[
                const SizedBox(width: AppSpacing.s8),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Contenedor de seccion uniforme con titulo, subtitulo y accion opcional.
class PzSectionContainer extends StatelessWidget {
  const PzSectionContainer({
    required this.title,
    required this.child,
    this.subtitle,
    this.trailing,
    this.useSurface = true,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;
  final bool useSurface;

  @override
  Widget build(BuildContext context) {
    final Widget inner = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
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
                    PzText(subtitle!, variant: PzTextVariant.bodySecondary),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...<Widget>[
              const SizedBox(width: AppSpacing.s12),
              trailing!,
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.s16),
        child,
      ],
    );

    return useSurface ? PzSurface(child: inner) : inner;
  }
}

/// Insignia semantica accesible (icono + texto + color).
class PzBadge extends StatelessWidget {
  const PzBadge({
    required this.label,
    this.tone = PzBadgeTone.neutral,
    this.icon,
    super.key,
  });

  final String label;
  final PzBadgeTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final (Color bg, Color fg, IconData defaultIcon) = switch (tone) {
      PzBadgeTone.neutral => (
        colors.surfaceSubtle,
        colors.textPrimary,
        Icons.label_outline_rounded,
      ),
      PzBadgeTone.primary => (
        colors.brandPrimary,
        colors.onBrandPrimary,
        Icons.verified_outlined,
      ),
      PzBadgeTone.wine => (
        colors.accentWine.withValues(alpha: 0.14),
        colors.accentWine,
        Icons.star_outline_rounded,
      ),
      PzBadgeTone.success => (
        colors.successContainer,
        colors.onSuccessContainer,
        Icons.check_circle_outline_rounded,
      ),
      PzBadgeTone.warning => (
        colors.warningContainer,
        colors.onWarningContainer,
        Icons.warning_amber_rounded,
      ),
      PzBadgeTone.error => (
        colors.errorContainer,
        colors.onErrorContainer,
        Icons.error_outline_rounded,
      ),
      PzBadgeTone.info => (
        colors.infoContainer,
        colors.onInfoContainer,
        Icons.info_outline_rounded,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s4 + 2,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon ?? defaultIcon, size: 15, color: fg),
          const SizedBox(width: AppSpacing.s4 + 2),
          Flexible(
            child: PzText(
              label,
              variant: PzTextVariant.metadata,
              color: fg,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Chip de seleccion accesible con altura minima de 48 dp e icono de estado.
class PzFilterChip extends StatelessWidget {
  const PzFilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback? onSelected;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final Duration duration = AppMotion.durationOf(
      context,
      duration: AppMotion.fast,
    );

    return Semantics(
      button: true,
      selected: selected,
      enabled: onSelected != null,
      label: label,
      child: InkWell(
        onTap: onSelected == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onSelected?.call();
              },
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
          ),
          child: AnimatedContainer(
            duration: duration,
            curve: AppMotion.standardCurve,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s16,
              vertical: AppSpacing.s12,
            ),
            decoration: BoxDecoration(
              color: selected ? colors.brandPrimary : colors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              border: Border.all(
                color: selected ? colors.brandPrimary : colors.border,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  selected
                      ? Icons.check_rounded
                      : (icon ?? Icons.circle_outlined),
                  size: 16,
                  color: selected
                      ? colors.onBrandPrimary
                      : colors.textSecondary,
                ),
                const SizedBox(width: AppSpacing.s8),
                Flexible(
                  child: PzText(
                    label,
                    variant: PzTextVariant.metadata,
                    color: selected
                        ? colors.onBrandPrimary
                        : colors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Avatar institucional con iniciales inspirado en `.avatar` de Hatchable.
class PzAvatar extends StatelessWidget {
  const PzAvatar({
    required this.initials,
    this.size = 44,
    this.semanticLabel,
    this.useWineTone = true,
    this.backgroundColor,
    this.foregroundColor,
    super.key,
  });

  final String initials;
  final double size;
  final String? semanticLabel;
  final bool useWineTone;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final Color bg =
        backgroundColor ??
        (useWineTone
            ? colors.accentWine.withValues(alpha: 0.16)
            : colors.surfaceSubtle);
    final Color fg =
        foregroundColor ??
        (useWineTone ? colors.accentWine : colors.brandHighlight);

    return Semantics(
      label: semanticLabel ?? 'Avatar $initials',
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: fg.withValues(alpha: 0.22)),
        ),
        child: Text(
          initials.toUpperCase(),
          style: TextStyle(
            fontFamily: AppTypography.displayFontFamily,
            fontSize: size * 0.34,
            fontWeight: FontWeight.w800,
            color: fg,
          ),
        ),
      ),
    );
  }
}

/// Separador horizontal coherente con el sistema visual, con etiqueta opcional.
class PzDivider extends StatelessWidget {
  const PzDivider({this.label, super.key});

  final String? label;

  @override
  Widget build(BuildContext context) {
    if (label == null) return const Divider();

    return Row(
      children: <Widget>[
        const Expanded(child: Divider()),
        Flexible(
          flex: 2,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
            child: PzText(
              label!,
              variant: PzTextVariant.metadata,
              textAlign: TextAlign.center,
            ),
          ),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}

/// Elemento compacto mostrado en encabezados institucionales sobre gradiente.
@immutable
class PzHeroChipItem {
  const PzHeroChipItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// Encabezado compacto de perfil institucional reutilizado en onboarding y Perfil.
class PzInstitutionalProfileHeader extends StatelessWidget {
  const PzInstitutionalProfileHeader({
    required this.initials,
    required this.fullName,
    required this.email,
    this.chips = const <PzHeroChipItem>[],
    this.footnote,
    super.key,
  });

  final String initials;
  final String fullName;
  final String email;
  final List<PzHeroChipItem> chips;
  final String? footnote;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              colors.heroStart,
              colors.heroMiddle,
              colors.heroEnd,
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  PzAvatar(
                    initials: initials,
                    size: 54,
                    backgroundColor: AppPalette.cream,
                    foregroundColor: AppPalette.forest,
                  ),
                  const SizedBox(width: AppSpacing.s16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        PzText(
                          fullName,
                          variant: PzTextVariant.headline,
                          color: AppPalette.smokeWhite,
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        PzText(
                          email,
                          variant: PzTextVariant.bodySecondary,
                          color: AppPalette.smokeWhite.withValues(alpha: 0.84),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (chips.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.s16),
                Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s8,
                  children: chips
                      .map(
                        (PzHeroChipItem chip) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s12,
                            vertical: AppSpacing.s4 + 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppPalette.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusPill,
                            ),
                            border: Border.all(
                              color: AppPalette.white.withValues(alpha: 0.24),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(
                                chip.icon,
                                size: 15,
                                color: AppPalette.cream,
                              ),
                              const SizedBox(width: AppSpacing.s4 + 2),
                              PzText(
                                chip.label,
                                variant: PzTextVariant.metadata,
                                color: AppPalette.smokeWhite,
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
              if (footnote != null) ...<Widget>[
                const SizedBox(height: AppSpacing.s12),
                PzText(
                  footnote!,
                  variant: PzTextVariant.metadata,
                  color: AppPalette.smokeWhite.withValues(alpha: 0.78),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

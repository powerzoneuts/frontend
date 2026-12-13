import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/core/theme/theme_mode_provider.dart';
import 'package:uts_powerzone/features/design_preview/presentation/design_preview_view_model.dart';
import 'package:uts_powerzone/l10n/app_localizations.dart';
import 'package:uts_powerzone/shared/widgets/design_system.dart';

/// Seccion de materiales Liquid Glass y biblioteca completa de botones.
class CatalogGlassAndButtonsSection extends ConsumerWidget {
  const CatalogGlassAndButtonsSection({
    required this.showGlass,
    required this.showButtons,
    super.key,
  });

  final bool showGlass;
  final bool showButtons;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final PzColorTheme colors = context.pzColors;
    final DesignPreviewState state = ref.watch(designPreviewViewModelProvider);
    final DesignPreviewViewModel vm = ref.read(
      designPreviewViewModelProvider.notifier,
    );
    final bool reduceTransparency = ref.watch(reduceTransparencyProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (showGlass) ...<Widget>[
          PzSectionContainer(
            title: l10n.glassSectionTitle,
            subtitle: l10n.glassSectionSubtitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                PzSwitchTile(
                  label: l10n.previewHighContrastGlassLabel,
                  subtitle:
                      'Incrementa opacidad y borde para mayor legibilidad.',
                  value: state.highContrastGlass,
                  onChanged: vm.setHighContrastGlass,
                ),
                const SizedBox(height: AppSpacing.s12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: <Color>[
                          colors.heroStart,
                          colors.brandSecondary,
                          colors.info.withValues(alpha: 0.78),
                        ],
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.s16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          PzGlassSurface(
                            variant: PzGlassVariant.light,
                            highContrast: state.highContrastGlass,
                            reduceTransparency: reduceTransparency,
                            child: const _GlassTierLabel(
                              title: 'Vidrio ligero',
                              subtitle: 'Chips, controles sutiles e insignias contextuales.',
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s12),
                          PzGlassSurface(
                            variant: PzGlassVariant.regular,
                            highContrast: state.highContrastGlass,
                            reduceTransparency: reduceTransparency,
                            child: const _GlassTierLabel(
                              title: 'Vidrio regular',
                              subtitle:
                                  'Tarjetas contextuales y paneles de resumen.',
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s12),
                          PzGlassSurface(
                            variant: PzGlassVariant.elevated,
                            highContrast: state.highContrastGlass,
                            reduceTransparency: reduceTransparency,
                            child: const _GlassTierLabel(
                              title: 'Vidrio elevado',
                              subtitle: 'Navegación flotante, diálogos, hojas y avisos.',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (showButtons) const SizedBox(height: AppSpacing.sectionGap),
        ],
        if (showButtons)
          PzSectionContainer(
            title: 'Biblioteca de botones',
            subtitle: 'Estados normal, carga, deshabilitado y variantes de acción accesibles.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                PzPrimaryButton(
                  label: state.isSimulatingLoading
                      ? 'Procesando acción…'
                      : l10n.componentPrimaryLoading,
                  icon: Icons.check_rounded,
                  isLoading: state.isSimulatingLoading,
                  onPressed: vm.toggleLoading,
                ),
                const SizedBox(height: AppSpacing.s12),
                PzSecondaryButton(
                  label: state.isSimulatingLoading
                      ? 'Detener estado de carga'
                      : l10n.componentSecondaryAction,
                  icon: Icons.tune_rounded,
                  onPressed: () {
                    if (state.isSimulatingLoading) {
                      vm.toggleLoading();
                    } else {
                      showPzSnackBar(
                        context,
                        message: 'Botón secundario activado en demostración.',
                      );
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.s12),
                PzGlassButton(
                  label: 'Botón con superficie Liquid Glass',
                  icon: Icons.auto_awesome_outlined,
                  isLoading: state.isSimulatingLoading,
                  onPressed: () {
                    showPzSnackBar(
                      context,
                      message: 'Botón Liquid Glass activado.',
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.s12),
                PzDestructiveButton(
                  label: 'Acción destructiva (con confirmación)',
                  onPressed: () async {
                    final bool confirmed = await showPzConfirmDialog(
                      context: context,
                      title: 'Confirmar acción de ejemplo',
                      message: 'Demostración de confirmación antes de una acción irreversible.',
                      confirmLabel: 'Confirmar',
                      isDestructive: true,
                    );
                    if (context.mounted && confirmed) {
                      showPzSnackBar(
                        context,
                        kind: PzStatusKind.warning,
                        message: 'Confirmación demostrativa completada.',
                      );
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.s12),
                PzPrimaryButton(
                  label: l10n.componentDisabledAction,
                  onPressed: null,
                ),
                const SizedBox(height: AppSpacing.s12),
                Wrap(
                  spacing: AppSpacing.s12,
                  runSpacing: AppSpacing.s8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.spaceBetween,
                  children: <Widget>[
                    PzTertiaryButton(
                      label: 'Acción terciaria',
                      icon: Icons.open_in_new_rounded,
                      onPressed: () {
                        showPzSnackBar(
                          context,
                          message: 'Acción terciaria ejecutada.',
                        );
                      },
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        PzIconButton(
                          icon: Icons.favorite_border_rounded,
                          tooltip: 'Botón icónico estándar',
                          onPressed: () {},
                        ),
                        const SizedBox(width: AppSpacing.s8),
                        PzIconButton(
                          icon: Icons.notifications_none_rounded,
                          tooltip: 'Botón icónico Liquid Glass',
                          useGlass: true,
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s12),
                Wrap(
                  spacing: AppSpacing.s12,
                  runSpacing: AppSpacing.s12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    PzFloatingActionButton(
                      icon: Icons.qr_code_2_rounded,
                      tooltip: 'FAB estándar',
                      onPressed: () {},
                    ),
                    PzFloatingActionButton(
                      icon: Icons.add_rounded,
                      label: 'FAB Liquid Glass',
                      tooltip: 'FAB extendido Liquid Glass',
                      useGlass: true,
                      onPressed: () {},
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s16),
                const PzDivider(label: 'Acceso institucional futuro'),
                const SizedBox(height: AppSpacing.s12),
                PzExternalAuthButton(
                  label: 'Continuar con cuenta institucional',
                  helperCaption:
                      'Componente visual genérico · Sin conexión en Fase 01.',
                  onPressed: () {
                    showPzSnackBar(
                      context,
                      message: 'Demostración visual: la autenticación Microsoft Entra ID corresponde a la Fase 02.',
                    );
                  },
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _GlassTierLabel extends StatelessWidget {
  const _GlassTierLabel({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        PzText(title, variant: PzTextVariant.title, color: colors.textPrimary),
        const SizedBox(height: AppSpacing.s4),
        PzText(
          subtitle,
          variant: PzTextVariant.bodySecondary,
          color: colors.textPrimary.withValues(alpha: 0.88),
        ),
      ],
    );
  }
}

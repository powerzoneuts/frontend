import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/app/router/app_routes.dart';
import 'package:uts_powerzone/core/config/app_config.dart';
import 'package:uts_powerzone/core/config/app_config_provider.dart';
import 'package:uts_powerzone/features/design_preview/presentation/design_preview_view_model.dart';
import 'package:uts_powerzone/l10n/app_localizations.dart';
import 'package:uts_powerzone/shared/widgets/design_system.dart';

/// Seccion de feedback, estados alternativos, dialogos, hojas y navegacion.
class CatalogFeedbackAndNavSection extends ConsumerWidget {
  const CatalogFeedbackAndNavSection({
    required this.showFeedback,
    required this.showNavigation,
    super.key,
  });

  final bool showFeedback;
  final bool showNavigation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final PzColorTheme colors = context.pzColors;
    final AppConfig config = ref.watch(appConfigProvider);
    final DesignPreviewState state = ref.watch(designPreviewViewModelProvider);
    final DesignPreviewViewModel vm = ref.read(
      designPreviewViewModelProvider.notifier,
    );

    final (String statusTitle, String statusMsg) = _copyForStatus(
      state.activeStatusKind,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (showFeedback) ...<Widget>[
          PzSectionContainer(
            title: 'Feedback, estados y animaciones',
            subtitle: 'Estados alternativos de Hatchable, skeleton, progreso, banners y animaciones accesibles.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                PzSurface(
                  backgroundColor: colors.surfaceSubtle,
                  child: const PzLoadingIndicator(),
                ),
                const SizedBox(height: AppSpacing.s12),
                const PzSkeletonCard(),
                const SizedBox(height: AppSpacing.s12),
                const PzLinearProgress(
                  label: 'Indicador de progreso',
                  value: 0.68,
                ),
                const SizedBox(height: AppSpacing.s12),
                const Row(
                  children: <Widget>[
                    Expanded(
                      child: PzText(
                        'Contador de notificaciones',
                        variant: PzTextVariant.label,
                      ),
                    ),
                    PzNotificationBadge(count: 3),
                    SizedBox(width: AppSpacing.s8),
                    PzNotificationBadge(count: 120),
                  ],
                ),
                const SizedBox(height: AppSpacing.s16),
                const PzText(
                  'Selector de estado alternativo',
                  variant: PzTextVariant.label,
                ),
                const SizedBox(height: AppSpacing.s8),
                Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s8,
                  children: PzStatusKind.values
                      .map(
                        (PzStatusKind kind) => PzFilterChip(
                          label: _labelForStatus(kind),
                          selected: state.activeStatusKind == kind,
                          onSelected: () => vm.setStatusKind(kind),
                        ),
                      )
                      .toList(growable: false),
                ),
                const SizedBox(height: AppSpacing.s16),
                PzAnimatedStateSwitcher(
                  child: PzBanner(
                    key: ValueKey<PzStatusKind>(state.activeStatusKind),
                    kind: state.activeStatusKind,
                    title: statusTitle,
                    message: statusMsg,
                  ),
                ),
                const SizedBox(height: AppSpacing.s12),
                PzStatusView(
                  kind: state.activeStatusKind,
                  title: statusTitle,
                  message: statusMsg,
                  primaryActionLabel: 'Acción sugerida',
                  onPrimaryAction: () {
                    showPzSnackBar(
                      context,
                      kind: state.activeStatusKind,
                      message: 'Estado "$statusTitle" probado correctamente.',
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.s16),
                PzSecondaryButton(
                  label: state.showAnimatedBanner
                      ? 'Ocultar bloque animado'
                      : 'Mostrar bloque animado',
                  icon: Icons.animation_rounded,
                  onPressed: vm.toggleAnimatedBanner,
                ),
                const SizedBox(height: AppSpacing.s8),
                PzAnimatedVisibility(
                  visible: state.showAnimatedBanner,
                  child: PzSurface(
                    key: const ValueKey<String>('animated_demo_box'),
                    backgroundColor: colors.surfaceWarm,
                    child: PzText(
                      'Transición de 180–220 ms respetando movimiento reducido.',
                      variant: PzTextVariant.bodySecondary,
                      color: colors.onSurfaceWarm,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          PzSectionContainer(
            title: 'Ventanas y capas flotantes',
            subtitle: 'Diálogos, hojas inferiores, menús contextuales y avisos superpuestos Liquid Glass.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                PzSecondaryButton(
                  label: 'Abrir diálogo Liquid Glass',
                  icon: Icons.chat_bubble_outline_rounded,
                  onPressed: () {
                    showPzDialog<void>(
                      context: context,
                      builder: (BuildContext dialogContext) => const PzDialog(
                        title: 'Diálogo de ejemplo',
                        message: 'Superficie Liquid Glass de alto contraste con cierre accesible.',
                        icon: Icons.info_outline_rounded,
                        primaryLabel: 'Entendido',
                        secondaryLabel: 'Cerrar',
                      ),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.s12),
                PzSecondaryButton(
                  label: 'Abrir panel inferior (Bottom Sheet)',
                  icon: Icons.vertical_align_bottom_rounded,
                  onPressed: () {
                    showPzBottomSheet<void>(
                      context: context,
                      title: 'Panel inferior de ejemplo',
                      subtitle: 'Respeta SafeArea, teclado y botón atrás.',
                      builder: (BuildContext sheetContext) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          const PzTextField(
                            label: 'Nota de prueba',
                            hintText: 'Verifica desplazamiento con teclado',
                          ),
                          const SizedBox(height: AppSpacing.s16),
                          PzPrimaryButton(
                            label: 'Cerrar panel',
                            onPressed: () => Navigator.of(sheetContext).pop(),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.s12),
                PzSecondaryButton(
                  label: 'Mostrar aviso superpuesto superior',
                  icon: Icons.notifications_active_outlined,
                  onPressed: () {
                    showPzOverlayNotice(
                      context,
                      title: 'UTS POWER ZONE',
                      tag: 'DEMO',
                      message: 'Aviso flotante superpuesto Liquid Glass (solo demostración).',
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.s12),
                Row(
                  children: <Widget>[
                    const Expanded(
                      child: PzText(
                        'Menú contextual reutilizable',
                        variant: PzTextVariant.label,
                      ),
                    ),
                    PzContextMenuButton<String>(
                      onSelected: (String value) {
                        showPzSnackBar(
                          context,
                          message: 'Opción seleccionada: $value',
                        );
                      },
                      items: const <PzContextMenuItem<String>>[
                        PzContextMenuItem<String>(
                          value: 'ver',
                          label: 'Ver detalle',
                          icon: Icons.visibility_outlined,
                        ),
                        PzContextMenuItem<String>(
                          value: 'editar',
                          label: 'Editar ejemplo',
                          icon: Icons.edit_outlined,
                        ),
                        PzContextMenuItem<String>(
                          value: 'eliminar',
                          label: 'Eliminar ejemplo',
                          icon: Icons.delete_outline_rounded,
                          isDestructive: true,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (showNavigation) const SizedBox(height: AppSpacing.sectionGap),
        ],
        if (showNavigation) ...<Widget>[
          PzSectionContainer(
            title: 'Navegación Liquid Glass y ambiente',
            subtitle: 'La barra flotante inferior simula la selección entre Inicio, Acceso, Horarios, Avisos y Perfil.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                PzBanner(
                  kind: PzStatusKind.info,
                  title:
                      'Destino simulado activo: ${PzFloatingBottomNav.studentDestinations()[state.selectedNavIndex].label}',
                  message: 'Toca cualquier pestaña en la barra inferior flotante para comprobar selección, icono y etiqueta.',
                ),
                const SizedBox(height: AppSpacing.s16),
                _EnvRow(
                  label: l10n.environmentNameLabel,
                  value: config.environment.code,
                ),
                const Divider(),
                _EnvRow(
                  label: l10n.environmentAppIdLabel,
                  value: config.provisionalApplicationId,
                ),
                const Divider(),
                _EnvRow(
                  label: l10n.environmentLocaleLabel,
                  value: '${config.localeCode} · ${config.functionalTimeZone}',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s20),
          PzSecondaryButton(
            label: l10n.previewTestUnknownRoute,
            icon: Icons.alt_route_rounded,
            onPressed: () => context.push('/ruta-desconocida-fase01'),
          ),
          const SizedBox(height: AppSpacing.s12),
          PzPrimaryButton(
            label: l10n.previewBackToWelcome,
            icon: Icons.arrow_back_rounded,
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.welcome);
              }
            },
          ),
        ],
      ],
    );
  }

  String _labelForStatus(PzStatusKind kind) {
    return switch (kind) {
      PzStatusKind.empty => 'Vacío',
      PzStatusKind.error => 'Error',
      PzStatusKind.success => 'Éxito',
      PzStatusKind.warning => 'Advertencia',
      PzStatusKind.info => 'Info',
      PzStatusKind.offline => 'Sin conexión',
      PzStatusKind.unauthorized => 'Sin permiso',
      PzStatusKind.pending => 'Pendiente',
    };
  }

  (String, String) _copyForStatus(PzStatusKind kind) {
    return switch (kind) {
      PzStatusKind.empty => (
        'Todavía no hay información para mostrar',
        'Estado vacío de referencia con guía clara para el usuario.',
      ),
      PzStatusKind.error => (
        'No pudimos completar la solicitud',
        'Error demostrativo con mensaje claro y acción de recuperación.',
      ),
      PzStatusKind.success => (
        'Acción de demostración completada',
        'Confirmación visual accesible (icono + texto + contraste).',
      ),
      PzStatusKind.warning => (
        'Revisa la información antes de continuar',
        'Advertencia contextual que no depende únicamente del color.',
      ),
      PzStatusKind.info => (
        'Información del sistema visual',
        'Aviso informativo coherente con la paleta DigitalBlue.',
      ),
      PzStatusKind.offline => (
        'La validación no se ha confirmado',
        'Sin conexión. Comprueba tu red e inténtalo de nuevo.',
      ),
      PzStatusKind.unauthorized => (
        'No tienes permisos para esta sección',
        'Estado de acceso restringido por rol autorizado.',
      ),
      PzStatusKind.pending => (
        'Validación pendiente de respuesta',
        'No se afirma éxito hasta recibir confirmación real.',
      ),
    };
  }
}

class _EnvRow extends StatelessWidget {
  const _EnvRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            flex: 2,
            child: PzText(label, variant: PzTextVariant.bodySecondary),
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            flex: 3,
            child: PzText(
              value,
              variant: PzTextVariant.metadata,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}

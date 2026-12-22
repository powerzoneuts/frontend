import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/features/notifications/domain/entities/notification_models.dart';
import 'package:uts_powerzone/features/notifications/presentation/viewmodels/notification_preferences_controller.dart';
import 'package:uts_powerzone/shared/widgets/design_system.dart';

/// Pantalla secundaria de preferencias de avisos y permiso de dispositivo.
class NotificationPreferencesScreen extends ConsumerStatefulWidget {
  const NotificationPreferencesScreen({super.key});

  @override
  ConsumerState<NotificationPreferencesScreen> createState() =>
      _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState
    extends ConsumerState<NotificationPreferencesScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref
          .read(notificationPreferencesControllerProvider.notifier)
          .refreshPermissionOnly();
    }
  }

  @override
  Widget build(BuildContext context) {
    final NotificationPreferencesUiState state = ref.watch(
      notificationPreferencesControllerProvider,
    );
    final NotificationPreferencesController controller = ref.read(
      notificationPreferencesControllerProvider.notifier,
    );

    final (
      String permLabel,
      PzBadgeTone permTone,
    ) = switch (state.permissionStatus) {
      SystemNotificationPermissionStatus.granted => (
        'Permitido en este dispositivo',
        PzBadgeTone.success,
      ),
      SystemNotificationPermissionStatus.denied => (
        'No concedido',
        PzBadgeTone.warning,
      ),
      SystemNotificationPermissionStatus.permanentlyDenied => (
        'Desactivado en ajustes del sistema',
        PzBadgeTone.error,
      ),
      SystemNotificationPermissionStatus.notRequested => (
        'Sin solicitar todavía',
        PzBadgeTone.neutral,
      ),
      SystemNotificationPermissionStatus.unavailable => (
        'No disponible en este entorno',
        PzBadgeTone.neutral,
      ),
    };

    return PzScaffold(
      scrollable: true,
      appBar: PzTopBar(
        title: 'Preferencias de avisos',
        showBackButton: true,
        onBackPressed: () => context.pop(),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          PzSurface(
            padding: const EdgeInsets.all(AppSpacing.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const PzText(
                  'Notificaciones en el dispositivo',
                  variant: PzTextVariant.title,
                ),
                const SizedBox(height: AppSpacing.s8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: PzBadge(label: permLabel, tone: permTone),
                ),
                const SizedBox(height: AppSpacing.s8),
                const PzText(
                  'Puedes consultar la bandeja de Avisos dentro de la app incluso sin activar notificaciones del sistema. El envío push con la app cerrada depende de la integración backend.',
                  variant: PzTextVariant.bodySecondary,
                ),
                const SizedBox(height: AppSpacing.s12),
                const PzBadge(
                  label: 'Entrega push en segundo plano pendiente',
                  tone: PzBadgeTone.info,
                  icon: Icons.cloud_off_outlined,
                ),
                const SizedBox(height: AppSpacing.s12),
                if (state.permissionStatus ==
                    SystemNotificationPermissionStatus.notRequested)
                  PzPrimaryButton(
                    label: 'Permitir notificaciones',
                    icon: Icons.notifications_outlined,
                    onPressed: controller.requestDevicePermission,
                  )
                else if (state.permissionStatus ==
                        SystemNotificationPermissionStatus.denied ||
                    state.permissionStatus ==
                        SystemNotificationPermissionStatus.permanentlyDenied)
                  PzSecondaryButton(
                    label: 'Abrir ajustes del sistema',
                    icon: Icons.settings_outlined,
                    onPressed: controller.openSettings,
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          if (state.actionMessage != null) ...<Widget>[
            PzInfoCard(
              title: state.actionMessage!,
              description: 'Cambio confirmado en esta sesión.',
              icon: Icons.check_circle_outline_rounded,
            ),
            const SizedBox(height: AppSpacing.s12),
          ],
          if (state.actionFailure != null) ...<Widget>[
            PzInfoCard(
              title: 'No se pudo actualizar',
              description: state.actionFailure!.message,
              icon: Icons.error_outline_rounded,
              badge: const PzBadge(label: 'Error', tone: PzBadgeTone.error),
            ),
            const SizedBox(height: AppSpacing.s12),
          ],
          const PzText(
            'Categorías de avisos de cuenta',
            variant: PzTextVariant.title,
          ),
          const SizedBox(height: AppSpacing.s8),
          if (state.isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.s24),
              child: PzLoadingIndicator(
                message: 'Consultando preferencias de cuenta...',
              ),
            )
          else if (state.isBackendPending)
            PzStatusView(
              kind: PzStatusKind.pending,
              title: 'Preferencias en integración',
              message: state.failure?.message ?? 'Aún no es posible sincronizar tus categorías con el servidor.',
              primaryActionLabel: 'Reintentar',
              onPrimaryAction: controller.load,
            )
          else if (state.failure != null)
            PzStatusView(
              kind: PzStatusKind.error,
              title: 'No pudimos cargar las categorías',
              message: state.failure!.message,
              primaryActionLabel: 'Reintentar',
              onPrimaryAction: controller.load,
            )
          else
            PzSurface(
              padding: const EdgeInsets.all(AppSpacing.s12),
              child: Column(
                children: <Widget>[
                  for (final NotificationCategoryPreference pref
                      in state.preferences) ...<Widget>[
                    PzSwitchTile(
                      label: pref.label,
                      subtitle: pref.isEditable
                          ? pref.description
                          : (pref.lockReason ?? pref.description),
                      value: pref.enabled,
                      onChanged:
                          !pref.isEditable || state.updatingCategory != null
                          ? null
                          : (bool next) =>
                                controller.toggleCategory(pref.category, next),
                    ),
                    if (pref != state.preferences.last)
                      const Divider(height: AppSpacing.s16),
                  ],
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.s24),
        ],
      ),
    );
  }
}

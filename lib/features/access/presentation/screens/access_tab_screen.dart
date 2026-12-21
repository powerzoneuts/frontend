import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/app/router/app_routes.dart';
import 'package:uts_powerzone/features/access/domain/entities/access_failure.dart';
import 'package:uts_powerzone/features/access/domain/entities/access_models.dart';
import 'package:uts_powerzone/features/access/presentation/viewmodels/access_controller.dart';
import 'package:uts_powerzone/features/access/presentation/widgets/qr_pass_card.dart';
import 'package:uts_powerzone/features/auth/domain/entities/auth_state.dart';
import 'package:uts_powerzone/features/auth/domain/entities/user_role.dart';
import 'package:uts_powerzone/features/auth/presentation/viewmodels/auth_controller.dart';
import 'package:uts_powerzone/l10n/app_localizations.dart';
import 'package:uts_powerzone/shared/widgets/design_system.dart';

/// Destino permanente `Acceso` (`/access`) para control QR, geolocalizacion
/// y entrada al escaner de porteria segun el rol verificado en servidor.
class AccessTabScreen extends ConsumerStatefulWidget {
  const AccessTabScreen({super.key});

  @override
  ConsumerState<AccessTabScreen> createState() => _AccessTabScreenState();
}

class _AccessTabScreenState extends ConsumerState<AccessTabScreen>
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
      unawaited(ref.read(accessControllerProvider.notifier).onAppResumed());
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AuthState authState = ref.watch(authControllerProvider);
    final UserRole? role = authState.activeRole;

    if (role == UserRole.trainer || role == UserRole.admin) {
      return _AuthorizedGatekeeperAccessView(
        title: l10n.navAccess,
        role: role!,
      );
    }

    return _StudentAccessView(title: l10n.navAccess);
  }
}

class _AuthorizedGatekeeperAccessView extends ConsumerWidget {
  const _AuthorizedGatekeeperAccessView({
    required this.title,
    required this.role,
  });

  final String title;
  final UserRole role;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AccessUiState state = ref.watch(accessControllerProvider);
    final AccessOverviewSnapshot? overview = state.overview;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        PzTopBar(title: title),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenHorizontal,
              AppSpacing.s16,
              AppSpacing.screenHorizontal,
              124,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                PzSurface(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Wrap(
                        spacing: AppSpacing.s8,
                        runSpacing: AppSpacing.s8,
                        children: <Widget>[
                          PzBadge(
                            label: role.displayLabel,
                            tone: PzBadgeTone.primary,
                            icon: Icons.verified_user_outlined,
                          ),
                          if (overview != null && overview.isDemoData)
                            const PzBadge(
                              label: 'Entorno de demostración',
                              tone: PzBadgeTone.warning,
                              icon: Icons.visibility_outlined,
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s12),
                      const PzText(
                        'Validación de acceso en portería',
                        variant: PzTextVariant.headline,
                      ),
                      const SizedBox(height: AppSpacing.s8),
                      const PzText(
                        'Escanea el código QR presentado por el estudiante para que el servidor verifique firma, reserva, ubicación y aforo antes de registrar el ingreso o la salida.',
                        variant: PzTextVariant.bodySecondary,
                      ),
                      const SizedBox(height: AppSpacing.s20),
                      PzPrimaryButton(
                        label: 'Abrir escáner de portería',
                        icon: Icons.qr_code_scanner_rounded,
                        onPressed: () => context.push(AppRoutes.accessScanner),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s16),
                if (overview != null && overview.isBackendPending)
                  PzBanner(
                    kind: PzStatusKind.pending,
                    title: 'Validación institucional no disponible',
                    message: overview.statusMessage,
                  )
                else
                  const PzInfoCard(
                    title: 'Reglas de verificación en sede',
                    description: 'Cada lectura evita duplicados accidentales y requiere respuesta confirmada del servidor. El dispositivo nunca autoriza accesos por reloj local o simulación.',
                    icon: Icons.security_outlined,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StudentAccessView extends ConsumerWidget {
  const _StudentAccessView({required this.title});

  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AccessUiState state = ref.watch(accessControllerProvider);
    final AccessController controller = ref.read(
      accessControllerProvider.notifier,
    );
    final AccessOverviewSnapshot? overview = state.overview;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        PzTopBar(
          title: title,
          actions: <Widget>[
            PzIconButton(
              icon: Icons.refresh_rounded,
              tooltip: 'Actualizar estado de acceso',
              onPressed: state.isLoadingOverview
                  ? null
                  : () => controller.loadInitial(),
            ),
          ],
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => controller.loadInitial(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.s16,
                AppSpacing.screenHorizontal,
                124,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (state.isLoadingOverview && overview == null)
                    const PzSkeletonCard()
                  else if (state.overviewFailure != null && overview == null)
                    PzStatusView(
                      kind: state.overviewFailure is AccessNetworkFailure
                          ? PzStatusKind.offline
                          : PzStatusKind.error,
                      title: 'No pudimos consultar tu estado de acceso',
                      message: state.overviewFailure!.message,
                      primaryActionLabel: 'Reintentar',
                      onPrimaryAction: () => controller.loadInitial(),
                    )
                  else if (overview != null && overview.isBackendPending)
                    _BackendPendingAccessCard(
                      overview: overview,
                      onRetry: () => controller.loadInitial(),
                      onHelp: () => context.push(AppRoutes.authHelp),
                    )
                  else if (overview != null) ...<Widget>[
                    if (state.feedbackMessage != null) ...<Widget>[
                      PzBanner(
                        kind: PzStatusKind.success,
                        title: state.feedbackMessage!,
                      ),
                      const SizedBox(height: AppSpacing.s16),
                    ],
                    if (overview.activeSession != null) ...<Widget>[
                      _ActiveSessionCard(
                        session: overview.activeSession!,
                        elapsed: state.sessionElapsed,
                        isClosing: state.isClosingSession,
                        onRegisterExit: () =>
                            controller.registerConfirmedExit(),
                      ),
                      const SizedBox(height: AppSpacing.s16),
                    ],
                    _AccessOverviewAndActionCard(
                      overview: overview,
                      state: state,
                      controller: controller,
                      onOpenSchedules: () => context.go(AppRoutes.schedules),
                    ),
                    if (state.awaitingLocationRationale) ...<Widget>[
                      const SizedBox(height: AppSpacing.s16),
                      _LocationRationaleCard(
                        message: state.locationMessage ?? 'Solicitamos tu ubicación únicamente al pedir ingreso para comprobar tu cercanía al gimnasio UTS.',
                        isBusy: state.isRequestingPass,
                        onConfirm: () =>
                            controller.confirmLocationAndRequestQr(),
                        onCancel: () => controller.dismissLocationRationale(),
                      ),
                    ] else if (_shouldShowLocationRecovery(state)) ...<Widget>[
                      const SizedBox(height: AppSpacing.s16),
                      _LocationRecoveryCard(
                        status: state.locationStatus,
                        message: state.locationMessage,
                        onRetry: () => controller.beginAccessVerification(),
                        onOpenAppSettings: () =>
                            controller.openSystemAppSettings(),
                        onOpenLocationSettings: () =>
                            controller.openSystemLocationSettings(),
                      ),
                    ],
                    if (state.requestFailure != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.s16),
                      _AccessFailureCard(
                        failure: state.requestFailure!,
                        onRetry: () => controller.beginAccessVerification(),
                        onOpenSchedules: () => context.go(AppRoutes.schedules),
                      ),
                    ],
                    if (state.activePass != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.s16),
                      AccessQrPassCard(
                        pass: state.activePass!,
                        isExpired: state.isPassExpired,
                        remaining: state.passRemaining,
                        isRenewing: state.isRequestingPass,
                        onRenew: () => controller.renewQrPass(),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.s24),
                    _AttendanceHistorySection(
                      state: state,
                      onRetry: () => controller.loadHistory(reset: true),
                      onLoadMore: () => controller.loadHistory(reset: false),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  bool _shouldShowLocationRecovery(AccessUiState state) {
    if (state.awaitingLocationRationale) return false;
    return switch (state.locationStatus) {
      LocationReadinessStatus.serviceDisabled ||
      LocationReadinessStatus.denied ||
      LocationReadinessStatus.deniedForever ||
      LocationReadinessStatus.unavailableOrInsufficient => true,
      _ => false,
    };
  }
}

class _BackendPendingAccessCard extends StatelessWidget {
  const _BackendPendingAccessCard({
    required this.overview,
    required this.onRetry,
    required this.onHelp,
  });

  final AccessOverviewSnapshot overview;
  final VoidCallback onRetry;
  final VoidCallback onHelp;

  @override
  Widget build(BuildContext context) {
    return PzStatusView(
      kind: PzStatusKind.pending,
      title: 'Acceso al gimnasio no disponible',
      message: overview.statusMessage,
      primaryActionLabel: 'Volver a intentar',
      onPrimaryAction: onRetry,
      secondaryActionLabel: 'Ayuda para ingresar',
      onSecondaryAction: onHelp,
    );
  }
}

class _ActiveSessionCard extends StatelessWidget {
  const _ActiveSessionCard({
    required this.session,
    required this.elapsed,
    required this.isClosing,
    required this.onRegisterExit,
  });

  final ActiveAttendanceSession session;
  final Duration elapsed;
  final bool isClosing;
  final VoidCallback onRegisterExit;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final String startHour = _formatClock(session.checkInAt);

    return PzSurface(
      backgroundColor: colors.successContainer,
      borderColor: colors.success.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: <Widget>[
              const PzBadge(
                label: 'Asistencia activa',
                tone: PzBadgeTone.success,
                icon: Icons.check_circle_outline_rounded,
              ),
              if (session.isDemoData)
                const PzBadge(
                  label: 'Sesión de demostración',
                  tone: PzBadgeTone.info,
                  icon: Icons.visibility_outlined,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          PzText(
            'Ingreso confirmado desde las $startHour',
            variant: PzTextVariant.title,
            color: colors.onSuccessContainer,
          ),
          const SizedBox(height: AppSpacing.s4),
          PzText(
            '${session.scheduleLabel} · ${session.locationLabel}',
            variant: PzTextVariant.bodySecondary,
            color: colors.onSuccessContainer,
          ),
          const SizedBox(height: AppSpacing.s12),
          Row(
            children: <Widget>[
              Icon(
                Icons.schedule_rounded,
                size: 18,
                color: colors.onSuccessContainer,
              ),
              const SizedBox(width: AppSpacing.s8),
              PzText(
                'Duración en sala: ${_formatElapsed(elapsed)}',
                variant: PzTextVariant.label,
                color: colors.onSuccessContainer,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s16),
          PzSecondaryButton(
            label: 'Registrar salida',
            icon: Icons.logout_rounded,
            isLoading: isClosing,
            onPressed: isClosing ? null : onRegisterExit,
          ),
        ],
      ),
    );
  }

  String _formatClock(DateTime dt) {
    final int hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final String minute = dt.minute.toString().padLeft(2, '0');
    final String period = dt.hour >= 12 ? 'p. m.' : 'a. m.';
    return '$hour:$minute $period';
  }

  String _formatElapsed(Duration d) {
    final int hours = d.inHours;
    final int minutes = d.inMinutes.remainder(60);
    final int seconds = d.inSeconds.remainder(60);
    if (hours > 0) {
      return '${hours}h ${minutes.toString().padLeft(2, '0')}m';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

class _AccessOverviewAndActionCard extends StatelessWidget {
  const _AccessOverviewAndActionCard({
    required this.overview,
    required this.state,
    required this.controller,
    required this.onOpenSchedules,
  });

  final AccessOverviewSnapshot overview;
  final AccessUiState state;
  final AccessController controller;
  final VoidCallback onOpenSchedules;

  @override
  Widget build(BuildContext context) {
    final PzBadgeTone availabilityTone = switch (overview.availabilityStatus) {
      GymAvailabilityStatus.open => PzBadgeTone.success,
      GymAvailabilityStatus.nearCapacity => PzBadgeTone.warning,
      GymAvailabilityStatus.full ||
      GymAvailabilityStatus.closed => PzBadgeTone.error,
      GymAvailabilityStatus.pendingIntegration => PzBadgeTone.wine,
    };

    final AccessReservationSnapshot? reservation = overview.activeReservation;
    final bool hasReservation = reservation != null;

    return PzSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: <Widget>[
              PzBadge(
                label: overview.availabilityLabel,
                tone: availabilityTone,
              ),
              if (overview.isDemoData)
                const PzBadge(
                  label: 'Demostración',
                  tone: PzBadgeTone.info,
                  icon: Icons.visibility_outlined,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          const PzText(
            'Pase personal de ingreso',
            variant: PzTextVariant.headline,
          ),
          const SizedBox(height: AppSpacing.s4),
          PzText(overview.statusMessage, variant: PzTextVariant.bodySecondary),
          const SizedBox(height: AppSpacing.s16),
          if (hasReservation)
            PzInfoCard(
              title: reservation.scheduleLabel,
              description: reservation.locationLabel,
              icon: Icons.event_available_rounded,
              badge: PzBadge(
                label: reservation.statusLabel,
                tone: PzBadgeTone.info,
              ),
            )
          else
            PzBanner(
              kind: PzStatusKind.warning,
              title: 'Sin reserva vigente',
              message: 'Necesitas una franja reservada para solicitar ingreso al gimnasio.',
              actionLabel: 'Ver horarios',
              onAction: onOpenSchedules,
            ),
          if (state.activePass == null &&
              overview.activeSession == null) ...<Widget>[
            const SizedBox(height: AppSpacing.s16),
            PzPrimaryButton(
              label: state.isRequestingPass
                  ? 'Validando ubicación…'
                  : 'Generar código de ingreso',
              icon: Icons.qr_code_2_rounded,
              isLoading: state.isRequestingPass,
              onPressed:
                  state.isRequestingPass || state.awaitingLocationRationale
                  ? null
                  : () => controller.beginAccessVerification(),
            ),
          ],
        ],
      ),
    );
  }
}

class _LocationRationaleCard extends StatelessWidget {
  const _LocationRationaleCard({
    required this.message,
    required this.isBusy,
    required this.onConfirm,
    required this.onCancel,
  });

  final String message;
  final bool isBusy;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    return PzSurface(
      backgroundColor: colors.infoContainer,
      borderColor: colors.info.withValues(alpha: 0.4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                Icons.my_location_rounded,
                color: colors.onInfoContainer,
                size: 22,
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: PzText(
                  'Comprobación de ubicación en sede',
                  variant: PzTextVariant.title,
                  color: colors.onInfoContainer,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          PzText(
            message,
            variant: PzTextVariant.bodySecondary,
            color: colors.onInfoContainer,
          ),
          const SizedBox(height: AppSpacing.s16),
          PzPrimaryButton(
            label: 'Permitir ubicación y continuar',
            icon: Icons.location_on_outlined,
            isLoading: isBusy,
            onPressed: isBusy ? null : onConfirm,
          ),
          const SizedBox(height: AppSpacing.s8),
          PzTertiaryButton(
            label: 'Ahora no',
            onPressed: isBusy ? null : onCancel,
          ),
        ],
      ),
    );
  }
}

class _LocationRecoveryCard extends StatelessWidget {
  const _LocationRecoveryCard({
    required this.status,
    required this.message,
    required this.onRetry,
    required this.onOpenAppSettings,
    required this.onOpenLocationSettings,
  });

  final LocationReadinessStatus status;
  final String? message;
  final VoidCallback onRetry;
  final VoidCallback onOpenAppSettings;
  final VoidCallback onOpenLocationSettings;

  @override
  Widget build(BuildContext context) {
    final String title = switch (status) {
      LocationReadinessStatus.serviceDisabled =>
        'Ubicación del teléfono desactivada',
      LocationReadinessStatus.deniedForever => 'Permiso de ubicación bloqueado',
      LocationReadinessStatus.denied => 'Permiso de ubicación requerido',
      _ => 'Ubicación no disponible o imprecisa',
    };

    final String body =
        message ??
        'Verifica los permisos de ubicación en tu dispositivo e intenta nuevamente.';

    final String primaryLabel = switch (status) {
      LocationReadinessStatus.serviceDisabled => 'Activar ubicación',
      LocationReadinessStatus.deniedForever => 'Abrir ajustes',
      _ => 'Intentar de nuevo',
    };

    final VoidCallback primaryAction = switch (status) {
      LocationReadinessStatus.serviceDisabled => onOpenLocationSettings,
      LocationReadinessStatus.deniedForever => onOpenAppSettings,
      _ => onRetry,
    };

    return PzStatusView(
      kind: PzStatusKind.warning,
      title: title,
      message: body,
      primaryActionLabel: primaryLabel,
      onPrimaryAction: primaryAction,
      secondaryActionLabel:
          status == LocationReadinessStatus.serviceDisabled ||
              status == LocationReadinessStatus.deniedForever
          ? 'Reintentar comprobación'
          : null,
      onSecondaryAction:
          status == LocationReadinessStatus.serviceDisabled ||
              status == LocationReadinessStatus.deniedForever
          ? onRetry
          : null,
    );
  }
}

class _AccessFailureCard extends StatelessWidget {
  const _AccessFailureCard({
    required this.failure,
    required this.onRetry,
    required this.onOpenSchedules,
  });

  final AccessFailure failure;
  final VoidCallback onRetry;
  final VoidCallback onOpenSchedules;

  @override
  Widget build(BuildContext context) {
    final AccessFailure f = failure;
    final bool missingReservation =
        f is AccessRejectedFailure &&
        f.reason == AccessRejectionReason.noActiveReservation;

    final PzStatusKind kind = switch (f) {
      AccessNetworkFailure() => PzStatusKind.offline,
      AccessServiceUnavailableFailure() => PzStatusKind.pending,
      AccessRejectedFailure() => PzStatusKind.unauthorized,
      _ => PzStatusKind.warning,
    };

    final String title = switch (f) {
      AccessRejectedFailure(
        reason: AccessRejectionReason.noActiveReservation,
      ) =>
        'Sin reserva activa para esta franja',
      AccessRejectedFailure(reason: AccessRejectionReason.outsideGeofence) =>
        'Fuera de la zona del gimnasio',
      AccessRejectedFailure(reason: AccessRejectionReason.capacityFull) =>
        'Aforo completo en este momento',
      AccessRejectedFailure(reason: AccessRejectionReason.tokenExpired) =>
        'Pase QR vencido',
      AccessServiceUnavailableFailure() => 'Acceso institucional no disponible',
      AccessNetworkFailure() => 'Sin conexión con el servidor',
      _ => 'No fue posible validar el acceso',
    };

    return PzStatusView(
      kind: kind,
      title: title,
      message: f.message,
      primaryActionLabel: missingReservation ? 'Ir a horarios' : 'Reintentar',
      onPrimaryAction: missingReservation ? onOpenSchedules : onRetry,
      secondaryActionLabel: missingReservation ? 'Volver a intentar' : null,
      onSecondaryAction: missingReservation ? onRetry : null,
    );
  }
}

class _AttendanceHistorySection extends StatelessWidget {
  const _AttendanceHistorySection({
    required this.state,
    required this.onRetry,
    required this.onLoadMore,
  });

  final AccessUiState state;
  final VoidCallback onRetry;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s4,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            const PzText(
              'Historial de asistencias',
              variant: PzTextVariant.title,
            ),
            if (state.overview?.isDemoData ?? false)
              const PzBadge(
                label: 'Datos demo',
                tone: PzBadgeTone.info,
                icon: Icons.visibility_outlined,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.s12),
        if (state.isLoadingHistory && state.historyItems.isEmpty)
          const PzSkeletonCard()
        else if (state.historyFailure != null && state.historyItems.isEmpty)
          PzStatusView(
            kind: PzStatusKind.error,
            title: 'No pudimos cargar tu historial',
            message: state.historyFailure!.message,
            primaryActionLabel: 'Reintentar',
            onPrimaryAction: onRetry,
          )
        else if (state.historyItems.isEmpty)
          const PzStatusView(
            kind: PzStatusKind.empty,
            title: 'Aún no registras asistencias',
            message: 'Cuando completes ingresos validados en portería verás fecha, franja horaria y duración aquí.',
          )
        else ...<Widget>[
          ...state.historyItems.map(
            (AttendanceHistoryRecord item) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s12),
              child: PzInfoCard(
                title: '${item.dateLabel} · ${item.slotLabel}',
                description: 'Duración: ${item.durationLabel}',
                icon: Icons.history_rounded,
                badge: PzBadge(
                  label: item.statusLabel,
                  tone: PzBadgeTone.neutral,
                ),
              ),
            ),
          ),
          if (state.historyHasMore)
            PzSecondaryButton(
              label: state.isLoadingMoreHistory
                  ? 'Cargando registros…'
                  : 'Cargar más asistencias',
              icon: Icons.expand_more_rounded,
              isLoading: state.isLoadingMoreHistory,
              onPressed: state.isLoadingMoreHistory ? null : onLoadMore,
            ),
        ],
      ],
    );
  }
}

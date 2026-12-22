import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uts_powerzone/app/router/app_routes.dart';
import 'package:uts_powerzone/core/utils/spanish_date_formatter.dart';
import 'package:uts_powerzone/features/schedules/domain/entities/schedule_models.dart';
import 'package:uts_powerzone/features/schedules/presentation/providers/schedules_providers.dart';
import 'package:uts_powerzone/features/schedules/presentation/viewmodels/schedules_controller.dart';
import 'package:uts_powerzone/l10n/app_localizations.dart';
import 'package:uts_powerzone/shared/widgets/design_system.dart';

/// Destino permanente `Horarios` (`F05-A`: Disponibilidad y Mis reservas).
class SchedulesTabScreen extends ConsumerStatefulWidget {
  const SchedulesTabScreen({super.key});

  @override
  ConsumerState<SchedulesTabScreen> createState() => _SchedulesTabScreenState();
}

class _SchedulesTabScreenState extends ConsumerState<SchedulesTabScreen>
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
      ref.read(schedulesControllerProvider.notifier).onAppResumed();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final SchedulesUiState state = ref.watch(schedulesControllerProvider);
    final SchedulesController controller = ref.read(
      schedulesControllerProvider.notifier,
    );
    final DateTime referenceNow = ref.watch(schedulesClockProvider)();
    final bool isDemo =
        state.dayAvailability?.isDemoData ??
        state.upcomingBookings.any((ReservationRecord b) => b.isDemoData) ||
            state.pastBookings.any((ReservationRecord b) => b.isDemoData);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        PzTopBar(
          title: l10n.navSchedules,
          actions: <Widget>[
            IconButton(
              tooltip: 'Actualizar horarios',
              onPressed: state.isLoadingDay || state.isLoadingReservations
                  ? null
                  : controller.loadInitial,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: controller.loadInitial,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.s12,
                AppSpacing.screenHorizontal,
                116,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _SegmentSwitch(
                    active: state.activeSegment,
                    upcomingCount: state.upcomingBookings.length,
                    onChanged: controller.selectSegment,
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  if (isDemo) ...<Widget>[
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: PzBadge(
                        label: 'Demostración · Cupos y reservas ficticias',
                        tone: PzBadgeTone.info,
                        icon: Icons.visibility_outlined,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s12),
                  ],
                  if (state.modifyingBooking != null) ...<Widget>[
                    _ModifyingBanner(
                      original: state.modifyingBooking!,
                      referenceNow: referenceNow,
                      onCancel: controller.cancelModifyingBooking,
                    ),
                    const SizedBox(height: AppSpacing.s12),
                  ],
                  if (state.actionMessage != null) ...<Widget>[
                    _FeedbackBanner(
                      message: state.actionMessage!,
                      isError: false,
                      onDismiss: controller.clearActionFeedback,
                    ),
                    const SizedBox(height: AppSpacing.s12),
                  ],
                  if (state.actionFailure != null) ...<Widget>[
                    _FeedbackBanner(
                      message: state.actionFailure!.message,
                      isError: true,
                      onDismiss: controller.clearActionFeedback,
                    ),
                    const SizedBox(height: AppSpacing.s12),
                  ],
                  if (state.isBackendPending)
                    _buildPendingState(controller)
                  else if (state.activeSegment ==
                      SchedulesTabSegment.availability)
                    _buildAvailabilitySection(
                      context,
                      state,
                      controller,
                      referenceNow,
                    )
                  else
                    _buildMyBookingsSection(
                      context,
                      state,
                      controller,
                      referenceNow,
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPendingState(SchedulesController controller) {
    return PzStatusView(
      kind: PzStatusKind.pending,
      title: 'No podemos consultar los horarios en este momento',
      message: 'La integración institucional de horarios y reservas todavía no está disponible. Intenta más tarde o vuelve al inicio.',
      primaryActionLabel: 'Reintentar',
      onPrimaryAction: controller.loadInitial,
      secondaryActionLabel: 'Ir a Inicio',
      onSecondaryAction: () => context.go(AppRoutes.home),
    );
  }

  Widget _buildAvailabilitySection(
    BuildContext context,
    SchedulesUiState state,
    SchedulesController controller,
    DateTime referenceNow,
  ) {
    final int horizon = state.dayAvailability?.rules.bookingHorizonDays ?? 7;
    final DateTime today = SpanishDateFormatter.dateOnly(referenceNow);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _DaySelectorStrip(
          today: today,
          selectedDate: state.selectedDate,
          horizonDays: horizon,
          onSelect: controller.selectDate,
        ),
        const SizedBox(height: AppSpacing.s16),
        if (state.isLoadingDay)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.s24),
            child: PzLoadingIndicator(
              message: 'Consultando franjas y cupos conocidos...',
            ),
          )
        else if (state.dayFailure != null)
          PzStatusView(
            kind: PzStatusKind.error,
            title: 'No pudimos cargar las franjas',
            message: state.dayFailure!.message,
            primaryActionLabel: 'Reintentar',
            onPrimaryAction: controller.refreshAvailability,
          )
        else if (state.dayAvailability == null ||
            state.dayAvailability!.facilityStatus == FacilityDayStatus.closed)
          PzStatusView(
            kind: PzStatusKind.warning,
            title: 'Sede cerrada en esta fecha',
            message:
                state.dayAvailability?.facilityMessage ??
                'No hay atención programada para el día seleccionado.',
          )
        else if (state.dayAvailability!.facilityStatus ==
            FacilityDayStatus.outsideWindow)
          PzStatusView(
            kind: PzStatusKind.info,
            title: 'Fecha fuera de plazo',
            message:
                state.dayAvailability?.facilityMessage ??
                'Selecciona una fecha dentro del horizonte habilitado.',
          )
        else if (state.dayAvailability!.slots.isEmpty)
          const PzStatusView(
            kind: PzStatusKind.empty,
            title: 'Sin franjas disponibles',
            message: 'No encontramos franjas habilitadas para este día. Prueba seleccionando otra fecha.',
          )
        else ...<Widget>[
          const PzText(
            'Cupos mostrados según el último dato conocido. No equivalen al aforo físico dentro de la sala.',
            variant: PzTextVariant.metadata,
          ),
          const SizedBox(height: AppSpacing.s12),
          for (final ScheduleSlot slot
              in state.dayAvailability!.slots) ...<Widget>[
            _SlotCard(
              slot: slot,
              referenceNow: referenceNow,
              isModifyingMode: state.modifyingBooking != null,
              isBusy: state.isMutating,
              onTapBook: () => _openConfirmBookingSheet(
                context,
                slot,
                referenceNow,
                state.modifyingBooking,
                controller,
              ),
              onTapViewBookings: () =>
                  controller.selectSegment(SchedulesTabSegment.myBookings),
            ),
            const SizedBox(height: AppSpacing.s12),
          ],
        ],
      ],
    );
  }

  Widget _buildMyBookingsSection(
    BuildContext context,
    SchedulesUiState state,
    SchedulesController controller,
    DateTime referenceNow,
  ) {
    if (state.isLoadingReservations) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.s24),
        child: PzLoadingIndicator(
          message: 'Actualizando próximas y anteriores...',
        ),
      );
    }

    if (state.reservationsFailure != null) {
      return PzStatusView(
        kind: PzStatusKind.error,
        title: 'No pudimos cargar tus reservas',
        message: state.reservationsFailure!.message,
        primaryActionLabel: 'Reintentar',
        onPrimaryAction: controller.refreshReservations,
      );
    }

    final bool hasAny =
        state.upcomingBookings.isNotEmpty || state.pastBookings.isNotEmpty;
    if (!hasAny) {
      return PzStatusView(
        kind: PzStatusKind.empty,
        title: 'Aún no tienes reservas',
        message: 'Explora las franjas disponibles y confirma tu próximo entrenamiento.',
        primaryActionLabel: 'Ver disponibilidad',
        onPrimaryAction: () =>
            controller.selectSegment(SchedulesTabSegment.availability),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PzText('Próximas reservas', variant: PzTextVariant.title),
        const SizedBox(height: AppSpacing.s8),
        if (state.upcomingBookings.isEmpty)
          const PzInfoCard(
            title: 'Sin reservas próximas',
            description:
                'Cuando reserves una franja aparecerá aquí y en Inicio.',
            icon: Icons.event_available_outlined,
          )
        else
          for (final ReservationRecord booking
              in state.upcomingBookings) ...<Widget>[
            _ReservationCard(
              booking: booking,
              referenceNow: referenceNow,
              isBusy: state.isMutating,
              onCancel: booking.canCancel
                  ? () => _openConfirmCancelSheet(
                      context,
                      booking,
                      referenceNow,
                      controller,
                    )
                  : null,
              onModify: booking.canModify
                  ? () => controller.startModifyingBooking(booking)
                  : null,
              onOpenAccess: booking.isEligibleForCurrentAccess(referenceNow)
                  ? () => context.go(AppRoutes.access)
                  : null,
            ),
            const SizedBox(height: AppSpacing.s12),
          ],
        const SizedBox(height: AppSpacing.s16),
        const PzText('Reservas anteriores', variant: PzTextVariant.title),
        const SizedBox(height: AppSpacing.s8),
        if (state.pastBookings.isEmpty)
          const PzText(
            'Aún no hay reservas anteriores registradas.',
            variant: PzTextVariant.bodySecondary,
          )
        else ...<Widget>[
          for (final ReservationRecord booking
              in state.pastBookings) ...<Widget>[
            _ReservationCard(
              booking: booking,
              referenceNow: referenceNow,
              isBusy: state.isMutating,
            ),
            const SizedBox(height: AppSpacing.s12),
          ],
          if (state.hasMorePast)
            PzSecondaryButton(
              label: 'Cargar más reservas',
              icon: Icons.expand_more_rounded,
              isLoading: state.isLoadingMorePast,
              onPressed: state.isLoadingMorePast
                  ? null
                  : controller.loadMorePastReservations,
            ),
        ],
      ],
    );
  }

  Future<void> _openConfirmBookingSheet(
    BuildContext context,
    ScheduleSlot slot,
    DateTime referenceNow,
    ReservationRecord? modifyingBooking,
    SchedulesController controller,
  ) async {
    final bool isModification = modifyingBooking != null;
    await showPzBottomSheet<void>(
      context: context,
      title: isModification
          ? 'Confirmar cambio de franja'
          : 'Confirmar reserva',
      builder: (BuildContext sheetContext) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          PzText(
            SpanishDateFormatter.relativeDayLabel(slot.date, referenceNow),
            variant: PzTextVariant.bodySecondary,
          ),
          const SizedBox(height: AppSpacing.s12),
          PzInfoCard(
            title: slot.timeRangeLabel,
            description: slot.locationLabel,
            icon: Icons.schedule_rounded,
            badge: PzBadge(
              label:
                  '${slot.availableSpots} de ${slot.maxSpots} disponibles (último dato)',
              tone: slot.status == SlotStatus.fewSpots
                  ? PzBadgeTone.warning
                  : PzBadgeTone.success,
            ),
          ),
          const SizedBox(height: AppSpacing.s12),
          const PzText(
            'La reserva no genera automáticamente un código QR de ingreso. La confirmación depende de la respuesta del servicio.',
            variant: PzTextVariant.bodySecondary,
          ),
          const SizedBox(height: AppSpacing.s16),
          PzPrimaryButton(
            label: isModification ? 'Confirmar cambio' : 'Confirmar reserva',
            icon: Icons.check_circle_outline_rounded,
            onPressed: () async {
              Navigator.of(sheetContext).pop();
              final BookingActionResult? result = isModification
                  ? await controller.confirmModification(slot.slotId)
                  : await controller.confirmReservation(slot.slotId);
              if (result != null && context.mounted && !isModification) {
                await _openBookingSuccessSheet(
                  context,
                  result,
                  referenceNow,
                  controller,
                );
              }
            },
          ),
          const SizedBox(height: AppSpacing.s8),
          PzSecondaryButton(
            label: 'Volver',
            onPressed: () => Navigator.of(sheetContext).pop(),
          ),
        ],
      ),
    );
  }

  Future<void> _openBookingSuccessSheet(
    BuildContext context,
    BookingActionResult result,
    DateTime referenceNow,
    SchedulesController controller,
  ) async {
    final bool canOpenAccess = result.booking.isEligibleForCurrentAccess(
      referenceNow,
    );
    await showPzBottomSheet<void>(
      context: context,
      title: 'Reserva confirmada',
      builder: (BuildContext sheetContext) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          PzText(
            result.booking.isDemoData
                ? 'Operación ficticia de demostración'
                : 'Confirmación recibida',
            variant: PzTextVariant.bodySecondary,
          ),
          const SizedBox(height: AppSpacing.s12),
          PzInfoCard(
            title: result.booking.scheduleLabel(referenceNow),
            description: result.booking.locationLabel,
            icon: Icons.event_available_rounded,
            badge: PzBadge(
              label: result.booking.statusLabel,
              tone: PzBadgeTone.success,
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          PzPrimaryButton(
            label: 'Ir a Mis reservas',
            icon: Icons.list_alt_rounded,
            onPressed: () {
              Navigator.of(sheetContext).pop();
              controller.selectSegment(SchedulesTabSegment.myBookings);
            },
          ),
          if (canOpenAccess) ...<Widget>[
            const SizedBox(height: AppSpacing.s8),
            PzSecondaryButton(
              label: 'Ir a Acceso',
              icon: Icons.qr_code_rounded,
              onPressed: () {
                Navigator.of(sheetContext).pop();
                context.go(AppRoutes.access);
              },
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _openConfirmCancelSheet(
    BuildContext context,
    ReservationRecord booking,
    DateTime referenceNow,
    SchedulesController controller,
  ) async {
    await showPzBottomSheet<void>(
      context: context,
      title: 'Cancelar reserva',
      builder: (BuildContext sheetContext) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const PzText(
            'Esta acción actualizará tu cupo al confirmarse',
            variant: PzTextVariant.bodySecondary,
          ),
          const SizedBox(height: AppSpacing.s12),
          PzInfoCard(
            title: booking.scheduleLabel(referenceNow),
            description: booking.locationLabel,
            icon: Icons.event_busy_outlined,
          ),
          const SizedBox(height: AppSpacing.s12),
          const PzText(
            'El cupo solo se libera una vez el servicio confirme la cancelación. Si es tu única reserva de hoy, ya no podrás generar pase QR.',
            variant: PzTextVariant.bodySecondary,
          ),
          const SizedBox(height: AppSpacing.s16),
          PzPrimaryButton(
            label: 'Confirmar cancelación',
            icon: Icons.delete_outline_rounded,
            onPressed: () async {
              Navigator.of(sheetContext).pop();
              await controller.confirmCancellation(booking.bookingId);
            },
          ),
          const SizedBox(height: AppSpacing.s8),
          PzSecondaryButton(
            label: 'Conservar reserva',
            onPressed: () => Navigator.of(sheetContext).pop(),
          ),
        ],
      ),
    );
  }
}

class _SegmentSwitch extends StatelessWidget {
  const _SegmentSwitch({
    required this.active,
    required this.upcomingCount,
    required this.onChanged,
  });

  final SchedulesTabSegment active;
  final int upcomingCount;
  final ValueChanged<SchedulesTabSegment> onChanged;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    return PzSurface(
      padding: const EdgeInsets.all(AppSpacing.s4),
      borderRadius: AppSpacing.radiusMd,
      child: Row(
        children: <Widget>[
          Expanded(
            child: _SegmentButton(
              label: 'Disponibilidad',
              selected: active == SchedulesTabSegment.availability,
              colors: colors,
              onTap: () => onChanged(SchedulesTabSegment.availability),
            ),
          ),
          const SizedBox(width: AppSpacing.s4),
          Expanded(
            child: _SegmentButton(
              label: upcomingCount > 0
                  ? 'Mis reservas ($upcomingCount)'
                  : 'Mis reservas',
              selected: active == SchedulesTabSegment.myBookings,
              colors: colors,
              onTap: () => onChanged(SchedulesTabSegment.myBookings),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.colors,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final PzColorTheme colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
          decoration: BoxDecoration(
            color: selected ? colors.brandPrimary : Colors.transparent,
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          ),
          child: PzText(
            label,
            variant: PzTextVariant.label,
            color: selected ? colors.onBrandPrimary : colors.textPrimary,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class _DaySelectorStrip extends StatelessWidget {
  const _DaySelectorStrip({
    required this.today,
    required this.selectedDate,
    required this.horizonDays,
    required this.onSelect,
  });

  final DateTime today;
  final DateTime selectedDate;
  final int horizonDays;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List<Widget>.generate(horizonDays, (int index) {
          final DateTime date = today.add(Duration(days: index));
          final bool selected = SpanishDateFormatter.isSameCalendarDay(
            date,
            selectedDate,
          );
          return Padding(
            padding: EdgeInsets.only(
              right: index < horizonDays - 1 ? AppSpacing.s8 : 0,
            ),
            child: Semantics(
              button: true,
              selected: selected,
              label: SpanishDateFormatter.relativeDayLabel(date, today),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                onTap: () => onSelect(date),
                child: Container(
                  constraints: const BoxConstraints(
                    minWidth: 72,
                    minHeight: 64,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s12,
                    vertical: AppSpacing.s8,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? colors.brandPrimary : colors.surface,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    border: Border.all(
                      color: selected ? colors.brandPrimary : colors.border,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      PzText(
                        SpanishDateFormatter.shortDayChipLabel(date, today),
                        variant: PzTextVariant.metadata,
                        color: selected
                            ? colors.onBrandPrimary
                            : colors.textSecondary,
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      PzText(
                        '${date.day}',
                        variant: PzTextVariant.title,
                        color: selected
                            ? colors.onBrandPrimary
                            : colors.textPrimary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _SlotCard extends StatelessWidget {
  const _SlotCard({
    required this.slot,
    required this.referenceNow,
    required this.isModifyingMode,
    required this.isBusy,
    required this.onTapBook,
    required this.onTapViewBookings,
  });

  final ScheduleSlot slot;
  final DateTime referenceNow;
  final bool isModifyingMode;
  final bool isBusy;
  final VoidCallback onTapBook;
  final VoidCallback onTapViewBookings;

  @override
  Widget build(BuildContext context) {
    final (
      String badgeLabel,
      PzBadgeTone tone,
      IconData icon,
    ) = switch (slot.status) {
      SlotStatus.available => (
        '${slot.availableSpots} de ${slot.maxSpots} disponibles',
        PzBadgeTone.success,
        Icons.check_circle_outline_rounded,
      ),
      SlotStatus.fewSpots => (
        'Últimos ${slot.availableSpots} cupos',
        PzBadgeTone.warning,
        Icons.warning_amber_rounded,
      ),
      SlotStatus.full => ('Cupo lleno', PzBadgeTone.error, Icons.block_rounded),
      SlotStatus.alreadyBooked => (
        'Ya reservada',
        PzBadgeTone.info,
        Icons.event_available_rounded,
      ),
      SlotStatus.closed => (
        'Cerrada',
        PzBadgeTone.neutral,
        Icons.lock_clock_outlined,
      ),
      SlotStatus.outsideWindow => (
        'Fuera de plazo',
        PzBadgeTone.neutral,
        Icons.schedule_outlined,
      ),
    };

    return PzSurface(
      padding: const EdgeInsets.all(AppSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              PzText(slot.timeRangeLabel, variant: PzTextVariant.title),
              PzBadge(label: badgeLabel, tone: tone, icon: icon),
            ],
          ),
          const SizedBox(height: AppSpacing.s4),
          PzText(slot.locationLabel, variant: PzTextVariant.bodySecondary),
          if (slot.statusMessage != null) ...<Widget>[
            const SizedBox(height: AppSpacing.s8),
            PzText(slot.statusMessage!, variant: PzTextVariant.metadata),
          ],
          const SizedBox(height: AppSpacing.s12),
          if (slot.isBookedByUser)
            PzSecondaryButton(
              label: 'Ver en Mis reservas',
              icon: Icons.event_note_outlined,
              onPressed: onTapViewBookings,
            )
          else if (slot.canBook)
            PzPrimaryButton(
              label: isModifyingMode ? 'Cambiar a esta franja' : 'Reservar',
              icon: isModifyingMode
                  ? Icons.swap_horiz_rounded
                  : Icons.add_circle_outline_rounded,
              isLoading: isBusy,
              onPressed: isBusy ? null : onTapBook,
            )
          else
            const PzText(
              'No disponible para nueva reserva en este momento.',
              variant: PzTextVariant.metadata,
            ),
        ],
      ),
    );
  }
}

class _ReservationCard extends StatelessWidget {
  const _ReservationCard({
    required this.booking,
    required this.referenceNow,
    required this.isBusy,
    this.onCancel,
    this.onModify,
    this.onOpenAccess,
  });

  final ReservationRecord booking;
  final DateTime referenceNow;
  final bool isBusy;
  final VoidCallback? onCancel;
  final VoidCallback? onModify;
  final VoidCallback? onOpenAccess;

  @override
  Widget build(BuildContext context) {
    final PzBadgeTone tone = switch (booking.status) {
      BookingStatus.confirmed => PzBadgeTone.success,
      BookingStatus.cancelled => PzBadgeTone.error,
      BookingStatus.expired => PzBadgeTone.warning,
      BookingStatus.pending => PzBadgeTone.info,
      BookingStatus.completed || BookingStatus.used => PzBadgeTone.neutral,
    };

    return PzSurface(
      padding: const EdgeInsets.all(AppSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              PzBadge(label: booking.statusLabel, tone: tone),
              if (booking.isDemoData)
                const PzBadge(label: 'Demo', tone: PzBadgeTone.info),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          PzText(
            booking.scheduleLabel(referenceNow),
            variant: PzTextVariant.title,
          ),
          const SizedBox(height: AppSpacing.s4),
          PzText(booking.locationLabel, variant: PzTextVariant.bodySecondary),
          if (onOpenAccess != null ||
              onModify != null ||
              onCancel != null) ...<Widget>[
            const SizedBox(height: AppSpacing.s12),
            if (onOpenAccess != null) ...<Widget>[
              PzPrimaryButton(
                label: 'Ir a Acceso',
                icon: Icons.qr_code_rounded,
                onPressed: isBusy ? null : onOpenAccess,
              ),
              const SizedBox(height: AppSpacing.s8),
            ],
            if (onModify != null || onCancel != null)
              Wrap(
                spacing: AppSpacing.s8,
                runSpacing: AppSpacing.s8,
                children: <Widget>[
                  if (onModify != null)
                    PzSecondaryButton(
                      label: 'Modificar',
                      icon: Icons.swap_horiz_rounded,
                      onPressed: isBusy ? null : onModify,
                    ),
                  if (onCancel != null)
                    PzSecondaryButton(
                      label: 'Cancelar',
                      icon: Icons.close_rounded,
                      onPressed: isBusy ? null : onCancel,
                    ),
                ],
              ),
          ],
        ],
      ),
    );
  }
}

class _ModifyingBanner extends StatelessWidget {
  const _ModifyingBanner({
    required this.original,
    required this.referenceNow,
    required this.onCancel,
  });

  final ReservationRecord original;
  final DateTime referenceNow;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s12),
      decoration: BoxDecoration(
        color: colors.infoContainer,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: colors.info.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.swap_horiz_rounded, color: colors.onInfoContainer),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: PzText(
              'Cambiando: ${original.scheduleLabel(referenceNow)}',
              variant: PzTextVariant.bodySecondary,
              color: colors.onInfoContainer,
            ),
          ),
          IconButton(
            tooltip: 'Cancelar cambio',
            onPressed: onCancel,
            icon: Icon(Icons.close_rounded, color: colors.onInfoContainer),
          ),
        ],
      ),
    );
  }
}

class _FeedbackBanner extends StatelessWidget {
  const _FeedbackBanner({
    required this.message,
    required this.isError,
    required this.onDismiss,
  });

  final String message;
  final bool isError;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final PzColorTheme colors = context.pzColors;
    final Color bg = isError ? colors.errorContainer : colors.successContainer;
    final Color fg = isError
        ? colors.onErrorContainer
        : colors.onSuccessContainer;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            isError ? Icons.error_outline_rounded : Icons.check_circle_outline,
            color: fg,
          ),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: PzText(
              message,
              variant: PzTextVariant.bodySecondary,
              color: fg,
            ),
          ),
          IconButton(
            tooltip: 'Cerrar aviso',
            onPressed: onDismiss,
            icon: Icon(Icons.close_rounded, color: fg),
          ),
        ],
      ),
    );
  }
}

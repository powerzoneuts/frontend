import 'package:uts_powerzone/core/utils/spanish_date_formatter.dart';
import 'package:uts_powerzone/features/schedules/domain/entities/schedule_failure.dart';
import 'package:uts_powerzone/features/schedules/domain/entities/schedule_models.dart';
import 'package:uts_powerzone/features/schedules/domain/repositories/schedules_repository.dart';

/// Escenarios ficticios de Horarios y Reservas exclusivos de DEV Demo y pruebas.
enum DevScheduleScenario {
  standard('standard'),
  noReservations('no_reservations'),
  slotFull('slot_full'),
  facilityClosed('facility_closed'),
  conflictError('conflict_error'),
  weeklyLimit('weekly_limit'),
  networkError('network_error'),
  uncertainResponse('uncertain_response'),
  emptyDay('empty_day'),
  noAtomicModification('no_atomic_modification');

  const DevScheduleScenario(this.code);
  final String code;

  static DevScheduleScenario fromCode(String? code) {
    final String normalized = (code ?? '').trim().toLowerCase();
    return DevScheduleScenario.values.firstWhere(
      (DevScheduleScenario s) => s.code == normalized,
      orElse: () => DevScheduleScenario.standard,
    );
  }
}

class _MutableDemoSlot {
  _MutableDemoSlot({
    required this.slotId,
    required this.date,
    required this.startsAt,
    required this.endsAt,
    required this.locationLabel,
    required this.availableSpots,
    required this.maxSpots,
    this.statusMessage,
  });

  final String slotId;
  final DateTime date;
  final DateTime startsAt;
  final DateTime endsAt;
  final String locationLabel;
  int availableSpots;
  final int maxSpots;
  final String? statusMessage;
}

/// Repositorio en memoria de demostración exclusivo para `DEV Demo` y pruebas.
///
/// Funciona como fuente única de verdad ficticia para coordinar `Inicio`,
/// `Horarios` y `Acceso` dentro del escenario de demostración. Nunca se
/// instancia ni es alcanzable en `PROD`.
class DevDemoSchedulesRepository implements SchedulesRepository {
  DevDemoSchedulesRepository({
    DevScheduleScenario initialScenario = DevScheduleScenario.standard,
    DateTime Function()? nowProvider,
  }) : _scenario = initialScenario,
       _now = nowProvider ?? DateTime.now {
    _seed();
  }

  static const String _facilityLocation =
      'Sede principal Bucaramanga · Bloque deportivo';
  static const int _bookingHorizonDays = 7;

  final DateTime Function() _now;
  DevScheduleScenario _scenario;
  int _bookingCounter = 100;

  late List<_MutableDemoSlot> _slots;
  late List<ReservationRecord> _bookings;

  DevScheduleScenario get scenario => _scenario;

  void setScenario(DevScheduleScenario next) {
    _scenario = next;
    _seed();
  }

  ScheduleRulesSnapshot get rules => ScheduleRulesSnapshot(
    bookingHorizonDays: _bookingHorizonDays,
    supportsAtomicModification:
        _scenario != DevScheduleScenario.noAtomicModification,
    cancellationCutoffMinutes: 60,
    maxWeeklyBookings: 5,
    facilityName: _facilityLocation,
    isDemoData: true,
  );

  void _seed() {
    final DateTime now = _now();
    final DateTime today = SpanishDateFormatter.dateOnly(now);
    _slots = <_MutableDemoSlot>[];
    _bookings = <ReservationRecord>[];

    // Sembrar franjas para 7 días (hoy .. hoy + 6).
    for (int offset = 0; offset < _bookingHorizonDays; offset++) {
      final DateTime day = today.add(Duration(days: offset));
      // Mantener un día sin franjas cuando el escenario es `emptyDay` (hoy).
      if (_scenario == DevScheduleScenario.emptyDay && offset == 0) {
        continue;
      }
      // Día cerrado: domingo (offset > 0) o día actual si `facilityClosed`.
      if (_scenario == DevScheduleScenario.facilityClosed && offset == 0) {
        continue;
      }

      final List<(int, int, int, int)> specs = <(int, int, int, int)>[
        (7, 0, 14, 30),
        (9, 0, 3, 30),
        (11, 0, 9, 30),
        (14, 0, 12, 30),
        (16, 0, 11, 30),
        (18, 0, 0, 30),
      ];

      for (final (int startHour, int startMin, int spots, int maxSpots)
          in specs) {
        final DateTime starts = DateTime(
          day.year,
          day.month,
          day.day,
          startHour,
          startMin,
        );
        final DateTime ends = starts.add(const Duration(hours: 1));
        final String id =
            'demo-slot-${day.year}${day.month.toString().padLeft(2, '0')}${day.day.toString().padLeft(2, '0')}-${startHour.toString().padLeft(2, '0')}';

        int resolvedSpots = spots;
        if (_scenario == DevScheduleScenario.slotFull && offset == 0) {
          resolvedSpots = 0;
        } else if (offset == 0 && startHour == 16) {
          // Reserva de referencia inicial del día actual.
          resolvedSpots = 11;
        }

        _slots.add(
          _MutableDemoSlot(
            slotId: id,
            date: day,
            startsAt: starts,
            endsAt: ends,
            locationLabel: _facilityLocation,
            availableSpots: resolvedSpots,
            maxSpots: maxSpots,
            statusMessage: resolvedSpots == 0
                ? 'Todos los cupos de esta franja están ocupados.'
                : null,
          ),
        );
      }
    }

    // Reserva inicial confirmada para escenarios con reserva vigente hoy.
    final bool seedActiveBooking =
        _scenario != DevScheduleScenario.noReservations &&
        _scenario != DevScheduleScenario.facilityClosed &&
        _scenario != DevScheduleScenario.emptyDay;

    if (seedActiveBooking) {
      final DateTime today16 = DateTime(
        today.year,
        today.month,
        today.day,
        16,
        0,
      );
      final DateTime start =
          today16.isAfter(now.subtract(const Duration(hours: 1)))
          ? today16
          : DateTime(today.year, today.month, today.day, now.hour, 0);
      final DateTime end = start.add(const Duration(hours: 1));
      final String targetSlotId =
          'demo-slot-${today.year}${today.month.toString().padLeft(2, '0')}${today.day.toString().padLeft(2, '0')}-16';

      _bookings.add(
        ReservationRecord(
          bookingId: 'demo-res-01',
          slotId: targetSlotId,
          startsAt: start,
          endsAt: end,
          locationLabel: _facilityLocation,
          status: BookingStatus.confirmed,
          statusLabel: 'Confirmada (demo)',
          canCancel: true,
          canModify: true,
          isUpcoming: true,
          isDemoData: true,
          updatedAt: now,
        ),
      );
    }

    // Historial anterior ficticio (fechas consistentes con `_now()`).
    _bookings.addAll(<ReservationRecord>[
      ReservationRecord(
        bookingId: 'demo-res-past-1',
        slotId: 'demo-slot-past-1',
        startsAt: today
            .subtract(const Duration(days: 1))
            .add(const Duration(hours: 16)),
        endsAt: today
            .subtract(const Duration(days: 1))
            .add(const Duration(hours: 17)),
        locationLabel: _facilityLocation,
        status: BookingStatus.completed,
        statusLabel: 'Finalizada (demo)',
        canCancel: false,
        canModify: false,
        isUpcoming: false,
        isDemoData: true,
      ),
      ReservationRecord(
        bookingId: 'demo-res-past-2',
        slotId: 'demo-slot-past-2',
        startsAt: today
            .subtract(const Duration(days: 3))
            .add(const Duration(hours: 10)),
        endsAt: today
            .subtract(const Duration(days: 3))
            .add(const Duration(hours: 11)),
        locationLabel: _facilityLocation,
        status: BookingStatus.used,
        statusLabel: 'Asistencia registrada (demo)',
        canCancel: false,
        canModify: false,
        isUpcoming: false,
        isDemoData: true,
      ),
      ReservationRecord(
        bookingId: 'demo-res-past-3',
        slotId: 'demo-slot-past-3',
        startsAt: today
            .subtract(const Duration(days: 5))
            .add(const Duration(hours: 14)),
        endsAt: today
            .subtract(const Duration(days: 5))
            .add(const Duration(hours: 15)),
        locationLabel: _facilityLocation,
        status: BookingStatus.cancelled,
        statusLabel: 'Cancelada (demo)',
        canCancel: false,
        canModify: false,
        isUpcoming: false,
        isDemoData: true,
      ),
      ReservationRecord(
        bookingId: 'demo-res-past-4',
        slotId: 'demo-slot-past-4',
        startsAt: today
            .subtract(const Duration(days: 8))
            .add(const Duration(hours: 8)),
        endsAt: today
            .subtract(const Duration(days: 8))
            .add(const Duration(hours: 9)),
        locationLabel: _facilityLocation,
        status: BookingStatus.expired,
        statusLabel: 'Vencida (demo)',
        canCancel: false,
        canModify: false,
        isUpcoming: false,
        isDemoData: true,
      ),
      ReservationRecord(
        bookingId: 'demo-res-past-5',
        slotId: 'demo-slot-past-5',
        startsAt: today
            .subtract(const Duration(days: 10))
            .add(const Duration(hours: 16)),
        endsAt: today
            .subtract(const Duration(days: 10))
            .add(const Duration(hours: 17)),
        locationLabel: _facilityLocation,
        status: BookingStatus.completed,
        statusLabel: 'Finalizada (demo)',
        canCancel: false,
        canModify: false,
        isUpcoming: false,
        isDemoData: true,
      ),
      ReservationRecord(
        bookingId: 'demo-res-past-6',
        slotId: 'demo-slot-past-6',
        startsAt: today
            .subtract(const Duration(days: 12))
            .add(const Duration(hours: 9)),
        endsAt: today
            .subtract(const Duration(days: 12))
            .add(const Duration(hours: 10)),
        locationLabel: _facilityLocation,
        status: BookingStatus.completed,
        statusLabel: 'Finalizada (demo)',
        canCancel: false,
        canModify: false,
        isUpcoming: false,
        isDemoData: true,
      ),
    ]);
  }

  /// Lectura sincrónica interna para coordinar `Inicio` y `Acceso` en DEV Demo.
  ReservationRecord? currentNextReservation() {
    final List<ReservationRecord> active =
        _bookings
            .where(
              (ReservationRecord b) =>
                  b.isUpcoming && b.status == BookingStatus.confirmed,
            )
            .toList()
          ..sort(
            (ReservationRecord a, ReservationRecord b) =>
                a.startsAt.compareTo(b.startsAt),
          );
    return active.isEmpty ? null : active.first;
  }

  /// Lectura sincrónica de la reserva elegible para el día actual (Acceso QR).
  ReservationRecord? currentAccessEligibleReservation() {
    final DateTime now = _now();
    final List<ReservationRecord> eligible =
        _bookings
            .where((ReservationRecord b) => b.isEligibleForCurrentAccess(now))
            .toList()
          ..sort(
            (ReservationRecord a, ReservationRecord b) =>
                a.startsAt.compareTo(b.startsAt),
          );
    return eligible.isEmpty ? null : eligible.first;
  }

  @override
  bool get isConfigured => true;

  @override
  bool get isSimulated => true;

  @override
  Future<ScheduleDayAvailability> fetchDayAvailability({
    required String userId,
    required DateTime date,
  }) async {
    if (_scenario == DevScheduleScenario.networkError) {
      throw const ScheduleNetworkFailure(
        message: 'No fue posible cargar los horarios. Verifica tu conexión e intenta de nuevo.',
      );
    }

    final DateTime now = _now();
    final DateTime today = SpanishDateFormatter.dateOnly(now);
    final DateTime target = SpanishDateFormatter.dateOnly(date);
    final int dayOffset = target.difference(today).inDays;

    if (dayOffset < 0 || dayOffset >= _bookingHorizonDays) {
      return ScheduleDayAvailability(
        date: target,
        facilityStatus: FacilityDayStatus.outsideWindow,
        slots: const <ScheduleSlot>[],
        rules: rules,
        facilityMessage: 'Esta fecha está fuera del horizonte de reserva permitido (7 días en demostración).',
        isDemoData: true,
      );
    }

    if (_scenario == DevScheduleScenario.facilityClosed && dayOffset == 0) {
      return ScheduleDayAvailability(
        date: target,
        facilityStatus: FacilityDayStatus.closed,
        slots: const <ScheduleSlot>[],
        rules: rules,
        facilityMessage: 'La sede se encuentra cerrada temporalmente por mantenimiento en esta fecha (demostración).',
        isDemoData: true,
      );
    }

    final List<ScheduleSlot> daySlots =
        _slots
            .where(
              (_MutableDemoSlot s) =>
                  SpanishDateFormatter.isSameCalendarDay(s.date, target),
            )
            .map((_MutableDemoSlot s) {
              final ReservationRecord? matchingBooking = _bookings
                  .where(
                    (ReservationRecord b) =>
                        b.slotId == s.slotId &&
                        b.status == BookingStatus.confirmed,
                  )
                  .firstOrNull;
              final bool booked = matchingBooking != null;
              final SlotStatus status;
              if (booked) {
                status = SlotStatus.alreadyBooked;
              } else if (s.availableSpots <= 0) {
                status = SlotStatus.full;
              } else if (s.availableSpots <= 4) {
                status = SlotStatus.fewSpots;
              } else {
                status = SlotStatus.available;
              }

              return ScheduleSlot(
                slotId: s.slotId,
                date: s.date,
                startsAt: s.startsAt,
                endsAt: s.endsAt,
                locationLabel: s.locationLabel,
                status: status,
                availableSpots: s.availableSpots,
                maxSpots: s.maxSpots,
                isBookedByUser: booked,
                activeBookingId: matchingBooking?.bookingId,
                statusMessage: s.statusMessage,
              );
            })
            .toList()
          ..sort(
            (ScheduleSlot a, ScheduleSlot b) =>
                a.startsAt.compareTo(b.startsAt),
          );

    return ScheduleDayAvailability(
      date: target,
      facilityStatus: FacilityDayStatus.open,
      slots: daySlots,
      rules: rules,
      isDemoData: true,
    );
  }

  @override
  Future<ReservationsPage> fetchReservations({
    required String userId,
    int page = 0,
    int pageSize = 5,
  }) async {
    if (_scenario == DevScheduleScenario.networkError) {
      throw const ScheduleNetworkFailure(
        message: 'No pudimos consultar tus reservas en este momento.',
      );
    }

    final List<ReservationRecord> upcoming =
        _bookings.where((ReservationRecord b) => b.isUpcoming).toList()..sort(
          (ReservationRecord a, ReservationRecord b) =>
              a.startsAt.compareTo(b.startsAt),
        );
    final List<ReservationRecord> pastAll =
        _bookings.where((ReservationRecord b) => !b.isUpcoming).toList()..sort(
          (ReservationRecord a, ReservationRecord b) =>
              b.startsAt.compareTo(a.startsAt),
        );

    final int start = page * pageSize;
    final int end = (start + pageSize).clamp(0, pastAll.length);
    final List<ReservationRecord> pastSlice = start >= pastAll.length
        ? const <ReservationRecord>[]
        : pastAll.sublist(start, end);

    return ReservationsPage(
      upcoming: upcoming,
      past: pastSlice,
      page: page,
      hasMorePast: end < pastAll.length,
      isDemoData: true,
    );
  }

  @override
  Future<BookingActionResult> createReservation({
    required String userId,
    required String slotId,
  }) async {
    if (_scenario == DevScheduleScenario.networkError) {
      throw const ScheduleNetworkFailure(
        message: 'No se pudo completar la reserva por un problema de conexión. Intenta nuevamente.',
      );
    }
    if (_scenario == DevScheduleScenario.uncertainResponse) {
      throw const ScheduleRejectedFailure(
        reason: ScheduleRejectionReason.uncertainResponse,
        message: 'No recibimos confirmación del servidor. Actualiza tus reservas antes de reintentar para evitar duplicados.',
      );
    }
    if (_scenario == DevScheduleScenario.weeklyLimit) {
      throw const ScheduleRejectedFailure(
        reason: ScheduleRejectionReason.weeklyLimitReached,
        message: 'Alcanzaste el límite semanal de reservas permitido en este escenario de demostración.',
      );
    }
    if (_scenario == DevScheduleScenario.conflictError) {
      throw const ScheduleRejectedFailure(
        reason: ScheduleRejectionReason.conflictExists,
        message: 'Ya tienes una reserva activa que se cruza con este horario.',
      );
    }

    final _MutableDemoSlot? slot = _slots
        .where((_MutableDemoSlot s) => s.slotId == slotId)
        .firstOrNull;
    if (slot == null) {
      throw const ScheduleRejectedFailure(
        reason: ScheduleRejectionReason.outsideBookingWindow,
        message: 'La franja seleccionada ya no está disponible.',
      );
    }
    final bool alreadyBooked = _bookings.any(
      (ReservationRecord b) =>
          b.slotId == slotId && b.status == BookingStatus.confirmed,
    );
    if (alreadyBooked) {
      throw const ScheduleRejectedFailure(
        reason: ScheduleRejectionReason.conflictExists,
        message: 'Ya cuentas con una reserva confirmada en esta franja.',
      );
    }
    if (slot.availableSpots <= 0) {
      throw const ScheduleRejectedFailure(
        reason: ScheduleRejectionReason.slotFull,
        message: 'Los cupos para esta franja se agotaron. Selecciona otro horario disponible.',
      );
    }

    slot.availableSpots -= 1;
    _bookingCounter += 1;
    final DateTime now = _now();
    final ReservationRecord record = ReservationRecord(
      bookingId: 'demo-res-$_bookingCounter',
      slotId: slot.slotId,
      startsAt: slot.startsAt,
      endsAt: slot.endsAt,
      locationLabel: slot.locationLabel,
      status: BookingStatus.confirmed,
      statusLabel: 'Confirmada (demo)',
      canCancel: true,
      canModify: true,
      isUpcoming: true,
      isDemoData: true,
      updatedAt: now,
    );
    _bookings.add(record);

    return BookingActionResult(
      booking: record,
      message: 'Reserva confirmada en demostración.',
    );
  }

  @override
  Future<void> cancelReservation({
    required String userId,
    required String bookingId,
  }) async {
    if (_scenario == DevScheduleScenario.networkError) {
      throw const ScheduleNetworkFailure(
        message: 'No pudimos cancelar la reserva por un error de red. Tu cupo sigue activo.',
      );
    }
    if (_scenario == DevScheduleScenario.uncertainResponse) {
      throw const ScheduleRejectedFailure(
        reason: ScheduleRejectionReason.uncertainResponse,
        message: 'La cancelación no pudo confirmarse. Actualiza «Mis reservas» para verificar el estado real.',
      );
    }

    final int index = _bookings.indexWhere(
      (ReservationRecord b) => b.bookingId == bookingId,
    );
    if (index == -1) {
      throw const ScheduleRejectedFailure(
        reason: ScheduleRejectionReason.reservationNotFound,
        message: 'No encontramos la reserva solicitada.',
      );
    }

    final ReservationRecord current = _bookings[index];
    if (current.status != BookingStatus.confirmed || !current.canCancel) {
      throw const ScheduleRejectedFailure(
        reason: ScheduleRejectionReason.reservationNotFound,
        message: 'Esta reserva ya no puede cancelarse.',
      );
    }

    final _MutableDemoSlot? slot = _slots
        .where((_MutableDemoSlot s) => s.slotId == current.slotId)
        .firstOrNull;
    if (slot != null && slot.availableSpots < slot.maxSpots) {
      slot.availableSpots += 1;
    }

    _bookings[index] = ReservationRecord(
      bookingId: current.bookingId,
      slotId: current.slotId,
      startsAt: current.startsAt,
      endsAt: current.endsAt,
      locationLabel: current.locationLabel,
      status: BookingStatus.cancelled,
      statusLabel: 'Cancelada (demo)',
      canCancel: false,
      canModify: false,
      isUpcoming: false,
      isDemoData: true,
      updatedAt: _now(),
    );
  }

  @override
  Future<BookingActionResult> modifyReservation({
    required String userId,
    required String bookingId,
    required String newSlotId,
  }) async {
    if (!rules.supportsAtomicModification) {
      throw const ScheduleRejectedFailure(
        reason: ScheduleRejectionReason.modificationNotSupported,
        message: 'La modificación directa no está habilitada para este escenario. Tu reserva original se mantiene sin cambios.',
      );
    }
    if (_scenario == DevScheduleScenario.networkError) {
      throw const ScheduleNetworkFailure(
        message: 'No pudimos modificar la reserva. Tu franja original se conserva sin cambios.',
      );
    }
    if (_scenario == DevScheduleScenario.conflictError) {
      throw const ScheduleRejectedFailure(
        reason: ScheduleRejectionReason.conflictExists,
        message: 'No se pudo cambiar a la franja elegida por cruce de horario. Tu reserva original se conserva.',
      );
    }

    final int index = _bookings.indexWhere(
      (ReservationRecord b) => b.bookingId == bookingId,
    );
    if (index == -1) {
      throw const ScheduleRejectedFailure(
        reason: ScheduleRejectionReason.reservationNotFound,
        message: 'No encontramos la reserva original.',
      );
    }
    final ReservationRecord original = _bookings[index];
    if (original.status != BookingStatus.confirmed || !original.canModify) {
      throw const ScheduleRejectedFailure(
        reason: ScheduleRejectionReason.reservationNotFound,
        message: 'Esta reserva ya no admite cambios.',
      );
    }

    final _MutableDemoSlot? targetSlot = _slots
        .where((_MutableDemoSlot s) => s.slotId == newSlotId)
        .firstOrNull;
    if (targetSlot == null || targetSlot.availableSpots <= 0) {
      throw const ScheduleRejectedFailure(
        reason: ScheduleRejectionReason.slotFull,
        message: 'La nueva franja no tiene cupos disponibles. Conservaste tu reserva original.',
      );
    }
    if (targetSlot.slotId == original.slotId) {
      throw const ScheduleRejectedFailure(
        reason: ScheduleRejectionReason.conflictExists,
        message: 'Selecciona una franja distinta a tu reserva actual.',
      );
    }

    // Operación atómica en memoria: liberar cupo anterior y tomar nuevo cupo.
    final _MutableDemoSlot? previousSlot = _slots
        .where((_MutableDemoSlot s) => s.slotId == original.slotId)
        .firstOrNull;
    if (previousSlot != null &&
        previousSlot.availableSpots < previousSlot.maxSpots) {
      previousSlot.availableSpots += 1;
    }
    targetSlot.availableSpots -= 1;

    final ReservationRecord updated = ReservationRecord(
      bookingId: original.bookingId,
      slotId: targetSlot.slotId,
      startsAt: targetSlot.startsAt,
      endsAt: targetSlot.endsAt,
      locationLabel: targetSlot.locationLabel,
      status: BookingStatus.confirmed,
      statusLabel: 'Modificada (demo)',
      canCancel: true,
      canModify: true,
      isUpcoming: true,
      isDemoData: true,
      updatedAt: _now(),
    );
    _bookings[index] = updated;

    return BookingActionResult(
      booking: updated,
      message: 'Reserva actualizada a la nueva franja (demostración).',
      isAtomicModification: true,
    );
  }

  @override
  Future<ReservationRecord?> fetchNextReservation({
    required String userId,
  }) async => currentNextReservation();
}

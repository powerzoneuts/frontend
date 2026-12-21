import 'package:flutter/foundation.dart';
import 'package:uts_powerzone/core/utils/spanish_date_formatter.dart';

/// Estado operativo general de la sede para una fecha seleccionada.
enum FacilityDayStatus { open, closed, outsideWindow }

/// Estado individual de una franja horaria reservable.
enum SlotStatus {
  available,
  fewSpots,
  full,
  closed,
  outsideWindow,
  alreadyBooked,
}

/// Estado del ciclo de vida de una reserva.
enum BookingStatus { confirmed, cancelled, completed, expired, used, pending }

/// Reglas visibles proporcionadas por el repositorio (nunca decididas por UI).
@immutable
class ScheduleRulesSnapshot {
  const ScheduleRulesSnapshot({
    required this.bookingHorizonDays,
    required this.supportsAtomicModification,
    required this.cancellationCutoffMinutes,
    required this.facilityName,
    this.maxWeeklyBookings,
    this.isDemoData = false,
  });

  final int bookingHorizonDays;
  final bool supportsAtomicModification;
  final int cancellationCutoffMinutes;
  final String facilityName;
  final int? maxWeeklyBookings;
  final bool isDemoData;
}

/// Franja horaria consultable y potencialmente reservable.
@immutable
class ScheduleSlot {
  const ScheduleSlot({
    required this.slotId,
    required this.date,
    required this.startsAt,
    required this.endsAt,
    required this.locationLabel,
    required this.status,
    required this.availableSpots,
    required this.maxSpots,
    this.isBookedByUser = false,
    this.activeBookingId,
    this.statusMessage,
  });

  final String slotId;
  final DateTime date;
  final DateTime startsAt;
  final DateTime endsAt;
  final String locationLabel;
  final SlotStatus status;
  final int availableSpots;
  final int maxSpots;
  final bool isBookedByUser;
  final String? activeBookingId;
  final String? statusMessage;

  bool get canBook =>
      !isBookedByUser &&
      (status == SlotStatus.available || status == SlotStatus.fewSpots) &&
      availableSpots > 0;

  String get timeRangeLabel =>
      SpanishDateFormatter.formatTimeRange(startsAt, endsAt);
}

/// Disponibilidad completa de una fecha específica.
@immutable
class ScheduleDayAvailability {
  const ScheduleDayAvailability({
    required this.date,
    required this.facilityStatus,
    required this.slots,
    required this.rules,
    this.facilityMessage,
    this.isDemoData = false,
    this.isBackendPending = false,
  });

  final DateTime date;
  final FacilityDayStatus facilityStatus;
  final List<ScheduleSlot> slots;
  final ScheduleRulesSnapshot rules;
  final String? facilityMessage;
  final bool isDemoData;
  final bool isBackendPending;
}

/// Registro de reserva perteneciente al usuario autenticado.
@immutable
class ReservationRecord {
  const ReservationRecord({
    required this.bookingId,
    required this.slotId,
    required this.startsAt,
    required this.endsAt,
    required this.locationLabel,
    required this.status,
    required this.statusLabel,
    required this.canCancel,
    required this.canModify,
    required this.isUpcoming,
    this.isDemoData = false,
    this.updatedAt,
  });

  final String bookingId;
  final String slotId;
  final DateTime startsAt;
  final DateTime endsAt;
  final String locationLabel;
  final BookingStatus status;
  final String statusLabel;
  final bool canCancel;
  final bool canModify;
  final bool isUpcoming;
  final bool isDemoData;
  final DateTime? updatedAt;

  /// Determina si la franja corresponde a una ventana elegible para ingreso hoy.
  bool isEligibleForCurrentAccess(DateTime referenceNow) {
    if (status != BookingStatus.confirmed) return false;
    final bool sameDay = SpanishDateFormatter.isSameCalendarDay(
      startsAt,
      referenceNow,
    );
    return sameDay && endsAt.isAfter(referenceNow);
  }

  String scheduleLabel(DateTime referenceNow) =>
      SpanishDateFormatter.formatScheduleLabel(startsAt, endsAt, referenceNow);
}

/// Página de resultados de «Mis reservas».
@immutable
class ReservationsPage {
  const ReservationsPage({
    required this.upcoming,
    required this.past,
    required this.page,
    required this.hasMorePast,
    this.isDemoData = false,
    this.isBackendPending = false,
  });

  final List<ReservationRecord> upcoming;
  final List<ReservationRecord> past;
  final int page;
  final bool hasMorePast;
  final bool isDemoData;
  final bool isBackendPending;
}

/// Respuesta confirmada tras reservar o modificar una reserva.
@immutable
class BookingActionResult {
  const BookingActionResult({
    required this.booking,
    required this.message,
    this.isAtomicModification = false,
  });

  final ReservationRecord booking;
  final String message;
  final bool isAtomicModification;
}

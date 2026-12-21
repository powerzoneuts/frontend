import 'package:uts_powerzone/features/schedules/domain/entities/schedule_models.dart';

/// Contrato abstracto de Horarios y Reservas (`F05-A` frontend).
///
/// La validación real de cupos transaccionales, límites semanales, concurrencia,
/// idempotencia y reglas institucionales pertenece exclusivamente al backend.
abstract interface class SchedulesRepository {
  bool get isConfigured;
  bool get isSimulated;

  Future<ScheduleDayAvailability> fetchDayAvailability({
    required String userId,
    required DateTime date,
  });

  Future<ReservationsPage> fetchReservations({
    required String userId,
    int page = 0,
    int pageSize = 5,
  });

  Future<BookingActionResult> createReservation({
    required String userId,
    required String slotId,
  });

  Future<void> cancelReservation({
    required String userId,
    required String bookingId,
  });

  Future<BookingActionResult> modifyReservation({
    required String userId,
    required String bookingId,
    required String newSlotId,
  });

  /// Resuelve la próxima reserva confirmada para sincronizar Inicio y Acceso.
  Future<ReservationRecord?> fetchNextReservation({required String userId});
}

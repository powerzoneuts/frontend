import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'package:uts_powerzone/features/schedules/domain/entities/schedule_failure.dart';
import 'package:uts_powerzone/features/schedules/domain/entities/schedule_models.dart';
import 'package:uts_powerzone/features/schedules/domain/repositories/schedules_repository.dart';

/// Adaptador oficial hacia Supabase para Horarios y Reservas (`F05-B`).
///
/// Hasta que las tablas, politicas RLS y RPC transaccionales esten desplegadas
/// y verificadas en backend, responde de forma honesta sin simular franjas,
/// cupos, reservas ni cancelaciones locales.
class SupabaseSchedulesRepository implements SchedulesRepository {
  const SupabaseSchedulesRepository({required this.client});

  final sb.SupabaseClient? client;

  static const String _unavailableMessage =
      'No podemos consultar los horarios en este momento. La integración institucional de horarios y reservas todavía no está disponible.';

  @override
  bool get isConfigured => client != null;

  @override
  bool get isSimulated => false;

  ScheduleServiceUnavailableFailure _pending() =>
      const ScheduleServiceUnavailableFailure(
        message: _unavailableMessage,
        isBackendPending: true,
      );

  @override
  Future<ScheduleDayAvailability> fetchDayAvailability({
    required String userId,
    required DateTime date,
  }) async {
    throw _pending();
  }

  @override
  Future<ReservationsPage> fetchReservations({
    required String userId,
    int page = 0,
    int pageSize = 5,
  }) async {
    throw _pending();
  }

  @override
  Future<BookingActionResult> createReservation({
    required String userId,
    required String slotId,
  }) async {
    throw _pending();
  }

  @override
  Future<void> cancelReservation({
    required String userId,
    required String bookingId,
  }) async {
    throw _pending();
  }

  @override
  Future<BookingActionResult> modifyReservation({
    required String userId,
    required String bookingId,
    required String newSlotId,
  }) async {
    throw _pending();
  }

  @override
  Future<ReservationRecord?> fetchNextReservation({
    required String userId,
  }) async => null;
}

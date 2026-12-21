import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'package:uts_powerzone/features/access/domain/entities/access_failure.dart';
import 'package:uts_powerzone/features/access/domain/entities/access_models.dart';
import 'package:uts_powerzone/features/access/domain/repositories/access_repository.dart';

/// Repositorio oficial de Acceso QR y geolocalizacion contra Supabase (F04-A).
///
/// Mientras las funciones de servidor (solicitud de pase QR firmado, geocerca,
/// validacion en porteria e historial de asistencias) no esten desplegadas y
/// verificadas en F04-B, reporta indisponibilidad honesta sin fabricar tokens,
/// reservas ni registros locales.
class SupabaseAccessRepository implements AccessRepository {
  const SupabaseAccessRepository({this.client});

  final sb.SupabaseClient? client;

  @override
  bool get isConfigured => client != null;

  @override
  bool get isSimulated => false;

  @override
  Future<AccessOverviewSnapshot> fetchAccessOverview({
    required String userId,
  }) async {
    return AccessOverviewSnapshot(
      availabilityStatus: GymAvailabilityStatus.pendingIntegration,
      availabilityLabel: 'Servicio no disponible',
      statusMessage: isConfigured
          ? 'El servicio institucional de acceso QR aún no está habilitado en este servidor.'
          : 'El control de ingreso institucional todavía no está disponible en esta versión.',
      isDemoData: false,
      isBackendPending: true,
    );
  }

  @override
  Future<AccessQrPass> requestAccessQrPass({
    required String userId,
    required AccessLocationFix locationFix,
    String? reservationId,
  }) async {
    throw const AccessServiceUnavailableFailure(
      message: 'No es posible generar tu código QR porque el servicio institucional de validación aún no está habilitado.',
    );
  }

  @override
  Future<AttendanceHistoryPage> fetchAttendanceHistory({
    required String userId,
    int page = 0,
    int pageSize = 5,
  }) async {
    if (!isConfigured) {
      throw const AccessServiceUnavailableFailure(
        message: 'El historial de asistencias estará disponible cuando se habilite la conexión institucional.',
      );
    }
    return AttendanceHistoryPage(
      items: const <AttendanceHistoryRecord>[],
      page: page,
      hasMore: false,
      isDemoData: false,
    );
  }

  @override
  Future<QrValidationDecision> validateScannedQr({
    required String trainerUserId,
    required String rawQrPayload,
  }) async {
    throw const AccessServiceUnavailableFailure(
      message: 'El validador de portería requiere conexión activa con el servicio institucional de acceso.',
    );
  }

  @override
  Future<ActiveAttendanceSession?> registerConfirmedExit({
    required String userId,
    required String sessionId,
  }) async {
    throw const AccessServiceUnavailableFailure();
  }
}
